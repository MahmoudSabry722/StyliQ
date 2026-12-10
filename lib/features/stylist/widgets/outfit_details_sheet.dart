import 'package:flutter/material.dart';
import 'package:styliq/core/locale/app_strings.dart';
import 'package:styliq/core/theme/app_text_styles.dart';
import 'package:styliq/core/theme/styliq_colors.dart';
import 'package:styliq/core/widgets/styliq_image.dart';
import 'package:styliq/features/ai/data/occasions.dart';
import 'package:styliq/features/stylist/cubit/stylist_cubit.dart';
import 'package:styliq/features/stylist/data/slot_labels.dart';

/// Opens the outfit details bottom sheet (score breakdown + pieces).
void showOutfitDetails(
  BuildContext context,
  StylistOutfit outfit,
  String occasionKey,
) {
  final c = StyliQColors.of(context);
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: c.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (_) =>
        OutfitDetailsSheet(outfit: outfit, occasionKey: occasionKey),
  );
}

class OutfitDetailsSheet extends StatelessWidget {
  const OutfitDetailsSheet({
    super.key,
    required this.outfit,
    required this.occasionKey,
  });

  final StylistOutfit outfit;
  final String occasionKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    final s = outfit.suggestion.score;

    Widget bar(String label, int value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: l10n.style(
                AppTextStyles.body.copyWith(
                  fontSize: 12,
                  color: c.textSecondary,
                ),
              ),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: value / 100,
                minHeight: 6,
                backgroundColor: c.border,
                valueColor: AlwaysStoppedAnimation(c.accentStrong),
              ),
            ),
          ),
          SizedBox(
            width: 44,
            child: Text(
              '$value%',
              textAlign: TextAlign.end,
              style: AppTextStyles.label.copyWith(
                fontSize: 12,
                color: c.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: c.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              Occasions.label(occasionKey, isArabic: l10n.isArabic),
              style: l10n.style(
                AppTextStyles.headlineSerif.copyWith(color: c.textPrimary),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              outfit.suggestion.fromGemini
                  ? l10n.tr(
                      'Styled by AI, checked against your wardrobe',
                      'تنسيق بالذكاء الاصطناعي، تم التحقق منه مع خزانتك',
                    )
                  : l10n.tr('Built with style rules', 'بُني بقواعد التنسيق'),
              style: l10n.style(
                AppTextStyles.label.copyWith(
                  fontSize: 11,
                  color: c.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              outfit.suggestion.explanation,
              style: l10n.style(
                AppTextStyles.body.copyWith(color: c.textSecondary),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.tr('MATCH SCORE', 'درجة التوافق'),
              style: l10n.caps.copyWith(fontSize: 9, color: c.accentStrong),
            ),
            bar(l10n.tr('Overall', 'الإجمالي'), s.total),
            bar(l10n.tr('Colors', 'الألوان'), s.color),
            bar(l10n.tr('Occasion', 'المناسبة'), s.occasion),
            bar(l10n.tr('Weather', 'الطقس'), s.weather),
            bar(l10n.tr('Style', 'الأسلوب'), s.style),
            const SizedBox(height: 14),
            Text(
              l10n.tr('PIECES', 'القطع'),
              style: l10n.caps.copyWith(fontSize: 9, color: c.accentStrong),
            ),
            const SizedBox(height: 8),
            for (final item in outfit.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 52,
                        height: 52,
                        child: StyliQImage(path: item.imagePath),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.displayName(isArabic: l10n.isArabic),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: l10n.style(
                              AppTextStyles.bodyStrong.copyWith(
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            '${slotLabel(l10n, item.categorySlug)} • ${item.displayColor(isArabic: l10n.isArabic)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: l10n.style(
                              AppTextStyles.body.copyWith(
                                fontSize: 11,
                                color: c.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
