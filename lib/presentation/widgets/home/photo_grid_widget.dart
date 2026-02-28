// lib/presentation/widgets/home/photo_grid_widget.dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';

/// 홈 화면 2x2 사진 그리드 위젯
/// 촬영된 사진과 빈 슬롯을 표시
class PhotoGridWidget extends StatelessWidget {
  final List<String> photoUrls;
  final int uploadCount;
  final VoidCallback? onTakePhoto;

  const PhotoGridWidget({
    super.key,
    required this.photoUrls,
    required this.uploadCount,
    this.onTakePhoto,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.0,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: AppConstants.maxDailyUploads,
        itemBuilder: (context, index) {
          final hasPhoto = index < photoUrls.length;
          return _PhotoSlot(
            index: index,
            photoUrl: hasPhoto ? photoUrls[index] : null,
            isNext: index == uploadCount,
            onTap: (index == uploadCount) ? onTakePhoto : null,
          );
        },
      ),
    );
  }
}

class _PhotoSlot extends StatelessWidget {
  final int index;
  final String? photoUrl;
  final bool isNext;
  final VoidCallback? onTap;

  const _PhotoSlot({
    required this.index,
    this.photoUrl,
    required this.isNext,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
          border: Border.all(
            color: isNext
                ? AppColors.primaryPurple
                : photoUrl != null
                    ? Colors.transparent
                    : AppColors.borderLight,
            width: isNext ? 2.0 : 1.0,
          ),
          boxShadow: photoUrl != null
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge - 1),
          child: photoUrl != null
              ? _FilledSlot(photoUrl: photoUrl!)
              : _EmptySlot(index: index, isNext: isNext),
        ),
      ),
    );
  }
}

/// 사진이 채워진 슬롯
class _FilledSlot extends StatelessWidget {
  final String photoUrl;
  const _FilledSlot({required this.photoUrl});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          photoUrl,
          fit: BoxFit.cover,
          loadingBuilder: (_, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              color: AppColors.backgroundGrey,
              child: const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primaryPurple,
                  strokeWidth: 2,
                ),
              ),
            );
          },
          errorBuilder: (_, __, ___) => Container(
            color: AppColors.backgroundGrey,
            child: const Icon(Icons.broken_image_outlined,
                color: AppColors.textTertiary),
          ),
        ),
        // 완료 체크 오버레이
        Positioned(
          top: 8,
          right: 8,
          child: Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              color: AppColors.accentMint,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check, color: Colors.white, size: 14),
          ),
        ),
      ],
    );
  }
}

/// 빈 슬롯
class _EmptySlot extends StatelessWidget {
  final int index;
  final bool isNext;
  const _EmptySlot({required this.index, required this.isNext});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: isNext
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF5F3FF), Color(0xFFEDE9FE)],
              )
            : const LinearGradient(
                colors: [Color(0xFFF9FAFB), Color(0xFFF3F4F6)],
              ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isNext ? Icons.add_a_photo_rounded : Icons.photo_camera_outlined,
            size: 32,
            color: isNext ? AppColors.primaryPurple : AppColors.textHint,
          ),
          const SizedBox(height: 6),
          Text(
            isNext ? '기록하기' : '${index + 1}번째',
            style: AppTextStyles.labelSmall.copyWith(
              color: isNext ? AppColors.primaryPurple : AppColors.textHint,
              fontWeight: isNext ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
