import 'package:flutter/material.dart';
import 'package:styliq/core/locale/app_strings.dart';
import 'package:styliq/core/theme/app_text_styles.dart';
import 'package:styliq/core/theme/styliq_colors.dart';
import 'package:styliq/core/widgets/styliq_widgets.dart';
import 'package:styliq/features/profile/cubit/profile_cubit.dart';
import 'package:styliq/features/profile/mood_labels.dart';
import 'package:styliq/features/profile/style_vocabulary.dart';
import 'package:styliq/features/stylist/screens/weather_screen.dart';

class OutfitPreferencesScreen extends StatefulWidget {
  const OutfitPreferencesScreen({super.key});

  @override
  State<OutfitPreferencesScreen> createState() =>
      _OutfitPreferencesScreenState();
}

class _OutfitPreferencesScreenState extends State<OutfitPreferencesScreen> {
  static const Set<String> _toneKeys = {'Camel', 'Ivory', 'Charcoal', 'Olive'};

  Set<String> _archetypes = StyleVocabulary.defaults.toSet();
  Set<String> _tones = {'Camel', 'Ivory', 'Charcoal', 'Olive'};
  String _formality = 'Smart Casual';
  String _climate = 'Balanced';
  String _silhouette = 'Relaxed';
  String _mood = 'Confident';
  late final TextEditingController _directives;

  @override
  void initState() {
    super.initState();
    final sp = maybeReadCubit<ProfileCubit>(context)?.state.styleProfile;
    if (sp != null) {
      if (sp.preferredStyles.isNotEmpty) {
        _archetypes = StyleVocabulary.normalizeToSet(sp.preferredStyles);
      }
      final savedTones = sp.preferredColors.where(_toneKeys.contains).toSet();
      if (savedTones.isNotEmpty) {
        _tones = savedTones;
      }
      _formality = sp.formalityLevel;
      _climate = sp.climateRigidity;
      _silhouette = sp.silhouetteVolume;
      _mood = sp.mood;
      _directives = TextEditingController(text: sp.stylistDirectives);
    } else {
      _directives = TextEditingController();
    }
  }

  @override
  void dispose() {
    _directives.dispose();
    super.dispose();
  }

