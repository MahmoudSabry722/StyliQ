import 'package:flutter/material.dart';

import '../../core/locale/app_strings.dart';
import 'cubit/weather_cubit.dart';

/// English / Arabic label for a WMO weather code.
String weatherConditionLabel(AppL10n l10n, int code, {bool isDay = true}) {
  if (code == 0) return l10n.tr('Clear Sky', 'سماء صافية');
  if (code == 1) return l10n.tr('Mainly Clear', 'صافية غالباً');
  if (code == 2) return l10n.tr('Partly Cloudy', 'غائم جزئياً');
  if (code == 3) return l10n.tr('Overcast', 'غائم تماماً');
  if (code == 45 || code == 48) return l10n.tr('Fog', 'شبورة');
  if (code >= 51 && code <= 57) return l10n.tr('Drizzle', 'رذاذ');
  if (code >= 61 && code <= 67) return l10n.tr('Rain', 'مطر');
  if (code >= 71 && code <= 77) return l10n.tr('Snow', 'ثلج');
  if (code >= 80 && code <= 82) return l10n.tr('Rain Showers', 'زخات مطر');
  if (code == 85 || code == 86) return l10n.tr('Snow Showers', 'زخات ثلج');
  if (code >= 95) return l10n.tr('Thunderstorm', 'عاصفة رعدية');
  return isDay ? l10n.tr('Mild', 'أجواء لطيفة') : l10n.tr('Clear Night', 'ليلة صافية');
}

IconData weatherIcon(int code, {bool isDay = true}) {
  if (code == 0 || code == 1) {
    return isDay ? Icons.wb_sunny_outlined : Icons.nightlight_outlined;
  }
  if (code == 2) return Icons.wb_cloudy_outlined;
  if (code == 3) return Icons.cloud_outlined;
  if (code == 45 || code == 48) return Icons.foggy;
  if (code >= 51 && code <= 67) return Icons.grain;
  if (code >= 71 && code <= 86) return Icons.ac_unit;
  if (code >= 95) return Icons.thunderstorm_outlined;
  return Icons.wb_cloudy_outlined;
}

/// One-line summary used on Home and in the stylist header.
String weatherSummaryLine(AppL10n l10n, WeatherState state) {
  final snapshot = state.snapshot;
  if (snapshot == null) {
    if (state.status == WeatherStatus.loading) {
      return l10n.tr('Updating live weather…', 'جارٍ تحديث الطقس…');
    }
    return l10n.tr('Live weather unavailable', 'بيانات الطقس غير متاحة');
  }
  final condition =
      weatherConditionLabel(l10n, snapshot.weatherCode, isDay: snapshot.isDay);
  return l10n.tr(
    '${snapshot.temperatureRound}°C $condition',
    '${snapshot.temperatureRound}°م $condition',
  );
}

/// "City, Country" for the weather card, or an honest status line.
String weatherPlaceLine(AppL10n l10n, WeatherState state) {
  final snapshot = state.snapshot;
  if (snapshot != null) return snapshot.placeName;
  if (state.status == WeatherStatus.loading) {
    return l10n.tr('Locating your city…', 'جارٍ تحديد مدينتك…');
  }
  if (state.city.isNotEmpty) return state.city;
  return l10n.tr('Weather unavailable', 'بيانات الطقس غير متاحة');
}
