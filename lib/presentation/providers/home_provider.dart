// lib/presentation/providers/home_provider.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../data/models/daily_record_model.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';

enum HomeStatus { initial, loading, loaded, error }

class HomeProvider extends ChangeNotifier {
  HomeStatus _status = HomeStatus.initial;
  DailyRecordModel? _todayRecord;
  String? _errorMessage;
  Timer? _cooldownTimer;
  Duration _remainingCooldown = Duration.zero;

  // 데모용 mock 사진 URL 목록
  static const _mockPhotoUrls = [
    'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400',
    'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=400',
    'https://images.unsplash.com/photo-1476514525535-07fb3b4ae5f1?w=400',
    'https://images.unsplash.com/photo-1519904981063-b0cf448d479e?w=400',
  ];

  HomeStatus get status => _status;
  DailyRecordModel? get todayRecord => _todayRecord;
  String? get errorMessage => _errorMessage;
  Duration get remainingCooldown => _remainingCooldown;

  int get todayUploadCount => _todayRecord?.uploadCount ?? 0;
  bool get canUploadToday => todayUploadCount < AppConstants.maxDailyUploads;
  bool get isCooldownOver => _remainingCooldown <= Duration.zero;
  bool get canTakePhoto => canUploadToday && isCooldownOver;
  List<String> get photoUrls => _todayRecord?.photoUrls ?? [];

  String get progressText =>
      '오늘의 기록 $todayUploadCount/${AppConstants.maxDailyUploads}';

  String get timerText {
    if (_remainingCooldown <= Duration.zero) return '';
    return KstDateUtils.formatCountdown(_remainingCooldown);
  }

  Future<void> loadTodayRecord(String uid) async {
    _status = HomeStatus.loading;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    final todayStr = KstDateUtils.todayString();
    // 초기 상태: 오늘 1회 업로드 + 쿨타임 진행 중 (데모)
    _todayRecord = DailyRecordModel(
      recordId: 'demo_record_${uid.hashCode}',
      uid: uid,
      date: todayStr,
      uploadCount: 1,
      lastUploadTime: DateTime.now().subtract(const Duration(minutes: 12)),
      photoUrls: [_mockPhotoUrls[0]],
    );

    _status = HomeStatus.loaded;
    _startCooldownTimer();
    notifyListeners();
  }

  void _startCooldownTimer() {
    _cooldownTimer?.cancel();

    if (_todayRecord == null || _todayRecord!.lastUploadTime == null) {
      _remainingCooldown = Duration.zero;
      return;
    }

    final cooldownEnd =
        _todayRecord!.lastUploadTime!.add(AppConstants.uploadCooldown);
    _remainingCooldown = cooldownEnd.difference(DateTime.now());

    if (_remainingCooldown <= Duration.zero) {
      _remainingCooldown = Duration.zero;
      return;
    }

    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _remainingCooldown = cooldownEnd.difference(DateTime.now());
      if (_remainingCooldown <= Duration.zero) {
        _remainingCooldown = Duration.zero;
        timer.cancel();
      }
      notifyListeners();
    });
  }

  void onUploadSuccess(DailyRecordModel updatedRecord) {
    _todayRecord = updatedRecord;
    _startCooldownTimer();
    notifyListeners();
  }

  /// 실제 사진 업로드 시뮬레이션 (카메라 화면에서 호출)
  /// 반환값: 업로드 후 upload count (포인트 내역 표시용)
  Future<int> simulatePhotoUpload() async {
    if (_todayRecord == null) return 0;
    final newCount = _todayRecord!.uploadCount + 1;
    if (newCount > AppConstants.maxDailyUploads) return todayUploadCount;

    _todayRecord = _todayRecord!.copyWith(
      uploadCount: newCount,
      lastUploadTime: DateTime.now(),
      photoUrls: _mockPhotoUrls.sublist(0, newCount),
    );
    _startCooldownTimer();
    notifyListeners();
    return newCount;
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    super.dispose();
  }
}
