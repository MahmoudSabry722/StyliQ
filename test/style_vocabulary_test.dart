import 'package:flutter_test/flutter_test.dart';

import 'package:styliq/core/locale/app_strings.dart';
import 'package:styliq/features/profile/style_vocabulary.dart';

void main() {
  const en = AppL10n(false);
  const ar = AppL10n(true);

  test('onboarding offers exactly the canonical style vocabulary', () {
    expect(
      StyleVocabulary.onboardingStyles.map((style) => style.$1).toList(),
      StyleVocabulary.canonical,
    );
    expect(StyleVocabulary.canonical, <String>[
      'Casual',
      'Classic',
      'Formal',
      'Sporty',
      'Streetwear',
      'Smart Casual',
    ]);
  });

  test('every style has its own label in both languages', () {
    final english = <String>{
      for (final style in StyleVocabulary.canonical)
        StyleVocabulary.label(en, style),
    };
    final arabic = <String>{
      for (final style in StyleVocabulary.canonical)
        StyleVocabulary.label(ar, style),
    };
    expect(english.length, StyleVocabulary.canonical.length);
    expect(arabic.length, StyleVocabulary.canonical.length);
    expect(StyleVocabulary.label(ar, 'Smart Casual'), 'سمارت كاجوال');
  });

  test('keys older builds saved keep the choice they stood for', () {
    expect(
      StyleVocabulary.normalize(const ['Minimal Classic', 'Parisian Chic']),
      <String>['Classic'],
    );
    expect(StyleVocabulary.normalize(const ['Minimal']), <String>['Casual']);
    expect(
      StyleVocabulary.normalize(const ['Old Money / Quiet Luxury']),
      <String>['Classic'],
    );
    expect(
      StyleVocabulary.normalize(const ['Avant-Garde Editorial']),
      <String>['Streetwear'],
    );
    expect(
      StyleVocabulary.normalize(const ['Relaxed Casual', 'Elegant']),
      <String>['Casual', 'Classic'],
    );
  });

  test('canonical keys are de-duplicated and put in vocabulary order', () {
    expect(
      StyleVocabulary.normalize(const ['Streetwear', 'Formal', 'Classic']),
      <String>['Classic', 'Formal', 'Streetwear'],
    );
    expect(
      StyleVocabulary.normalize(const ['Classic', 'Minimal Classic']),
      <String>['Classic'],
    );
    expect(
      StyleVocabulary.normalizeToSet(const ['Minimal', 'Casual']),
      <String>{'Casual'},
    );
  });

  test('a key the app never used is kept instead of dropped', () {
    expect(
      StyleVocabulary.normalize(const ['Classic', 'Vintage Prep']),
      <String>['Classic', 'Vintage Prep'],
    );
    expect(StyleVocabulary.label(en, 'Vintage Prep'), 'Vintage Prep');
  });
}
