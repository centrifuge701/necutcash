// lib/presentation/screens/camera/camera_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/home_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/point_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../reward/reward_screen.dart';

enum CameraState { ready, capturing, processing, done, error }

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraState _state = CameraState.ready;
  String? _errorMessage;

  Future<void> _simulateTakePhoto() async {
    setState(() => _state = CameraState.capturing);
    await Future.delayed(const Duration(milliseconds: 500));

    setState(() => _state = CameraState.processing);
    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;

    // context 캡처 (async gap 이전)
    final homeProvider = context.read<HomeProvider>();
    final authProvider = context.read<AuthProvider>();
    final pointProvider = context.read<PointProvider>();

    final uploadCount = await homeProvider.simulatePhotoUpload();

    final uid = authProvider.currentUser?.uid ?? '';
    final currentPoints = authProvider.currentUser?.currentPoints ?? 0;

    pointProvider.addPhotoUploadReward(uid, uploadCount);
    authProvider.refreshPoints(currentPoints + 20);

    setState(() => _state = CameraState.done);
    await Future.delayed(const Duration(milliseconds: 400));

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const RewardScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    switch (_state) {
      case CameraState.ready:
        return _buildReadyState();
      case CameraState.capturing:
      case CameraState.processing:
        return _buildLoadingState();
      case CameraState.done:
        return _buildDoneState();
      case CameraState.error:
        return _buildErrorState();
    }
  }

  Widget _buildReadyState() {
    final provider = context.watch<HomeProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child:
                      const Icon(Icons.close, color: Colors.white, size: 22),
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  provider.progressText,
                  style: const TextStyle(
                    fontFamily: 'Pretendard',
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Center(
            child: Container(
              margin: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColors.primaryPurpleLight.withValues(alpha: 0.6),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  color: const Color(0xFF1A0A2E),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.photo_camera_rounded,
                        size: 80,
                        color: Colors.white.withValues(alpha: 0.25),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        '${provider.todayUploadCount + 1}번째 일상을\n담아보세요 ✨',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Pretendard',
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '버튼을 눌러 촬영 시뮬레이션',
                        style: TextStyle(
                          fontFamily: 'Pretendard',
                          color: Colors.white.withValues(alpha: 0.3),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Column(
            children: [
              GestureDetector(
                onTap: _simulateTakePhoto,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.primaryPurpleLight,
                        AppColors.primaryPurple
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryPurple.withValues(alpha: 0.5),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.camera_alt_rounded,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '탭해서 촬영',
                style: TextStyle(
                  fontFamily: 'Pretendard',
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    final msg = _state == CameraState.capturing
        ? '📸 사진 촬영 중...'
        : '🔧 이미지 처리 & 압축 중...';
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
              color: AppColors.primaryPurpleLight, strokeWidth: 3),
          const SizedBox(height: 20),
          Text(
            msg,
            style: const TextStyle(
                fontFamily: 'Pretendard', color: Colors.white70, fontSize: 15),
          ),
        ],
      ),
    );
  }

  Widget _buildDoneState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
                color: AppColors.accentMint, shape: BoxShape.circle),
            child: const Icon(Icons.check, color: Colors.white, size: 40),
          ),
          const SizedBox(height: 16),
          const Text(
            '기록 완료! 🎉',
            style: TextStyle(
                fontFamily: 'Pretendard',
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline,
                color: AppColors.accentCoral, size: 56),
            const SizedBox(height: 16),
            Text(
              _errorMessage ?? '오류가 발생했습니다.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontFamily: 'Pretendard', color: Colors.white, fontSize: 15),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => setState(() => _state = CameraState.ready),
              style:
                  ElevatedButton.styleFrom(backgroundColor: AppColors.primaryPurple),
              child: const Text('다시 시도'),
            ),
          ],
        ),
      ),
    );
  }
}
