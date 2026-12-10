import 'package:flutter/material.dart';
import 'package:styliq/core/locale/app_strings.dart';
import 'package:styliq/core/network/ai_exception.dart';
import 'package:styliq/core/theme/app_text_styles.dart';
import 'package:styliq/core/theme/styliq_colors.dart';
import 'package:styliq/core/widgets/styliq_widgets.dart';
import 'package:styliq/features/ai/data/occasions.dart';
import 'package:styliq/features/ai/data/weather_advice.dart';
import 'package:styliq/features/home/screens/home_screen.dart';
import 'package:styliq/features/profile/cubit/profile_cubit.dart';
import 'package:styliq/features/profile/mood_labels.dart';
import 'package:styliq/features/profile/models/style_profile.dart';
import 'package:styliq/features/stylist/cubit/stylist_cubit.dart';
import 'package:styliq/features/stylist/data/outfit_saver.dart';
import 'package:styliq/features/stylist/data/slot_labels.dart';
import 'package:styliq/features/stylist/screens/choose_occasion_screen.dart';
import 'package:styliq/features/stylist/widgets/outfit_details_sheet.dart';
import 'package:styliq/features/wardrobe/cubit/wardrobe_cubit.dart';
import 'package:styliq/features/wardrobe/models/clothing_item.dart';
import 'package:styliq/features/wardrobe/models/outfit_model.dart';
import 'package:styliq/features/wardrobe/screens/add_new_clothing_screen.dart';
import 'package:styliq/features/wardrobe/screens/empty_favorites_screen.dart';
import 'package:styliq/features/wardrobe/screens/my_wardrobe_screen.dart';
import 'package:styliq/features/weather/cubit/weather_cubit.dart';
import 'package:styliq/features/weather/weather_text.dart';

/// AI Stylist.
///
/// "Start Styling" sends the user's real wardrobe, occasion, preferences and
/// today's weather to the AI service and shows the outfits that come back.
/// Loading, errors and an offline backend are handled on screen; the user can
/// always retry or go to the wardrobe instead.
class AiStylistScreen extends StatefulWidget {
  const AiStylistScreen({
    super.key,
    this.autoGenerate = false,
    this.useWeather = true,
  });

  /// Generate as soon as the screen opens (used at the end of the
  /// occasion -> preferences -> weather flow).
  final bool autoGenerate;

  /// When false (e.g. user tapped "Skip Weather Constraint"), omits weather.
  final bool useWeather;

  @override
  State<AiStylistScreen> createState() => _AiStylistScreenState();
}

class _AiStylistScreenState extends State<AiStylistScreen> {
  int _selected = 0;