  Future<void> _persistPreferences() async {
    final cubit = maybeReadCubit<ProfileCubit>(context);
    if (cubit == null) return;
    await cubit.saveStyleProfile(
      cubit.state.styleProfile.copyWith(
        preferredStyles: StyleVocabulary.normalize(_archetypes),
        preferredColors: _tones.toList(growable: false),
        formalityLevel: _formality,
        climateRigidity: _climate,
        silhouetteVolume: _silhouette,
        mood: _mood,
        stylistDirectives: _directives.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    final archetypes = [
      for (final style in StyleVocabulary.canonical)
        (style, StyleVocabulary.label(l10n, style)),
    ];
    final tones = [
      ('Camel', l10n.tr('Camel', 'جملي'), '#D8B894', const Color(0xFFD8B894)),
      ('Ivory', l10n.tr('Ivory', 'عاجي'), '#F2EFE9', const Color(0xFFF2EFE9)),
      ('Charcoal', l10n.tr('Charcoal', 'فحمي'), '#191919', const Color(0xFF191919)),
      ('Olive', l10n.tr('Olive', 'زيتي'), '#5B5B46', const Color(0xFF5B5B46)),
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
                      l10n.tr('Outfit Preferences', 'تفضيلات الإطلالة'),
                      style: l10n.style(AppTextStyles.bodyStrong
                          .copyWith(color: c.textPrimary)),
                    ),
                  ),
                ),
                const LanguageToggle(compact: true),
              ],
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: Text(
                  l10n.tr('STEP 2 OF 4', 'الخطوة ٢ من ٤'),
                  overflow: TextOverflow.ellipsis,
                  style: l10n.caps.copyWith(fontSize: 9, color: c.accentStrong),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: ChipPill(
                  label: l10n.tr('FW24 Mood Matrix', 'مصفوفة مزاج خريف وشتاء'),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: c.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.tr('Warm Minimalism', 'بساطة دافئة'),
                    style: l10n.style(AppTextStyles.headlineSerif
                        .copyWith(color: c.textPrimary)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.tr(
                      'Sculptural silhouettes, raw fabrics and quiet champagne tones.',
                      'قصّات انسيابية، أقمشة طبيعية ودرجات شامبين هادئة.',
                    ),
                    style: l10n.style(AppTextStyles.body
                        .copyWith(fontSize: 12, color: c.textSecondary)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _Head(l10n.tr('Style Archetype', 'الطابع الأسلوبي')),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final (key, label) in archetypes)
                GestureDetector(
                  onTap: () => setState(() {
                    _archetypes.contains(key)
                        ? _archetypes.remove(key)
                        : _archetypes.add(key);
                  }),
                  child: _SelChip(
                    (_archetypes.contains(key) ? '✓ ' : '') + label,
                    selected: _archetypes.contains(key),
                  ),
                ),
            ]),
            const SizedBox(height: 18),
            _Head(
              l10n.tr('Color Palette Harmony', 'تناغم لوحة الألوان'),
              trailing:
                  l10n.tr('Neutral Tones Extracted', 'درجات محايدة مختارة'),
            ),
            const SizedBox(height: 10),
            Row(children: [
              for (final (i, t) in tones.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() {
                      _tones.contains(t.$1)
                          ? _tones.remove(t.$1)
                          : _tones.add(t.$1);
                    }),
                    child: _ToneCard(
                      t.$2,
                      t.$3,
                      t.$4,
                      checked: _tones.contains(t.$1),
                    ),
                  ),
                ),
              ],
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Icon(Icons.block, size: 13, color: c.iconSecondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.tr(
                    'Exclude neon & vibrant saturated tones (Synced)',
                    'استبعاد الألوان الفاقعة والنيون (متزامن)',
                  ),
                  style: l10n.style(AppTextStyles.body
                      .copyWith(fontSize: 11, color: c.textSecondary)),
                ),
              ),
            ]),
            const SizedBox(height: 18),
            _Head(
              l10n.tr('Mood Today', 'مزاج اليوم'),
              trailing: l10n.tr('Saved with your profile', 'محفوظ مع ملفك'),
            ),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final mood in kStyleMoods)
                GestureDetector(
                  onTap: () => setState(() => _mood = mood),
                  child: _SelChip(
                    moodLabel(l10n, mood),
                    selected: _mood == mood,
                  ),
                ),
            ]),
            const SizedBox(height: 18),
            _Head(l10n.tr('Formality Level', 'درجة الرسمية')),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _formality = 'Relaxed Casual'),
                  child: _WideSel(
                    l10n.tr('Relaxed Casual', 'كاجوال مريح'),
                    selected: _formality == 'Relaxed Casual',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _formality = 'Smart Casual'),
                  child: _WideSel(
                    l10n.tr('Smart Casual', 'سمارت كاجوال'),
                    selected: _formality == 'Smart Casual',
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 18),
            _Head(l10n.tr('Climate & Rigidity', 'الراحة والبنية')),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _climate = 'Comfort'),
                  child: _WideSel(
                    l10n.tr('Maximum\nComfort', 'أقصى\nراحة'),
                    icon: Icons.weekend_outlined,
                    selected: _climate == 'Comfort',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _climate = 'Balanced'),
                  child: _WideSel(
                    l10n.tr('Balanced\nStructure', 'توازن\nالهيكل'),
                    icon: Icons.architecture,
                    selected: _climate == 'Balanced',
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 18),
            _Head(l10n.tr('Silhouette & Volume', 'القصة والحجم')),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _silhouette = 'Relaxed'),
                  child: _WideSel(
                    l10n.tr('Relaxed\nTailored', 'مفصل\nمريح'),
                    icon: Icons.checkroom,
                    selected: _silhouette == 'Relaxed',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _silhouette = 'Oversized'),
                  child: _WideSel(
                    l10n.tr('Oversized\nLayering', 'طبقات\nواسعة'),
                    icon: Icons.layers_outlined,
                    selected: _silhouette == 'Oversized',
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 18),
            _Head(l10n.tr('Stylist AI Directives', 'توجيهات المنسّق الذكي')),
            const SizedBox(height: 10),
            TextField(
              controller: _directives,
              maxLines: 4,
              style: l10n
                  .style(AppTextStyles.body.copyWith(color: c.textPrimary)),
              decoration: InputDecoration(
                hintText: l10n.tr(
                  'e.g. Must pair well with chocolate suede boots; outdoor lunch on the Mayfair terrace…',
                  'مثال: يجب أن يتناسب مع بوت شمواه بني؛ غداء في الهواء الطلق…',
                ),
                hintStyle: l10n.style(AppTextStyles.body
                    .copyWith(color: c.textSecondary, fontSize: 13)),
                filled: true,
                fillColor: c.card,
                contentPadding: const EdgeInsets.all(16),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(color: c.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(color: c.accentStrong, width: 1.2),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(children: [
              Icon(Icons.auto_awesome, size: 13, color: c.accentStrong),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.tr(
                    'AI adapts recommendations for footwear comfort',
                    'يكيف الذكاء الاصطناعي التوصيات لراحة الحذاء',
                  ),
                  style: l10n.style(AppTextStyles.body
                      .copyWith(fontSize: 11, color: c.textSecondary)),
                ),
              ),
            ]),
            const SizedBox(height: 20),
            PillButton(
              label: l10n.tr(
                  'Continue to Weather & Items', 'المتابعة إلى الطقس والقطع'),
              showArrow: true,
              onPressed: () async {
                final nav = Navigator.of(context);
                await _persistPreferences();
                nav.push(
                  MaterialPageRoute(builder: (_) => const WeatherScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Head extends StatelessWidget {
  const _Head(this.title, {this.trailing});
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
            overflow: TextOverflow.ellipsis,
            style: l10n.caps.copyWith(fontSize: 9, color: c.textSecondary),
          ),
        ),
      ],
    ]);
  }
}

