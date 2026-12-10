import 'package:styliq/features/ai/data/occasions.dart';
import 'package:styliq/features/stylist/cubit/stylist_cubit.dart';
import 'package:styliq/features/stylist/data/slot_labels.dart';
import 'package:styliq/features/wardrobe/cubit/wardrobe_cubit.dart';
import 'package:styliq/features/wardrobe/models/outfit_model.dart';

/// Saves an AI-generated outfit into the user's lookbook (SQLite).
class OutfitSaver {
  const OutfitSaver._();

  /// Returns the saved [Outfit], or null if it could not be saved.
  static Future<Outfit?> save({
    required WardrobeCubit cubit,
    required StylistOutfit outfit,
    required String occasionKey,
  }) {
    final items = outfit.items;
    final first = items.first;
    String joined(bool ar) =>
        items.take(2).map((i) => i.displayName(isArabic: ar)).join(' + ');
    final season = items
        .map((i) => i.season)
        .firstWhere((s) => s != 'All-Season', orElse: () => 'All-Season');

    return cubit.createAndSaveOutfit(
      title: joined(false),
      titleAr: joined(true),
      subtitle: Occasions.label(occasionKey, isArabic: false),
      subtitleAr: Occasions.label(occasionKey, isArabic: true),
      occasion: occasionKey,
      season: season,
      styleTag: first.style.isEmpty ? 'Minimal Classic' : first.style,
      palette: [
        for (final i in items)
          if (i.colorName.isNotEmpty) i.colorName,
      ],
      matchPct: outfit.suggestion.score.total,
      coverImagePath: first.imagePath,
      isCoverAsset: first.isAssetImage,
      items: [
        for (var i = 0; i < items.length; i++)
          OutfitItemSlot(
            clothingItemId: items[i].id!,
            slotLabel: slotKey(items[i].categorySlug),
            sortOrder: i,
          ),
      ],
      notes: outfit.suggestion.explanation,
    );
  }
}
