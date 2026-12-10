/// The 11 occasions of the "Choose Occasion" screen. The English string is the
/// key stored in `StyleProfile.selectedOccasion` AND the value the AI backend
/// accepts, so the two sides never drift.
class Occasions {
  const Occasions._();

  static const String fallback = 'Casual Outing';

  /// key -> (English label, Arabic label)
  static const Map<String, (String, String)> labels = {
    'Work & Executive': ('Work & Executive', 'العمل والاجتماعات'),
    'University & Campus': ('University & Campus', 'الجامعة والحرم الجامعي'),
    'Job Interview': ('Job Interview', 'مقابلة عمل'),
    'Casual Outing': ('Casual Outing', 'خروجة كاجوال'),
    'Romantic Date': ('Romantic Date', 'موعد مسائي'),
    'Party & Soirée': ('Party & Soirée', 'حفل وسهرة'),
    'Travel & Transit': ('Travel & Transit', 'السفر والتنقل'),
    'Athletic & Club': ('Athletic & Club', 'النادي والرياضة'),
    'Special Cultural Event': ('Special Cultural Event', 'فعالية ثقافية خاصة'),
    'Black Tie Gala': ('Black Tie Gala', 'حفل رسمي فاخر'),
    'Intimate Soirée': ('Intimate Soirée', 'أمسية خاصة'),
  };

  static bool isSupported(String key) => labels.containsKey(key);

  /// Unknown or legacy values (e.g. "Casual Elegance") map to [fallback].
  static String normalize(String raw) => isSupported(raw) ? raw : fallback;

  static String label(String key, {required bool isArabic}) {
    final pair = labels[normalize(key)]!;
    return isArabic ? pair.$2 : pair.$1;
  }
}
