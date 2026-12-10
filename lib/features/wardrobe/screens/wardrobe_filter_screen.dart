import 'package:flutter/material.dart';
import 'package:styliq/core/locale/app_strings.dart';
import 'package:styliq/core/theme/app_text_styles.dart';
import 'package:styliq/core/theme/styliq_colors.dart';
import 'package:styliq/core/widgets/styliq_widgets.dart';
import 'package:styliq/features/wardrobe/cubit/wardrobe_cubit.dart';

class WardrobeFilterScreen extends StatefulWidget {
  const WardrobeFilterScreen({super.key});

  @override
  State<WardrobeFilterScreen> createState() => _WardrobeFilterScreenState();
}

class _WardrobeFilterScreenState extends State<WardrobeFilterScreen> {
  static const _defaults = [
    'Outerwear',
    'Camel Tan',
    'Autumn / Winter',
    'Charcoal',
  ];
  List<String> _params = List.of(_defaults);
  String _category = 'Outerwear';
  Set<String> _colors = {'Camel Tan', 'Charcoal'};
  String _season = 'autumn';
  Set<String> _fabrics = {'Virgin Wool'};
  String _archetype = 'Quiet Luxury';
  String _sort = 'Newest Archived';

  @override
  void initState() {
    super.initState();
    final criteria = maybeReadCubit<WardrobeCubit>(context)?.state.filterCriteria;
    if (criteria != null) {
      _category = criteria.categorySlug == 'all'
          ? 'All'
          : criteria.categorySlug[0].toUpperCase() +
              criteria.categorySlug.substring(1);
      if (criteria.colors.isNotEmpty) {
        _colors = Set.of(criteria.colors);
      }
      if (criteria.season.isNotEmpty) {
        _season = criteria.season;
      }
      if (criteria.materials.isNotEmpty) {
        _fabrics = Set.of(criteria.materials);
      }
      if (criteria.styleArchetype.isNotEmpty) {
        _archetype = criteria.styleArchetype;
      }
      _sort = switch (criteria.sortBy) {
        'most_worn' => 'Most Styled Outfits',
        'least_worn' => 'Least Worn (Circulation)',
        _ => 'Newest Archived',
      };
    }
  }

  void _resetAll() => setState(() {
        _params = List.of(_defaults);
        _category = 'Outerwear';
        _colors = {'Camel Tan', 'Charcoal'};
        _season = 'autumn';
        _fabrics = {'Virgin Wool'};
        _archetype = 'Quiet Luxury';
        _sort = 'Newest Archived';
      });

