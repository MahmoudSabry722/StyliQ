import 'package:equatable/equatable.dart';

/// Current conditions for one place, as returned by Open-Meteo.
class WeatherSnapshot extends Equatable {
  const WeatherSnapshot({
    required this.placeName,
    required this.temperatureC,
    required this.feelsLikeC,
    required this.weatherCode,
    required this.humidityPercent,
    required this.windKph,
    required this.rainChancePercent,
    required this.isDay,
    required this.fetchedAt,
  });

  final String placeName;
  final double temperatureC;
  final double feelsLikeC;

  /// WMO weather code (0 = clear sky, 61 = rain, 95 = thunderstorm …).
  final int weatherCode;
  final int humidityPercent;
  final double windKph;
  final int rainChancePercent;
  final bool isDay;
  final DateTime fetchedAt;

  int get temperatureRound => temperatureC.round();
  int get feelsLikeRound => feelsLikeC.round();
  int get windRound => windKph.round();

  @override
  List<Object?> get props => [
        placeName,
        temperatureC,
        feelsLikeC,
        weatherCode,
        humidityPercent,
        windKph,
        rainChancePercent,
        isDay,
        fetchedAt,
      ];
}
