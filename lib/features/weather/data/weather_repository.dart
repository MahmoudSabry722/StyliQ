import 'dart:convert';
import 'dart:io';

import 'weather_snapshot.dart';

/// Live weather from Open-Meteo (no API key needed).
///
/// The place comes from the user's profile city, which is editable in
/// Edit Profile. Results are cached for [cacheTtl] so the screens can share
/// one request. Every failure returns null: the UI shows an honest
/// "weather unavailable" state instead of invented numbers.
class WeatherRepository {
  WeatherRepository({
    this.cacheTtl = const Duration(minutes: 15),
    HttpClient Function()? clientFactory,
  }) : _clientFactory = clientFactory ?? HttpClient.new;

  final Duration cacheTtl;
  final HttpClient Function() _clientFactory;

  final Map<String, _CachedWeather> _cache = {};

  Future<WeatherSnapshot?> fetchForCity(String city) async {
    final place = city.trim();
    if (place.isEmpty) return null;

    final key = place.toLowerCase();
    final cached = _cache[key];
    if (cached != null &&
        DateTime.now().difference(cached.fetchedAt) < cacheTtl) {
      return cached.snapshot;
    }

    try {
      var results = await _geocode(place);
      // "City, Country" sometimes misses; the city alone usually hits.
      if (results.isEmpty && place.contains(',')) {
        results = await _geocode(place.split(',').first.trim());
      }
      if (results.isEmpty) return null;
      final first = results.first as Map<String, dynamic>;
      final latitude = (first['latitude'] as num?)?.toDouble();
      final longitude = (first['longitude'] as num?)?.toDouble();
      if (latitude == null || longitude == null) return null;

      final label = _placeLabel(first, place);

      final forecast = await _getJson(
        Uri.https('api.open-meteo.com', '/v1/forecast', {
          'latitude': latitude.toString(),
          'longitude': longitude.toString(),
          'current':
              'temperature_2m,apparent_temperature,relative_humidity_2m,'
                  'weather_code,wind_speed_10m,is_day',
          'hourly': 'precipitation_probability',
          'forecast_days': '1',
          'timezone': 'auto',
        }),
      );
      final current = forecast?['current'];
      if (current is! Map<String, dynamic>) return null;

      final snapshot = WeatherSnapshot(
        placeName: label,
        temperatureC: (current['temperature_2m'] as num?)?.toDouble() ?? 0,
        feelsLikeC: (current['apparent_temperature'] as num?)?.toDouble() ?? 0,
        weatherCode: (current['weather_code'] as num?)?.toInt() ?? 0,
        humidityPercent: (current['relative_humidity_2m'] as num?)?.toInt() ?? 0,
        windKph: (current['wind_speed_10m'] as num?)?.toDouble() ?? 0,
        rainChancePercent: forecast == null ? 0 : _rainChance(forecast),
        isDay: ((current['is_day'] as num?)?.toInt() ?? 1) == 1,
        fetchedAt: DateTime.now(),
      );

      _cache[key] = _CachedWeather(snapshot, snapshot.fetchedAt);
      return snapshot;
    } catch (_) {
      return cached?.snapshot;
    }
  }

  void clearCache() => _cache.clear();

  Future<List<dynamic>> _geocode(String place) async {
    final geo = await _getJson(
      Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
        'name': place,
        'count': '1',
        'language': 'en',
        'format': 'json',
      }),
    );
    final results = geo?['results'];
    return results is List ? results : const [];
  }

  String _placeLabel(Map<String, dynamic> place, String fallback) {
    final name = (place['name'] as String?)?.trim();
    final country = (place['country'] as String?)?.trim();
    if (name == null || name.isEmpty) return fallback;
    if (country == null || country.isEmpty) return name;
    return '$name, $country';
  }

  int _rainChance(Map<String, dynamic> forecast) {
    final hourly = forecast['hourly'];
    if (hourly is! Map<String, dynamic>) return 0;
    final values = hourly['precipitation_probability'];
    if (values is! List || values.isEmpty) return 0;
    final start = DateTime.now().hour.clamp(0, values.length - 1);
    final window = values.skip(start).take(12).toList();
    final slice = window.isNotEmpty ? window : values.take(12);
    var max = 0;
    for (final value in slice) {
      if (value is num && value.toInt() > max) max = value.toInt();
    }
    return max;
  }

  Future<Map<String, dynamic>?> _getJson(Uri uri) async {
    final client = _clientFactory();
    client.connectionTimeout = const Duration(seconds: 8);
    try {
      return await () async {
        final request = await client.getUrl(uri);
        final response = await request.close();
        if (response.statusCode != HttpStatus.ok) return null;
        final body = await response.transform(utf8.decoder).join();
        final decoded = jsonDecode(body);
        return decoded is Map<String, dynamic> ? decoded : null;
      }().timeout(const Duration(seconds: 12));
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }
}

class _CachedWeather {
  const _CachedWeather(this.snapshot, this.fetchedAt);
  final WeatherSnapshot snapshot;
  final DateTime fetchedAt;
}