  void _clearAll() => setState(() {
        _params = [];
        _category = 'All';
        _colors = {};
        _season = '';
        _fabrics = {};
        _archetype = '';
        _sort = '';
      });

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    final paramLabels = {
      'Outerwear':       l10n.tr('Outerwear', 'المعاطف'),
      'Camel Tan':       l10n.tr('Camel Tan', 'جملي دافئ'),
      'Autumn / Winter': l10n.tr('Autumn / Winter', 'خريف / شتاء'),
      'Charcoal':        l10n.tr('Charcoal', 'فحمي'),
    };
    final categories = [
      ('All', l10n.tr('All', 'الكل')),
      ('Tops', l10n.tr('Tops', 'علوي')),
      ('Bottoms', l10n.tr('Bottoms', 'سفلي')),
      ('Outerwear', l10n.tr('Outerwear', 'معاطف')),
      ('Dresses', l10n.tr('Dresses', 'فساتين')),
    ];
    final colorPairs = [
      [
        ('Camel Tan', l10n.tr('Camel Tan', 'جملي دافئ'), const Color(0xFFD5BD9D)),
        ('Ivory Cream', l10n.tr('Ivory Cream', 'كريمي عاجي'), const Color(0xFFF2EFE9)),
      ],
      [
        ('Charcoal', l10n.tr('Charcoal', 'فحمي'), const Color(0xFF2B2B2B)),
        ('Deep Navy', l10n.tr('Deep Navy', 'كحلي داكن'), const Color(0xFF1F2A44)),
      ],
      [
        ('Olive Noir', l10n.tr('Olive Noir', 'زيتي داكن'), const Color(0xFF4A4A38)),
        ('Burgundy', l10n.tr('Burgundy', 'عنابي'), const Color(0xFF6E2A3C)),
      ],
      [
        ('Espresso Dark', l10n.tr('Espresso Dark', 'بني داكن'), const Color(0xFF3B2A20)),
        ('Blush', l10n.tr('Blush', 'وردي ناعم'), const Color(0xFFE7C4C4)),
      ],
    ];
    final seasons = [
      ('spring', l10n.tr('Spring /\nSummer', 'ربيع /\nصيف')),
      ('autumn', l10n.tr('Autumn /\nWinter', 'خريف /\nشتاء')),
      ('all', l10n.tr('All-Season', 'كل المواسم')),
    ];
    final fabrics = [
      ('Virgin Wool', l10n.tr('Virgin Wool', 'صوف نقي')),
      ('Mulberry Silk', l10n.tr('Mulberry Silk', 'حرير طبيعي')),
      ('Cashmere', l10n.tr('Cashmere', 'كشمير')),
      ('Structured Denim', l10n.tr('Structured Denim', 'دنيم متماسك')),
      ('Linen', l10n.tr('Linen', 'كتان')),
      ('Nappa Leather', l10n.tr('Nappa Leather', 'جلد نابا')),
    ];
    final archetypePairs = [
      [
        ('Minimal Classic', l10n.tr('Minimal Classic', 'كلاسيكي بسيط'), l10n.tr('Essential silhouettes, noble basics.', 'قصّات أساسية أنيقة وبسيطة.')),
        ('Parisian Chic', l10n.tr('Parisian Chic', 'أناقة باريسية'), l10n.tr('Effortless Rive Gauche tailoring.', 'تفصيل باريسي عفوي وأنيق.')),
      ],
      [
        ('Modern Editorial', l10n.tr('Modern Editorial', 'طراز عصري'), l10n.tr('Structured avant-garde lines.', 'خطوط حديثة ومحددة.')),
        ('Quiet Luxury', l10n.tr('Quiet Luxury', 'فخامة هادئة'), l10n.tr('Noble raw materials, discreet logos.', 'خامات فاخرة بدون شعارات بارزة.')),
      ],
    ];
    final sortOptions = [
      ('Newest Archived', l10n.tr('Newest Archived', 'الأحدث أرشفة')),
      ('Most Styled Outfits', l10n.tr('Most Styled Outfits', 'الأكثر تنسيقاً')),
      ('Least Worn (Circulation)', l10n.tr('Least Worn (Circulation)', 'الأقل ارتداءً')),
      ('Thermal Insulation Index', l10n.tr('Thermal Insulation Index', 'مؤشر الدفء الحراري')),
    ];

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Row(
              children: [
                const BackCircle(),
                Expanded(
                  child: Center(
                    child: Text(
                      l10n.tr('Wardrobe Filter', 'تصفية الخزانة'),
                      style: l10n.style(AppTextStyles.bodyStrong
                          .copyWith(color: c.textPrimary)),
                    ),
                  ),
                ),
                const LanguageToggle(compact: true),
                const SizedBox(width: 8),
                const AvatarButton(radius: 16),
              ],
            ),
            const SizedBox(height: 16),
            Row(children: [
              Flexible(
                child: ChipPill(
                  label: l10n.tr('CURATION ENGINE', 'محرك الانتقاء'),
                  icon: Icons.tune,
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _resetAll,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.restart_alt, size: 14, color: c.accentStrong),
                  const SizedBox(width: 4),
                  Text(
                    l10n.tr('RESET ALL', 'إعادة ضبط'),
                    style:
                        l10n.caps.copyWith(fontSize: 10, color: c.accentStrong),
                  ),
                ]),
              ),
            ]),
            const SizedBox(height: 14),
            Text(
              l10n.tr('Refine Wardrobe', 'تخصيص الخزانة'),
              style: l10n.style(
                  AppTextStyles.displayMedium.copyWith(color: c.textPrimary)),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.tr(
                'Filter your private archive by composition, palette, and style archetype.',
                'صفّ أرشيف ملابسك حسب الخامة والألوان والطابع الأسلوبي.',
              ),
              style: l10n
                  .style(AppTextStyles.body.copyWith(color: c.textSecondary)),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: Text(
                  l10n.tr('ACTIVE PARAMETERS', 'المعايير النشطة'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: l10n.caps.copyWith(color: c.accentStrong),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: c.chipBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  l10n.tr('${_params.length} Applied',
                      'تم تطبيق ${_params.length}'),
                  style: l10n.caps.copyWith(fontSize: 9, color: c.chipText),
                ),
              ),
            ]),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in _params)
                  GestureDetector(
                    onTap: () => setState(() => _params.remove(p)),
                    child:
                        _ParamChip(paramLabels[p] ?? p, isCamel: p == 'Camel Tan'),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: c.border),
              ),
              child: Row(children: [
                const ArchImage(
                  asset: 'assets/images/wardrobe_coat.jpg',
                  width: 54,
                  height: 66,
                  circular: true,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Icon(Icons.auto_awesome,
                            size: 11, color: c.accentStrong),
                        const SizedBox(width: 4),
                        Text(
                          l10n.tr('ATELIER MATCH', 'تطابق الأتيليه'),
                          style: l10n.caps
                              .copyWith(fontSize: 9, color: c.accentStrong),
                        ),
                      ]),
                      const SizedBox(height: 3),
                      Text(
                        l10n.tr('Tailored Double-Cashmere Overcoat',
                            'معطف كشمير مزدوج مفصّل'),
                        style: l10n.style(AppTextStyles.bodyStrong
                            .copyWith(color: c.textPrimary)),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.tr('Matches 4 of your selected criteria',
                            'يطابق ٤ من معاييرك المختارة'),
                        style: l10n.style(AppTextStyles.body.copyWith(
                            fontSize: 11, color: c.textSecondary)),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios,
                    size: 13, color: c.iconSecondary),
              ]),
            ),
            const SizedBox(height: 18),
            _SectionHead(
              l10n.tr('Category', 'الفئة'),
              trailing: l10n.tr('Single Select', 'اختيار واحد'),
            ),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final (key, label) in categories)
                GestureDetector(
                  onTap: () => setState(() => _category = key),
                  child: _SelectChip(label, selected: _category == key),
                ),
            ]),
            const SizedBox(height: 18),
            _SectionHead(
              l10n.tr('Color Palette', 'لوحة الألوان'),
              trailing: l10n.tr(
                  '${_colors.length} Selected', 'تم اختيار ${_colors.length}'),
            ),
            const SizedBox(height: 10),
            for (final (pi, pair) in colorPairs.indexed) ...[
              if (pi > 0) const SizedBox(height: 8),
              Row(children: [
                for (final (i, item) in pair.indexed) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _colors.contains(item.$1)
                            ? _colors.remove(item.$1)
                            : _colors.add(item.$1);
                      }),
                      child: _ColorRow(
                        item.$2,
                        item.$3,
                        checked: _colors.contains(item.$1),
                      ),
                    ),
                  ),
                ],
              ]),
            ],
            const SizedBox(height: 18),
            _SectionHead(l10n.tr('Seasonality Cycle', 'الموسمية')),
            const SizedBox(height: 10),
            Row(children: [
              for (final (i, s) in seasons.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _season = s.$1),
                    child: _SelectChip(s.$2, selected: _season == s.$1),
                  ),
                ),
              ],
            ]),
            const SizedBox(height: 18),
            _SectionHead(
              l10n.tr('Fabric & Tactility', 'الخامة والملمس'),
              trailing: l10n.tr('multiple allowed', 'اختيار متعدد'),
            ),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final (key, label) in fabrics)
                GestureDetector(
                  onTap: () => setState(() {
                    _fabrics.contains(key)
                        ? _fabrics.remove(key)
                        : _fabrics.add(key);
                  }),
                  child: _SelectChip(
                    (_fabrics.contains(key) ? '✓ ' : '') + label,
                    selected: _fabrics.contains(key),
                  ),
                ),
            ]),
            const SizedBox(height: 18),
            _SectionHead(
              l10n.tr('Style Archetype', 'الطابع الأسلوبي'),
              trailing: l10n.tr('Persona Filter', 'تصفية الأسلوب'),
            ),
            const SizedBox(height: 10),
            for (final (pi, pair) in archetypePairs.indexed) ...[
              if (pi > 0) const SizedBox(height: 10),
              Row(children: [
                for (final (i, a) in pair.indexed) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _archetype = a.$1),
                      child: _ArchetypeCard(
                        a.$2,
                        a.$3,
                        checked: _archetype == a.$1,
                      ),
                    ),
                  ),
                ],
              ]),
            ],
            const SizedBox(height: 18),
            _SectionHead(l10n.tr('Sort Wardrobe Archive', 'ترتيب أرشيف الخزانة')),
            const SizedBox(height: 10),
            for (final (key, label) in sortOptions)
              GestureDetector(
                onTap: () => setState(() => _sort = key),
                child: _SortRow(label, selected: _sort == key),
              ),
            const SizedBox(height: 20),
            PillButton(
              label: l10n.tr('Show Filtered Pieces', 'عرض القطع المطابقة'),
              showArrow: true,
              onPressed: () async {
                final nav = Navigator.of(context);
                final cubit = maybeReadCubit<WardrobeCubit>(context);
                if (cubit != null) {
                  await cubit.applyFilterCriteria(
                    WardrobeFilterCriteria(
                      categorySlug: _category.toLowerCase(),
                      colors: _colors,
                      season: _season,
                      materials: _fabrics,
                      styleArchetype: _archetype,
                      sortBy: switch (_sort) {
                        'Most Styled Outfits' => 'most_worn',
                        'Least Worn (Circulation)' => 'least_worn',
                        _ => 'recent',
                      },
                    ),
                  );
                }
                nav.maybePop(_params);
              },
            ),
            const SizedBox(height: 14),
            Center(
              child: GestureDetector(
                onTap: _clearAll,
                child: Text(
                  l10n.tr('CLEAR ALL FILTERS', 'مسح جميع الفلاتر'),
                  style: l10n.caps.copyWith(
                    fontSize: 10,
                    color: c.accentStrong,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHead extends StatelessWidget {
  const _SectionHead(this.title, {this.trailing});
  final String title;
  final String? trailing;
  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Row(children: [
      Expanded(
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: l10n.style(AppTextStyles.bodyStrong
              .copyWith(fontSize: 16, color: c.textPrimary)),
        ),
      ),
      if (trailing != null) ...[
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            trailing!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: l10n.caps.copyWith(fontSize: 9, color: c.textSecondary),
          ),
        ),
      ],
    ]);
  }
}

