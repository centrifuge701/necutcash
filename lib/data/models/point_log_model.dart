// lib/data/models/point_log_model.dart

/// 포인트 변동 내역 모델
class PointLogModel {
  final String logId;
  final String uid;
  final int changeAmount;
  final String description;
  final PointLogType logType;
  final DateTime timestamp;
  final String? referenceId;

  const PointLogModel({
    required this.logId,
    required this.uid,
    required this.changeAmount,
    required this.description,
    required this.logType,
    required this.timestamp,
    this.referenceId,
  });

  bool get isEarning => changeAmount > 0;

  String get formattedChange {
    final sign = isEarning ? '+' : '';
    return '$sign${changeAmount}P';
  }

  Map<String, dynamic> toMap() {
    return {
      'log_id': logId,
      'uid': uid,
      'change_amount': changeAmount,
      'description': description,
      'log_type': logType.value,
      'timestamp': timestamp.toIso8601String(),
      'reference_id': referenceId,
    };
  }
}

enum PointLogType {
  photoUpload('photo_upload'),
  scratchWin('scratch_win'),
  dailyBonus('daily_bonus'),
  referral('referral'),
  exchange('exchange'),
  other('other');

  final String value;
  const PointLogType(this.value);

  static PointLogType fromString(String value) {
    return PointLogType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => PointLogType.other,
    );
  }

  String get displayName {
    switch (this) {
      case PointLogType.photoUpload:
        return '📸 사진 기록 보상';
      case PointLogType.scratchWin:
        return '🎰 행운 복권 당첨';
      case PointLogType.dailyBonus:
        return '🎁 일일 보너스';
      case PointLogType.referral:
        return '👥 친구 추천 보상';
      case PointLogType.exchange:
        return '💳 포인트 교환';
      case PointLogType.other:
        return '기타';
    }
  }
}
