import 'package:flutter/material.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/network/ai_exception.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/styliq_colors.dart';
import '../../../core/widgets/styliq_image.dart';
import '../../../core/widgets/styliq_widgets.dart';
import '../../notifications/screens/notifications_screen.dart';
import '../../ai/data/occasions.dart';
import '../../ai/data/recommend_payload.dart';
import '../../ai/data/weather_advice.dart';
import '../../profile/cubit/profile_cubit.dart';
import '../../profile/models/style_profile.dart';
import '../../profile/screens/profile_screen.dart';
import '../../stylist/cubit/stylist_cubit.dart';
import '../../stylist/data/outfit_saver.dart';
import '../../stylist/screens/ai_stylist_screen.dart';
import '../../stylist/screens/choose_occasion_screen.dart';
import '../../stylist/widgets/outfit_details_sheet.dart';
import '../../wardrobe/cubit/wardrobe_cubit.dart';
import '../../wardrobe/models/clothing_item.dart';
import '../../wardrobe/models/outfit_model.dart';
import '../../wardrobe/screens/add_new_clothing_screen.dart';
import '../../wardrobe/screens/clothing_details_screen.dart';
import '../../wardrobe/screens/empty_favorites_screen.dart';
import '../../wardrobe/screens/my_wardrobe_screen.dart';
import '../../weather/cubit/weather_cubit.dart';
import '../../weather/data/weather_snapshot.dart';
import '../../weather/weather_text.dart';

