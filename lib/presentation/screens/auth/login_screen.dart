// lib/presentation/screens/auth/login_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../config/app_router.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _handleGoogleLogin() async {
    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.signInWithGoogle();
    if (success && mounted) {
      Navigator.pushReplacementNamed(context, AppRouter.home);
    } else if (mounted && authProvider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage!),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final isLoading = authProvider.status == AuthStatus.loading;

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Spacer(flex: 2),
                  // ── 앱 로고 & 일러스트
                  _buildHeroSection(),
                  const Spacer(flex: 1),
                  // ── 타이틀 & 설명
                  _buildTitleSection(),
                  const SizedBox(height: 40),
                  // ── 로그인 버튼들
                  _buildLoginButtons(isLoading),
                  const SizedBox(height: 16),
                  // ── 약관 텍스트
                  _buildTermsText(),
                  const Spacer(flex: 2),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection() {
    return Column(
      children: [
        // 앱 아이콘 영역
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryPurple.withValues(alpha: 0.35),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Center(
            child: Text('📷', style: TextStyle(fontSize: 44)),
          ),
        ),
        const SizedBox(height: 20),
        // 4컷 미리보기 (데모 그리드)
        SizedBox(
          width: 200,
          height: 200,
          child: GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _DemoPhotoSlot(emoji: '🌸', color: const Color(0xFFFDF2F8)),
              _DemoPhotoSlot(emoji: '☕', color: const Color(0xFFFFF7ED)),
              _DemoPhotoSlot(emoji: '🌆', color: const Color(0xFFEFF6FF)),
              _DemoPhotoSlot(emoji: '🎵', color: const Color(0xFFF5F3FF)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTitleSection() {
    return Column(
      children: [
        RichText(
          textAlign: TextAlign.center,
          text: const TextSpan(
            children: [
              TextSpan(
                text: '네컷',
                style: TextStyle(
                  fontFamily: 'Pretendard',
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryPurple,
                ),
              ),
              TextSpan(
                text: '캐시',
                style: TextStyle(
                  fontFamily: 'Pretendard',
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: AppColors.accentMint,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '하루 네 번, 일상을 기록하고\n포인트를 모아보세요 💜',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyLarge.copyWith(
            color: AppColors.textSecondary,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 20),
        // 포인트 적립 배지 3개
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _FeatureBadge(emoji: '📸', text: '하루 4회 기록'),
            const SizedBox(width: 8),
            _FeatureBadge(emoji: '🎬', text: '광고 보상'),
            const SizedBox(width: 8),
            _FeatureBadge(emoji: '🎰', text: '행운 복권'),
          ],
        ),
      ],
    );
  }

  Widget _buildLoginButtons(bool isLoading) {
    return Column(
      children: [
        // 구글 로그인
        _GoogleLoginButton(
          onPressed: isLoading ? null : _handleGoogleLogin,
          isLoading: isLoading,
        ),
      ],
    );
  }

  Widget _buildTermsText() {
    return Text(
      '로그인 시 이용약관 및 개인정보처리방침에\n동의한 것으로 간주합니다.',
      textAlign: TextAlign.center,
      style: AppTextStyles.labelSmall.copyWith(
        color: AppColors.textTertiary,
        height: 1.6,
      ),
    );
  }
}

// ─────────────────────────────────────────────
// 서브 위젯
// ─────────────────────────────────────────────

class _DemoPhotoSlot extends StatelessWidget {
  final String emoji;
  final Color color;
  const _DemoPhotoSlot({required this.emoji, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Center(
        child: Text(emoji, style: const TextStyle(fontSize: 28)),
      ),
    );
  }
}

class _FeatureBadge extends StatelessWidget {
  final String emoji;
  final String text;
  const _FeatureBadge({required this.emoji, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.softLilacPale,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.softLilacLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          Text(
            text,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.primaryPurple,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _GoogleLoginButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isLoading;

  const _GoogleLoginButton({this.onPressed, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(color: AppColors.borderMedium, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.primaryPurple,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Google 로고 (간략화)
                  Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(shape: BoxShape.circle),
                    child: const Text(
                      'G',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF4285F4),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '구글로 계속하기',
                    style: AppTextStyles.titleSmall.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
