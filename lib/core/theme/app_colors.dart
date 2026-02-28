// lib/core/theme/app_colors.dart
import 'package:flutter/material.dart';

/// 네컷캐시 앱 컬러 시스템
/// 딥 퍼플 & 소프트 라일락 메인 팔레트
abstract class AppColors {
  // ─────────────────────────────────────────────
  // 메인 브랜드 컬러: 딥 퍼플
  // ─────────────────────────────────────────────
  static const Color primaryDeepPurple = Color(0xFF5B21B6);
  static const Color primaryPurple = Color(0xFF7C3AED);
  static const Color primaryPurpleLight = Color(0xFF8B5CF6);
  static const Color primaryPurpleSurface = Color(0xFFEDE9FE);

  // ─────────────────────────────────────────────
  // 소프트 라일락 (세컨더리)
  // ─────────────────────────────────────────────
  static const Color softLilac = Color(0xFFC4B5FD);
  static const Color softLilacLight = Color(0xFFDDD6FE);
  static const Color softLilacPale = Color(0xFFF5F3FF);

  // ─────────────────────────────────────────────
  // 포인트 컬러 (액션 버튼)
  // ─────────────────────────────────────────────
  // 비비드 민트 (주 액션 버튼)
  static const Color accentMint = Color(0xFF10B981);
  static const Color accentMintLight = Color(0xFF34D399);
  static const Color accentMintSurface = Color(0xFFD1FAE5);

  // 코랄 핑크 (보조 액션/강조)
  static const Color accentCoral = Color(0xFFF43F5E);
  static const Color accentCoralLight = Color(0xFFFB7185);
  static const Color accentCoralSurface = Color(0xFFFFE4E6);

  // ─────────────────────────────────────────────
  // 배경색
  // ─────────────────────────────────────────────
  static const Color backgroundWhite = Color(0xFFFFFFFF);
  static const Color backgroundLight = Color(0xFFF8F9FA);
  static const Color backgroundGrey = Color(0xFFF1F3F5);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color surfaceElevated = Color(0xFFFAFAFB);

  // ─────────────────────────────────────────────
  // 텍스트 컬러
  // ─────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);
  static const Color textHint = Color(0xFFD1D5DB);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnAccent = Color(0xFFFFFFFF);

  // ─────────────────────────────────────────────
  // 보더 & 구분선
  // ─────────────────────────────────────────────
  static const Color borderLight = Color(0xFFE5E7EB);
  static const Color borderMedium = Color(0xFFD1D5DB);
  static const Color divider = Color(0xFFF3F4F6);

  // ─────────────────────────────────────────────
  // 상태 컬러
  // ─────────────────────────────────────────────
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // ─────────────────────────────────────────────
  // 그라디언트
  // ─────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryPurple, primaryDeepPurple],
  );

  static const LinearGradient lilacGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [softLilacLight, softLilac],
  );

  static const LinearGradient mintGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [accentMint, accentMintLight],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [softLilacPale, backgroundWhite],
  );

  // 빈 사진 슬롯 배경 그라디언트
  static const LinearGradient emptySlotGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF5F3FF), Color(0xFFEDE9FE)],
  );
}