class _ParamChip extends StatelessWidget {
  const _ParamChip(this.label, {this.isCamel = false});
  final String label;
  final bool isCamel;
  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(
        color: c.accentStrong,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (isCamel) ...[
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: c.onAccent, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
        ],
        Text(
          label,
          style: l10n.style(
              AppTextStyles.label.copyWith(color: c.onAccent, fontSize: 12)),
        ),
        const SizedBox(width: 6),
        Icon(Icons.close, size: 13, color: c.onAccent),
      ]),
    );
  }
}

class _SelectChip extends StatelessWidget {
  const _SelectChip(this.label, {this.selected = false});
  final String label;
  final bool selected;
  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: selected ? c.accentStrong : c.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: selected ? c.accentStrong : c.border),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: l10n.style(AppTextStyles.label.copyWith(
          fontSize: 11.5,
          color: selected ? c.onAccent : c.textPrimary,
        )),
      ),
    );
  }
}

class _ColorRow extends StatelessWidget {
  const _ColorRow(this.name, this.color, {this.checked = false});
  final String name;
  final Color color;
  final bool checked;
  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: checked ? c.accentStrong : c.border),
      ),
      child: Row(children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: c.border),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            name,
            style: l10n.style(AppTextStyles.label
                .copyWith(fontSize: 12, color: c.textPrimary)),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Icon(
          checked ? Icons.check_circle : Icons.radio_button_off,
          size: 17,
          color: checked ? c.accentStrong : c.border,
        ),
      ]),
    );
  }
}

