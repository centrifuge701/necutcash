// lib/services/image_processing/image_processor.dart
// 이미지 처리 stub (웹 프리뷰용)
// 실제 배포 시: flutter_image_compress + image 패키지 사용

/// 이미지 처리 서비스
/// 실제 Android 앱에서는:
///   1. FlutterImageCompress로 리사이징 + 압축 (200KB 이하)
///   2. keepExif: false 로 EXIF 위치정보 완전 제거
///   3. 단색(블랙박스) 어뷰징 감지
class ImageProcessor {
  static Future<String?> process(String sourcePath) async {
    // 웹 프리뷰용: 원본 경로 그대로 반환
    // 실제 앱에서는 압축 + EXIF 제거 처리
    await Future.delayed(const Duration(milliseconds: 300));
    return sourcePath;
  }
}