class _SelChip extends StatelessWidget {
  const _SelChip(this.label, {this.selected = false});
  final String label;
  final bool selected;
  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: selected ? c.accentStrong : c.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: selected ? c.accentStrong : c.border),
      ),
      child: Text(
        label,
        style: l10n.style(AppTextStyles.label.copyWith(
          fontSize: 12,
          color: selected ? c.onAccent : c.textPrimary,
        )),
      ),
    );
  }
}

class _ToneCard extends StatelessWidget {
  const _ToneCard(this.name, this.hex, this.color, {this.checked = false});
  final String name;
  final String hex;
  final Color color;
  final bool checked;
  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: checked ? c.accentStrong : c.border,
          width: checked ? 1.4 : 1,
        ),
      ),
      child: Column(children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: c.border),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          name,
          style: l10n.style(AppTextStyles.label
              .copyWith(fontSize: 11, color: c.textPrimary)),
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          hex,
          style: AppTextStyles.caps
              .copyWith(fontSize: 8, color: c.textSecondary),
        ),
        if (checked)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Icon(Icons.check_circle, size: 13, color: c.accentStrong),
          ),
      ]),
    );
  }
}

class _WideSel extends StatelessWidget {
  const _WideSel(this.label, {this.icon, this.selected = false});
  final String label;
  final IconData? icon;
  final bool selected;
  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: selected ? c.accentStrong : c.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: selected ? c.accentStrong : c.border),
      ),
      child: Column(children: [
        if (icon != null) ...[
          Icon(icon,
              size: 20, color: selected ? c.onAccent : c.accentStrong),
          const SizedBox(height: 6),
        ],
        Text(
          label,
          textAlign: TextAlign.center,
          style: l10n.style(AppTextStyles.label.copyWith(
            fontSize: 12,
            color: selected ? c.onAccent : c.textPrimary,
          )),
        ),
      ]),
    );
  }
}
