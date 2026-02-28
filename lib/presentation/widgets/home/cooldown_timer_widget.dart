// lib/presentation/widgets/home/cooldown_timer_widget.dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/date_utils.dart';

/// 쿨타임 타이머 위젯
/// 1시간 대기 중 카운트다운 표시
class CooldownTimerWidget extends StatelessWidget {
  final Duration remaining;
  final VoidCallback? onScratchTap;

  const CooldownTimerWidget({
    super.key,
    required this.remaining,
    this.onScratchTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF5F3FF), Color(0xFFEDE9FE)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.softLilacLight, width: 1),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('⏳', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(
                '다음 기록까지',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.primaryPurple,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            KstDateUtils.formatCountdown(remaining),
            style: AppTextStyles.timerDisplay,
          ),
          const SizedBox(height: 4),
          Text(
            '남았어요',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: 16),
          // 스크래치 복권 유도 버튼
          GestureDetector(
            onTap: onScratchTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.softLilacLight),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.softLilac.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🎰', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                  Text(
                    '기다리는 동안 행운 복권!',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.primaryPurple,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 12,
                    color: AppColors.primaryPurple,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
