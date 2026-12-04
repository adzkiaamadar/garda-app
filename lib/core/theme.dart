import 'package:flutter/material.dart';

/// Palet warna utama Garda App untuk Dark Mode & Light Mode.
abstract final class AppColors {
  // === Brand Primary ===
  static const Color primaryBlue = Color(0xFF1759E6);
  static const Color accentBlue = Color(0xFF3B82F6);

  // === Status ===
  static const Color statusIdeal = Color(0xFF22C55E);
  static const Color statusWatch = Color(0xFFF59E0B);
  static const Color statusUnchecked = Color(0xFFEF4444);

  // === Dark Mode Surfaces & Text ===
  static const Color darkBackground = Color(0xFF141414);
  static const Color darkSurfaceInput = Color(0xFF0B0C0E);
  static const Color darkSurfaceNav = Color(0xFF181A20);
  static const Color darkSurfaceCardStart = Color(0xFF333333);
  static const Color darkSurfaceCardEnd = Color(0xFF141414);
  static const Color darkBorder = Color(0xFF27272A);
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFFA1A1AA);
  static const Color darkTextMuted = Color(0xFF71717A);

  // === Light Mode Surfaces & Text ===
  static const Color lightBackground = Color(0xFFF4F6FB);
  static const Color lightSurfaceInput = Color(0xFFFFFFFF);
  static const Color lightSurfaceNav = Color(0xFFFFFFFF);
  static const Color lightSurfaceCardStart = Color(0xFFFFFFFF);
  static const Color lightSurfaceCardEnd = Color(0xFFF1F5F9);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextMuted = Color(0xFF94A3B8);

  // === Gradasi Biru Utama ===
  static const LinearGradient primaryBlueGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryBlue, accentBlue],
  );

  // === Gradasi Kartu Matte Dark & Light ===
  static const LinearGradient darkMatteCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [darkSurfaceCardStart, darkSurfaceCardEnd],
  );

  static const LinearGradient lightMatteCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [lightSurfaceCardStart, lightSurfaceCardEnd],
  );
}

/// ThemeExtension untuk menyediakan gradasi & shadow yang otomatis beradaptasi
/// antara Light Mode dan Dark Mode via `context.gradients`.
@immutable
class AppGradients extends ThemeExtension<AppGradients> {
  const AppGradients({
    required this.primaryBlue,
    required this.matteCard,
    required this.primaryGlow,
  });

  final LinearGradient primaryBlue;
  final LinearGradient matteCard;
  final List<BoxShadow> primaryGlow;

  static const AppGradients dark = AppGradients(
    primaryBlue: AppColors.primaryBlueGradient,
    matteCard: AppColors.darkMatteCardGradient,
    primaryGlow: [
      BoxShadow(
        color: Color(0x661759E6),
        blurRadius: 18,
        offset: Offset(0, 6),
      ),
    ],
  );

  static const AppGradients light = AppGradients(
    primaryBlue: AppColors.primaryBlueGradient,
    matteCard: AppColors.lightMatteCardGradient,
    primaryGlow: [
      BoxShadow(
        color: Color(0x331759E6),
        blurRadius: 14,
        offset: Offset(0, 5),
      ),
    ],
  );

  @override
  AppGradients copyWith({
    LinearGradient? primaryBlue,
    LinearGradient? matteCard,
    List<BoxShadow>? primaryGlow,
  }) {
    return AppGradients(
      primaryBlue: primaryBlue ?? this.primaryBlue,
      matteCard: matteCard ?? this.matteCard,
      primaryGlow: primaryGlow ?? this.primaryGlow,
    );
  }

  @override
  AppGradients lerp(ThemeExtension<AppGradients>? other, double t) {
    if (other is! AppGradients) return this;
    return AppGradients(
      primaryBlue: LinearGradient.lerp(primaryBlue, other.primaryBlue, t) ?? primaryBlue,
      matteCard: LinearGradient.lerp(matteCard, other.matteCard, t) ?? matteCard,
      primaryGlow: BoxShadow.lerpList(primaryGlow, other.primaryGlow, t) ?? primaryGlow,
    );
  }
}

extension AppGradientsContextX on BuildContext {
  AppGradients get gradients =>
      Theme.of(this).extension<AppGradients>() ??
      (Theme.of(this).brightness == Brightness.dark ? AppGradients.dark : AppGradients.light);
}

abstract final class AppTheme {
  static ThemeData get darkTheme => _build(Brightness.dark);
  static ThemeData get lightTheme => _build(Brightness.light);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final surface = isDark ? AppColors.darkSurfaceNav : AppColors.lightSurfaceNav;
    final inputBg = isDark ? AppColors.darkSurfaceInput : AppColors.lightSurfaceInput;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final textMuted = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final cardHighlight = isDark ? AppColors.darkSurfaceCardStart : AppColors.lightSurfaceCardEnd;

    final scheme = isDark
        ? ColorScheme.dark(
            primary: AppColors.primaryBlue,
            onPrimary: Colors.white,
            primaryContainer: AppColors.primaryBlue.withValues(alpha: 0.2),
            onPrimaryContainer: const Color(0xFF93C5FD),
            secondary: AppColors.accentBlue,
            onSecondary: Colors.white,
            surface: surface,
            onSurface: textPrimary,
            onSurfaceVariant: textSecondary,
            surfaceContainerHighest: cardHighlight,
            outline: border,
            outlineVariant: border,
            error: AppColors.statusUnchecked,
            onError: Colors.white,
          )
        : ColorScheme.light(
            primary: AppColors.primaryBlue,
            onPrimary: Colors.white,
            primaryContainer: const Color(0xFFDBEAFE),
            onPrimaryContainer: const Color(0xFF1E3A8A),
            secondary: AppColors.accentBlue,
            onSecondary: Colors.white,
            surface: surface,
            onSurface: textPrimary,
            onSurfaceVariant: textSecondary,
            surfaceContainerHighest: cardHighlight,
            outline: border,
            outlineVariant: border,
            error: AppColors.statusUnchecked,
            onError: Colors.white,
          );

    final baseTheme = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: bg,
      primaryColor: AppColors.primaryBlue,
      colorScheme: scheme,
    );

    return baseTheme.copyWith(
      extensions: [isDark ? AppGradients.dark : AppGradients.light],
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: surface,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputBg,
        hintStyle: TextStyle(color: textMuted, fontSize: 14),
        labelStyle: TextStyle(color: textSecondary),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.statusUnchecked),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          side: BorderSide(color: border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: border),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: border,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surface,
        contentTextStyle: TextStyle(color: textPrimary),
        actionTextColor: AppColors.accentBlue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: border),
        ),
      ),
    );
  }
}

/// Fungsi helper agar `app.dart` dan test tema tetap kompatibel.
ThemeData buildTheme(Brightness brightness) =>
    brightness == Brightness.dark ? AppTheme.darkTheme : AppTheme.lightTheme;
