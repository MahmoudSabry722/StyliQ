import 'package:flutter/material.dart';
import 'styliq_colors.dart';

/// Deprecated static color namespace kept only for backwards compilation.
///
/// Use [StyliQColors.of(context)] for all theme-aware colors.
@Deprecated('Use StyliQColors.of(context) instead')
class AppColors {
  AppColors._();

  static final Color ivory      = StyliQColors.minimalBeige.background;
  static final Color cream      = StyliQColors.minimalBeige.surface;
  static final Color creamDeep  = StyliQColors.minimalBeige.deepSurface;
  static final Color border     = StyliQColors.minimalBeige.border;
  static final Color ink        = StyliQColors.minimalBeige.textPrimary;
  static final Color inkSoft    = StyliQColors.minimalBeige.textPrimary;
  static final Color body       = StyliQColors.minimalBeige.textSecondary;
  static final Color hint       = StyliQColors.minimalBeige.textSecondary;
  static final Color grayText   = StyliQColors.minimalBeige.textSecondary;
  static final Color camel      = StyliQColors.minimalBeige.accent;
  static final Color camelLight = StyliQColors.minimalBeige.surface;
  static final Color bronze     = StyliQColors.minimalBeige.accentStrong;
  static final Color white      = StyliQColors.minimalBeige.white;
  static final Color error      = StyliQColors.minimalBeige.error;
}
