import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/storage/local_image_storage.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/styliq_colors.dart';
import '../../../core/widgets/styliq_image.dart';
import '../../../core/widgets/styliq_widgets.dart';
import '../cubit/profile_cubit.dart';
import '../style_vocabulary.dart';

/// My Style Profile — Figma node 2-5555 (long scroll frame).
/// Interactive mock preferences with EN / AR localization.
class MyStyleProfileScreen extends StatefulWidget {
  const MyStyleProfileScreen({super.key});

  @override
  State<MyStyleProfileScreen> createState() => _MyStyleProfileScreenState();
}

class _MyStyleProfileScreenState extends State<MyStyleProfileScreen> {
  final Set<String> _fallbackStyles = StyleVocabulary.defaults.toSet();
  final Set<String> _fallbackFits = {
    'Relaxed Tailored',
    'Oversized Knitwear',
    'High-Waisted Structured',
  };

  Future<void> _uploadInspirationPhoto(AppL10n l10n) async {
    try {
      final bytes =
          await LocalImageStorage.instance.pickImageBytes(ImageSource.gallery);
      if (bytes == null || !mounted) return;
      final cubit = maybeReadCubit<ProfileCubit>(context);
      if (cubit != null) {
        await cubit.addMoodboardImageBytes(bytes);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.tr(
            'Inspiration photo saved to your atelier.',
            'تم حفظ صورة الإلهام في ملفك.',
          )),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.tr(
            'Could not import photo: $e',
            'تعذر استيراد الصورة: $e',
          )),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    final profileCubit = maybeWatchCubit<ProfileCubit>(context);
    final styleProfile = profileCubit?.state.styleProfile;
    final styles = styleProfile == null
        ? _fallbackStyles
        : StyleVocabulary.normalizeToSet(styleProfile.preferredStyles);
    final fits   = styleProfile?.preferredFits.toSet() ?? _fallbackFits;
    final customMoodboard = styleProfile?.moodboardImagePaths ?? const <String>[];
    final moodboardAssets = <String>[
      ...customMoodboard.reversed,
      'assets/images/wardrobe_coat.jpg',
      'assets/images/wardrobe_blouse.jpg',
      'assets/images/wardrobe_pants.jpg',
      'assets/images/wardrobe_bag.jpg',
    ].take(4).toList(growable: false);
    final styleItems = [
      for (final style in StyleVocabulary.canonical)
        (style, StyleVocabulary.label(l10n, style)),
    ];
    final fitItems = [
      ('Relaxed Tailored', l10n.tr('Relaxed Tailored', 'مفصل مريح')),
      ('Oversized Knitwear', l10n.tr('Oversized Knitwear', 'تريكو واسع')),
      ('High-Waisted Structured',
          l10n.tr('High-Waisted Structured', 'خصر عالٍ محدد')),
      ('Skinny / Tight', l10n.tr('Skinny / Tight', 'ضيق')),
    ];

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).maybePop(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.card,
                      border: Border.all(color: c.border),
                    ),
                    child: Icon(Icons.arrow_back,
                        size: 18, color: c.textPrimary),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.tr('Style Profile', 'ملف الأناقة'),
                    overflow: TextOverflow.ellipsis,
                    style: l10n.style(AppTextStyles.headlineSerif
                        .copyWith(fontSize: 21, color: c.textPrimary)),
                  ),
                ),
                const SizedBox(width: 8),
                const LanguageToggle(),
                const SizedBox(width: 8),
                const AvatarButton(radius: 17),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(Icons.auto_awesome, size: 13, color: c.accentStrong),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    l10n.tr('ATELIER PERSONALIZATION', 'تخصيص الأتيليه'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: l10n.caps.copyWith(color: c.accentStrong),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.tr(
                'Fine-tune your personal aesthetic AI engine for precision outfit curation and bespoke seasonal capsules.',
                'اضبط محرك الذكاء الجمالي بدقة لتنسيق إطلالات متقنة وكبسولات موسمية مخصصة لك.',
              ),
              style: l10n.style(AppTextStyles.body.copyWith(
                  fontSize: 13, color: c.textSecondary, height: 1.45)),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.tr('Preferred Styles', 'الأنماط المفضلة'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: l10n.style(AppTextStyles.bodyStrong
                        .copyWith(fontSize: 15, color: c.textPrimary)),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: c.chipBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    l10n.tr(
                        '${styles.length} Selected',
                        'تم اختيار ${styles.length}'),
                    style: l10n.style(AppTextStyles.label
                        .copyWith(fontSize: 10, color: c.chipText)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (key, label) in styleItems)
                  GestureDetector(
                    onTap: () {
                      final next = Set<String>.of(styles);
                      next.contains(key) ? next.remove(key) : next.add(key);
                      if (profileCubit != null) {
                        profileCubit.saveStyleProfile(
                          profileCubit.state.styleProfile.copyWith(
                            preferredStyles: StyleVocabulary.normalize(next),
                          ),
                        );
                      } else {
                        setState(() {
                          _fallbackStyles
                            ..clear()
                            ..addAll(next);
                        });
                      }
                    },
                    child: _StylePill(label, selected: styles.contains(key)),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.tr('Preferred Color Palette', 'لوحة الألوان المفضلة'),
                    overflow: TextOverflow.ellipsis,
                    style: l10n.style(AppTextStyles.bodyStrong
                        .copyWith(fontSize: 15, color: c.textPrimary)),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.tr('Recommended base', 'الأساس الموصى به'),
                  style: l10n.style(AppTextStyles.label
                      .copyWith(fontSize: 10.5, color: c.textSecondary)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _ColorTile(
                    name: l10n.tr('Camel Tan', 'جملي دافئ'),
                    sub: l10n.tr('Warm neutral', 'محايد دافئ'),
                    color: const Color(0xFFC9A876),
                    picked: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ColorTile(
                    name: l10n.tr('Cream / Ivory', 'كريمي / عاجي'),
                    sub: l10n.tr('Soft tone', 'درجة ناعمة'),
                    color: const Color(0xFFF3EDE2),
                    picked: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ColorTile(
                    name: l10n.tr('Charcoal', 'فحمي'),
                    sub: l10n.tr('Deep anchor', 'لون أساسي'),
                    color: const Color(0xFF3A3A3A),
                    picked: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _ColorTile(
                    name: l10n.tr('Deep Navy', 'كحلي داكن'),
                    sub: l10n.tr('Midnight', 'داكن أنيق'),
                    color: const Color(0xFF232A3A),
                    picked: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ColorTile(
                    name: l10n.tr('Warm Olive', 'زيتي دافئ'),
                    sub: l10n.tr('Earth undertone', 'ترابي'),
                    color: const Color(0xFF6B6248),
                    picked: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ColorTile(
                    name: l10n.tr('Burgundy', 'عنابي'),
                    sub: l10n.tr('Rich berry', 'توتي غني'),
                    color: const Color(0xFF7A3040),
                    picked: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Flexible(
                  child: Text(
                    l10n.tr('Avoided Colors', 'ألوان مستبعدة'),
                    overflow: TextOverflow.ellipsis,
                    style: l10n.style(AppTextStyles.bodyStrong
                        .copyWith(fontSize: 15, color: c.textPrimary)),
                  ),
                ),
                const SizedBox(width: 5),
                Icon(Icons.block, size: 14, color: c.error),
                const SizedBox(width: 8),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      l10n.tr('Excluded by AI', 'مستبعد بالذكاء'),
                      overflow: TextOverflow.ellipsis,
                      style: l10n.style(AppTextStyles.label
                          .copyWith(fontSize: 10.5, color: c.textSecondary)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _ColorTile(
                    name: l10n.tr('Neon Orange', 'برتقالي نيون'),
                    color: const Color(0xFFE86A2A),
                    avoided: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ColorTile(
                    name: l10n.tr('Electric Lime', 'ليموني ساطع'),
                    color: const Color(0xFFB8D43A),
                    avoided: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ColorTile(
                    name: l10n.tr('Fuchsia Pink', 'فوشيا ساطع'),
                    color: const Color(0xFFD43A8C),
                    avoided: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              l10n.tr('Preferred Fits & Silhouettes', 'القصّات والمقاسات المفضلة'),
              style: l10n.style(AppTextStyles.bodyStrong
                  .copyWith(fontSize: 15, color: c.textPrimary)),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (key, label) in fitItems)
                  GestureDetector(
                    onTap: () {
                      if (profileCubit != null) {
                        profileCubit.togglePreferredFit(key);
                      } else {
                        setState(() {
                          _fallbackFits.contains(key)
                              ? _fallbackFits.remove(key)
                              : _fallbackFits.add(key);
                        });
                      }
                    },
                    child: _StylePill(label, selected: fits.contains(key)),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              l10n.tr('Favorite Clothing Categories', 'فئات الملابس المفضلة'),
              style: l10n.style(AppTextStyles.bodyStrong
                  .copyWith(fontSize: 15, color: c.textPrimary)),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _CategoryChip(Icons.checkroom,
                    l10n.tr('Trench Coats & Blazers', 'معاطف ترينش وبليزرات')),
                _CategoryChip(
                    Icons.dry_cleaning, l10n.tr('Silk Blouses', 'بلوزات حرير')),
                _CategoryChip(Icons.view_agenda_outlined,
                    l10n.tr('Pleated Trousers', 'بناطيل بكسرات')),
                _CategoryChip(Icons.directions_walk,
                    l10n.tr('Minimal Footwear', 'أحذية بسيطة')),
                _CategoryChip(Icons.shopping_bag_outlined,
                    l10n.tr('Leather Tote Bags', 'حقائب جلدية')),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.tr('Style Inspiration Moodboard',
                        'لوحة الإلهام الأسلوبي'),
                    overflow: TextOverflow.ellipsis,
                    style: l10n.style(AppTextStyles.headlineSerif
                        .copyWith(fontSize: 19, color: c.textPrimary)),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.tr('Active Anchor', 'المرجع النشط'),
                  style: l10n.style(AppTextStyles.label
                      .copyWith(fontSize: 10.5, color: c.textSecondary)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: (MediaQuery.sizeOf(context).width * 0.78)
                    .clamp(220.0, 320.0),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Column(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Expanded(
                                  child: StyliQImage(
                                      path: moodboardAssets[0],
                                      fit: BoxFit.cover)),
                              Expanded(
                                  child: StyliQImage(
                                      path: moodboardAssets[1],
                                      fit: BoxFit.cover)),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Row(
                            children: [
                              Expanded(
                                  child: StyliQImage(
                                      path: moodboardAssets[2],
                                      fit: BoxFit.cover)),
                              Expanded(
                                  child: StyliQImage(
                                      path: moodboardAssets[3],
                                      fit: BoxFit.cover)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.62),
                          ],
                        ),
                      ),
                    ),
                    Align(
                      alignment: AlignmentDirectional.topStart,
                      child: Container(
                        margin: const EdgeInsets.all(12),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: c.accentStrong,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.circle, size: 6, color: c.onAccent),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                l10n.tr('MOODBOARD REFERENCE',
                                    'مرجع لوحة الإلهام'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: l10n.caps.copyWith(
                                    fontSize: 9, color: c.onAccent),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Align(
                      alignment: AlignmentDirectional.bottomStart,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.tr(
                                  'Current Mood: Warm Minimalist FW25 Curation',
                                  'المزاج الحالي: بساطة دافئة خريف وشتاء ٢٥'),
                              style: l10n.style(AppTextStyles.headlineSerif
                                  .copyWith(fontSize: 16, color: c.white)),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              l10n.tr(
                                  'Bespoke wool textures, refined neutrals, tailored drape...',
                                  'خامات صوف فاخرة، درجات محايدة راقية، وقصّات منسدلة...'),
                              style: l10n.style(AppTextStyles.body.copyWith(
                                  fontSize: 11,
                                  color: c.white.withValues(alpha: 0.78))),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.auto_awesome, size: 13, color: c.accentStrong),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    l10n.tr(
                      '${14 + customMoodboard.length} visual references',
                      '${14 + customMoodboard.length} مرجعاً بصرياً',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: l10n.style(AppTextStyles.label
                        .copyWith(fontSize: 11, color: c.textSecondary)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: GestureDetector(
                      onTap: () => _uploadInspirationPhoto(l10n),
                      child: Text(
                        l10n.tr('+ Upload New Inspiration Photo',
                            '+ رفع صورة إلهام جديدة'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: l10n.style(AppTextStyles.label
                            .copyWith(fontSize: 11.5, color: c.accentStrong)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _StylePill extends StatelessWidget {
  const _StylePill(this.label, {this.selected = false});
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: selected ? c.accentStrong : c.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (selected) ...[
            Icon(Icons.check, size: 13, color: c.onAccent),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: l10n.style(AppTextStyles.label.copyWith(
                fontSize: 12,
                color: selected ? c.onAccent : c.textPrimary,
              )),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorTile extends StatelessWidget {
  const _ColorTile({
    required this.name,
    this.sub,
    required this.color,
    this.picked = false,
    this.avoided = false,
  });
  final String name;
  final String? sub;
  final Color color;
  final bool picked;
  final bool avoided;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    final iconColor = avoided
        ? c.white
        : (color.computeLuminance() > 0.65 ? Colors.black87 : Colors.white);
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              border: Border.all(color: c.border),
            ),
            child: Icon(
              picked ? Icons.check : Icons.close,
              size: 12,
              color: iconColor,
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: l10n.style(AppTextStyles.label
                      .copyWith(fontSize: 10.5, color: c.textPrimary)),
                  overflow: TextOverflow.ellipsis,
                ),
                if (sub != null)
                  Text(
                    sub!,
                    style: l10n.style(AppTextStyles.body
                        .copyWith(fontSize: 8.5, color: c.textSecondary)),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: c.accentStrong),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: l10n.style(AppTextStyles.label
                  .copyWith(fontSize: 11.5, color: c.textPrimary)),
            ),
          ),
        ],
      ),
    );
  }
}
