// lib/core/constants/app_constants.dart

/// 네컷캐시 앱 전체 상수 정의
abstract class AppConstants {
  // ─────────────────────────────────────────────
  // 앱 기본 정보
  // ─────────────────────────────────────────────
  static const String appName = '네컷캐시';
  static const String appNameEn = 'Daily 4 Cuts';
  static const String packageName = 'com.necutcash.app';

  // ─────────────────────────────────────────────
  // Firestore 컬렉션 이름
  // ─────────────────────────────────────────────
  static const String colUsers = 'users';
  static const String colDailyRecords = 'daily_records';
  static const String colPointLogs = 'point_logs';
  static const String colScratchTickets = 'scratch_tickets';
  static const String colAppConfig = 'app_config'; // 서버 설정 저장용

  // ─────────────────────────────────────────────
  // Firebase Storage 경로
  // ─────────────────────────────────────────────
  static const String storagePhotoPath = 'photos'; // photos/{uid}/{date}/{filename}

  // ─────────────────────────────────────────────
  // AdMob 광고 ID (테스트 ID - 배포 시 교체 필수)
  // ─────────────────────────────────────────────
  static const String admobAppId = 'ca-app-pub-3940256099942544~3347511713'; // 테스트
  static const String rewardAdUnitIdAndroid =
      'ca-app-pub-3940256099942544/5224354917'; // 테스트 리워드
  static const String interstitialAdUnitId =
      'ca-app-pub-3940256099942544/1033173712'; // 테스트 전면

  // ─────────────────────────────────────────────
  // 비즈니스 로직 상수
  // ─────────────────────────────────────────────

  /// 하루 최대 업로드 횟수
  static const int maxDailyUploads = 4;

  /// 업로드 후 쿨타임 (1시간)
  static const Duration uploadCooldown = Duration(hours: 1);

  /// 사진 업로드 기본 보상 포인트 (광고 시청 시)
  static const int photoUploadRewardPoints = 20;

  /// 스크래치 복권 일일 최대 수령 횟수
  static const int maxDailyScratchTickets = 5;

  /// 이미지 최대 압축 크기 (KB)
  static const int maxImageSizeKB = 200;

  /// 이미지 최대 가로/세로 픽셀 (리사이징 기준)
  static const int maxImageDimension = 1080;

  /// 어뷰징 방지 - 단색 판별 최소 분산값
  static const double minColorVariance = 15.0;

  /// 어뷰징 방지 - 최소 명도값 (0~255)
  static const int minBrightness = 30;

  // ─────────────────────────────────────────────
  // 스크래치 복권 확률 설정
  // ─────────────────────────────────────────────
  /// 평균 기대값: 3~5P
  static const List<Map<String, int>> scratchProbabilityTable = [
    {'points': 1, 'weight': 300},   // 30%
    {'points': 2, 'weight': 250},   // 25%
    {'points': 3, 'weight': 180},   // 18%
    {'points': 5, 'weight': 120},   // 12%
    {'points': 10, 'weight': 80},   // 8%
    {'points': 20, 'weight': 40},   // 4%
    {'points': 30, 'weight': 18},   // 1.8%
    {'points': 50, 'weight': 8},    // 0.8%
    {'points': 100, 'weight': 4},   // 0.4%
  ];

  // ─────────────────────────────────────────────
  // Shared Preferences 키
  // ─────────────────────────────────────────────
  static const String prefKeyUserId = 'user_id';
  static const String prefKeyLoginProvider = 'login_provider';
  static const String prefKeyLastLoginDate = 'last_login_date';
  static const String prefKeyFirstLaunch = 'first_launch';
  static const String prefKeyNotificationEnabled = 'notification_enabled';

  // ─────────────────────────────────────────────
  // 타임존 설정 (KST)
  // ─────────────────────────────────────────────
  static const String kstTimeZone = 'Asia/Seoul';
  static const int kstOffsetHours = 9; // UTC+9

  // ─────────────────────────────────────────────
  // 카카오 SDK 설정
  // ─────────────────────────────────────────────
  static const String kakaoNativeAppKey = 'YOUR_KAKAO_NATIVE_APP_KEY'; // 교체 필요
  static const String kakaoRestApiKey = 'YOUR_KAKAO_REST_API_KEY';     // 교체 필요

  // ─────────────────────────────────────────────
  // Cloud Functions 엔드포인트
  // ─────────────────────────────────────────────
  static const String cfVerifyAdReward = 'verifyAdReward';    // SSV 검증 후 포인트 적립
  static const String cfGrantScratchTicket = 'grantScratchTicket'; // 복권 지급
  static const String cfUseScratchTicket = 'useScratchTicket'; // 복권 사용 & 결과

  // ─────────────────────────────────────────────
  // UI 상수
  // ─────────────────────────────────────────────
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 16.0;
  static const double borderRadiusLarge = 20.0;
  static const double borderRadiusXLarge = 28.0;
  static const double borderRadiusCircle = 100.0;

  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;

  static const double horizontalPadding = 20.0;
}
