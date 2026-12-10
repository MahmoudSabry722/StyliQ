import 'package:flutter/material.dart';

/// Typographic scale for StyliQ.
///
/// Colors are intentionally omitted from the base styles so they inherit
/// from the active [ThemeData.textTheme] / [StyliQColors] instead of falling
/// back to a static light-mode color.
class AppTextStyles {
  AppTextStyles._();

  static const String serif = 'PlayfairDisplay';
  static const String sans = 'Manrope';
  static const String arabic = 'Cairo';

  /// Arabic glyphs fall back to Cairo on every style.
  static const List<String> fallback = [arabic];

  static const TextStyle displayLarge = TextStyle(
    fontFamily: serif,
    fontWeight: FontWeight.w600,
    fontSize: 34,
    height: 1.15,
    fontFamilyFallback: fallback,
  );
  static const TextStyle displayMedium = TextStyle(
    fontFamily: serif,
    fontWeight: FontWeight.w600,
    fontSize: 28,
    height: 1.2,
    fontFamilyFallback: fallback,
  );
  static const TextStyle headlineSerif = TextStyle(
    fontFamily: serif,
    fontWeight: FontWeight.w600,
    fontSize: 22,
    height: 1.25,
    fontFamilyFallback: fallback,
  );
  static const TextStyle wordmark = TextStyle(
    fontFamily: serif,
    fontWeight: FontWeight.w700,
    fontSize: 20,
    letterSpacing: 3.5,
    fontFamilyFallback: fallback,
  );
  static const TextStyle body = TextStyle(
    fontFamily: sans,
    fontWeight: FontWeight.w400,
    fontSize: 14,
    height: 1.5,
    fontFamilyFallback: fallback,
  );
  static const TextStyle bodyStrong = TextStyle(
    fontFamily: sans,
    fontWeight: FontWeight.w600,
    fontSize: 14,
    height: 1.4,
    fontFamilyFallback: fallback,
  );
  static const TextStyle label = TextStyle(
    fontFamily: sans,
    fontWeight: FontWeight.w600,
    fontSize: 13,
    fontFamilyFallback: fallback,
  );
  static const TextStyle caps = TextStyle(
    fontFamily: sans,
    fontWeight: FontWeight.w700,
    fontSize: 11,
    letterSpacing: 1.6,
    fontFamilyFallback: fallback,
  );
  static const TextStyle button = TextStyle(
    fontFamily: sans,
    fontWeight: FontWeight.w600,
    fontSize: 15,
    letterSpacing: 0.2,
    fontFamilyFallback: fallback,
  );
  static const TextStyle link = TextStyle(
    fontFamily: sans,
    fontWeight: FontWeight.w700,
    fontSize: 14,
    decoration: TextDecoration.underline,
    fontFamilyFallback: fallback,
  );
}