  /// Outfits already saved from this screen (to avoid duplicates).
  final Set<String> _savedKeys = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.autoGenerate) _generate();
    });
  }

  void _generate({String? occasion}) {
    final stylist = maybeReadCubit<StylistCubit>(context);
    if (stylist == null) return;
    final wardrobe =
        maybeReadCubit<WardrobeCubit>(context)?.state.items ??
        const <ClothingItem>[];
    final profile = maybeReadCubit<ProfileCubit>(context);
    var style = profile?.state.styleProfile ?? const StyleProfile();
    if (occasion != null) {
      style = style.copyWith(selectedOccasion: occasion);
      profile?.saveStyleProfile(style);
    }
    setState(() => _selected = 0);
    final includeWeather =
        widget.useWeather && style.atmosphericFilterEnabled;
    stylist.generate(
      wardrobe: wardrobe,
      style: style,
      isArabic: AppL10n.read(context).isArabic,
      weather: includeWeather
          ? maybeReadCubit<WeatherCubit>(context)?.state.snapshot
          : null,
    );
  }

  Future<void> _saveLook(StylistOutfit outfit, String occasionKey) async {
    final l10n = AppL10n.read(context);
    final messenger = ScaffoldMessenger.of(context);
    if (_savedKeys.contains(outfit.key)) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.tr(
              'This look is already saved.',
              'هذه الإطلالة محفوظة بالفعل.',
            ),
          ),
        ),
      );
      return;
    }
    final cubit = maybeReadCubit<WardrobeCubit>(context);
    if (cubit == null) return;
    final saved = await OutfitSaver.save(
      cubit: cubit,
      outfit: outfit,
      occasionKey: occasionKey,
    );
    if (!mounted) return;
    if (saved != null) setState(() => _savedKeys.add(outfit.key));
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          saved != null
              ? l10n.tr(
                  'Outfit saved to your lookbook.',
                  'تم حفظ الإطلالة في المحفوظات.',
                )
              : l10n.tr('Could not save this outfit.', 'تعذّر حفظ الإطلالة.'),
        ),
      ),
    );
  }

  void _openDetails(StylistOutfit outfit, String occasionKey) =>
      showOutfitDetails(context, outfit, occasionKey);

  void _push(Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    final profileState = maybeWatchCubit<ProfileCubit>(context)?.state;
    final wardrobeState = maybeWatchCubit<WardrobeCubit>(context)?.state;
    final st =
        maybeWatchCubit<StylistCubit>(context)?.state ?? const StylistState();
    final weatherState =
        maybeWatchCubit<WeatherCubit>(context)?.state ?? const WeatherState();
    final mood = profileState?.styleProfile.mood ?? 'Confident';

    final firstName =
        profileState?.profile.firstName ?? l10n.tr('Alex', 'أليكس');
    final totalItems =
        wardrobeState?.stats.totalItems ?? wardrobeState?.items.length ?? 0;
    final occasionKey = Occasions.normalize(
      profileState?.styleProfile.selectedOccasion ?? Occasions.fallback,
    );
    final occasionLabel = Occasions.label(occasionKey, isArabic: l10n.isArabic);
    final loading = st.status == StylistStatus.loading;
    final savedOutfits =
        wardrobeState?.savedOutfits.take(2).toList() ?? const <Outfit>[];
    final selected = st.outfits.isEmpty
        ? 0
        : _selected.clamp(0, st.outfits.length - 1).toInt();

    const presets = <(IconData, String, String, String)>[
      (
        Icons.work_outline,
        'Work & Office',
        'العمل والمكتب',
        'Work & Executive',
      ),
      (Icons.nightlife_outlined, 'Dinner Gala', 'حفل عشاء', 'Party & Soirée'),
      (
        Icons.local_cafe_outlined,
        'Casual Chic',
        'كاجوال أنيق',
        'Casual Outing',
      ),
      (
        Icons.terrain_outlined,
        'Weekend Escape',
        'عطلة نهاية الأسبوع',
        'Travel & Transit',
      ),
      (
        Icons.museum_outlined,
        'Gallery Evening',
        'أمسية معرض',
        'Special Cultural Event',
      ),
    ];

    return Scaffold(
      backgroundColor: c.background,
      bottomNavigationBar: const StyliQBottomNav(active: StyliQTab.stylist),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Row(
              children: [
                const _LogoMark(),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'StyliQ',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodyStrong.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                      Text(
                        l10n.tr('AI STYLIST', 'المنسّق الذكي'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: l10n.style(
                          TextStyle(
                            fontFamily: AppTextStyles.sans,
                            fontSize: 8,
                            letterSpacing: 2,
                            color: c.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const LanguageToggle(compact: true),
                const SizedBox(width: 8),
                const AvatarButton(radius: 16),
              ],
            ),
            const SizedBox(height: 18),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChipPill(label: l10n.tr('AI STYLIST', 'المنسّق الذكي')),
                  ChipPill(
                    label: l10n.tr(
                      'MOOD • ${moodLabel(l10n, mood)}',
                      'المزاج • ${moodLabel(l10n, mood)}',
                    ),
                    icon: Icons.auto_awesome,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.tr('Good morning, $firstName', 'صباح الخير، $firstName'),
              style: l10n.style(
                AppTextStyles.displayMedium.copyWith(color: c.textPrimary),
              ),
            ),
            const SizedBox(height: 6),
            RichText(
              text: TextSpan(
                style: l10n.style(
                  AppTextStyles.body.copyWith(color: c.textSecondary),
                ),
                children: [
                  TextSpan(text: l10n.tr('Your wardrobe has ', 'تضم خزانتك ')),
                  TextSpan(
                    text: l10n.tr('$totalItems items', '$totalItems قطعة'),
                    style: l10n.style(
                      AppTextStyles.bodyStrong.copyWith(color: c.textPrimary),
                    ),
                  ),
                  TextSpan(
                    text: l10n.tr(' ready to style.', ' جاهزة للتنسيق.'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _WeatherCard(
              state: weatherState,
              onRetry: () => maybeReadCubit<WeatherCubit>(context)?.refresh(),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: c.deepSurface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: c.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: c.card.withValues(alpha: 0.72),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            l10n.tr(
                              '● $totalItems ITEMS READY',
                              '● $totalItems قطعة جاهزة',
                            ),
                            overflow: TextOverflow.ellipsis,
                            style: l10n.caps.copyWith(
                              fontSize: 8,
                              color: c.accentStrong,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          occasionLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: l10n.style(
                            AppTextStyles.body.copyWith(
                              fontSize: 10,
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.tr(
                      "Synthesize Today's Silhouette",
                      'ابتكر إطلالة اليوم',
                    ),
                    style: l10n.style(
                      AppTextStyles.headlineSerif.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.tr(
                      'The stylist builds outfits from your own wardrobe, matched to the occasion and today\'s weather.',
                      'يبني المنسّق إطلالات من خزانتك، بما يناسب المناسبة وطقس اليوم.',
                    ),
                    style: l10n.style(
                      AppTextStyles.body.copyWith(
                        fontSize: 12,
                        color: c.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: Material(
                            color: loading
                                ? c.accentStrong.withValues(alpha: 0.6)
                                : c.accentStrong,
                            borderRadius: BorderRadius.circular(28),
                            child: InkWell(
                              onTap: loading ? null : _generate,
                              borderRadius: BorderRadius.circular(28),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (loading)
                                    SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: c.onAccent,
                                      ),
                                    )
                                  else
                                    Icon(
                                      Icons.auto_awesome,
                                      size: 16,
                                      color: c.onAccent,
                                    ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      loading
                                          ? l10n.tr('Styling…', 'جارٍ التنسيق…')
                                          : l10n.tr(
                                              'Start Styling →',
                                              'ابدأ التنسيق ←',
                                            ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: l10n.style(
                                        AppTextStyles.button.copyWith(
                                          color: c.onAccent,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () => _push(const ChooseOccasionScreen()),
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: c.card,
                            shape: BoxShape.circle,
                            border: Border.all(color: c.border),
                          ),
                          child: Icon(
                            Icons.tune,
                            size: 20,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            ..._buildResults(l10n, c, st, selected, occasionKey),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.tr('Styling Occasion', 'مناسبة التنسيق'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: l10n.style(
                      AppTextStyles.headlineSerif.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.tr('Tap to restyle', 'اضغط لإعادة التنسيق'),
                  style: l10n.caps.copyWith(
                    fontSize: 9,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final p in presets)
                    GestureDetector(
                      onTap: loading ? null : () => _generate(occasion: p.$4),
                      child: _OccChip(
                        p.$1,
                        l10n.tr(p.$2, p.$3),
                        occasionKey == p.$4,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.tr('Saved Looks', 'الإطلالات المحفوظة'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: l10n.style(
                          AppTextStyles.headlineSerif.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.tr('Your lookbook', 'دفتر إطلالاتك'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: l10n.style(
                          TextStyle(
                            fontFamily: AppTextStyles.sans,
                            fontSize: 11,
                            color: c.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _push(const EmptyFavoritesScreen()),
                  child: Text(
                    l10n.tr('See All ›', 'عرض الكل ‹'),
                    style: l10n.style(
                      AppTextStyles.label.copyWith(
                        fontSize: 12,
                        color: c.accentStrong,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (savedOutfits.isEmpty)
              _InfoCard(
                icon: Icons.bookmark_border,
                text: l10n.tr(
                  'Looks you save will appear here.',
                  'ستظهر هنا الإطلالات التي تحفظها.',
                ),
              )
            else
              Row(
                children: [
                  for (var i = 0; i < 2; i++) ...[
                    if (i == 1) const SizedBox(width: 10),
                    Expanded(
                      child: i < savedOutfits.length
                          ? _GeneratedCard(
                              imagePath: savedOutfits[i].coverImagePath,
                              pill: l10n.tr('Saved', 'محفوظة'),
                              caps: savedOutfits[i].styleTag.toUpperCase(),
                              title: savedOutfits[i].displayTitle(
                                isArabic: l10n.isArabic,
                              ),
                              meta: l10n.tr(
                                '${savedOutfits[i].items.length} Pieces',
                                '${savedOutfits[i].items.length} قطع',
                              ),
                              fit: l10n.tr(
                                '${savedOutfits[i].matchPct}% Fit',
                                'تطابق ${savedOutfits[i].matchPct}٪',
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            if (st.status == StylistStatus.ready && st.outfits.isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: c.chipBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.psychology_outlined,
                        size: 18,
                        color: c.accentStrong,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.tr('Stylist Reflection', 'رؤية المنسّق'),
                            style: l10n.style(
                              AppTextStyles.bodyStrong.copyWith(
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            st.outfits[selected].suggestion.explanation,
                            style: l10n.style(
                              AppTextStyles.body.copyWith(
                                fontSize: 12,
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
          ],
        ),
      ),
    );
  }

  List<Widget> _buildResults(
    AppL10n l10n,
    StyliQColors c,
    StylistState st,
    int selected,
    String occasionKey,
  ) {
    switch (st.status) {
      case StylistStatus.idle:
        return [
          _InfoCard(
            icon: Icons.auto_awesome,
            text: l10n.tr(
              'Tap "Start Styling" to get outfit ideas from your wardrobe.',
              'اضغط "ابدأ التنسيق" لتحصل على اقتراحات من خزانتك.',
            ),
          ),
        ];
      case StylistStatus.loading:
        return [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: c.border),
            ),
            child: Column(
              children: [
                CircularProgressIndicator(color: c.accentStrong),
                const SizedBox(height: 14),
                Text(
                  l10n.tr(
                    'Building outfits from your wardrobe…',
                    'نبني إطلالات من خزانتك…',
                  ),
                  textAlign: TextAlign.center,
                  style: l10n.style(
                    AppTextStyles.body.copyWith(color: c.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ];
      case StylistStatus.error:
        final error = st.error ?? const AiException(AiErrorKind.unknown);
        final incomplete = error.kind == AiErrorKind.wardrobeIncomplete;
        return [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: c.error.withValues(alpha: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      incomplete ? Icons.checkroom : Icons.cloud_off_outlined,
                      size: 18,
                      color: c.error,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        incomplete
                            ? l10n.tr(
                                'Not enough pieces yet',
                                'القطع غير كافية بعد',
                              )
                            : l10n.tr(
                                "Couldn't style right now",
                                'تعذّر التنسيق حالياً',
                              ),
                        style: l10n.style(
                          AppTextStyles.headlineSerif.copyWith(
                            fontSize: 15.5,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  error.message(isArabic: l10n.isArabic),
                  style: l10n.style(
                    AppTextStyles.body.copyWith(
                      fontSize: 12,
                      color: c.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (error.isRetryable) ...[
                  PillButton(
                    label: l10n.tr('Try again', 'حاول مرة أخرى'),
                    onPressed: _generate,
                  ),
                  const SizedBox(height: 8),
                ],
                PillButton(
                  label: incomplete
                      ? l10n.tr('Add clothes', 'أضف ملابس')
                      : l10n.tr('Open my wardrobe', 'افتح خزانتي'),
                  variant: PillVariant.white,
                  onPressed: () => _push(
                    incomplete
                        ? const AddNewClothingScreen()
                        : const MyWardrobeScreen(),
                  ),
                ),
              ],
            ),
          ),
        ];
      case StylistStatus.ready:
        final outfit = st.outfits[selected];
        return [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          size: 11,
                          color: c.accentStrong,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            outfit.suggestion.fromGemini
                                ? l10n.tr(
                                    'STYLED BY AI',
                                    'تنسيق بالذكاء الاصطناعي',
                                  )
                                : l10n.tr('STYLE RULES', 'قواعد التنسيق'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: l10n.caps.copyWith(
                              fontSize: 9,
                              color: c.accentStrong,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.tr('Your Outfit Suggestions', 'اقتراحات إطلالاتك'),
                      style: l10n.style(
                        AppTextStyles.headlineSerif.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!st.geminiUsed) ...[
            const SizedBox(height: 8),
            Text(
              l10n.tr(
                'The AI service is unavailable right now, so these were built with style rules.',
                'خدمة الذكاء الاصطناعي غير متاحة حالياً، لذلك بُنيت هذه الاقتراحات بقواعد التنسيق.',
              ),
              style: l10n.style(
                AppTextStyles.label.copyWith(
                  fontSize: 11,
                  color: c.textSecondary,
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (var i = 0; i < st.outfits.length; i++)
                  GestureDetector(
                    onTap: () => setState(() => _selected = i),
                    child: _OccChip(
                      Icons.checkroom,
                      l10n.tr(
                        'Look ${i + 1} · ${st.outfits[i].suggestion.score.total}%',
                        'إطلالة ${i + 1} · ${st.outfits[i].suggestion.score.total}٪',
                      ),
                      i == selected,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _OutfitMosaic(outfit: outfit),
          const SizedBox(height: 12),
          Text(
            l10n.tr(
              'LOOK #${selected + 1} • ${Occasions.label(occasionKey, isArabic: false)}',
              'إطلالة #${selected + 1} • ${Occasions.label(occasionKey, isArabic: true)}',
            ),
            style: l10n.caps.copyWith(fontSize: 9, color: c.accentStrong),
          ),
          const SizedBox(height: 6),
          Text(
            outfit.suggestion.explanation,
            style: l10n.style(
              AppTextStyles.body.copyWith(color: c.textSecondary),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in outfit.items)
                _SlotChip(
                  slotLabel(l10n, item.categorySlug),
                  item.displayName(isArabic: l10n.isArabic),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: Material(
                    color: c.accentStrong,
                    borderRadius: BorderRadius.circular(28),
                    child: InkWell(
                      onTap: () => _openDetails(outfit, occasionKey),
                      borderRadius: BorderRadius.circular(28),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              l10n.tr(
                                'View Outfit Details',
                                'عرض تفاصيل الإطلالة',
                              ),
                              style: l10n.style(
                                AppTextStyles.button.copyWith(
                                  color: c.onAccent,
                                ),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            Icons.arrow_forward,
                            size: 16,
                            color: c.onAccent,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () => _saveLook(outfit, occasionKey),
                child: Container(
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: c.card,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: c.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _savedKeys.contains(outfit.key)
                            ? Icons.bookmark
                            : Icons.bookmark_add_outlined,
                        size: 16,
                        color: c.textPrimary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        _savedKeys.contains(outfit.key)
                            ? l10n.tr('Saved', 'تم الحفظ')
                            : l10n.tr('Save Look', 'حفظ الإطلالة'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: l10n.style(
                          AppTextStyles.label.copyWith(
                            fontSize: 11.5,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ];
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────
// Widgets
// ─────────────────────────────────────────────────────────────────────────

class _WeatherCard extends StatelessWidget {
  const _WeatherCard({required this.state, required this.onRetry});

  final WeatherState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    final isAr = l10n.isArabic;
    final w = state.snapshot;
    final loading = w == null && state.status == WeatherStatus.loading;

    final String title;
    final String subtitle;
    if (w != null) {
      final condition = weatherConditionLabel(
        l10n,
        w.weatherCode,
        isDay: w.isDay,
      );
      title = l10n.tr(
        '${w.placeName}, ${w.temperatureRound}°C',
        '${w.placeName}، ${w.temperatureRound}°م',
      );
      subtitle = l10n.tr(
        '$condition • Humidity ${w.humidityPercent}% • Wind ${w.windRound} km/h • Rain ${w.rainChancePercent}%',
        '$condition • الرطوبة ${w.humidityPercent}٪ • الرياح ${w.windRound} كم/س • مطر ${w.rainChancePercent}٪',
      );
    } else if (loading) {
      title = weatherSummaryLine(l10n, state);
      subtitle = '';
    } else {
      title = l10n.tr('Weather unavailable', 'الطقس غير متاح');
      subtitle = l10n.tr(
        'Tap to retry. Outfits can still be generated without it.',
        'اضغط لإعادة المحاولة. يمكن التنسيق بدونه.',
      );
    }

    return GestureDetector(
      onTap: (w == null && !loading) ? onRetry : null,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: c.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: c.chipBg,
                    shape: BoxShape.circle,
                  ),
                  child: loading
                      ? Padding(
                          padding: const EdgeInsets.all(9),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: c.accentStrong,
                          ),
                        )
                      : Icon(
                          w == null
                              ? Icons.cloud_off_outlined
                              : weatherIcon(w.weatherCode, isDay: w.isDay),
                          size: 18,
                          color: c.accentStrong,
                        ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: l10n.style(
                          AppTextStyles.bodyStrong.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      if (subtitle.isNotEmpty)
                        Text(
                          subtitle,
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
                if (w != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      WeatherAdvice.feelLabel(
                        w.temperatureC,
                        isArabic: isAr,
                      ).toUpperCase(),
                      textAlign: TextAlign.center,
                      style: l10n.caps.copyWith(
                        fontSize: 8,
                        color: c.accentStrong,
                      ),
                    ),
                  ),
              ],
            ),
            if (w != null) ...[
              Divider(height: 22, color: c.border),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.auto_awesome, size: 14, color: c.accentStrong),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      WeatherAdvice.hint(
                        w.temperatureC,
                        w.weatherCode,
                        isArabic: isAr,
                      ),
                      style: l10n.style(
                        AppTextStyles.body.copyWith(
                          fontSize: 12,
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Big arch photo + up to two small ones, built from the outfit's real items.
class _OutfitMosaic extends StatelessWidget {
  const _OutfitMosaic({required this.outfit});
  final StylistOutfit outfit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final items = outfit.items;
    final big = items.first;
    final small = items.skip(1).take(2).toList();
    final score = outfit.suggestion.score.total;

    final bigImage = Stack(
      children: [
        ArchImage(asset: big.imagePath, height: 210, circular: true),
        PositionedDirectional(
          top: 10,
          start: 10,
          end: 10,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: _PhotoPill(l10n.tr('$score% Match', 'توافق $score٪')),
          ),
        ),
        PositionedDirectional(
          bottom: 10,
          start: 10,
          end: 10,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: _PhotoPill(big.displayName(isArabic: l10n.isArabic)),
          ),
        ),
      ],
    );

    if (small.isEmpty) return bigImage;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 3, child: bigImage),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: Column(
            children: [
              for (var i = 0; i < small.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                ArchImage(
                  asset: small[i].imagePath,
                  height: small.length == 1 ? 210 : 100,
                  label: small[i].displayName(isArabic: l10n.isArabic),
                  circular: true,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: c.accentStrong),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: l10n.style(
                AppTextStyles.body.copyWith(
                  fontSize: 12,
                  color: c.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoMark extends StatelessWidget {
  const _LogoMark();
  @override
  Widget build(BuildContext context) {
    final c = StyliQColors.of(context);
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(color: c.accentStrong, shape: BoxShape.circle),
      child: Icon(Icons.auto_awesome, size: 18, color: c.onAccent),
    );
  }
}

class _PhotoPill extends StatelessWidget {
  const _PhotoPill(this.label);
  final String label;
  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: c.card.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: l10n.caps.copyWith(fontSize: 8, color: c.textPrimary),
      ),
    );
  }
}

class _SlotChip extends StatelessWidget {
  const _SlotChip(this.slot, this.name);
  final String slot;
  final String name;
  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            slot,
            style: l10n.caps.copyWith(fontSize: 8, color: c.textSecondary),
          ),
          const SizedBox(height: 2),
          Text(
            name,
            style: l10n.style(
              AppTextStyles.label.copyWith(fontSize: 12, color: c.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _OccChip extends StatelessWidget {
  const _OccChip(this.icon, this.label, this.selected);
  final IconData icon;
  final String label;
  final bool selected;
  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    return Container(
      margin: const EdgeInsetsDirectional.only(end: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: selected ? c.accentStrong : c.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: selected ? c.accentStrong : c.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: selected ? c.onAccent : c.accentStrong),
          const SizedBox(width: 6),
          Text(
            label,
            style: l10n.style(
              AppTextStyles.label.copyWith(
                fontSize: 12,
                color: selected ? c.onAccent : c.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GeneratedCard extends StatelessWidget {
  const _GeneratedCard({
    required this.imagePath,
    required this.pill,
    required this.caps,
    required this.title,
    required this.meta,
    required this.fit,
  });
  final String imagePath;
  final String pill;
  final String caps;
  final String title;
  final String meta;
  final String fit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ArchImage(asset: imagePath, height: 150, circular: true),
              PositionedDirectional(top: 8, start: 8, child: _PhotoPill(pill)),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  caps,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: l10n.caps.copyWith(fontSize: 8, color: c.accentStrong),
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  style: l10n.style(
                    AppTextStyles.bodyStrong.copyWith(
                      fontSize: 13,
                      color: c.textPrimary,
                    ),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: l10n.style(
                          AppTextStyles.body.copyWith(
                            fontSize: 11,
                            color: c.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          fit,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: l10n.style(
                            AppTextStyles.label.copyWith(
                              fontSize: 11,
                              color: c.accentStrong,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
