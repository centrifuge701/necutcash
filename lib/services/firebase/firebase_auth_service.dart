// lib/services/firebase/firebase_auth_service.dart
//
// ★ 실제 Firebase 연동 시 활성화하는 파일
// pubspec.yaml에 아래 패키지 추가 후 사용:
//   firebase_core: 3.6.0
//   firebase_auth: 5.3.1
//   google_sign_in: 6.2.2
//   cloud_firestore: 5.4.3
//   firebase_storage: 12.3.2

/*
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/models/user_model.dart';
import '../../core/constants/app_constants.dart';

/// Firebase 인증 서비스 (실제 연동 버전)
class FirebaseAuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  // ────────────────────────────────────────────────
  // 구글 로그인
  // ────────────────────────────────────────────────
  static Future<UserModel?> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null; // 취소

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential = await _auth.signInWithCredential(credential);
    final firebaseUser = userCredential.user!;

    return await _createOrGetUser(
      uid: firebaseUser.uid,
      email: firebaseUser.email,
      displayName: firebaseUser.displayName,
      photoUrl: firebaseUser.photoURL,
      provider: 'google',
    );
  }

  // ────────────────────────────────────────────────
  // 카카오 로그인 (Firebase Custom Token 방식)
  // 1. 카카오 SDK로 accessToken 획득
  // 2. Cloud Functions의 createKakaoCustomToken 호출
  // 3. 반환된 customToken으로 Firebase 로그인
  // ────────────────────────────────────────────────
  static Future<UserModel?> signInWithKakao(String kakaoAccessToken) async {
    // Cloud Functions 호출 (커스텀 토큰 발급)
    // final functions = FirebaseFunctions.instanceFor(region: 'asia-northeast3');
    // final callable = functions.httpsCallable('createKakaoCustomToken');
    // final result = await callable.call({'accessToken': kakaoAccessToken});
    // final customToken = result.data['customToken'] as String;

    // Firebase 커스텀 토큰으로 로그인
    // final userCredential = await _auth.signInWithCustomToken(customToken);
    // ...
    throw UnimplementedError('카카오 Custom Token 방식 구현 필요');
  }

  // ────────────────────────────────────────────────
  // Firestore 사용자 문서 생성 또는 조회
  // ────────────────────────────────────────────────
  static Future<UserModel> _createOrGetUser({
    required String uid,
    String? email,
    String? displayName,
    String? photoUrl,
    required String provider,
  }) async {
    final ref = _db.collection(AppConstants.colUsers).doc(uid);
    final doc = await ref.get();

    if (!doc.exists) {
      // 신규 가입 처리
      final newUser = UserModel(
        uid: uid,
        email: email,
        displayName: displayName,
        photoUrl: photoUrl,
        loginProvider: provider,
        currentPoints: 0,
        totalAccumulatedPoints: 0,
        createdAt: DateTime.now(),
        status: 'active',
      );

      // Firestore에 저장 (batch write)
      final batch = _db.batch();
      batch.set(ref, {
        'email': email,
        'display_name': displayName,
        'photo_url': photoUrl,
        'login_provider': provider,
        'current_points': 0,
        'total_accumulated_points': 0,
        'created_at': FieldValue.serverTimestamp(),
        'status': 'active',
      });

      // 스크래치 복권 초기 문서 생성
      batch.set(
        _db.collection(AppConstants.colScratchTickets).doc(uid),
        {
          'available_tickets': 0,
          'daily_ad_watched': 0,
          'last_reset_date': FieldValue.serverTimestamp(),
        },
      );

      await batch.commit();
      return newUser;
    } else {
      // 기존 유저: 프로필만 업데이트
      await ref.update({
        'display_name': displayName,
        'photo_url': photoUrl,
      });
      return _userFromDoc(doc);
    }
  }

  static UserModel _userFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return UserModel(
      uid: doc.id,
      email: data['email'] as String?,
      displayName: data['display_name'] as String?,
      photoUrl: data['photo_url'] as String?,
      loginProvider: data['login_provider'] as String? ?? 'google',
      currentPoints: (data['current_points'] as num?)?.toInt() ?? 0,
      totalAccumulatedPoints:
          (data['total_accumulated_points'] as num?)?.toInt() ?? 0,
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: data['status'] as String? ?? 'active',
    );
  }

  // ────────────────────────────────────────────────
  // 인증 상태 스트림
  // ────────────────────────────────────────────────
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ────────────────────────────────────────────────
  // 로그아웃
  // ────────────────────────────────────────────────
  static Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  // ────────────────────────────────────────────────
  // 현재 유저 Firestore 문서 조회
  // ────────────────────────────────────────────────
  static Future<UserModel?> getCurrentUser() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return null;

    final doc = await _db
        .collection(AppConstants.colUsers)
        .doc(firebaseUser.uid)
        .get();

    if (!doc.exists) return null;
    return _userFromDoc(doc);
  }
}
*/

// ── 이 파일은 실제 Firebase 연동 시 위 주석을 해제하고 사용하세요 ──
// 현재는 웹 프리뷰용 stub 모드로 동작 중입니다.
