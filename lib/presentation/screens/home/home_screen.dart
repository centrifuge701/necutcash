// lib/presentation/screens/home/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/home_provider.dart';
import '../../widgets/home/photo_grid_widget.dart';
import '../../widgets/home/cooldown_timer_widget.dart';
import '../../widgets/common/app_button.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../../config/app_router.dart';
import '../scratch/scratch_screen.dart';
import '../mypage/mypage_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentNavIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().currentUser?.uid;
      if (uid != null) {
        context.read<HomeProvider>().loadTodayRecord(uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: IndexedStack(
        index: _currentNavIndex,
        children: const [
          _HomeTab(),
          _ScratchTabPlaceholder(),
          _MyPageTabPlaceholder(),
        ],
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              _NavItem(
                icon: Icons.home_rounded,
                label: '홈',
                isSelected: _currentNavIndex == 0,
                onTap: () => setState(() => _currentNavIndex = 0),
              ),
              _NavItem(
                icon: Icons.confirmation_number_rounded,
                label: '행운복권',
                isSelected: _currentNavIndex == 1,
                onTap: () => setState(() => _currentNavIndex = 1),
              ),
              _NavItem(
                icon: Icons.person_rounded,
                label: '마이',
                isSelected: _currentNavIndex == 2,
                onTap: () => setState(() => _currentNavIndex = 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// 홈 탭
// ─────────────────────────────────────────────
class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Consumer2<AuthProvider, HomeProvider>(
        builder: (context, authProvider, homeProvider, _) {
          final user = authProvider.currentUser;
          final isLoading = homeProvider.status == HomeStatus.loading ||
              homeProvider.status == HomeStatus.initial;

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── 앱바
              SliverToBoxAdapter(child: _buildAppBar(context, user?.currentPoints ?? 0)),
              // ── 날짜 & 인사말
              SliverToBoxAdapter(child: _buildGreetingSection(user?.displayName)),
              // ── 진행 상태 헤더
              SliverToBoxAdapter(
                child: _buildProgressHeader(homeProvider.progressText),
              ),
              // ── 사진 그리드 (핵심)
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.horizontalPadding,
                ),
                sliver: SliverToBoxAdapter(
                  child: isLoading
                      ? _buildGridSkeleton()
                      : PhotoGridWidget(
                          photoUrls: homeProvider.photoUrls,
                          uploadCount: homeProvider.todayUploadCount,
                          onTakePhoto: homeProvider.canTakePhoto
                              ? () => Navigator.pushNamed(context, AppRouter.camera)
                              : null,
                        ),
                ),
              ),
              // ── 쿨타임 or 촬영 버튼
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.horizontalPadding,
                    vertical: 16,
                  ),
                  child: _buildActionArea(context, homeProvider),
                ),
              ),
              // ── 오늘의 현황 카드
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.horizontalPadding,
                  ),
                  child: _buildStatusCard(homeProvider),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          );
        },
      ),
    );
  }

  /// 앱바 (포인트 + 알림)
  Widget _buildAppBar(BuildContext context, int points) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        children: [
          // 로고
          RichText(
            text: const TextSpan(
              children: [
                TextSpan(
                  text: '네컷',
                  style: TextStyle(
                    fontFamily: 'Pretendard',
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryPurple,
                  ),
                ),
                TextSpan(
                  text: '캐시',
                  style: TextStyle(
                    fontFamily: 'Pretendard',
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.accentMint,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          // 포인트 배지
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(AppConstants.borderRadiusCircle),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryPurple.withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                const Text('💜', style: TextStyle(fontSize: 13)),
                const SizedBox(width: 5),
                Text(
                  _formatPoints(points),
                  style: AppTextStyles.labelMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // 알림 아이콘
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded, size: 26),
            color: AppColors.textSecondary,
            onPressed: () {},
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  String _formatPoints(int points) {
    if (points >= 1000) {
      return '${(points / 1000).toStringAsFixed(1)}kP';
    }
    return '${points}P';
  }

  /// 날짜 & 인사말
  Widget _buildGreetingSection(String? name) {
    final now = DateTime.now();
    final hour = now.hour;
    String greeting;
    if (hour < 12) {
      greeting = '좋은 아침이에요 ☀️';
    } else if (hour < 18) {
      greeting = '오늘도 활기차게! 🌤️';
    } else {
      greeting = '오늘 하루 어땠나요? 🌙';
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greeting,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            name != null ? '$name님의 오늘' : '오늘의 일상 기록',
            style: AppTextStyles.headlineMedium,
          ),
        ],
      ),
    );
  }

  /// 진행 상태 헤더 (오늘의 기록 2/4)
  Widget _buildProgressHeader(String progressText) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Row(
        children: [
          Text(
            progressText,
            style: AppTextStyles.titleSmall.copyWith(
              color: AppColors.primaryPurple,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Consumer<HomeProvider>(
              builder: (_, p, __) => _ProgressBar(
                current: p.todayUploadCount,
                total: AppConstants.maxDailyUploads,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 액션 영역: 쿨타임 or 촬영 버튼
  Widget _buildActionArea(BuildContext context, HomeProvider homeProvider) {
    // 오늘 4개 모두 완료
    if (!homeProvider.canUploadToday) {
      return _buildCompletedBanner();
    }

    // 쿨타임 중
    if (!homeProvider.isCooldownOver) {
      return CooldownTimerWidget(
        remaining: homeProvider.remainingCooldown,
        onScratchTap: () => Navigator.pushNamed(context, AppRouter.scratch),
      );
    }

    // 촬영 가능
    return AppPrimaryButton(
      label: '첫 번째 일상 기록하기',
      icon: '📸',
      onPressed: () => Navigator.pushNamed(context, AppRouter.camera),
    );
  }

  /// 오늘 기록 완료 배너
  Widget _buildCompletedBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.mintGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentMint.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text('🎉', style: TextStyle(fontSize: 32)),
          const SizedBox(height: 8),
          Text(
            '오늘의 기록을 모두 완료했어요!',
            style: AppTextStyles.titleMedium.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            '내일 자정에 새 기록이 시작됩니다',
            style: AppTextStyles.bodySmall.copyWith(
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  /// 오늘의 현황 카드
  Widget _buildStatusCard(HomeProvider homeProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          _StatusItem(
            label: '오늘 기록',
            value: '${homeProvider.todayUploadCount}회',
            icon: '📸',
          ),
          _Divider(),
          _StatusItem(
            label: '획득 포인트',
            value: '+${homeProvider.todayUploadCount * AppConstants.photoUploadRewardPoints}P',
            icon: '💜',
          ),
          _Divider(),
          _StatusItem(
            label: '남은 횟수',
            value: '${AppConstants.maxDailyUploads - homeProvider.todayUploadCount}회',
            icon: '⏰',
          ),
        ],
      ),
    );
  }

  /// 그리드 스켈레톤 로딩
  Widget _buildGridSkeleton() {
    return AspectRatio(
      aspectRatio: 1.0,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: 4,
        itemBuilder: (_, __) => Container(
          decoration: BoxDecoration(
            color: AppColors.backgroundGrey,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// 서브 위젯
// ─────────────────────────────────────────────

class _ProgressBar extends StatelessWidget {
  final int current;
  final int total;
  const _ProgressBar({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: current / total,
        backgroundColor: AppColors.softLilacPale,
        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryPurple),
        minHeight: 6,
      ),
    );
  }
}

class _StatusItem extends StatelessWidget {
  final String label;
  final String value;
  final String icon;
  const _StatusItem({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 4),
          Text(value, style: AppTextStyles.titleSmall),
          Text(label, style: AppTextStyles.labelSmall),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 40,
      color: AppColors.borderLight,
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 24,
              color: isSelected ? AppColors.primaryPurple : AppColors.textTertiary,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Pretendard',
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? AppColors.primaryPurple : AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// 다른 탭 Placeholder
// ─────────────────────────────────────────────
class _ScratchTabPlaceholder extends StatelessWidget {
  const _ScratchTabPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ScratchScreen();
  }
}

class _MyPageTabPlaceholder extends StatelessWidget {
  const _MyPageTabPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const MyPageScreen();
  }
}
