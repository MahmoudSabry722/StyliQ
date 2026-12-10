import 'package:flutter/material.dart';

import '../../core/locale/app_strings.dart';

/// The single source of truth for the style keys saved in
/// `StyleProfile.preferredStyles`.
///
/// First-run onboarding, My Style Profile and Outfit Preferences all read and
/// write these keys, so a style picked in one screen is the same style in the
/// others.
class StyleVocabulary {
  StyleVocabulary._();

  /// The six house styles offered at first-run onboarding, with the icon each
  /// one is shown with there.
  static const List<(String, IconData)> onboardingStyles =
      <(String, IconData)>[
    ('Casual', Icons.local_cafe_outlined),
    ('Classic', Icons.checkroom_outlined),
    ('Formal', Icons.workspace_premium_outlined),
    ('Sporty', Icons.directions_run),
    ('Streetwear', Icons.skateboarding),
    ('Smart Casual', Icons.business_center_outlined),
  ];

  /// Every style key the app uses, in display order.
  static final List<String> canonical = List<String>.unmodifiable(
    onboardingStyles.map((style) => style.$1),
  );

  /// Selection shown when the user has not picked any style yet.
  static const List<String> defaults = <String>['Casual', 'Classic'];

  /// Keys older builds saved, mapped to the canonical key that means the same
  /// thing, so a saved profile still shows the user's choice.
  static const Map<String, String> legacyAliases = <String, String>{
    'Minimal': 'Casual',
    'Relaxed Casual': 'Casual',
    'Minimal Classic': 'Classic',
    'Parisian Chic': 'Classic',
    'Old Money / Quiet Luxury': 'Classic',
    'Warm Tailoring': 'Classic',
    'Elegant': 'Classic',
    'Avant-Garde': 'Streetwear',
    'Avant-Garde Editorial': 'Streetwear',
  };

  /// Canonical key for [key], or null when the app has never used it.
  static String? canonicalKey(String key) =>
      canonical.contains(key) ? key : legacyAliases[key];

  /// [keys] mapped to canonical keys, de-duplicated, in [canonical] order.
  /// Values the app does not know are kept at the end instead of dropped.
  static List<String> normalize(Iterable<String> keys) {
    final wanted = <String>{
      for (final key in keys) canonicalKey(key) ?? key,
    };
    return <String>[
      for (final key in canonical)
        if (wanted.remove(key)) key,
      ...wanted,
    ];
  }

  /// [normalize] as a set, for chip selection.
  static Set<String> normalizeToSet(Iterable<String> keys) =>
      normalize(keys).toSet();

  /// Localized label for [key], including keys older builds saved.
  static String label(AppL10n l10n, String key) =>
      switch (canonicalKey(key)) {
        'Casual' => l10n.tr('Casual', 'كاجوال'),
        'Classic' => l10n.tr('Classic', 'كلاسيكي'),
        'Formal' => l10n.tr('Formal', 'رسمي'),
        'Sporty' => l10n.tr('Sporty', 'رياضي'),
        'Streetwear' => l10n.tr('Streetwear', 'ستريت وير'),
        'Smart Casual' => l10n.tr('Smart Casual', 'سمارت كاجوال'),
        _ => key,
      };
}
