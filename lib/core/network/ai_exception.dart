/// Everything that can go wrong when talking to the AI service, reduced to
/// kinds the UI knows how to explain and recover from.
enum AiErrorKind {
  /// No route to the server (offline, wrong URL, server down).
  network,

  /// The server did not answer in time.
  timeout,

  /// The file is not a decodable photo (HTTP 400).
  invalidImage,

  /// The photo exceeds the upload limit (HTTP 413).
  tooLarge,

  /// Gemini looked at the photo and found no clothing item (HTTP 422).
  notAGarment,

  /// Gemini is down, rate limited, or out of quota (HTTP 502).
  aiUnavailable,

  /// The backend has no Gemini key configured (HTTP 503).
  notConfigured,

  /// Missing/wrong X-API-Key (HTTP 401).
  unauthorized,

  /// Not enough pieces for an outfit (a top + bottom, or a dress).
  wardrobeIncomplete,

  /// Any other 5xx.
  server,

  unknown,
}

class AiException implements Exception {
  const AiException(this.kind, [this.detail = '']);

  final AiErrorKind kind;

  /// Technical detail for logs; never shown to the user.
  final String detail;

  /// Whether pressing "Try again" can plausibly succeed.
  bool get isRetryable => switch (kind) {
    AiErrorKind.network ||
    AiErrorKind.timeout ||
    AiErrorKind.aiUnavailable ||
    AiErrorKind.server ||
    AiErrorKind.unknown => true,
    _ => false,
  };

  /// User-facing message in English or Arabic.
  String message({required bool isArabic}) {
    final (en, ar) = switch (kind) {
      AiErrorKind.network => (
        'Could not reach the styling server. Check your connection.',
        'تعذّر الاتصال بخادم التنسيق. تحقق من اتصالك بالإنترنت.',
      ),
      AiErrorKind.timeout => (
        'The server took too long to respond.',
        'استغرق الخادم وقتاً طويلاً في الرد.',
      ),
      AiErrorKind.invalidImage => (
        'This file is not a usable photo. Please pick another one.',
        'هذا الملف ليس صورة صالحة. اختر صورة أخرى.',
      ),
      AiErrorKind.tooLarge => (
        'This photo is too large. Please pick a smaller one.',
        'الصورة كبيرة جداً. اختر صورة أصغر.',
      ),
      AiErrorKind.notAGarment => (
        'We could not find a clothing item in this photo.',
        'لم نجد قطعة ملابس في هذه الصورة.',
      ),
      AiErrorKind.aiUnavailable => (
        'The AI service is busy right now. Please try again shortly.',
        'خدمة الذكاء الاصطناعي مشغولة حالياً. حاول مرة أخرى بعد قليل.',
      ),
      AiErrorKind.notConfigured => (
        'The AI service is not set up yet.',
        'خدمة الذكاء الاصطناعي غير مفعّلة بعد.',
      ),
      AiErrorKind.unauthorized => (
        'The app is not authorized to use the AI service.',
        'التطبيق غير مصرّح له باستخدام خدمة الذكاء الاصطناعي.',
      ),
      AiErrorKind.wardrobeIncomplete => (
        'Add at least one top and one bottom (or a dress) to get outfit ideas.',
        'أضف قطعة علوية وقطعة سفلية (أو فستاناً) على الأقل لتحصل على اقتراحات.',
      ),
      AiErrorKind.server || AiErrorKind.unknown => (
        'Something went wrong. Please try again.',
        'حدث خطأ ما. حاول مرة أخرى.',
      ),
    };
    return isArabic ? ar : en;
  }

  @override
  String toString() => 'AiException($kind${detail.isEmpty ? '' : ', $detail'})';
}
