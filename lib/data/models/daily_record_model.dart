// lib/data/models/daily_record_model.dart
import '../../core/constants/app_constants.dart';

/// 일일 기록 모델
class DailyRecordModel {
  final String recordId;
  final String uid;
  final String date;
  final int uploadCount;
  final DateTime? lastUploadTime;
  final List<String> photoUrls;

  const DailyRecordModel({
    required this.recordId,
    required this.uid,
    required this.date,
    required this.uploadCount,
    this.lastUploadTime,
    required this.photoUrls,
  });

  bool get canUploadToday => uploadCount < AppConstants.maxDailyUploads;

  bool get isCooldownOver {
    if (lastUploadTime == null) return true;
    final cooldownEnd = lastUploadTime!.add(AppConstants.uploadCooldown);
    return DateTime.now().isAfter(cooldownEnd);
  }

  Duration get remainingCooldown {
    if (lastUploadTime == null) return Duration.zero;
    final cooldownEnd = lastUploadTime!.add(AppConstants.uploadCooldown);
    final remaining = cooldownEnd.difference(DateTime.now());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  String get progressText => '오늘의 기록 $uploadCount/4';
  bool get isCompleted => uploadCount >= AppConstants.maxDailyUploads;

  DailyRecordModel copyWith({
    String? recordId,
    String? uid,
    String? date,
    int? uploadCount,
    DateTime? lastUploadTime,
    List<String>? photoUrls,
  }) {
    return DailyRecordModel(
      recordId: recordId ?? this.recordId,
      uid: uid ?? this.uid,
      date: date ?? this.date,
      uploadCount: uploadCount ?? this.uploadCount,
      lastUploadTime: lastUploadTime ?? this.lastUploadTime,
      photoUrls: photoUrls ?? this.photoUrls,
    );
  }

  factory DailyRecordModel.empty({required String uid, required String date}) {
    return DailyRecordModel(
      recordId: '',
      uid: uid,
      date: date,
      uploadCount: 0,
      lastUploadTime: null,
      photoUrls: [],
    );
  }
}
