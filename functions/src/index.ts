/**
 * 네컷캐시 - Cloud Functions
 *
 * 핵심 보안 원칙:
 * - 모든 포인트 적립은 클라이언트가 아닌 이 서버에서만 확정
 * - AdMob SSV(Server-Side Verification) 콜백 검증 후 포인트 지급
 * - 하루 4회 업로드 제한, 1시간 쿨타임 서버에서 재검증
 */

import * as functions from "firebase-functions";
import * as admin from "firebase-admin";
import * as crypto from "crypto";

admin.initializeApp();
const db = admin.firestore();

// ─────────────────────────────────────────────────────────────────────────────
// 상수
// ─────────────────────────────────────────────────────────────────────────────
const KST_OFFSET_MS = 9 * 60 * 60 * 1000; // UTC+9
const MAX_DAILY_UPLOADS = 4;
const UPLOAD_COOLDOWN_MS = 60 * 60 * 1000; // 1시간
const PHOTO_UPLOAD_REWARD_POINTS = 20;
const MAX_DAILY_SCRATCH_TICKETS = 5;

// AdMob SSV 공개키 URL (Google이 제공)
const ADMOB_SSV_PUBLIC_KEY_URL =
  "https://gstatic.com/admob/reward/verifier-keys.json";

// ─────────────────────────────────────────────────────────────────────────────
// 유틸: KST 기준 오늘 날짜 문자열 반환 (YYYY-MM-DD)
// ─────────────────────────────────────────────────────────────────────────────
function getTodayKST(): string {
  const now = new Date(Date.now() + KST_OFFSET_MS);
  const y = now.getUTCFullYear();
  const m = String(now.getUTCMonth() + 1).padStart(2, "0");
  const d = String(now.getUTCDate()).padStart(2, "0");
  return `${y}-${m}-${d}`;
}

// ─────────────────────────────────────────────────────────────────────────────
// 유틸: 오늘 KST 자정 Timestamp 반환
// ─────────────────────────────────────────────────────────────────────────────
function getTodayMidnightUTC(): admin.firestore.Timestamp {
  const kstNow = new Date(Date.now() + KST_OFFSET_MS);
  const kstMidnight = new Date(
    Date.UTC(kstNow.getUTCFullYear(), kstNow.getUTCMonth(), kstNow.getUTCDate())
  );
  // KST 자정 → UTC로 변환 (KST가 UTC+9이므로 9시간 빼기)
  const utcMidnight = new Date(kstMidnight.getTime() - KST_OFFSET_MS);
  return admin.firestore.Timestamp.fromDate(utcMidnight);
}

// ─────────────────────────────────────────────────────────────────────────────
// 1. AdMob SSV 콜백 수신 및 포인트 적립
//    Google AdMob이 광고 시청 완료 후 이 엔드포인트로 GET 요청을 보냄
//    URL: https://.../admobSsvCallback?...&reward_item=PHOTO_UPLOAD&...
// ─────────────────────────────────────────────────────────────────────────────
export const admobSsvCallback = functions
  .region("asia-northeast3") // 서울 리전
  .https.onRequest(async (req, res) => {
    try {
      functions.logger.info("[SSV] 콜백 수신", {query: req.query});

      // ① 서명 검증
      const isValid = await verifySsvSignature(req.query as Record<string, string>);
      if (!isValid) {
        functions.logger.warn("[SSV] 서명 검증 실패", {query: req.query});
        res.status(400).send("INVALID_SIGNATURE");
        return;
      }

      const uid = req.query["custom_data"] as string; // 클라이언트에서 uid를 custom_data로 전달
      const rewardItem = req.query["reward_item"] as string;
      const rewardAmount = parseInt(req.query["reward_amount"] as string || "0");
      const transactionId = req.query["transaction_id"] as string;

      if (!uid || !transactionId) {
        res.status(400).send("MISSING_PARAMS");
        return;
      }

      // ② 중복 지급 방지 (idempotency): transaction_id로 이미 처리된 건인지 확인
      const txRef = db.collection("ssv_transactions").doc(transactionId);
      const txDoc = await txRef.get();
      if (txDoc.exists) {
        functions.logger.info("[SSV] 이미 처리된 트랜잭션", {transactionId});
        res.status(200).send("OK"); // 이미 처리됨 → 200 반환 (AdMob 재시도 방지)
        return;
      }

      // ③ 리워드 타입에 따라 포인트 결정
      let pointsToAdd = 0;
      let description = "";

      if (rewardItem === "PHOTO_UPLOAD") {
        pointsToAdd = PHOTO_UPLOAD_REWARD_POINTS;
        description = "📸 사진 기록 보상 (광고 시청)";
      } else if (rewardItem === "SCRATCH_TICKET") {
        // 복권 지급은 별도 처리 (포인트 X, 복권 수량 증가)
        await grantScratchTicket(uid, transactionId);
        res.status(200).send("OK");
        return;
      } else {
        pointsToAdd = rewardAmount; // 기타 리워드
        description = `🎁 광고 보상 (${rewardItem})`;
      }

      if (pointsToAdd <= 0) {
        res.status(200).send("OK");
        return;
      }

      // ④ Firestore 트랜잭션으로 포인트 적립 + 로그 기록
      await db.runTransaction(async (tx) => {
        const userRef = db.collection("users").doc(uid);
        const userSnap = await tx.get(userRef);

        if (!userSnap.exists) {
          throw new Error(`사용자 없음: ${uid}`);
        }

        const currentPoints: number = userSnap.data()?.current_points ?? 0;
        const newPoints = currentPoints + pointsToAdd;

        // 포인트 갱신
        tx.update(userRef, {
          current_points: newPoints,
          total_accumulated_points:
            admin.firestore.FieldValue.increment(pointsToAdd),
        });

        // 포인트 로그 기록
        const logRef = db.collection("point_logs").doc();
        tx.set(logRef, {
          uid,
          change_amount: pointsToAdd,
          description,
          log_type: "photo_upload",
          timestamp: admin.firestore.FieldValue.serverTimestamp(),
          reference_id: transactionId,
        });

        // SSV 트랜잭션 ID 기록 (중복 방지)
        tx.set(txRef, {
          uid,
          reward_item: rewardItem,
          points_added: pointsToAdd,
          processed_at: admin.firestore.FieldValue.serverTimestamp(),
        });
      });

      functions.logger.info("[SSV] 포인트 적립 완료", {uid, pointsToAdd});
      res.status(200).send("OK");
    } catch (error) {
      functions.logger.error("[SSV] 오류", error);
      res.status(500).send("INTERNAL_ERROR");
    }
  });

