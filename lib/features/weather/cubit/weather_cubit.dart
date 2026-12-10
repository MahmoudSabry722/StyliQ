import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/weather_repository.dart';
import '../data/weather_snapshot.dart';

enum WeatherStatus { idle, loading, ready, unavailable }

class WeatherState extends Equatable {
  const WeatherState({
    this.status = WeatherStatus.idle,
    this.snapshot,
    this.city = '',
  });

  final WeatherStatus status;
  final WeatherSnapshot? snapshot;

  /// City the current state belongs to, so a profile change can be detected.
  final String city;

  bool get hasData => snapshot != null;

  WeatherState copyWith({
    WeatherStatus? status,
    WeatherSnapshot? snapshot,
    bool clearSnapshot = false,
    String? city,
  }) {
    return WeatherState(
      status: status ?? this.status,
      snapshot: clearSnapshot ? null : (snapshot ?? this.snapshot),
      city: city ?? this.city,
    );
  }

  @override
  List<Object?> get props => [status, snapshot, city];
}

/// Holds one live weather reading for the signed-in user's city.
class WeatherCubit extends Cubit<WeatherState> {
  WeatherCubit(this._repository) : super(const WeatherState());

  static const String defaultCity = 'Cairo, Egypt';

  final WeatherRepository _repository;

  Future<void> load(String city, {bool force = false}) async {
    final place = city.trim();
    if (place.isEmpty) return;
    if (!force &&
        state.city == place &&
        (state.status == WeatherStatus.loading ||
            state.status == WeatherStatus.ready)) {
      return;
    }

    final cityChanged = state.city != place;
    emit(
      state.copyWith(
        status: WeatherStatus.loading,
        city: place,
        clearSnapshot: cityChanged,
      ),
    );
    try {
      final snapshot = await _repository.fetchForCity(place);
      if (isClosed) return;
      if (snapshot == null) {
        emit(
          state.copyWith(
            status: WeatherStatus.unavailable,
            clearSnapshot: cityChanged,
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          status: WeatherStatus.ready,
          snapshot: snapshot,
          city: place,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: WeatherStatus.unavailable,
          clearSnapshot: cityChanged,
        ),
      );
    }
  }

  Future<void> refresh() =>
      load(state.city.trim().isEmpty ? defaultCity : state.city, force: true);
}
