import 'dart:convert';

import 'package:equatable/equatable.dart';

/// Persisted style preferences and fashion DNA stored in `style_profile`.
class StyleProfile extends Equatable {
  const StyleProfile({
    this.id = 1,
    this.userId = 1,
    this.preferredStyles = const ['Casual', 'Minimal', 'Classic', 'Elegant'],
    this.preferredFits = const [
      'Relaxed Tailored',
      'Oversized Knitwear',
      'High-Waisted Structured',
    ],
    this.preferredColors = const [
      'Camel Tan',
      'Cream / Ivory',
      'Charcoal',
      'Deep Navy',
      'Warm Olive',
      'Burgundy',
    ],
    this.avoidedColors = const [
      'Neon Orange',
      'Electric Lime',
      'Fuchsia Pink',
    ],
    this.favoriteCategories = const [
      'Trench Coats & Blazers',
      'Silk Blouses',
      'Pleated Trousers',
      'Minimal Footwear',
      'Leather Tote Bags',
    ],
    this.formalityLevel = 'Smart Casual',
    this.climateRigidity = 'Balanced',
    this.silhouetteVolume = 'Relaxed',
    this.mood = 'Confident',
    this.stylistDirectives = '',
    this.selectedOccasion = 'Work & Executive',
    this.atmosphericFilterEnabled = true,
    this.moodboardImagePaths = const [],
    this.styleOnboardingCompleted = false,
    this.updatedAt = '',
  });

  final int id;
  final int userId;
  final List<String> preferredStyles;
  final List<String> preferredFits;
  final List<String> preferredColors;
  final List<String> avoidedColors;
  final List<String> favoriteCategories;
  final String formalityLevel;
  final String climateRigidity;
  final String silhouetteVolume;

  /// How the user wants to feel today (Confident, Cozy, Playful, Focused,
  /// Romantic, Bold). Saved with the profile and read by the stylist flow.
  final String mood;
  final String stylistDirectives;
  final String selectedOccasion;
  final bool atmosphericFilterEnabled;
  final List<String> moodboardImagePaths;

  /// True once the user has been through the six-style onboarding.
  final bool styleOnboardingCompleted;
  final String updatedAt;

  StyleProfile copyWith({
    int? id,
    int? userId,
    List<String>? preferredStyles,
    List<String>? preferredFits,
    List<String>? preferredColors,
    List<String>? avoidedColors,
    List<String>? favoriteCategories,
    String? formalityLevel,
    String? climateRigidity,
    String? silhouetteVolume,
    String? mood,
    String? stylistDirectives,
    String? selectedOccasion,
    bool? atmosphericFilterEnabled,
    List<String>? moodboardImagePaths,
    bool? styleOnboardingCompleted,
    String? updatedAt,
  }) {
    return StyleProfile(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      preferredStyles: preferredStyles ?? this.preferredStyles,
      preferredFits: preferredFits ?? this.preferredFits,
      preferredColors: preferredColors ?? this.preferredColors,
      avoidedColors: avoidedColors ?? this.avoidedColors,
      favoriteCategories: favoriteCategories ?? this.favoriteCategories,
      formalityLevel: formalityLevel ?? this.formalityLevel,
      climateRigidity: climateRigidity ?? this.climateRigidity,
      silhouetteVolume: silhouetteVolume ?? this.silhouetteVolume,
      mood: mood ?? this.mood,
      stylistDirectives: stylistDirectives ?? this.stylistDirectives,
      selectedOccasion: selectedOccasion ?? this.selectedOccasion,
      atmosphericFilterEnabled:
          atmosphericFilterEnabled ?? this.atmosphericFilterEnabled,
      moodboardImagePaths: moodboardImagePaths ?? this.moodboardImagePaths,
      styleOnboardingCompleted:
          styleOnboardingCompleted ?? this.styleOnboardingCompleted,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'preferred_styles_json': jsonEncode(preferredStyles),
        'preferred_fits_json': jsonEncode(preferredFits),
        'preferred_colors_json': jsonEncode(preferredColors),
        'avoided_colors_json': jsonEncode(avoidedColors),
        'favorite_categories_json': jsonEncode(favoriteCategories),
        'formality_level': formalityLevel,
        'climate_rigidity': climateRigidity,
        'silhouette_volume': silhouetteVolume,
        'mood': mood,
        'stylist_directives': stylistDirectives,
        'selected_occasion': selectedOccasion,
        'atmospheric_filter_enabled': atmosphericFilterEnabled ? 1 : 0,
        'moodboard_image_paths_json': jsonEncode(moodboardImagePaths),
        'style_onboarding_completed': styleOnboardingCompleted ? 1 : 0,
        'updated_at': updatedAt,
      };

  factory StyleProfile.fromMap(Map<String, Object?> map) {
    return StyleProfile(
      id: (map['id'] as int?) ?? 1,
      userId: (map['user_id'] as int?) ?? 1,
      preferredStyles: _decodeStringList(map['preferred_styles_json']),
      preferredFits: _decodeStringList(map['preferred_fits_json']),
      preferredColors: _decodeStringList(map['preferred_colors_json']),
      avoidedColors: _decodeStringList(map['avoided_colors_json']),
      favoriteCategories: _decodeStringList(map['favorite_categories_json']),
      formalityLevel: (map['formality_level'] as String?) ?? 'Smart Casual',
      climateRigidity: (map['climate_rigidity'] as String?) ?? 'Balanced',
      silhouetteVolume: (map['silhouette_volume'] as String?) ?? 'Relaxed',
      mood: (map['mood'] as String?) ?? 'Confident',
      stylistDirectives: (map['stylist_directives'] as String?) ?? '',
      selectedOccasion:
          (map['selected_occasion'] as String?) ?? 'Work & Executive',
      atmosphericFilterEnabled:
          ((map['atmospheric_filter_enabled'] as int?) ?? 1) == 1,
      moodboardImagePaths: _decodeStringList(map['moodboard_image_paths_json']),
      styleOnboardingCompleted:
          ((map['style_onboarding_completed'] as int?) ?? 0) == 1,
      updatedAt: (map['updated_at'] as String?) ?? '',
    );
  }

  static List<String> _decodeStringList(Object? raw) {
    if (raw is! String || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<String>().toList(growable: false);
      }
    } catch (_) {}
    return const [];
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        preferredStyles,
        preferredFits,
        preferredColors,
        avoidedColors,
        favoriteCategories,
        formalityLevel,
        climateRigidity,
        silhouetteVolume,
        mood,
        stylistDirectives,
        selectedOccasion,
        atmosphericFilterEnabled,
        moodboardImagePaths,
        styleOnboardingCompleted,
        updatedAt,
      ];
}
