// lib/presentation/providers/point_provider.dart
import 'package:flutter/foundation.dart';
import '../../data/models/point_log_model.dart';
import '../../core/constants/app_constants.dart';

class PointProvider extends ChangeNotifier {
  List<PointLogModel> _pointLogs = [];
  bool _isLoading = false;

  List<PointLogModel> get pointLogs => _pointLogs;
  bool get isLoading => _isLoading;

  Future<void> loadPointLogs(String uid) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 400));

    final now = DateTime.now();
    _pointLogs = [
      PointLogModel(
        logId: 'log_001',
        uid: uid,
        changeAmount: AppConstants.photoUploadRewardPoints,
        description: '사진 기록 보상 (4번째) 🎉',
        logType: PointLogType.photoUpload,
        timestamp: now.subtract(const Duration(minutes: 30)),
      ),
      PointLogModel(
        logId: 'log_002',
        uid: uid,
        changeAmount: 10,
        description: '행운 복권 당첨 🥈',
        logType: PointLogType.scratchWin,
        timestamp: now.subtract(const Duration(hours: 1)),
      ),
      PointLogModel(
        logId: 'log_003',
        uid: uid,
        changeAmount: AppConstants.photoUploadRewardPoints,
        description: '사진 기록 보상 (3번째)',
        logType: PointLogType.photoUpload,
        timestamp: now.subtract(const Duration(hours: 2)),
      ),
      PointLogModel(
        logId: 'log_004',
        uid: uid,
        changeAmount: 3,
        description: '행운 복권 당첨',
        logType: PointLogType.scratchWin,
        timestamp: now.subtract(const Duration(hours: 3)),
      ),
      PointLogModel(
        logId: 'log_005',
        uid: uid,
        changeAmount: AppConstants.photoUploadRewardPoints,
        description: '사진 기록 보상 (2번째)',
        logType: PointLogType.photoUpload,
        timestamp: now.subtract(const Duration(hours: 4, minutes: 15)),
      ),
      PointLogModel(
        logId: 'log_006',
        uid: uid,
        changeAmount: 5,
        description: '행운 복권 당첨',
        logType: PointLogType.scratchWin,
        timestamp: now.subtract(const Duration(hours: 5)),
      ),
      PointLogModel(
        logId: 'log_007',
        uid: uid,
        changeAmount: AppConstants.photoUploadRewardPoints,
        description: '사진 기록 보상 (1번째)',
        logType: PointLogType.photoUpload,
        timestamp: now.subtract(const Duration(hours: 6)),
      ),
      PointLogModel(
        logId: 'log_008',
        uid: uid,
        changeAmount: AppConstants.photoUploadRewardPoints,
        description: '사진 기록 보상 (4번째)',
        logType: PointLogType.photoUpload,
        timestamp: now.subtract(const Duration(days: 1, hours: 1)),
      ),
      PointLogModel(
        logId: 'log_009',
        uid: uid,
        changeAmount: 50,
        description: '행운 복권 대박 당첨 🥇',
        logType: PointLogType.scratchWin,
        timestamp: now.subtract(const Duration(days: 1, hours: 3)),
      ),
      PointLogModel(
        logId: 'log_010',
        uid: uid,
        changeAmount: AppConstants.photoUploadRewardPoints,
        description: '사진 기록 보상 (3번째)',
        logType: PointLogType.photoUpload,
        timestamp: now.subtract(const Duration(days: 2)),
      ),
    ];

    _isLoading = false;
    notifyListeners();
  }

  /// 포인트 적립 (사진 업로드 후)
  void addPhotoUploadReward(String uid, int uploadCount) {
    final log = PointLogModel(
      logId: 'log_new_${DateTime.now().millisecondsSinceEpoch}',
      uid: uid,
      changeAmount: AppConstants.photoUploadRewardPoints,
      description: '사진 기록 보상 ($uploadCount번째)',
      logType: PointLogType.photoUpload,
      timestamp: DateTime.now(),
    );
    _pointLogs.insert(0, log);
    notifyListeners();
  }

  /// 스크래치 복권 포인트 적립
  void addScratchReward(String uid, int points) {
    final log = PointLogModel(
      logId: 'log_scratch_${DateTime.now().millisecondsSinceEpoch}',
      uid: uid,
      changeAmount: points,
      description: '행운 복권 당첨 +$points P (서버 검증 완료)',
      logType: PointLogType.scratchWin,
      timestamp: DateTime.now(),
    );
    _pointLogs.insert(0, log);
    notifyListeners();
  }

  Future<void> refresh(String uid) => loadPointLogs(uid);
}
