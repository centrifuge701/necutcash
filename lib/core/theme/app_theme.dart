// lib/core/theme/app_theme.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

/// 네컷캐시 앱 테마 설정
class AppTheme {
  AppTheme._();

  /// 메인 라이트 테마
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: _colorScheme,
      textTheme: _textTheme,
      appBarTheme: _appBarTheme,
      cardTheme: _cardTheme,
      elevatedButtonTheme: _elevatedButtonTheme,
      outlinedButtonTheme: _outlinedButtonTheme,
      textButtonTheme: _textButtonTheme,
      inputDecorationTheme: _inputDecorationTheme,
      bottomNavigationBarTheme: _bottomNavBarTheme,
      scaffoldBackgroundColor: AppColors.backgroundLight,
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: _snackBarTheme,
      dialogTheme: _dialogTheme,
      chipTheme: _chipTheme,
      fontFamily: 'Pretendard',
    );
  }

  // ─────────────────────────────────────────────
  // Color Scheme
  // ─────────────────────────────────────────────
  static final ColorScheme _colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primaryPurple,
    onPrimary: AppColors.textOnPrimary,
    primaryContainer: AppColors.primaryPurpleSurface,
    onPrimaryContainer: AppColors.primaryDeepPurple,
    secondary: AppColors.softLilac,
    onSecondary: AppColors.primaryDeepPurple,
    secondaryContainer: AppColors.softLilacLight,
    onSecondaryContainer: AppColors.primaryDeepPurple,
    tertiary: AppColors.accentMint,
    onTertiary: AppColors.textOnAccent,
    error: AppColors.error,
    onError: Colors.white,
    surface: AppColors.surfaceCard,
    onSurface: AppColors.textPrimary,
    surfaceContainerHighest: AppColors.backgroundGrey,
    outline: AppColors.borderLight,
    outlineVariant: AppColors.borderMedium,
  );

  // ─────────────────────────────────────────────
  // Text Theme (Material3 매핑)
  // ─────────────────────────────────────────────
  static final TextTheme _textTheme = const TextTheme(
    displayLarge: AppTextStyles.displayLarge,
    displayMedium: AppTextStyles.displayMedium,
    headlineLarge: AppTextStyles.headlineLarge,
    headlineMedium: AppTextStyles.headlineMedium,
    headlineSmall: AppTextStyles.headlineSmall,
    titleLarge: AppTextStyles.titleLarge,
    titleMedium: AppTextStyles.titleMedium,
    titleSmall: AppTextStyles.titleSmall,
    bodyLarge: AppTextStyles.bodyLarge,
    bodyMedium: AppTextStyles.bodyMedium,
    bodySmall: AppTextStyles.bodySmall,
    labelLarge: AppTextStyles.labelLarge,
    labelMedium: AppTextStyles.labelMedium,
    labelSmall: AppTextStyles.labelSmall,
  );

  // ─────────────────────────────────────────────
  // AppBar Theme
  // ─────────────────────────────────────────────
  static final AppBarTheme _appBarTheme = AppBarTheme(
    backgroundColor: AppColors.backgroundLight,
    foregroundColor: AppColors.textPrimary,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: true,
    titleTextStyle: AppTextStyles.appBarTitle,
    systemOverlayStyle: const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
    iconTheme: const IconThemeData(
      color: AppColors.textPrimary,
      size: 24,
    ),
  );

  // ─────────────────────────────────────────────
  // Card Theme
  // ─────────────────────────────────────────────
  static final CardThemeData _cardTheme = CardThemeData(
    color: AppColors.surfaceCard,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: const BorderSide(color: AppColors.borderLight, width: 1),
    ),
    margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
  );

  // ─────────────────────────────────────────────
  // Elevated Button Theme (주 CTA 버튼)
  // ─────────────────────────────────────────────
  static final ElevatedButtonThemeData _elevatedButtonTheme =
      ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.accentMint,
      foregroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      textStyle: AppTextStyles.labelLarge,
      minimumSize: const Size(double.infinity, 56),
    ),
  );

  // ─────────────────────────────────────────────
  // Outlined Button Theme
  // ─────────────────────────────────────────────
  static final OutlinedButtonThemeData _outlinedButtonTheme =
      OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.primaryPurple,
      side: const BorderSide(color: AppColors.primaryPurple, width: 1.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      textStyle: AppTextStyles.labelLarge.copyWith(
        color: AppColors.primaryPurple,
      ),
      minimumSize: const Size(double.infinity, 56),
    ),
  );

  // ─────────────────────────────────────────────
  // Text Button Theme
  // ─────────────────────────────────────────────
  static final TextButtonThemeData _textButtonTheme = TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.textSecondary,
      textStyle: AppTextStyles.textButtonStyle,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    ),
  );

  // ─────────────────────────────────────────────
  // Input Decoration Theme
  // ─────────────────────────────────────────────
  static final InputDecorationTheme _inputDecorationTheme =
      InputDecorationTheme(
    filled: true,
    fillColor: AppColors.backgroundGrey,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.borderLight, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.primaryPurple, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.error, width: 1),
    ),
    hintStyle: AppTextStyles.bodyMedium.copyWith(
      color: AppColors.textHint,
    ),
  );

  // ─────────────────────────────────────────────
  // Bottom Navigation Bar Theme
  // ─────────────────────────────────────────────
  static final BottomNavigationBarThemeData _bottomNavBarTheme =
      const BottomNavigationBarThemeData(
    backgroundColor: AppColors.backgroundWhite,
    selectedItemColor: AppColors.primaryPurple,
    unselectedItemColor: AppColors.textTertiary,
    selectedLabelStyle: TextStyle(
      fontFamily: 'Pretendard',
      fontSize: 11,
      fontWeight: FontWeight.w600,
    ),
    unselectedLabelStyle: TextStyle(
      fontFamily: 'Pretendard',
      fontSize: 11,
      fontWeight: FontWeight.w400,
    ),
    elevation: 8,
    type: BottomNavigationBarType.fixed,
  );

  // ─────────────────────────────────────────────
  // SnackBar Theme
  // ─────────────────────────────────────────────
  static final SnackBarThemeData _snackBarTheme = SnackBarThemeData(
    backgroundColor: AppColors.textPrimary,
    contentTextStyle: AppTextStyles.bodyMedium.copyWith(
      color: Colors.white,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    behavior: SnackBarBehavior.floating,
    insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  );

  // ─────────────────────────────────────────────
  // Dialog Theme
  // ─────────────────────────────────────────────
  static final DialogThemeData _dialogTheme = DialogThemeData(
    backgroundColor: AppColors.backgroundWhite,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(24),
    ),
    titleTextStyle: AppTextStyles.headlineSmall,
    contentTextStyle: AppTextStyles.bodyMedium,
  );

  // ─────────────────────────────────────────────
  // Chip Theme
  // ─────────────────────────────────────────────
  static final ChipThemeData _chipTheme = ChipThemeData(
    backgroundColor: AppColors.softLilacPale,
    labelStyle: AppTextStyles.labelMedium.copyWith(
      color: AppColors.primaryPurple,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
    ),
    side: const BorderSide(color: AppColors.softLilacLight, width: 1),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
  );
}