/// Home Screen — Figma node 30-1023.
/// All sections (greeting, live weather, Today's Pick, studio counts, curated
/// looks, scheduled ensembles, and stylist pro tip) are driven by SQLite,
/// Open-Meteo, and the AI stylist.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// The daily pick is requested once per visit, as soon as the wardrobe has
  /// enough pieces (it may finish loading after the first frame).
  bool _autoRequested = false;

  void _scheduleAutoPick(
    StylistState st,
    List<ClothingItem> items,
    StyleProfile? style,
    bool isArabic, {
    required bool weatherSettled,
  }) {
    if (_autoRequested || st.status != StylistStatus.idle) return;
    if (!RecommendPayload.hasOutfitBase(items)) return;
    // Wait for the live weather (or a "no data" answer) so the first pick
    // already takes today's temperature into account.
    if (!weatherSettled) return;
    _autoRequested = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _generateNow(items, style, isArabic);
    });
  }

  void _generateNow(List<ClothingItem> items, StyleProfile? style, bool ar) {
    final effectiveStyle = style ?? const StyleProfile();
    maybeReadCubit<StylistCubit>(context)?.generate(
      wardrobe: items,
      style: effectiveStyle,
      isArabic: ar,
      weather: effectiveStyle.atmosphericFilterEnabled
          ? maybeReadCubit<WeatherCubit>(context)?.state.snapshot
          : null,
    );
  }

  /// What the hero card shows: the AI's top outfit, else the stored pick.
  _HeroView? _buildHero(
    bool ar,
    StylistState st,
    Outfit? dbPick,
    String occasionKey,
  ) {
    if (st.status == StylistStatus.ready && st.outfits.isNotEmpty) {
      final outfit = st.outfits.first;
      final items = outfit.items;
      final names = items.take(2).map((i) => i.displayName(isArabic: ar));
      final colors = <String>[];
      for (final i in items) {
        final color = i.displayColor(isArabic: ar);
        if (color.isNotEmpty && !colors.contains(color)) colors.add(color);
      }
      final style = items.first.style;
      return _HeroView(
        imagePath: items.first.imagePath,
        styleTag: style.isEmpty ? 'Minimal Classic' : style,
        occasion: Occasions.label(occasionKey, isArabic: ar),
        title: names.join(' + '),
        palette: colors.take(3).toList(),
        pieces: [
          for (final i in items.take(4))
            _OutfitPiece(
              i.displayName(isArabic: ar),
              i.displayColor(isArabic: ar),
            ),
        ],
        aiOutfit: outfit,
      );
    }
    if (dbPick != null) {
      final items = dbPick.items
          .map((slot) => slot.item)
          .whereType<ClothingItem>();
      return _HeroView(
        imagePath: dbPick.coverImagePath,
        styleTag: dbPick.styleTag,
        occasion: dbPick.displaySubtitle(isArabic: ar),
        title: dbPick.displayTitle(isArabic: ar),
        palette: dbPick.palette.take(3).toList(),
        pieces: [
          for (final i in items.take(4))
            _OutfitPiece(
              i.displayName(isArabic: ar),
              i.displayColor(isArabic: ar),
            ),
        ],
        dbPick: dbPick,
      );
    }
    return null;
  }

  List<_ScheduledEnsembleData> _buildScheduled(
    AppL10n l10n,
    bool ar,
    List<Outfit> outfits,
  ) {
    final scheduled = outfits
        .where((o) => o.scheduledDate != null && o.scheduledDate!.trim().isNotEmpty)
        .toList()
      ..sort((a, b) => a.scheduledDate!.compareTo(b.scheduledDate!));

    const weekdaysEn = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    const weekdaysAr = ['إثن', 'ثلا', 'أرب', 'خمي', 'جمع', 'سبت', 'أحد'];

    return [
      for (final o in scheduled.take(3))
        () {
          final dt = DateTime.tryParse(o.scheduledDate!.trim());
          final weekday = dt == null
              ? l10n.tr('PLAN', 'مجدول')
              : (ar ? weekdaysAr[dt.weekday - 1] : weekdaysEn[dt.weekday - 1]);
          final day = dt == null ? '•' : '${dt.day}';
          final detail = o.displaySubtitle(isArabic: ar).isNotEmpty
              ? o.displaySubtitle(isArabic: ar)
              : l10n.tr('${o.items.length} Pieces', '${o.items.length} قطع');
          return _ScheduledEnsembleData(
            weekday: weekday,
            day: day,
            title: o.displayTitle(isArabic: ar),
            detail: detail,
            outfit: o,
          );
        }(),
    ];
  }

  String _buildProTipBody(
    AppL10n l10n,
    bool ar,
    List<ClothingItem> wardrobeItems,
    WeatherSnapshot? weather,
    StyleProfile? styleProfile,
    String occasionKey,
  ) {
    if (wardrobeItems.isEmpty) {
      return l10n.tr(
        'Scan 2–3 key pieces with AI Analysis to unlock personalized color, fabric, and weather-matched outfits.',
        'امسح ٢–٣ قطع أساسية بالتحليل الذكي للحصول على تنسيقات مخصصة للألوان والأقمشة والطقس.',
      );
    }
    final occLabel = Occasions.label(occasionKey, isArabic: ar);
    if (weather != null) {
      final weatherHint = WeatherAdvice.hint(
        weather.temperatureC,
        weather.weatherCode,
        isArabic: ar,
      );
      return ar
          ? '$weatherHint مُعاير لمناسبة $occLabel.'
          : '$weatherHint Tailored for $occLabel.';
    }
    final mood = styleProfile?.mood ?? 'Confident';
    return l10n.tr(
      'You have ${wardrobeItems.length} pieces ready for $occLabel ($mood mood). Open AI Stylist to build today\'s look.',
      'لديك ${wardrobeItems.length} قطعة جاهزة لمناسبة $occLabel. افتح المنسّق الذكي لابتكار إطلالة اليوم.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final ar = l10n.isArabic;
    final c = StyliQColors.of(context);
    final profileState = maybeWatchCubit<ProfileCubit>(context)?.state;
    final wardrobeState = maybeWatchCubit<WardrobeCubit>(context)?.state;
    final firstName =
        profileState?.profile.firstName ?? (ar ? 'أليكس' : 'Alex');
    final greetingText = ar
        ? 'صباح الخير، $firstName'
        : 'Good Morning, $firstName';
    final wardrobeItems = wardrobeState?.items ?? const <ClothingItem>[];
    final totalGarments = wardrobeState?.stats.totalItems ?? wardrobeItems.length;
    final allOutfits = wardrobeState?.outfits ?? const <Outfit>[];
    final scheduledItems = _buildScheduled(l10n, ar, allOutfits);
    final st =
        maybeWatchCubit<StylistCubit>(context)?.state ?? const StylistState();
    final styleProfile = profileState?.styleProfile;
    final occasionKey = Occasions.normalize(
      styleProfile?.selectedOccasion ?? Occasions.fallback,
    );
    final occasionLabel = Occasions.label(occasionKey, isArabic: ar);

    final resolvedTiles = [
      _StudioTileData(
        l10n.tr('My Wardrobe', 'خزانتي'),
        l10n.tr('$totalGarments garments indexed', '$totalGarments قطعة مفهرسة'),
      ),
      _StudioTileData(
        l10n.tr('AI Stylist', 'المنسّق الذكي'),
        occasionLabel,
      ),
      _StudioTileData(
        l10n.tr('Add Piece', 'إضافة قطعة'),
        l10n.tr('AI tag & fabric scan', 'تحليل القماش والوسم الذكي'),
      ),
      _StudioTileData(
        l10n.tr('Planner', 'المخطط'),
        scheduledItems.isEmpty
            ? l10n.tr('No scheduled looks', 'لا توجد إطلالات مجدولة')
            : l10n.tr(
                '${scheduledItems.length} scheduled',
                '${scheduledItems.length} إطلالة مجدولة',
              ),
      ),
    ];

    final todaysPick = wardrobeState?.todaysPick;
    final dbCurated = allOutfits
        .where((o) => !o.isTodaysPick)
        .toList(growable: false);
    final curatedLooks = <_CuratedLookData>[
      if (dbCurated.isNotEmpty)
        for (final o in dbCurated)
          _CuratedLookData(
            image: o.coverImagePath,
            matchPct: o.matchPct,
            tag: o.styleTag,
            title: o.displayTitle(isArabic: ar),
            detail: o.displaySubtitle(isArabic: ar),
            outfit: o,
          )
      else if (st.status == StylistStatus.ready && st.outfits.length > 1)
        for (final ai in st.outfits.skip(1))
          _CuratedLookData(
            image: ai.items.first.imagePath,
            matchPct: ai.suggestion.score.total,
            tag: ai.items.first.style.isEmpty
                ? 'Minimal Classic'
                : ai.items.first.style,
            title: ai.items
                .take(2)
                .map((i) => i.displayName(isArabic: ar))
                .join(' + '),
            detail: ai.suggestion.explanation,
            aiOutfit: ai,
          ),
    ];

    final weatherCubit = maybeWatchCubit<WeatherCubit>(context);
    final weatherState = weatherCubit?.state ?? const WeatherState();
    final city = profileState?.profile.city.trim() ?? '';
    final weatherSettled =
        weatherCubit == null ||
        city.isEmpty ||
        weatherState.status == WeatherStatus.ready ||
        weatherState.status == WeatherStatus.unavailable;
    _scheduleAutoPick(
      st,
      wardrobeItems,
      styleProfile,
      ar,
      weatherSettled: weatherSettled,
    );
    final hero = _buildHero(ar, st, todaysPick, occasionKey);
    final proTipBody = _buildProTipBody(
      l10n,
      ar,
      wardrobeItems,
      weatherState.snapshot,
      styleProfile,
      occasionKey,
    );
    return Scaffold(
      backgroundColor: c.background,
      bottomNavigationBar: const StyliQBottomNav(active: StyliQTab.home),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            const SizedBox(height: 8),
            _HomeTopBar(),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.tr(
                          'ATELIER DAILY EDITION',
                          'إصدار الأتيليه اليومي',
                        ),
                        style: l10n.caps.copyWith(color: c.accentStrong),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        greetingText,
                        style: l10n.style(
                          AppTextStyles.headlineSerif.copyWith(
                            fontSize: 27,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.cloud_outlined,
                            size: 15,
                            color: c.textSecondary,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              weatherSummaryLine(l10n, weatherState),
                              style: l10n.style(
                                AppTextStyles.body.copyWith(
                                  fontSize: 12,
                                  color: c.textSecondary,
                                ),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const _BellButton(),
              ],
            ),
            const SizedBox(height: 18),
            _HeroCard(
              view: hero,
              stylist: st,
              occasionKey: occasionKey,
              canAutoPick: RecommendPayload.hasOutfitBase(wardrobeItems),
              onGenerate: () => _generateNow(wardrobeItems, styleProfile, ar),
            ),
            const SizedBox(height: 22),
            _SectionHeader(
              title: l10n.tr('Wardrobe Studio', 'استوديو الخزانة'),
              action: l10n.tr('CAPSULE MODE', 'وضع الكبسولة'),
              onActionTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MyWardrobeScreen()),
              ),
            ),
            const SizedBox(height: 12),
            _StudioGrid(tiles: resolvedTiles),
            const SizedBox(height: 22),
            _SectionHeader(
              title: l10n.tr('Curated For You', 'مختارات لك'),
              action: l10n.tr('EXPLORE', 'استكشف'),
              onActionTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ChooseOccasionScreen()),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              l10n.tr(
                'Algorithmic aesthetic recommendations',
                'توصيات جمالية ذكية مخصصة لك',
              ),
              style: l10n.style(
                AppTextStyles.body.copyWith(
                  fontSize: 12,
                  color: c.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (curatedLooks.isEmpty)
              _EmptySectionCard(
                icon: Icons.auto_awesome,
                title: l10n.tr('No curated looks yet', 'لا توجد مختارات بعد'),
                subtitle: l10n.tr(
                  'Tap to generate personalized outfits from your wardrobe.',
                  'اضغط لإنشاء إطلالات مخصصة من خزانتك.',
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ChooseOccasionScreen()),
                ),
              )
            else
              _CuratedRow(looks: curatedLooks, occasionKey: occasionKey),
            const SizedBox(height: 22),
            _SectionHeader(
              title: l10n.tr('Scheduled Ensembles', 'إطلالات مجدولة'),
              action: l10n.tr('Upcoming', 'القادمة'),
              actionIsCaps: false,
              onActionTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const EmptyFavoritesScreen()),
              ),
            ),
            const SizedBox(height: 12),
            if (scheduledItems.isEmpty)
              _EmptySectionCard(
                icon: Icons.calendar_month_outlined,
                title: l10n.tr(
                  'No scheduled outfits yet',
                  'لا توجد إطلالات مجدولة بعد',
                ),
                subtitle: l10n.tr(
                  'Save looks from AI Stylist or plan outfits from your wardrobe.',
                  'احفظ إطلالات من المنسّق الذكي أو خطط لها من خزانتك.',
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MyWardrobeScreen()),
                ),
              )
            else
              for (final e in scheduledItems) ...[
                _EnsembleCard(ensemble: e),
                const SizedBox(height: 10),
              ],
            const SizedBox(height: 6),
            _ProTipCard(
              title: l10n.tr("Stylist's Pro Tip", 'نصيحة المنسّق الذهبية'),
              body: proTipBody,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _HomeTopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    return Row(
      children: [
        Flexible(
          child: RichText(
            overflow: TextOverflow.ellipsis,
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'StyliQ',
                  style: AppTextStyles.wordmark.copyWith(
                    fontSize: 20,
                    color: c.textPrimary,
                  ),
                ),
                TextSpan(
                  text: l10n.tr(' · Home', ' · الرئيسية'),
                  style: l10n.style(
                    AppTextStyles.body.copyWith(
                      fontSize: 15,
                      color: c.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        const LanguageToggle(),
        const SizedBox(width: 10),
        const AvatarButton(radius: 17),
      ],
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton();

  @override
  Widget build(BuildContext context) {
    final c = StyliQColors.of(context);
    return GestureDetector(
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const NotificationsScreen())),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(color: c.card, shape: BoxShape.circle),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.notifications_outlined, size: 20, color: c.iconPrimary),
            PositionedDirectional(
              top: 9,
              end: 10,
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: c.accent,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Everything the hero card needs to draw one outfit.
class _HeroView {
  const _HeroView({
    required this.imagePath,
    required this.styleTag,
    required this.occasion,
    required this.title,
    required this.palette,
    required this.pieces,
    this.aiOutfit,
    this.dbPick,
  });

  final String imagePath;
  final String styleTag;
  final String occasion;
  final String title;
  final List<String> palette;
  final List<_OutfitPiece> pieces;

  /// Set when the pick was generated by the AI stylist.
  final StylistOutfit? aiOutfit;

  /// Set when the pick is an outfit stored in the database.
  final Outfit? dbPick;
}

class _HeroCard extends StatefulWidget {
  const _HeroCard({
    required this.view,
    required this.stylist,
    required this.occasionKey,
    required this.canAutoPick,
    required this.onGenerate,
  });

  final _HeroView? view;
  final StylistState stylist;
  final String occasionKey;
  final bool canAutoPick;
  final VoidCallback onGenerate;

  @override
  State<_HeroCard> createState() => _HeroCardState();
}

class _HeroCardState extends State<_HeroCard> {
  /// AI outfits saved from this card (so the bookmark shows the right state).
  final Set<String> _savedKeys = {};

  bool _isSaved(_HeroView view) {
    final ai = view.aiOutfit;
    return ai != null
        ? _savedKeys.contains(ai.key)
        : (view.dbPick?.isSaved ?? false);
  }

  Future<void> _onBookmark(_HeroView view) async {
    final l10n = AppL10n.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final cubit = maybeReadCubit<WardrobeCubit>(context);
    if (cubit == null) return;

    final ai = view.aiOutfit;
    if (ai != null) {
      if (_savedKeys.contains(ai.key)) {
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
      final saved = await OutfitSaver.save(
        cubit: cubit,
        outfit: ai,
        occasionKey: widget.occasionKey,
      );
      if (!mounted) return;
      if (saved != null) setState(() => _savedKeys.add(ai.key));
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            saved != null
                ? l10n.tr(
                    'Look saved to your favorites.',
                    'تم حفظ الإطلالة في المفضلة.',
                  )
                : l10n.tr('Could not save this outfit.', 'تعذّر حفظ الإطلالة.'),
          ),
        ),
      );
      return;
    }

    final id = view.dbPick?.id;
    if (id == null) return;
    final nextSaved = await cubit.toggleOutfitSaved(id);
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          nextSaved
              ? l10n.tr(
                  'Look saved to your favorites.',
                  'تم حفظ الإطلالة في المفضلة.',
                )
              : l10n.tr('Removed from favorites.', 'تمت الإزالة من المفضلة.'),
        ),
      ),
    );
  }

  void _openDetails(_HeroView view) {
    final ai = view.aiOutfit;
    if (ai != null) {
      showOutfitDetails(context, ai, widget.occasionKey);
      return;
    }

    // A stored look opens the garment it is actually made of, so details
    // never fall back to whatever piece happens to be first in the wardrobe.
    final slots = view.dbPick?.items ?? const <OutfitItemSlot>[];
    if (slots.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppL10n.read(context).tr(
              'This look has no pieces from your wardrobe yet.',
              'هذه الإطلالة ليس لها قطع من خزانتك بعد.',
            ),
          ),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ClothingDetailsScreen(
          itemId: slots.first.clothingItemId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    if (view == null) return _buildPlaceholder(context);

    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    final saved = _isSaved(view);
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            child: SizedBox(
              height: (MediaQuery.sizeOf(context).height * 0.34).clamp(
                220.0,
                320.0,
              ),
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  StyliQImage(path: view.imagePath),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00000000), Color(0x99000000)],
                        stops: [0.45, 1.0],
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    top: 12,
                    start: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: c.card.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            size: 13,
                            color: c.accentStrong,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            view.styleTag,
                            style: l10n.style(
                              AppTextStyles.label.copyWith(
                                fontSize: 12,
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    top: 12,
                    end: 12,
                    child: GestureDetector(
                      onTap: () => _onBookmark(view),
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: saved ? c.accentStrong : c.card,
                        child: Icon(
                          saved ? Icons.bookmark : Icons.bookmark_border,
                          size: 16,
                          color: saved ? c.onAccent : c.iconPrimary,
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: 14,
                    end: 14,
                    bottom: 12,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: c.chipBg,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                l10n.tr("TODAY'S PICK", 'اختيار اليوم'),
                                style: l10n.caps.copyWith(
                                  color: c.chipText,
                                  fontSize: 9,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 12,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                view.occasion,
                                style: l10n.style(
                                  AppTextStyles.body.copyWith(
                                    fontSize: 11,
                                    color: Colors.white,
                                  ),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          view.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: l10n.style(
                            AppTextStyles.headlineSerif.copyWith(
                              fontSize: 22,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (view.palette.isNotEmpty)
                  Row(
                    children: [
                      Text(
                        l10n.tr('PALETTE\nMATCH', 'تطابق\nالألوان'),
                        style: l10n.caps.copyWith(
                          height: 1.3,
                          color: c.accentStrong,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            for (final p in view.palette) _PaletteDot(label: p),
                          ],
                        ),
                      ),
                    ],
                  ),
                if (view.pieces.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.35,
                    children: [
                      for (final piece in view.pieces) _PieceChip(piece: piece),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                PillButton(
                  label: l10n.tr('View Outfit Details', 'عرض تفاصيل الإطلالة'),
                  showArrow: true,
                  onPressed: () => _openDetails(view),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Shown while the pick is loading, or when no pick can be made.
  Widget _buildPlaceholder(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    final st = widget.stylist;
    final loading =
        st.status == StylistStatus.loading ||
        (st.status == StylistStatus.idle && widget.canAutoPick);
    final error = st.status == StylistStatus.error ? st.error : null;
    final needsClothes =
        error?.kind == AiErrorKind.wardrobeIncomplete ||
        (st.status == StylistStatus.idle && !widget.canAutoPick);

    final String title;
    final String body;
    if (loading) {
      title = l10n.tr("Styling today's pick…", 'نجهّز اختيار اليوم…');
      body = l10n.tr(
        'Matching your wardrobe with the weather and your style.',
        'نطابق خزانتك مع الطقس وأسلوبك.',
      );
    } else if (needsClothes) {
      title = l10n.tr('Not enough pieces yet', 'القطع غير كافية بعد');
      body = l10n.tr(
        'Add at least one top and one bottom (or a dress) to get a daily pick.',
        'أضف قطعة علوية وقطعة سفلية (أو فستاناً) على الأقل لتحصل على اختيار يومي.',
      );
    } else {
      title = l10n.tr("Couldn't style right now", 'تعذّر التنسيق حالياً');
      body = (error ?? const AiException(AiErrorKind.unknown)).message(
        isArabic: l10n.isArabic,
      );
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (loading)
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: c.accentStrong,
                  ),
                )
              else
                Icon(
                  needsClothes ? Icons.checkroom : Icons.cloud_off_outlined,
                  size: 18,
                  color: c.accentStrong,
                ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: l10n.style(
                    AppTextStyles.headlineSerif.copyWith(
                      fontSize: 17,
                      color: c.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: l10n.style(
              AppTextStyles.body.copyWith(fontSize: 12, color: c.textSecondary),
            ),
          ),
          if (!loading) ...[
            const SizedBox(height: 14),
            if (needsClothes)
              PillButton(
                label: l10n.tr('Add clothes', 'أضف ملابس'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const AddNewClothingScreen(),
                  ),
                ),
              )
            else
              PillButton(
                label: l10n.tr('Try again', 'حاول مرة أخرى'),
                onPressed: widget.onGenerate,
              ),
          ],
        ],
      ),
    );
  }
}

class _PaletteDot extends StatelessWidget {
  const _PaletteDot({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    final dot = switch (label) {
      'Camel' || 'جملي' => c.accent,
      'Charcoal' || 'فحمي' => c.textPrimary,
      _ => c.surface,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: c.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: l10n.style(
              AppTextStyles.label.copyWith(fontSize: 11, color: c.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _PieceChip extends StatelessWidget {
  const _PieceChip({required this.piece});
  final _OutfitPiece piece;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.checkroom_outlined, size: 18, color: c.accentStrong),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  piece.name,
                  style: l10n.style(
                    AppTextStyles.bodyStrong.copyWith(
                      fontSize: 11,
                      color: c.textPrimary,
                    ),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  piece.detail,
                  style: l10n.style(
                    AppTextStyles.body.copyWith(
                      fontSize: 10,
                      color: c.textSecondary,
                    ),
                  ),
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.action,
    this.actionIsCaps = true,
    this.onActionTap,
  });
  final String title;
  final String action;
  final bool actionIsCaps;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Flexible(
          child: Text(
            title,
            style: l10n.style(
              AppTextStyles.headlineSerif.copyWith(
                fontSize: 21,
                color: c.textPrimary,
              ),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: onActionTap,
          child: Text(
            action,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: actionIsCaps
                ? l10n.caps.copyWith(color: c.accentStrong)
                : l10n.style(
                    AppTextStyles.body.copyWith(
                      fontSize: 12,
                      color: c.textSecondary,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _StudioGrid extends StatelessWidget {
  const _StudioGrid({required this.tiles});
  final List<_StudioTileData> tiles;

  static const _icons = [
    Icons.checkroom_outlined,
    Icons.auto_awesome,
    Icons.photo_camera_outlined,
    Icons.calendar_month_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: MediaQuery.sizeOf(context).width < 360 ? 0.92 : 1.12,
      children: [
        for (var i = 0; i < tiles.length; i++)
          GestureDetector(
            onTap: () => _onTileTap(context, i),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: c.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: i == 0 ? c.chipBg : c.surface,
                    child: Icon(_icons[i], size: 17, color: c.accentStrong),
                  ),
                  const Spacer(),
                  Text(
                    tiles[i].title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: l10n.style(
                      AppTextStyles.bodyStrong.copyWith(
                        fontSize: 15,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tiles[i].subtitle,
                    maxLines: 1,
                    style: l10n.style(
                      AppTextStyles.body.copyWith(
                        fontSize: 11,
                        color: c.textSecondary,
                      ),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  void _onTileTap(BuildContext context, int index) {
    final Widget dest = switch (index) {
      0 => const MyWardrobeScreen(),
      1 => const ChooseOccasionScreen(),
      2 => const AddNewClothingScreen(), // Add Piece → camera intake
      _ => const MyWardrobeScreen(), // Planner → wardrobe for now
    };
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => dest));
  }
}

class _CuratedRow extends StatelessWidget {
  const _CuratedRow({required this.looks, required this.occasionKey});
  final List<_CuratedLookData> looks;
  final String occasionKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    return SizedBox(
      height: 256,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: looks.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final look = looks[i];
          return GestureDetector(
            onTap: () {
              if (look.aiOutfit != null) {
                showOutfitDetails(context, look.aiOutfit!, occasionKey);
                return;
              }
              final itemId = look.outfit?.items.isNotEmpty == true
                  ? look.outfit!.items.first.clothingItemId
                  : null;
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => itemId != null
                      ? ClothingDetailsScreen(itemId: itemId)
                      : const EmptyFavoritesScreen(),
                ),
              );
            },
            child: Container(
              width: 170,
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: c.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    child: SizedBox(
                      height: 130,
                      width: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          StyliQImage(path: look.image, fit: BoxFit.cover),
                          PositionedDirectional(
                            top: 8,
                            start: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: c.card.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.star_outline,
                                    size: 11,
                                    color: c.accentStrong,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    l10n.tr(
                                      '${look.matchPct}% Match',
                                      'تطابق ${look.matchPct}%',
                                    ),
                                    style: l10n.style(
                                      AppTextStyles.label.copyWith(
                                        fontSize: 10,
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
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          look.tag,
                          style: l10n.caps.copyWith(
                            fontSize: 9,
                            color: c.accentStrong,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          look.title,
                          style: l10n.style(
                            AppTextStyles.bodyStrong.copyWith(
                              fontSize: 13,
                              color: c.textPrimary,
                            ),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          look.detail,
                          style: l10n.style(
                            AppTextStyles.body.copyWith(
                              fontSize: 10,
                              color: c.textSecondary,
                            ),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EnsembleCard extends StatelessWidget {
  const _EnsembleCard({required this.ensemble});
  final _ScheduledEnsembleData ensemble;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    return GestureDetector(
      onTap: () {
        final itemId = ensemble.outfit.items.isNotEmpty
            ? ensemble.outfit.items.first.clothingItemId
            : null;
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => itemId != null
                ? ClothingDetailsScreen(itemId: itemId)
                : const EmptyFavoritesScreen(),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.border),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    ensemble.weekday,
                    style: l10n.caps.copyWith(
                      fontSize: 8,
                      color: c.accentStrong,
                    ),
                  ),
                  Text(
                    ensemble.day,
                    style: l10n.style(
                      AppTextStyles.bodyStrong.copyWith(
                        fontSize: 16,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ensemble.title,
                    style: l10n.style(
                      AppTextStyles.bodyStrong.copyWith(
                        fontSize: 14,
                        color: c.textPrimary,
                      ),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    ensemble.detail,
                    style: l10n.style(
                      AppTextStyles.body.copyWith(
                        fontSize: 11,
                        color: c.textSecondary,
                      ),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            CircleAvatar(
              radius: 14,
              backgroundColor: c.surface,
              child: Icon(
                Icons.arrow_forward_ios,
                size: 12,
                color: c.iconSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptySectionCard extends StatelessWidget {
  const _EmptySectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.border),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 19, color: c.accentStrong),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: l10n.style(
                      AppTextStyles.bodyStrong.copyWith(
                        fontSize: 13.5,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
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
            const SizedBox(width: 8),
            Icon(Icons.arrow_forward_ios, size: 13, color: c.iconSecondary),
          ],
        ),
      ),
    );
  }
}

class _OutfitPiece {
  const _OutfitPiece(this.name, this.detail);
  final String name;
  final String detail;
}

class _StudioTileData {
  const _StudioTileData(this.title, this.subtitle);
  final String title;
  final String subtitle;
}

class _CuratedLookData {
  const _CuratedLookData({
    required this.image,
    required this.matchPct,
    required this.tag,
    required this.title,
    required this.detail,
    this.outfit,
    this.aiOutfit,
  });
  final String image;
  final int matchPct;
  final String tag;
  final String title;
  final String detail;
  final Outfit? outfit;
  final StylistOutfit? aiOutfit;
}

class _ScheduledEnsembleData {
  const _ScheduledEnsembleData({
    required this.weekday,
    required this.day,
    required this.title,
    required this.detail,
    required this.outfit,
  });
  final String weekday;
  final String day;
  final String title;
  final String detail;
  final Outfit outfit;
}

class _ProTipCard extends StatelessWidget {
  const _ProTipCard({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.chipBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline, size: 17, color: c.chipText),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: l10n.style(
                    AppTextStyles.bodyStrong.copyWith(
                      fontSize: 14,
                      color: c.chipText,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: l10n.style(
              AppTextStyles.body.copyWith(
                fontSize: 12,
                height: 1.45,
                color: c.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum StyliQTab { home, wardrobe, stylist, saved, profile }

/// Bottom navigation bar shared by the main sections
/// (Figma: HOME / WARDROBE / STYLIST / SAVED / Profile).
class StyliQBottomNav extends StatelessWidget {
  const StyliQBottomNav({super.key, required this.active});
  final StyliQTab active;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    final items = [
      (StyliQTab.home, Icons.home_outlined, l10n.tr('HOME', 'الرئيسية')),
      (
        StyliQTab.wardrobe,
        Icons.checkroom_outlined,
        l10n.tr('WARDROBE', 'خزانتي'),
      ),
      (StyliQTab.stylist, Icons.auto_awesome, l10n.tr('STYLIST', 'المنسّق')),
      (StyliQTab.saved, Icons.bookmark_border, l10n.tr('SAVED', 'المحفوظات')),
      (StyliQTab.profile, Icons.person_outline, l10n.tr('Profile', 'حسابي')),
    ];
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.border)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (final (tab, icon, label) in items)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: tab == active ? null : () => _goToTab(context, tab),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        size: 22,
                        color: tab == active ? c.accentStrong : c.iconSecondary,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: l10n.caps.copyWith(
                          fontSize: 9,
                          color: tab == active
                              ? c.accentStrong
                              : c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Mock tab navigation: swaps the section with pushReplacement, no live data.
  static void _goToTab(BuildContext context, StyliQTab tab) {
    final Widget dest = switch (tab) {
      StyliQTab.home => const HomeScreen(),
      StyliQTab.wardrobe => const MyWardrobeScreen(),
      StyliQTab.stylist => const AiStylistScreen(),
      StyliQTab.saved => const EmptyFavoritesScreen(),
      StyliQTab.profile => const ProfileScreen(),
    };
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => dest));
  }
}
