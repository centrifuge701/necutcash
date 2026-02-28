// lib/presentation/screens/scratch/scratch_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/scratch_ticket_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../providers/scratch_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/point_provider.dart';
import '../../widgets/common/app_button.dart';

class ScratchScreen extends StatefulWidget {
  const ScratchScreen({super.key});

  @override
  State<ScratchScreen> createState() => _ScratchScreenState();
}

class _ScratchScreenState extends State<ScratchScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _bounceController;
  late Animation<double> _bounceAnim;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _bounceAnim = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().currentUser?.uid;
      if (uid != null) {
        context.read<ScratchProvider>().initialize(uid);
      }
    });
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  Future<void> _watchAdForTicket() async {
    final scratchProvider = context.read<ScratchProvider>();
    final success = await scratchProvider.watchAdForTicket();
    if (success && mounted) {
      _bounceController.forward().then((_) => _bounceController.reverse());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Text('🎫', style: TextStyle(fontSize: 16)),
              SizedBox(width: 8),
              Text('복권 1장 획득!', style: TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          backgroundColor: AppColors.primaryPurple,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _scratchTicket() async {
    final scratchProvider = context.read<ScratchProvider>();
    final result = await scratchProvider.scratchTicket();

    if (result != null && mounted) {
      // 포인트 내역에 추가
      final uid = context.read<AuthProvider>().currentUser?.uid ?? '';
      context.read<PointProvider>().addScratchReward(uid, result.points);

      // 포인트 증가 알림
      context.read<AuthProvider>().refreshPoints(
        (context.read<AuthProvider>().currentUser?.currentPoints ?? 0) +
            result.points,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Consumer<ScratchProvider>(
          builder: (context, scratch, _) {
            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _buildHeader(scratch)),
                SliverToBoxAdapter(child: _buildTicketCountSection(scratch)),
                SliverToBoxAdapter(child: _buildScratchArea(scratch)),
                SliverToBoxAdapter(child: _buildResultSection(scratch)),
                SliverToBoxAdapter(child: _buildTodaySummary(scratch)),
                SliverToBoxAdapter(child: _buildActionButtons(scratch)),
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(ScratchProvider scratch) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🎰', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 8),
              Text('행운 복권', style: AppTextStyles.headlineMedium),
              const Spacer(),
              ScaleTransition(
                scale: _bounceAnim,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🎫', style: TextStyle(fontSize: 13)),
                      const SizedBox(width: 4),
                      Text(
                        '${scratch.availableTickets}장',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '광고를 보고 복권을 받아 포인트를 획득하세요!',
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildTicketCountSection(ScratchProvider scratch) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('보유 복권', style: AppTextStyles.labelMedium),
                  const SizedBox(height: 2),
                  Text(
                    '${scratch.availableTickets}장',
                    style: AppTextStyles.headlineSmall
                        .copyWith(color: AppColors.primaryPurple),
                  ),
                ],
              ),
            ),
            Container(width: 1, height: 40, color: AppColors.borderLight),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('오늘 남은 수령', style: AppTextStyles.labelMedium),
                  const SizedBox(height: 2),
                  Text(
                    '${scratch.remainingDailyTickets}회',
                    style: AppTextStyles.headlineSmall
                        .copyWith(color: AppColors.accentMint),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScratchArea(ScratchProvider scratch) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: GestureDetector(
        onTap: (scratch.availableTickets > 0 && !scratch.isRevealed)
            ? _scratchTicket
            : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 220,
          decoration: BoxDecoration(
            gradient: scratch.isRevealed
                ? LinearGradient(
                    colors: [
                      _getResultColor(scratch.currentResult)
                          .withValues(alpha: 0.1),
                      _getResultColor(scratch.currentResult)
                          .withValues(alpha: 0.05),
                    ],
                  )
                : const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF7C3AED), Color(0xFF5B21B6)],
                  ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: scratch.isRevealed
                  ? _getResultColor(scratch.currentResult)
                  : AppColors.softLilac,
              width: scratch.isRevealed ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: (scratch.isRevealed
                        ? _getResultColor(scratch.currentResult)
                        : AppColors.primaryPurple)
                    .withValues(alpha: 0.2),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: _buildScratchContent(scratch),
        ),
      ),
    );
  }

  Widget _buildScratchContent(ScratchProvider scratch) {
    if (scratch.isScratching) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
            SizedBox(height: 16),
            Text(
              '긁는 중...',
              style: TextStyle(
                fontFamily: 'Pretendard',
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    if (scratch.isRevealed && scratch.currentResult != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _getPrizeEmoji(scratch.currentResult!.prizeLevel),
              style: const TextStyle(fontSize: 52),
            ),
            const SizedBox(height: 8),
            Text(
              '+${scratch.currentResult!.points}P',
              style: AppTextStyles.pointsDisplay.copyWith(
                color: _getResultColor(scratch.currentResult),
                fontSize: 42,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              scratch.currentResult!.message,
              style: AppTextStyles.titleSmall.copyWith(
                color: _getResultColor(scratch.currentResult),
              ),
            ),
          ],
        ),
      );
    }

    if (scratch.availableTickets > 0) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🎰', style: TextStyle(fontSize: 52)),
            const SizedBox(height: 12),
            const Text(
              '탭해서 복권 긁기',
              style: TextStyle(
                fontFamily: 'Pretendard',
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '최대 100P까지 당첨!',
              style: TextStyle(
                fontFamily: 'Pretendard',
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '🎫',
            style: TextStyle(
              fontSize: 48,
              color: Colors.white.withValues(alpha: 0.3),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '복권이 없어요',
            style: TextStyle(
              fontFamily: 'Pretendard',
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '아래 버튼으로 광고를 보고 받으세요',
            style: TextStyle(
              fontFamily: 'Pretendard',
              color: Colors.white.withValues(alpha: 0.35),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultSection(ScratchProvider scratch) {
    if (!scratch.isRevealed || scratch.currentResult == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Row(
          children: [
            const Text('💜', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('포인트 적립 완료!', style: AppTextStyles.labelSmall),
                Text(
                  '+${scratch.currentResult!.points}P 지급',
                  style: AppTextStyles.titleSmall.copyWith(
                    color: AppColors.primaryPurple,
                  ),
                ),
              ],
            ),
            const Spacer(),
            if (scratch.availableTickets > 0)
              TextButton(
                onPressed: () => scratch.resetReveal(),
                child: Text(
                  '한 번 더',
                  style: AppTextStyles.labelMedium
                      .copyWith(color: AppColors.primaryPurple),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodaySummary(ScratchProvider scratch) {
    if (scratch.todayResults.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.softLilacPale,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Text('📊', style: TextStyle(fontSize: 16)),
            const SizedBox(width: 8),
            Text(
              '오늘 복권 ${scratch.todayResults.length}회 · 총 ${scratch.todayTotalPoints}P 획득',
              style: AppTextStyles.labelMedium
                  .copyWith(color: AppColors.primaryPurple),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(ScratchProvider scratch) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        children: [
          if (scratch.canReceiveTicket)
            AppRewardButton(
              label: '🎬  동영상 보고 복권 1장 받기',
              onPressed: scratch.isAdLoading ? null : _watchAdForTicket,
              isLoading: scratch.isAdLoading,
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.backgroundGrey,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  '오늘 복권 수령을 모두 완료했어요 🎉',
                  style: AppTextStyles.labelMedium
                      .copyWith(color: AppColors.textSecondary),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            '하루 최대 ${ScratchProvider.dailyMaxTickets}장 수령 가능 · 평균 기대값 3~5P',
            style:
                AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary),
          ),
        ],
      ),
    );
  }

  Color _getResultColor(ScratchResult? result) {
    if (result == null) return AppColors.primaryPurple;
    switch (result.prizeLevel) {
      case ScratchPrizeLevel.diamond:
        return const Color(0xFF06B6D4);
      case ScratchPrizeLevel.gold:
        return const Color(0xFFF59E0B);
      case ScratchPrizeLevel.silver:
        return AppColors.primaryPurple;
      case ScratchPrizeLevel.bronze:
        return AppColors.textSecondary;
    }
  }

  String _getPrizeEmoji(ScratchPrizeLevel level) {
    switch (level) {
      case ScratchPrizeLevel.diamond:
        return '💎';
      case ScratchPrizeLevel.gold:
        return '🥇';
      case ScratchPrizeLevel.silver:
        return '🥈';
      case ScratchPrizeLevel.bronze:
        return '🎖️';
    }
  }
}
