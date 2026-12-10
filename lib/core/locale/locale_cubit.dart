import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/preferences_repository.dart';

const _kLanguageKey = 'styliq_is_arabic';

/// EN / العربية toggle.
/// Persists the selection across app restarts via [SharedPreferences] and SQLite.
class LocaleCubit extends Cubit<bool> {
  LocaleCubit(
    this._prefs, {
    this._prefsRepo,
    bool? initialArabic,
  }) : super(initialArabic ?? _prefs.getBool(_kLanguageKey) ?? false);
  // false = English (LTR), true = Arabic (RTL)

  final SharedPreferences _prefs;
  final PreferencesRepository? _prefsRepo;

  bool get isArabic => state;

  void toggle() {
    final next = !state;
    emit(next);
    _prefs.setBool(_kLanguageKey, next);
    _prefsRepo?.setBool(PreferencesRepository.keyIsArabic, next);
  }

  void setArabic(bool value) {
    if (state != value) {
      emit(value);
      _prefs.setBool(_kLanguageKey, value);
      _prefsRepo?.setBool(PreferencesRepository.keyIsArabic, value);
    }
  }
}
