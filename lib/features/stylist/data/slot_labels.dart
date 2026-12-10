import 'package:styliq/core/locale/app_strings.dart';

/// Short English key stored with each outfit piece (`outfit_items.slot_label`).
String slotKey(String categorySlug) => switch (categorySlug.toLowerCase()) {
  'outerwear' => 'OUTER',
  'tops' => 'TOP',
  'bottoms' => 'BOTTOM',
  'dresses' => 'DRESS',
  'shoes' => 'SHOES',
  'bags' => 'BAG',
  _ => 'ACCESSORY',
};

/// Localized label for a piece's role in the outfit.
String slotLabel(AppL10n l10n, String categorySlug) =>
    switch (categorySlug.toLowerCase()) {
      'outerwear' => l10n.tr('OUTER', 'الطبقة الخارجية'),
      'tops' => l10n.tr('TOP', 'القطعة العلوية'),
      'bottoms' => l10n.tr('BOTTOM', 'القطعة السفلية'),
      'dresses' => l10n.tr('DRESS', 'فستان'),
      'shoes' => l10n.tr('SHOES', 'الحذاء'),
      'bags' => l10n.tr('BAG', 'الحقيبة'),
      _ => l10n.tr('ACCESSORY', 'إكسسوار'),
    };
