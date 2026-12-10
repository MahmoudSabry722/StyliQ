import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/ai_exception.dart';
import '../../ai/data/ai_service.dart';
import '../../ai/data/recommend_payload.dart';
import '../../ai/models/outfit_suggestion.dart';
import '../../profile/models/style_profile.dart';
import '../../wardrobe/models/clothing_item.dart';
import '../../weather/data/weather_snapshot.dart';

enum StylistStatus { idle, loading, ready, error }

/// A suggestion resolved against the user's real wardrobe items.
class StylistOutfit extends Equatable {
  const StylistOutfit({required this.suggestion, required this.items});

  final OutfitSuggestion suggestion;

  /// Same order as [OutfitSuggestion.itemIds].
  final List<ClothingItem> items;

  /// Stable key to recognise an outfit (e.g. "already saved").
  String get key => ([...suggestion.itemIds]..sort()).join('-');

  @override
  List<Object?> get props => [
    suggestion.itemIds,
    suggestion.explanation,
    items,
  ];
}

class StylistState extends Equatable {
  const StylistState({
    this.status = StylistStatus.idle,
    this.outfits = const [],
    this.error,
    this.occasion = '',
    this.geminiUsed = false,
    this.fallbackReason,
  });

  final StylistStatus status;
  final List<StylistOutfit> outfits;
  final AiException? error;

  /// Occasion the current [outfits] were generated for.
  final String occasion;

  /// False when the backend fell back to its rule-based generator.
  final bool geminiUsed;
  final String? fallbackReason;

  StylistState copyWith({
    StylistStatus? status,
    List<StylistOutfit>? outfits,
    AiException? error,
    bool clearError = false,
    String? occasion,
    bool? geminiUsed,
    String? fallbackReason,
  }) {
    return StylistState(
      status: status ?? this.status,
      outfits: outfits ?? this.outfits,
      error: clearError ? null : (error ?? this.error),
      occasion: occasion ?? this.occasion,
      geminiUsed: geminiUsed ?? this.geminiUsed,
      fallbackReason: fallbackReason ?? this.fallbackReason,
    );
  }

  @override
  List<Object?> get props => [
    status,
    outfits,
    error,
    occasion,
    geminiUsed,
    fallbackReason,
  ];
}

/// Owns the "AI Stylist" flow: asks the AI service for outfits and keeps the
/// result. Weather comes from the app-wide `WeatherCubit` and is passed in.
class StylistCubit extends Cubit<StylistState> {
  StylistCubit({required this._ai, StylistState? initialState})
    : super(initialState ?? const StylistState());

  final AiService _ai;

  /// Asks the AI backend for outfits built from [wardrobe].
  ///
  /// [weather] is optional: without it the outfits are styled without
  /// considering the temperature.
  Future<void> generate({
    required List<ClothingItem> wardrobe,
    required StyleProfile style,
    required bool isArabic,
    WeatherSnapshot? weather,
    int count = 3,
  }) async {
    if (state.status == StylistStatus.loading) return;
    emit(state.copyWith(status: StylistStatus.loading, clearError: true));

    try {
      // Fail fast, without a network call, when no outfit is possible.
      if (!RecommendPayload.hasOutfitBase(wardrobe)) {
        throw const AiException(AiErrorKind.wardrobeIncomplete);
      }

      final request = RecommendPayload.build(
        wardrobe: wardrobe,
        style: style,
        isArabic: isArabic,
        weather: weather,
        count: count,
      );
      final result = await _ai.recommend(request);

      final byId = {
        for (final item in wardrobe)
          if (item.id != null) item.id!: item,
      };
      final outfits = <StylistOutfit>[];
      for (final s in result.outfits) {
        final items = [
          for (final id in s.itemIds)
            if (byId[id] != null) byId[id]!,
        ];
        // Skip anything that no longer matches the wardrobe.
        if (items.isNotEmpty && items.length == s.itemIds.length) {
          outfits.add(StylistOutfit(suggestion: s, items: items));
        }
      }
      if (outfits.isEmpty) {
        throw const AiException(
          AiErrorKind.unknown,
          'no outfit matched the wardrobe',
        );
      }
      if (isClosed) return;
      emit(
        StylistState(
          status: StylistStatus.ready,
          outfits: outfits,
          occasion: style.selectedOccasion,
          geminiUsed: result.geminiUsed,
          fallbackReason: result.fallbackReason,
        ),
      );
    } on AiException catch (e) {
      if (!isClosed) {
        emit(state.copyWith(status: StylistStatus.error, error: e));
      }
    } catch (e) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: StylistStatus.error,
            error: AiException(AiErrorKind.unknown, '$e'),
          ),
        );
      }
    }
  }

  /// Back to the initial screen state.
  void reset() => emit(const StylistState());
}
