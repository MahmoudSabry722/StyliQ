import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/preferences_repository.dart';

// ── Storage keys ────────────────────────────────────────────────────────────
const _kThemeId  = 'styliq_theme_id';
const _kDarkMode = 'styliq_dark_mode';

/// Approved visual themes for StyliQ — strictly three.
enum StyliQThemeId {
  /// Minimal Beige (default). Warm, editorial quiet-luxury palette.
  minimalBeige,

  /// Classic Dark. Nocturne editorial dark palette with champagne accents.
  classicDark,

  /// Cute Pink. Soft, feminine, rose-tinted palette.
  cutePink,
}

/// Manages the active theme selection across the 3 approved themes
/// and persists it via [SharedPreferences] and optional [PreferencesRepository] (SQLite).
class ThemeCubit extends Cubit<StyliQThemeId> {
  ThemeCubit(this._prefs, {this._prefsRepo, StyliQThemeId? initialTheme})
      : super(initialTheme ?? _load(_prefs));

  final SharedPreferences _prefs;
  final PreferencesRepository? _prefsRepo;

  // ── Mutations ───────────────────────────────────────────────────────────
  void setThemeId(StyliQThemeId id) {
    if (state != id) {
      emit(id);
    }
    _save(id);
  }

  /// Convenience index setter (0 = Minimal Beige, 1 = Classic Dark, 2 = Cute Pink).
  void setTheme(int index) => setThemeId(switch (index) {
        1 => StyliQThemeId.classicDark,
        2 => StyliQThemeId.cutePink,
        _ => StyliQThemeId.minimalBeige,
      });

  int get themeIndex => switch (state) {
        StyliQThemeId.minimalBeige => 0,
        StyliQThemeId.classicDark  => 1,
        StyliQThemeId.cutePink     => 2,
      };

  // ── Persistence ─────────────────────────────────────────────────────────
  static StyliQThemeId parseThemeId(String? idStr) {
    if (idStr == 'classicDark') return StyliQThemeId.classicDark;
    if (idStr == 'cutePink')    return StyliQThemeId.cutePink;
    return StyliQThemeId.minimalBeige;
  }

  static StyliQThemeId _load(SharedPreferences p) {
    final idStr = p.getString(_kThemeId);
    if (idStr == 'classicDark') return StyliQThemeId.classicDark;
    if (idStr == 'cutePink')    return StyliQThemeId.cutePink;
    if (idStr == 'minimalBeige') {
      // Preserve dark preference if an older build stored dark mode for beige.
      if (p.getBool(_kDarkMode) == true) return StyliQThemeId.classicDark;
      return StyliQThemeId.minimalBeige;
    }
    return StyliQThemeId.minimalBeige;
  }

  void _save(StyliQThemeId id) {
    _prefs.setString(_kThemeId, id.name);
    _prefs.remove(_kDarkMode);
    _prefs.remove('styliq_system_mode');
    _prefsRepo?.setString(PreferencesRepository.keyThemeId, id.name);
  }
}
