import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../theme/app_text_styles.dart';
import 'locale_cubit.dart';

/// Lightweight localization helper backed by [LocaleCubit].
///
/// Call `final l10n = AppL10n.of(context);` inside `build()` so the widget
/// subscribes to [LocaleCubit] changes, then use `l10n.tr(en, ar)` anywhere
/// in the subtree (including callbacks).
class AppL10n {
  const AppL10n(this.isArabic);

  final bool isArabic;

  static AppL10n of(BuildContext context) =>
      AppL10n(context.watch<LocaleCubit>().state);

  static AppL10n read(BuildContext context) =>
      AppL10n(context.read<LocaleCubit>().state);

  String tr(String en, String ar) => isArabic ? ar : en;

  /// Returns a copy of [style] that clears letterSpacing and uses the Cairo
  /// font family when Arabic is active so glyphs stay properly connected.
  TextStyle style(TextStyle style) {
    if (!isArabic) return style;
    return style.copyWith(
      fontFamily: AppTextStyles.arabic,
      letterSpacing: 0,
    );
  }

  TextStyle get caps => style(AppTextStyles.caps);
}
