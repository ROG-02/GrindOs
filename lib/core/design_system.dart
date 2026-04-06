import 'package:flutter/material.dart';

/// Centralized design tokens and themed defaults for GrindOS.
class AppColors {
  AppColors._();

  // Required core tokens.
  static const Color background = Color(0xFF0A0A0F);
  static const Color surface = Color(0xFF111118);
  static const Color elevated = Color(0xFF1C1C28);
  static const Color primary = Color(0xFFFF4500);
  static const Color complete = Color(0xFF00E5CC);
  static const Color freeze = Color(0xFF89CFF0);
  static const Color milestone = Color(0xFFFFD700);
  static const Color danger = Color(0xFFFF2D55);
  static const Color textPrimary = Color(0xFFF0F0F5);
  static const Color textMuted = Color(0xFF5A5A78);

  // Compatibility and utility tokens used across current UI modules.
  static const Color textSecondary = Color(0xFFB0B0C0);
  static const Color textDisabled = Color(0xFF3A3A4A);
  static const Color border = elevated;
  static const Color divider = elevated;

  static const Color xp = Color(0xFFFFD700);
  static const Color quest = primary;
  static const Color levelUp = complete;

  static const Color primaryLight = Color(0xFFFF6B35);
  static const Color primaryDark = Color(0xFFCC3700);
  static const Color completeLight = Color(0xFF4DFFD9);
  static const Color completeDark = Color(0xFF00B8A3);
  static const Color freezeLight = Color(0xFFB8E2F8);
  static const Color freezeDark = Color(0xFF5AADD6);

  static const Color upperPush = Color(0xFFFF6B6B);
  static const Color upperPull = Color(0xFF4ECDC4);
  static const Color lower = Color(0xFFFFE66D);

  // BRUX palette.
  static const Color bruxFur = Color(0xFF8B6914);
  static const Color bruxOutline = Color(0xFF5C4A1E);
  static const Color bruxShirt = Color(0xFF2D5016);
  static const Color bruxNose = Color(0xFF332816);
  static const Color bruxEye = Color(0xFF1E1A12);
  static const Color bruxTattoo = Color(0x80332816);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryLight, primary, primaryDark],
  );

  static const LinearGradient streakGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primaryLight, primary, primaryDark],
  );

  static const LinearGradient xpGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [milestone, Color(0xFFE7B800), Color(0xFFC79A00)],
  );

  static const LinearGradient completeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [completeLight, complete, completeDark],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [milestone, Color(0xFFFFE44D), Color(0xFFCCAA00)],
  );

  static Color primaryShadow = primary.withValues(alpha: 0.30);
  static Color completeShadow = complete.withValues(alpha: 0.30);
  static Color xpShadow = milestone.withValues(alpha: 0.28);
  static Color cardShadow = Colors.black.withValues(alpha: 0.40);

  static Color primaryFaded = primary.withValues(alpha: 0.15);
  static Color completeFaded = complete.withValues(alpha: 0.15);
  static Color dangerFaded = danger.withValues(alpha: 0.30);
  static Color freezeFaded = freeze.withValues(alpha: 0.20);
  static Color borderFaded = elevated.withValues(alpha: 0.70);
  static Color whiteFaded = Colors.white.withValues(alpha: 0.10);
  static Color whiteShimmer = Colors.white.withValues(alpha: 0.20);
}

class AppTextStyles {
  AppTextStyles._();

  // Required typography tokens.
  static const TextStyle streakNumber = TextStyle(
    fontFamily: 'BebasNeue',
    fontSize: 72,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.0,
    letterSpacing: 1.5,
  );

  static const TextStyle sessionName = TextStyle(
    fontFamily: 'BebasNeue',
    fontSize: 32,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.1,
    letterSpacing: 1.0,
  );

  static const TextStyle screenTitle = TextStyle(
    fontFamily: 'BebasNeue',
    fontSize: 28,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.1,
    letterSpacing: 0.8,
  );

  static const TextStyle bodyText = TextStyle(
    fontFamily: 'DMSans',
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.45,
  );

  static const TextStyle labelText = TextStyle(
    fontFamily: 'DMSans',
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
    height: 1.3,
    letterSpacing: 0.3,
  );

  static const TextStyle buttonText = TextStyle(
    fontFamily: 'DMSans',
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    height: 1.2,
    letterSpacing: 0.4,
  );

  // Additional app-level text presets.
  static const TextStyle subtitle = TextStyle(
    fontFamily: 'BebasNeue',
    fontSize: 24,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
    height: 1.1,
    letterSpacing: 0.6,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: 'DMSans',
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
    height: 1.35,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: 'DMSans',
    fontSize: 10,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
    height: 1.2,
    letterSpacing: 0.2,
  );
}

/// Compatibility alias to keep existing modules compiling while using tokens.
class AppTypography {
  AppTypography._();

