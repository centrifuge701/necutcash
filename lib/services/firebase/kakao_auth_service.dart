// lib/services/firebase/kakao_auth_service.dart
//
// ★ 카카오 로그인 연동 가이드
//
// [1단계] pubspec.yaml에 추가:
//   kakao_flutter_sdk_user: ^1.9.0
//
// [2단계] AndroidManifest.xml의 scheme을 실제 앱 키로 교체:
//   <data android:scheme="kakao{YOUR_NATIVE_APP_KEY}" android:host="oauth" />
//
// [3단계] Cloud Functions에 카카오 커스텀 토큰 발급 함수 배포:
//   functions/src/kakao.ts 참고
//
// [4단계] 아래 주석을 해제하고 사용

/*
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_functions/firebase_functions.dart';
import '../../core/constants/app_constants.dart';

class KakaoAuthService {
  // ────────────────────────────────────────────────
  // 카카오 로그인 실행
  // ────────────────────────────────────────────────
  static Future<OAuthToken?> loginWithKakao() async {
    try {
      // 카카오톡 앱이 설치된 경우 카카오톡으로 로그인
      if (await isKakaoTalkInstalled()) {
        return await UserApi.instance.loginWithKakaoTalk();
      } else {
        // 카카오 계정 웹 로그인
        return await UserApi.instance.loginWithKakaoAccount();
      }
    } catch (e) {
      throw Exception('카카오 로그인 실패: $e');
    }
  }

  // ────────────────────────────────────────────────
  // 카카오 토큰 → Firebase Custom Token → Firebase 로그인
  // ────────────────────────────────────────────────
  static Future<UserCredential?> signInWithKakaoFirebase() async {
    final oauthToken = await loginWithKakao();
    if (oauthToken == null) return null;

    // Cloud Functions로 커스텀 토큰 요청
    final functions = FirebaseFunctions.instanceFor(region: 'asia-northeast3');
    final callable = functions.httpsCallable('createKakaoCustomToken');
    final result = await callable.call({
      'accessToken': oauthToken.accessToken,
    });

    final customToken = result.data['customToken'] as String;

    // Firebase 커스텀 토큰으로 로그인
    final userCredential = await FirebaseAuth.instance
        .signInWithCustomToken(customToken);

    // 카카오 사용자 정보 Firestore에 저장
    final kakaoUser = await UserApi.instance.me();
    await _saveKakaoUserToFirestore(
      uid: userCredential.user!.uid,
      kakaoUser: kakaoUser,
    );

    return userCredential;
  }

  static Future<void> _saveKakaoUserToFirestore({
    required String uid,
    required User kakaoUser,
  }) async {
    // Firestore 사용자 정보 저장 로직 (firebase_auth_service.dart 참조)
  }

  // ────────────────────────────────────────────────
  // 카카오 로그아웃
  // ────────────────────────────────────────────────
  static Future<void> signOut() async {
    try {
      await UserApi.instance.logout();
    } catch (_) {}
    await FirebaseAuth.instance.signOut();
  }
}
*/

// ── Cloud Functions: 카카오 커스텀 토큰 발급 ──
// functions/src/kakao.ts 에 아래 코드를 추가하세요:
/*
import * as functions from "firebase-functions";
import * as admin from "firebase-admin";
import axios from "axios";

export const createKakaoCustomToken = functions
  .region("asia-northeast3")
  .https.onCall(async (data, context) => {
    const accessToken: string = data.accessToken;

    // 카카오 사용자 정보 조회
    const { data: kakaoUser } = await axios.get(
      "https://kapi.kakao.com/v2/user/me",
      { headers: { Authorization: `Bearer ${accessToken}` } }
    );

    const kakaoId = String(kakaoUser.id);
    const uid = `kakao:${kakaoId}`;

    // Firebase 커스텀 토큰 생성
    const customToken = await admin.auth().createCustomToken(uid, {
      provider: "kakao",
      kakaoId,
      email: kakaoUser.kakao_account?.email,
      name: kakaoUser.kakao_account?.profile?.nickname,
      photoUrl: kakaoUser.kakao_account?.profile?.thumbnail_image_url,
    });

    return { customToken };
  });
*/
