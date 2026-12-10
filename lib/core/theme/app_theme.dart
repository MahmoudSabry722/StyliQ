import 'package:flutter/material.dart';
import 'app_text_styles.dart';
import 'styliq_colors.dart';
import 'theme_cubit.dart';

/// ──────────────────────────────────────────────────────────────────────────
/// StyliQ Theme Factory
///
/// Builds [ThemeData] for each of the three approved themes:
///   Minimal Beige (default)  •  Classic Dark  •  Cute Pink
/// All colour values come from [StyliQColors] — no hardcoded theme literals.
/// ──────────────────────────────────────────────────────────────────────────
class AppTheme {
  AppTheme._();

  static ThemeData build(StyliQThemeId themeId) {
    final (palette, brightness) = switch (themeId) {
      StyliQThemeId.minimalBeige => (StyliQColors.minimalBeige, Brightness.light),
      StyliQThemeId.classicDark  => (StyliQColors.classicDark,  Brightness.dark),
      StyliQThemeId.cutePink     => (StyliQColors.cutePink,     Brightness.light),
    };
    return _build(palette, brightness);
  }

  static ThemeData _build(StyliQColors c, Brightness brightness) {
    final cs = ColorScheme(
      brightness:              brightness,
      primary:                 c.accentStrong,
      onPrimary:               c.onAccent,
      primaryContainer:        c.surface,
      onPrimaryContainer:      c.textPrimary,
      secondary:               c.accent,
      onSecondary:             c.onAccent,
      secondaryContainer:      c.deepSurface,
      onSecondaryContainer:    c.textPrimary,
      tertiary:                c.accent,
      onTertiary:              c.onAccent,
      error:                   c.error,
      onError:                 c.white,
      surface:                 c.card,
      onSurface:               c.textPrimary,
      surfaceContainerHighest: c.deepSurface,
      outline:                 c.border,
      outlineVariant:          c.border,
    );

    final tt = TextTheme(
      displayLarge:   AppTextStyles.displayLarge.copyWith(color: c.textPrimary),
      displayMedium:  AppTextStyles.displayMedium.copyWith(color: c.textPrimary),
      headlineMedium: AppTextStyles.headlineSerif.copyWith(color: c.textPrimary),
      headlineSmall:  AppTextStyles.headlineSerif.copyWith(color: c.textPrimary),
      bodyLarge:      AppTextStyles.bodyStrong.copyWith(color: c.textPrimary),
      bodyMedium:     AppTextStyles.body.copyWith(color: c.textSecondary),
      labelLarge:     AppTextStyles.label.copyWith(color: c.textPrimary),
      labelSmall:     AppTextStyles.caps.copyWith(color: c.accentStrong),
    );

    return ThemeData(
      useMaterial3:            true,
      brightness:              brightness,
      colorScheme:             cs,
      scaffoldBackgroundColor: c.background,
      cardColor:               c.card,
      dividerColor:            c.border,
      dividerTheme:            DividerThemeData(color: c.border, thickness: 1),
      textTheme:               tt,
      extensions:              [StyliQColorsExtension(c)],
      appBarTheme: AppBarTheme(
        backgroundColor:  c.card,
        foregroundColor:  c.textPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: c.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: c.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled:    true,
        fillColor: c.card,
        hintStyle: TextStyle(
          color: c.textSecondary,
          fontSize: 14,
          fontFamily: AppTextStyles.sans,
        ),
        labelStyle: TextStyle(
          color: c.textSecondary,
          fontSize: 13,
          fontFamily: AppTextStyles.sans,
        ),
        prefixIconColor: c.iconSecondary,
        suffixIconColor: c.iconSecondary,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(color: c.accentStrong, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(color: c.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(color: c.error, width: 1.4),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? c.accentStrong
              : Colors.transparent,
        ),
        checkColor: WidgetStatePropertyAll(c.onAccent),
        side: BorderSide(color: c.border, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? c.onAccent
              : c.textSecondary,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? c.accentStrong
              : c.surface,
        ),
        trackOutlineColor: WidgetStatePropertyAll(c.border),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.accentStrong,
        linearTrackColor: c.border,
      ),
      iconTheme: IconThemeData(color: c.iconPrimary, size: 22),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.accentStrong,
        foregroundColor: c.onAccent,
        shape: const CircleBorder(),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: c.accentStrong),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.accentStrong,
          foregroundColor: c.onAccent,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.textPrimary,
          side: BorderSide(color: c.border),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.deepSurface,
        contentTextStyle: TextStyle(
          color: c.textPrimary,
          fontSize: 13,
          fontFamily: AppTextStyles.sans,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        titleTextStyle:
            AppTextStyles.headlineSerif.copyWith(color: c.textPrimary, fontSize: 18),
        contentTextStyle:
            AppTextStyles.body.copyWith(color: c.textSecondary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.card,
        surfaceTintColor: Colors.transparent,
        textStyle: AppTextStyles.body.copyWith(color: c.textPrimary),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor:     c.card,
        selectedItemColor:   c.accentStrong,
        unselectedItemColor: c.textSecondary,
      ),
      splashFactory: InkSparkle.splashFactory,
    );
  }
}
