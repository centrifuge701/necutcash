// lib/config/app_router.dart
import 'package:flutter/material.dart';
import '../presentation/screens/auth/login_screen.dart';
import '../presentation/screens/home/home_screen.dart';
import '../presentation/screens/camera/camera_screen.dart';
import '../presentation/screens/reward/reward_screen.dart';
import '../presentation/screens/scratch/scratch_screen.dart';
import '../presentation/screens/mypage/mypage_screen.dart';

/// 네컷캐시 앱 라우팅 설정
class AppRouter {
  static const String login = '/login';
  static const String home = '/home';
  static const String camera = '/camera';
  static const String reward = '/reward';
  static const String scratch = '/scratch';
  static const String mypage = '/mypage';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return _fadeRoute(const LoginScreen(), settings);
      case home:
        return _fadeRoute(const HomeScreen(), settings);
      case camera:
        return _slideRoute(const CameraScreen(), settings);
      case reward:
        return _slideUpRoute(const RewardScreen(), settings);
      case scratch:
        return _slideUpRoute(const ScratchScreen(), settings);
      case mypage:
        return _fadeRoute(const MyPageScreen(), settings);
      default:
        return _fadeRoute(const HomeScreen(), settings);
    }
  }

  static PageRouteBuilder _fadeRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 200),
    );
  }

  static PageRouteBuilder _slideRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        final tween = Tween(
          begin: const Offset(1.0, 0.0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeOutCubic));
        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  static PageRouteBuilder _slideUpRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        final tween = Tween(
          begin: const Offset(0.0, 1.0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeOutCubic));
        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 350),
    );
  }
}