class _ArchetypeCard extends StatelessWidget {
  const _ArchetypeCard(this.title, this.sub, {this.checked = false});
  final String title;
  final String sub;
  final bool checked;
  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: checked ? c.accentStrong : c.border,
          width: checked ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
              child: Text(
                title,
                style: l10n.style(AppTextStyles.bodyStrong
                    .copyWith(fontSize: 13, color: c.textPrimary)),
              ),
            ),
            Icon(
              checked ? Icons.check_circle : Icons.radio_button_off,
              size: 16,
              color: checked ? c.accentStrong : c.border,
            ),
          ]),
          const SizedBox(height: 4),
          Text(
            sub,
            style: l10n.style(AppTextStyles.body
                .copyWith(fontSize: 11, color: c.textSecondary)),
          ),
        ],
      ),
    );
  }
}

class _SortRow extends StatelessWidget {
  const _SortRow(this.label, {this.selected = false});
  final String label;
  final bool selected;
  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? c.accentStrong : c.border,
          width: selected ? 1.3 : 1,
        ),
      ),
      child: Row(children: [
        Expanded(
          child: Text(
            label,
            style: l10n.style(AppTextStyles.label
                .copyWith(fontSize: 13, color: c.textPrimary)),
          ),
        ),
        Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_off,
          size: 18,
          color: selected ? c.accentStrong : c.border,
        ),
      ]),
    );
  }
}
