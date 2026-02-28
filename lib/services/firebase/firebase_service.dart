// lib/services/firebase/firebase_service.dart
// Firebase stub - 실제 배포 시 firebase_core, cloud_firestore, firebase_storage 패키지 추가 필요

import '../../data/models/daily_record_model.dart';
import '../../core/utils/date_utils.dart';

/// Firebase 서비스 stub (웹 프리뷰용)
class FirebaseService {
  static Stream<DailyRecordModel?> todayRecordStream(String uid) {
    // 실제 배포 시 Firestore 스트림 연동
    return Stream.value(null);
  }

  static Future<DailyRecordModel> uploadPhoto({
    required String uid,
    required String localImagePath,
  }) async {
    // 실제 배포 시 Firebase Storage 업로드 + Firestore 갱신
    await Future.delayed(const Duration(milliseconds: 800));
    final todayStr = KstDateUtils.todayString();
    return DailyRecordModel(
      recordId: 'mock_${DateTime.now().millisecondsSinceEpoch}',
      uid: uid,
      date: todayStr,
      uploadCount: 1,
      lastUploadTime: DateTime.now(),
      photoUrls: [
        'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400',
      ],
    );
  }

  static Stream<int> scratchTicketCountStream(String uid) => Stream.value(0);
  static Stream<int> userPointsStream(String uid) => Stream.value(0);
}