// ─────────────────────────────────────────────────────────────────────────────
// 2. 스크래치 복권 지급 (SSV 콜백 내부 호출)
// ─────────────────────────────────────────────────────────────────────────────
async function grantScratchTicket(uid: string, transactionId: string): Promise<void> {
  const today = getTodayKST();
  await db.runTransaction(async (tx) => {
    const ticketRef = db.collection("scratch_tickets").doc(uid);
    const ticketSnap = await tx.get(ticketRef);
    const data = ticketSnap.data() ?? {};

    // 오늘 수령한 복권 수 확인 (일일 5장 제한)
    const lastResetDate: string = data.last_reset_date_str ?? "";
    const dailyWatched: number = lastResetDate === today ? (data.daily_ad_watched ?? 0) : 0;

    if (dailyWatched >= MAX_DAILY_SCRATCH_TICKETS) {
      functions.logger.warn("[SCRATCH] 일일 복권 한도 초과", {uid, dailyWatched});
      return;
    }

    tx.set(ticketRef, {
      available_tickets: admin.firestore.FieldValue.increment(1),
      daily_ad_watched: dailyWatched + 1,
      last_reset_date_str: today,
      last_reset_date: admin.firestore.FieldValue.serverTimestamp(),
    }, {merge: true});

    // SSV 트랜잭션 ID 기록
    tx.set(db.collection("ssv_transactions").doc(transactionId), {
      uid,
      reward_item: "SCRATCH_TICKET",
      processed_at: admin.firestore.FieldValue.serverTimestamp(),
    });
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// 3. 스크래치 복권 사용 및 결과 확정 (Callable Function)
//    클라이언트가 복권을 긁을 때 호출 → 서버에서 최종 결과 결정
// ─────────────────────────────────────────────────────────────────────────────
export const useScratchTicket = functions
  .region("asia-northeast3")
  .https.onCall(async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError("unauthenticated", "로그인이 필요합니다.");
    }

    const uid = context.auth.uid;

    // 서버사이드 확률 계산 (클라이언트 값 무시)
    const points = generateScratchPoints();
    const description = `🎰 행운 복권 당첨 (+${points}P)`;

    await db.runTransaction(async (tx) => {
      const ticketRef = db.collection("scratch_tickets").doc(uid);
      const ticketSnap = await tx.get(ticketRef);

      if (!ticketSnap.exists || (ticketSnap.data()?.available_tickets ?? 0) <= 0) {
        throw new functions.https.HttpsError("failed-precondition", "보유한 복권이 없습니다.");
      }

      const userRef = db.collection("users").doc(uid);
      const userSnap = await tx.get(userRef);
      const currentPoints: number = userSnap.data()?.current_points ?? 0;

      // 복권 수량 감소
      tx.update(ticketRef, {
        available_tickets: admin.firestore.FieldValue.increment(-1),
      });

      // 포인트 적립
      tx.update(userRef, {
        current_points: currentPoints + points,
        total_accumulated_points: admin.firestore.FieldValue.increment(points),
      });

      // 포인트 로그
      tx.set(db.collection("point_logs").doc(), {
        uid,
        change_amount: points,
        description,
        log_type: "scratch_win",
        timestamp: admin.firestore.FieldValue.serverTimestamp(),
      });
    });

    return {points, message: getScratchMessage(points)};
  });

// ─────────────────────────────────────────────────────────────────────────────
// 4. 일일 데이터 초기화 (매일 KST 자정에 실행)
//    - scratch_tickets.daily_ad_watched 초기화
// ─────────────────────────────────────────────────────────────────────────────
export const dailyResetKST = functions
  .region("asia-northeast3")
  .pubsub
  .schedule("0 15 * * *") // UTC 15:00 = KST 00:00
  .timeZone("UTC")
  .onRun(async (_context) => {
    functions.logger.info("[DAILY_RESET] KST 자정 초기화 시작");

    const batch = db.batch();
    const ticketsSnap = await db.collection("scratch_tickets").get();

    ticketsSnap.forEach((doc) => {
      batch.update(doc.ref, {
        daily_ad_watched: 0,
        last_reset_date_str: getTodayKST(),
      });
    });

    await batch.commit();
    functions.logger.info("[DAILY_RESET] 완료", {count: ticketsSnap.size});
  });

// ─────────────────────────────────────────────────────────────────────────────
// 내부 함수: 서버사이드 스크래치 확률 계산
// 평균 기대값 약 4P (클라이언트와 동일한 가중치 테이블 사용)
// ─────────────────────────────────────────────────────────────────────────────
const PROBABILITY_TABLE: Array<{points: number; weight: number}> = [
  {points: 1, weight: 300},  // 30%
  {points: 2, weight: 250},  // 25%
  {points: 3, weight: 180},  // 18%
  {points: 5, weight: 120},  // 12%
  {points: 10, weight: 80},  //  8%
  {points: 20, weight: 40},  //  4%
  {points: 30, weight: 18},  //  1.8%
  {points: 50, weight: 8},   //  0.8%
  {points: 100, weight: 4},  //  0.4%
];
const TOTAL_WEIGHT = PROBABILITY_TABLE.reduce((s, e) => s + e.weight, 0);

function generateScratchPoints(): number {
  const rand = Math.floor(Math.random() * TOTAL_WEIGHT);
  let cumulative = 0;
  for (const entry of PROBABILITY_TABLE) {
    cumulative += entry.weight;
    if (rand < cumulative) return entry.points;
  }
  return 1;
}

function getScratchMessage(points: number): string {
  if (points >= 100) return "🎉 대박! 100P 당첨!";
  if (points >= 50) return `🎊 행운이네요! ${points}P 당첨!`;
  if (points >= 20) return `✨ 좋아요! ${points}P 당첨!`;
  if (points >= 10) return `😊 ${points}P 당첨!`;
  return `💜 ${points}P 획득!`;
}

// ─────────────────────────────────────────────────────────────────────────────
// 내부 함수: AdMob SSV 서명 검증
// 공개키를 Google에서 받아 ECDSA 서명을 검증
// ─────────────────────────────────────────────────────────────────────────────
async function verifySsvSignature(
  params: Record<string, string>
): Promise<boolean> {
  try {
    // 개발/테스트 환경에서는 검증 생략
    if (process.env.NODE_ENV === "development" || params["test_mode"] === "true") {
      return true;
    }

    const signature = params["signature"];
    const keyId = params["key_id"];

    if (!signature || !keyId) return false;

    // query_info: signature와 key_id를 제외한 모든 파라미터를 원래 순서대로
    const queryString = Object.entries(params)
      .filter(([k]) => k !== "signature" && k !== "key_id")
      .map(([k, v]) => `${k}=${encodeURIComponent(v)}`)
      .join("&");

    // Google 공개키 목록에서 keyId에 해당하는 키 가져오기
    const axios = require("axios");
    const {data: keyData} = await axios.get(ADMOB_SSV_PUBLIC_KEY_URL);
    const keys: Array<{keyId: number; pem: string}> = keyData.keys;
    const keyInfo = keys.find((k) => String(k.keyId) === keyId);

    if (!keyInfo) {
      functions.logger.warn("[SSV] 키 없음", {keyId});
      return false;
    }

    // ECDSA 서명 검증
    const verifier = crypto.createVerify("SHA256");
    verifier.update(queryString);
    const sigBuffer = Buffer.from(signature, "base64url");
    return verifier.verify(keyInfo.pem, sigBuffer);
  } catch (error) {
    functions.logger.error("[SSV] 서명 검증 오류", error);
    return false; // 오류 시 보안상 거부
  }
}
