// lib/presentation/screens/reward/reward_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../widgets/common/app_button.dart';

class RewardScreen extends StatefulWidget {
  const RewardScreen({super.key});

  @override
  State<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends State<RewardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  bool _isAdLoading = false;
  bool _isAdWatched = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scaleAnim = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.elasticOut),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  /// 광고 시청 (Opt-in)
  Future<void> _watchAd() async {
    setState(() => _isAdLoading = true);

    // TODO: 실제 AdMob 리워드 광고 로드 & 표시
    // rewarded ad show 이후 SSV 콜백으로 Cloud Functions에서 포인트 적립
    // 현재는 시뮬레이션
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;
    setState(() {
      _isAdLoading = false;
      _isAdWatched = true;
    });

    // 포인트 적립 완료 스낵바
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Text('💜', style: TextStyle(fontSize: 16)),
            const SizedBox(width: 8),
            Text(
              '+${AppConstants.photoUploadRewardPoints}P 적립 완료!',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 4),
            Text(
              '(서버 검증 후 반영)',
              style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.7)),
            ),
          ],
        ),
        backgroundColor: AppColors.primaryPurple,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  // ── 헤더
                  _buildHeader(),
                  const SizedBox(height: 32),
                  // ── 완료 일러스트 카드
                  _buildSuccessCard(),
                  const SizedBox(height: 24),
                  // ── 포인트 정보
                  _buildPointInfoCard(user?.currentPoints ?? 0),
                  const Spacer(),
                  // ── 광고 시청 버튼 (Opt-in)
                  if (!_isAdWatched) ...[
                    AppRewardButton(
                      label: '🎬  광고 시청하고 ${AppConstants.photoUploadRewardPoints}P 받기',
                      onPressed: _isAdLoading ? null : _watchAd,
                      isLoading: _isAdLoading,
                    ),
                    const SizedBox(height: 12),
                    // 건너뛰기 (선택)
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.popUntil(
                          context,
                          (route) => route.isFirst,
                        ),
                        child: Text(
                          '건너뛰기',
                          style: AppTextStyles.textButtonStyle,
                        ),
                      ),
                    ),
                  ] else ...[
                    AppPrimaryButton(
                      label: '홈으로 돌아가기',
                      icon: '🏠',
                      onPressed: () => Navigator.popUntil(
                        context,
                        (route) => route.isFirst,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.popUntil(context, (route) => route.isFirst),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.borderLight),
            ),
            child: const Icon(Icons.close, size: 20, color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(width: 12),
        Text('기록 완료!', style: AppTextStyles.headlineSmall),
      ],
    );
  }

  Widget _buildSuccessCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryPurple, AppColors.primaryDeepPurple],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryPurple.withValues(alpha: 0.4),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text('✅', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            '사진 기록 성공!',
            style: AppTextStyles.headlineMedium.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            '오늘의 일상이 기록되었어요 💜',
            style: AppTextStyles.bodyMedium.copyWith(
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 20),
          // 광고 시청 안내 배너
          if (!_isAdWatched)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('💡', style: TextStyle(fontSize: 14)),
                  const SizedBox(width: 6),
                  Text(
                    '광고를 시청하면 +${AppConstants.photoUploadRewardPoints}P!',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          if (_isAdWatched)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.accentMint.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('💜', style: TextStyle(fontSize: 14)),
                  const SizedBox(width: 6),
                  Text(
                    '포인트가 적립되었어요!',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPointInfoCard(int currentPoints) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.softLilacPale,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Center(
              child: Text('💜', style: TextStyle(fontSize: 22)),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('현재 보유 포인트', style: AppTextStyles.bodySmall),
              const SizedBox(height: 2),
              Text(
                '${currentPoints}P',
                style: AppTextStyles.pointsSmall,
              ),
            ],
          ),
          const Spacer(),
          Text(
            _isAdWatched ? '+${AppConstants.photoUploadRewardPoints}P' : '광고 후 적립',
            style: AppTextStyles.labelMedium.copyWith(
              color: _isAdWatched ? AppColors.accentMint : AppColors.textTertiary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
