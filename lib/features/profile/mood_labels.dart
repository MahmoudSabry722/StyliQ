import '../../core/locale/app_strings.dart';

/// The moods the stylist flow records with the style profile.
const List<String> kStyleMoods = [
  'Confident',
  'Cozy',
  'Playful',
  'Focused',
  'Romantic',
  'Bold',
];

String moodLabel(AppL10n l10n, String mood) {
  switch (mood) {
    case 'Confident':
      return l10n.tr('Confident', 'واثق');
    case 'Cozy':
      return l10n.tr('Cozy', 'دافئ');
    case 'Playful':
      return l10n.tr('Playful', 'مرح');
    case 'Focused':
      return l10n.tr('Focused', 'مركّز');
    case 'Romantic':
      return l10n.tr('Romantic', 'رومانسي');
    case 'Bold':
      return l10n.tr('Bold', 'جسور');
    default:
      return mood;
  }
}