  static const TextStyle streakNumber = AppTextStyles.streakNumber;
  static const TextStyle xpNumber = TextStyle(
    fontFamily: 'BebasNeue',
    fontSize: 56,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.0,
    letterSpacing: 1.0,
  );
  static const TextStyle sessionTitle = AppTextStyles.sessionName;
  static const TextStyle screenTitle = AppTextStyles.screenTitle;
  static const TextStyle cardTitle = AppTextStyles.subtitle;
  static const TextStyle buttonLarge = TextStyle(
    fontFamily: 'BebasNeue',
    fontSize: 20,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.0,
    letterSpacing: 0.8,
  );
  static const TextStyle displaySmall = TextStyle(
    fontFamily: 'BebasNeue',
    fontSize: 18,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.2,
    letterSpacing: 0.4,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: 'DMSans',
    fontSize: 18,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.45,
  );
  static const TextStyle bodyMedium = AppTextStyles.bodyText;
  static const TextStyle bodySmall = AppTextStyles.bodySmall;
  static const TextStyle label = AppTextStyles.labelText;
  static const TextStyle caption = AppTextStyles.caption;

  static TextStyle get bodyLargeBold =>
      bodyLarge.copyWith(fontWeight: FontWeight.w700);
  static TextStyle get bodyMediumBold =>
      bodyMedium.copyWith(fontWeight: FontWeight.w700);
  static TextStyle get bodySmallBold =>
      bodySmall.copyWith(fontWeight: FontWeight.w600);
  static TextStyle get labelBold =>
      label.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary);
}

class AppSpacing {
  AppSpacing._();

  // Required spacing tokens.
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;

  // Compatibility values used by existing widgets.
  static const double xxs = xs;
  static const double xxxl = 64.0;

  static const EdgeInsets paddingXS = EdgeInsets.all(xs);
  static const EdgeInsets paddingSM = EdgeInsets.all(sm);
  static const EdgeInsets paddingMD = EdgeInsets.all(md);
  static const EdgeInsets paddingLG = EdgeInsets.all(lg);
  static const EdgeInsets screenPadding =
      EdgeInsets.symmetric(horizontal: md, vertical: lg);
  static const EdgeInsets cardPadding = EdgeInsets.all(md);

  static const SizedBox gapH4 = SizedBox(width: xs);
  static const SizedBox gapH8 = SizedBox(width: sm);
  static const SizedBox gapH12 = SizedBox(width: 12);
  static const SizedBox gapH16 = SizedBox(width: md);
  static const SizedBox gapH24 = SizedBox(width: lg);
  static const SizedBox gapH32 = SizedBox(width: xl);

  static const SizedBox gapV4 = SizedBox(height: xs);
  static const SizedBox gapV8 = SizedBox(height: sm);
  static const SizedBox gapV12 = SizedBox(height: 12);
  static const SizedBox gapV16 = SizedBox(height: md);
  static const SizedBox gapV24 = SizedBox(height: lg);
  static const SizedBox gapV32 = SizedBox(height: xl);
  static const SizedBox gapV48 = SizedBox(height: xxl);
  static const SizedBox gapV64 = SizedBox(height: xxxl);

  static const BorderRadius borderRadiusSM =
      BorderRadius.all(Radius.circular(AppRadius.sm));
  static const BorderRadius borderRadiusMD =
      BorderRadius.all(Radius.circular(AppRadius.md));
  static const BorderRadius borderRadiusLG =
      BorderRadius.all(Radius.circular(AppRadius.lg));
  static const BorderRadius borderRadiusXL =
      BorderRadius.all(Radius.circular(AppRadius.xl));
  static const BorderRadius borderRadiusFull =
      BorderRadius.all(Radius.circular(999));

  static const double iconXS = 16;
  static const double iconSM = 20;
  static const double iconMD = 24;
  static const double iconLG = 32;
  static const double iconXL = 48;

  static const double buttonHeightSM = 40;
  static const double buttonHeightMD = 48;
  static const double buttonHeightLG = 56;
  static const double bottomNavHeight = 74;

  static const double bruxSmall = 80;
  static const double bruxMedium = 120;
  static const double bruxLarge = 200;
  static const double bruxXL = 280;
}

class AppRadius {
  AppRadius._();

  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
}

class AppTheme {
  AppTheme._();

  static ThemeData createTheme() {
    final colorScheme = const ColorScheme.dark(
      brightness: Brightness.dark,
      primary: AppColors.primary,
      onPrimary: AppColors.background,
      secondary: AppColors.complete,
      onSecondary: AppColors.background,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      error: AppColors.danger,
      onError: AppColors.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: AppTextStyles.screenTitle,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
      ),
      textTheme: const TextTheme(
        displayLarge: AppTextStyles.streakNumber,
        displaySmall: AppTextStyles.screenTitle,
        headlineMedium: AppTextStyles.sessionName,
        bodyLarge: AppTextStyles.bodyText,
        bodyMedium: AppTextStyles.bodyText,
        bodySmall: AppTextStyles.bodySmall,
        labelSmall: AppTextStyles.labelText,
        labelLarge: AppTextStyles.buttonText,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.background,
          textStyle: AppTextStyles.buttonText,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.elevated,
        selectedColor: AppColors.primary,
        disabledColor: AppColors.surface,
        labelStyle: AppTextStyles.labelText,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.elevated,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surface,
        contentTextStyle: AppTextStyles.bodyText,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
    );
  }

  static ThemeData get darkTheme => createTheme();
}
