import 'package:flutter/material.dart';
import 'package:styliq/core/locale/app_strings.dart';
import 'package:styliq/core/theme/app_text_styles.dart';
import 'package:styliq/core/theme/styliq_colors.dart';
import 'package:styliq/core/widgets/styliq_widgets.dart';
import 'package:styliq/features/ai/data/weather_advice.dart';
import 'package:styliq/features/profile/cubit/profile_cubit.dart';
import 'package:styliq/features/profile/screens/edit_profile_screen.dart';
import 'package:styliq/features/stylist/screens/ai_stylist_screen.dart';
import 'package:styliq/features/weather/cubit/weather_cubit.dart';
import 'package:styliq/features/weather/data/weather_snapshot.dart';
import 'package:styliq/features/weather/weather_text.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  bool _atmosphericFilter = true;

  @override
  void initState() {
    super.initState();
    final saved = maybeReadCubit<ProfileCubit>(context)
        ?.state
        .styleProfile
        .atmosphericFilterEnabled;
    if (saved != null) {
      _atmosphericFilter = saved;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = maybeReadCubit<WeatherCubit>(context);
      if (cubit != null && cubit.state.status == WeatherStatus.idle) {
        final city =
            maybeReadCubit<ProfileCubit>(context)?.state.profile.city.trim() ??
                '';
        cubit.load(city.isNotEmpty ? city : WeatherCubit.defaultCity);
      }
    });
  }

  /// Asks for a fresh reading for the city on the signed-in profile.
  void _refreshWeather() {
    final cubit = maybeReadCubit<WeatherCubit>(context);
    if (cubit == null) return;
    final city =
        maybeReadCubit<ProfileCubit>(context)?.state.profile.city.trim() ?? '';
    cubit.load(city.isNotEmpty ? city : WeatherCubit.defaultCity, force: true);
  }

  _WeatherGuidance _guidance(AppL10n l10n, WeatherSnapshot? snapshot) {
    if (snapshot == null) {
      return _WeatherGuidance(
        badge: l10n.tr('BALANCED THERMAL', 'توازن حراري'),
        headline: l10n.tr(
          'Breathable Base + Light Outer Layer + Structured Trousers',
          'طبقة أساسية مسامية + طبقة خارجية خفيفة + بنطال محدد القصة',
        ),
        summary: l10n.tr(
          'Live climate data is currently unavailable. Balanced, adaptable layers keep your look comfortable indoors and out.',
          'بيانات الطقس المباشرة غير متاحة حالياً. الطبقات المتوازنة تحافظ على راحتك وأناقتك في الداخل والخارج.',
        ),
        outerTitle: l10n.tr('Light Blazer or Trench', 'بليزر خفيف أو ترينش'),
        baseTitle: l10n.tr('Cotton Shirt or Fine Knit', 'قميص قطني أو تريكو خفيف'),
        shoesTitle: l10n.tr('Leather Loafers or Sneakers', 'حذاء لوفرز أو سنيكرز'),
        shoesBadge: l10n.tr('VERSATILE', 'متعدد الاستخدام'),
        note: l10n.tr(
          'Neutral breathable layers keep your silhouette versatile until live weather sync resumes.',
          'الطبقات المحايدة المسامية تحافظ على مرونة إطلالتك حتى عودة بيانات الطقس الحية.',
        ),
      );
    }

    final t = snapshot.temperatureC;
    final wet = WeatherAdvice.isRain(snapshot.weatherCode) ||
        WeatherAdvice.isSnow(snapshot.weatherCode) ||
        snapshot.rainChancePercent >= 50;
    final isAr = l10n.isArabic;
    final feel = WeatherAdvice.feelLabel(t, isArabic: isAr).toUpperCase();

    if (t < 14) {
      return _WeatherGuidance(
        badge: '$feel · ${snapshot.temperatureRound}°C',
        headline: l10n.tr(
          'Wool Overcoat + Knit Layer + Tailored Trousers',
          'معطف صوف + طبقة تريكو + بنطال مفصّل',
        ),
        summary: WeatherAdvice.hint(t, snapshot.weatherCode, isArabic: isAr),
        outerTitle: l10n.tr(
          wet ? 'Water-Resistant Coat or Trench' : 'Tailored Wool Overcoat',
          wet ? 'معطف مقاوم للمطر أو ترينش' : 'معطف صوف مفصّل',
        ),
        baseTitle: l10n.tr('Cashmere or Heavy Cotton Knit', 'تريكو كشمير أو قطن دافئ'),
        shoesTitle: l10n.tr(
          wet ? 'Weatherproof Leather Boots' : 'Ankle Leather Boots',
          wet ? 'بوت جلد مقاوم للماء' : 'بوت جلد قصير',
        ),
        shoesBadge: l10n.tr(
          wet ? 'WET GUARD' : 'WARMTH',
          wet ? 'مقاوم للمطر' : 'دفء',
        ),
        note: l10n.tr(
          'At ${snapshot.temperatureRound}°C (feels like ${snapshot.feelsLikeRound}°C), structured insulation holds warmth without bulk.',
          'عند ${snapshot.temperatureRound}°م (المحسوسة ${snapshot.feelsLikeRound}°م)، العزل المنظّم يحفظ الدفء دون ثقل.',
        ),
      );
    }

    if (t < 24) {
      return _WeatherGuidance(
        badge: '$feel · ${snapshot.temperatureRound}°C',
        headline: l10n.tr(
          'Light Jacket or Blazer + Breathable Top + Chinos',
          'جاكيت خفيف أو بليزر + بلوزة مسامية + بنطال',
        ),
        summary: WeatherAdvice.hint(t, snapshot.weatherCode, isArabic: isAr),
        outerTitle: l10n.tr(
          wet ? 'Light Rain Trench' : 'Unstructured Blazer or Overshirt',
          wet ? 'ترينش خفيف للمطر' : 'بليزر مرن أو أوفرشيرت',
        ),
        baseTitle: l10n.tr('Cotton Poplin or Silk Blouse', 'قميص قطن أو بلوزة حرير'),
        shoesTitle: l10n.tr(
          wet ? 'Closed Leather Loafers' : 'Loafers or Clean Sneakers',
          wet ? 'لوفرز جلد مغلق' : 'لوفرز أو سنيكرز أنيق',
        ),
        shoesBadge: l10n.tr(
          wet ? 'RAIN READY' : 'ALL-DAY',
          wet ? 'مناسب للمطر' : 'مريح طوال اليوم',
        ),
        note: l10n.tr(
          'At ${snapshot.temperatureRound}°C with ${snapshot.windRound} km/h wind, a light removable outer layer adapts smoothly.',
          'عند ${snapshot.temperatureRound}°م مع رياح ${snapshot.windRound} كم/س، الطبقة الخارجية الخفيفة تمنحك مرونة كاملة.',
        ),
      );
    }

    return _WeatherGuidance(
      badge: '$feel · ${snapshot.temperatureRound}°C',
      headline: l10n.tr(
        'Breathable Linen Shirt + Light Trousers + Open Footwear',
        'قميص كتان مسامي + بنطال خفيف + حذاء مريح',
      ),
      summary: WeatherAdvice.hint(t, snapshot.weatherCode, isArabic: isAr),
      outerTitle: l10n.tr(
        wet ? 'Packable Rain Shell' : 'Optional Light Overshirt',
        wet ? 'جاكيت مطر خفيف' : 'طبقة خفيفة اختيارية',
      ),
      baseTitle: l10n.tr('Linen or Light Cotton Tee', 'كتان أو تيشيرت قطن خفيف'),
      shoesTitle: l10n.tr('Breathable Loafers or Sandals', 'لوفرز مسامي أو صندل'),
      shoesBadge: l10n.tr('AIRFLOW', 'تهوية عالية'),
      note: l10n.tr(
        'Warm ${snapshot.temperatureRound}°C air favors natural linen and cotton weaves to stay cool.',
        'الأجواء الدافئة (${snapshot.temperatureRound}°م) تفضل أقمشة الكتان والقطن الطبيعي للانتعاش.',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    final weatherState =
        maybeWatchCubit<WeatherCubit>(context)?.state ?? const WeatherState();
    final snapshot = weatherState.snapshot;
    final isLoading =
        weatherState.status == WeatherStatus.loading && snapshot == null;
    final isUnavailable =
        weatherState.status == WeatherStatus.unavailable && snapshot == null;
    final guidance = _guidance(l10n, snapshot);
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
                      l10n.tr('Weather', 'الطقس'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: l10n.style(
                        AppTextStyles.bodyStrong.copyWith(color: c.textPrimary),
                      ),
                    ),
                  ),
                ),
                const LanguageToggle(compact: true),
                const SizedBox(width: 8),
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c.surface,
                    border: Border.all(color: c.border),
                  ),
                  child: Icon(
                    Icons.phone_iphone,
                    size: 18,
                    color: c.iconPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.tr(
                      'STEP 3 OF 4 • CLIMATE CONTEXT',
                      'الخطوة ٣ من ٤ • سياق الطقس',
                    ),
                    overflow: TextOverflow.ellipsis,
                    style: l10n.caps.copyWith(
                      fontSize: 9,
                      color: c.accentStrong,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ChipPill(
                  label: l10n.tr('Live Telemetry', 'بيانات حية'),
                  icon: Icons.sensors,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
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
                      Icon(
                        Icons.near_me_outlined,
                        size: 12,
                        color: c.accentStrong,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.tr('CURRENT LOCATION', 'الموقع الحالي'),
                        style: l10n.caps.copyWith(
                          fontSize: 9,
                          color: c.accentStrong,
                        ),
                      ),
                      const Spacer(),
                      if (isLoading)
                        SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: c.accentStrong,
                          ),
                        )
                      else
                        GestureDetector(
                          onTap: _refreshWeather,
                          child: Icon(
                            Icons.refresh,
                            size: 15,
                            color: c.accentStrong,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    weatherPlaceLine(l10n, weatherState),
                    style: l10n.style(
                      AppTextStyles.headlineSerif.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              snapshot == null
                                  ? '--'
                                  : '${snapshot.temperatureRound}°C',
                              style: AppTextStyles.displayLarge.copyWith(
                                fontSize: 44,
                                color: c.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              snapshot == null
                                  ? l10n.tr(
                                      'Waiting for live readings',
                                      'في انتظار بيانات الطقس',
                                    )
                                  : l10n.tr(
                                      'Feels like ${snapshot.feelsLikeRound}°C',
                                      'المحسوسة ${snapshot.feelsLikeRound}°م',
                                    ),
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              snapshot == null
                                  ? Icons.cloud_outlined
                                  : weatherIcon(
                                      snapshot.weatherCode,
                                      isDay: snapshot.isDay,
                                    ),
                              size: 20,
                              color: c.accentStrong,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              snapshot == null
                                  ? l10n.tr('No Data', 'لا توجد بيانات')
                                  : weatherConditionLabel(
                                      l10n,
                                      snapshot.weatherCode,
                                      isDay: snapshot.isDay,
                                    ),
                              style: l10n.caps.copyWith(
                                fontSize: 8,
                                color: c.accentStrong,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _metric(
                          c,
                          l10n,
                          Icons.umbrella_outlined,
                          l10n.tr('RAIN RISK', 'احتمال المطر'),
                          snapshot == null
                              ? '--'
                              : l10n.tr(
                                  '${snapshot.rainChancePercent}%',
                                  '${snapshot.rainChancePercent}٪',
                                ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _metric(
                          c,
                          l10n,
                          Icons.air,
                          l10n.tr('AIR CURRENT', 'سرعة الرياح'),
                          snapshot == null
                              ? '--'
                              : '${snapshot.windRound} km/h',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          snapshot == null
                              ? (isLoading
                                  ? l10n.tr(
                                      'Fetching live weather…',
                                      'جارٍ جلب حالة الطقس…',
                                    )
                                  : l10n.tr(
                                      'Weather data unavailable • Tap refresh to retry',
                                      'بيانات الطقس غير متاحة • اضغط تحديث للمحاولة',
                                    ))
                              : l10n.tr(
                                  'Humidity: ${snapshot.humidityPercent}% • Live from Open-Meteo',
                                  'الرطوبة: ${snapshot.humidityPercent}٪ • بيانات حية من Open-Meteo',
                                ),
                          style: l10n.style(
                            AppTextStyles.body.copyWith(
                              fontSize: 11,
                              color: isUnavailable ? c.error : c.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const EditProfileScreen(),
                          ),
                        ),
                        child: Text(
                          l10n.tr('Change City ›', 'تغيير المدينة ‹'),
                          style: l10n.style(
                            AppTextStyles.label.copyWith(
                              fontSize: 11,
                              color: c.accentStrong,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: c.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_awesome, size: 12, color: c.accentStrong),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.tr(
                            'ATELIER LAYERING MATRIX',
                            'مصفوفة الطبقات الذكية',
                          ),
                          overflow: TextOverflow.ellipsis,
                          style: l10n.caps.copyWith(
                            fontSize: 9,
                            color: c.accentStrong,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: c.chipBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          guidance.badge,
                          style: l10n.caps.copyWith(
                            fontSize: 8,
                            color: c.chipText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    guidance.headline,
                    style: l10n.style(
                      AppTextStyles.headlineSerif.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    guidance.summary,
                    style: l10n.style(
                      AppTextStyles.body.copyWith(color: c.textSecondary),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const ArchImage(
                          asset: 'assets/images/wardrobe_coat.jpg',
                          width: 46,
                          height: 56,
                          circular: true,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.tr(
                                  'FABRIC STRATEGY',
                                  'استراتيجية الخامات',
                                ),
                                style: l10n.caps.copyWith(
                                  fontSize: 8,
                                  color: c.accentStrong,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.tr(
                                  'Breathable Insulation',
                                  'عزل حراري مسامي',
                                ),
                                style: l10n.style(
                                  AppTextStyles.bodyStrong.copyWith(
                                    color: c.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.tr(
                                  'Prioritizing natural fibers for micro-climate regulation indoors and out.',
                                  'إعطاء الأولوية للألياف الطبيعية لتنظيم الحرارة داخلياً وخارجياً.',
                                ),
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
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.tr('Curation Requirements', 'متطلبات التنسيق'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: l10n.style(
                      AppTextStyles.bodyStrong.copyWith(
                        fontSize: 16,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.tr('3 Adaptive Layers', '٣ طبقات متكيفة'),
                  style: l10n.caps.copyWith(
                    fontSize: 9,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _ReqRow(
              icon: Icons.checkroom,
              title: l10n.tr('Outer Shell', 'الطبقة الخارجية'),
              badge: l10n.tr('CRUCIAL', 'أساسي'),
              sub: guidance.outerTitle,
            ),
            const SizedBox(height: 8),
            _ReqRow(
              icon: Icons.dry_cleaning,
              title: l10n.tr('Base & Core', 'الطبقة الأساسية'),
              badge: l10n.tr('THERMAL OPT', 'مثالي حرارياً'),
              sub: guidance.baseTitle,
            ),
            const SizedBox(height: 8),
            _ReqRow(
              icon: Icons.hiking,
              title: l10n.tr('Footwear', 'الأحذية'),
              badge: guidance.shoesBadge,
              sub: guidance.shoesTitle,
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: c.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.tr(
                        'Apply Atmospheric Filter',
                        'تطبيق فلتر الطقس التلقائي',
                      ),
                      style: l10n.style(
                        AppTextStyles.bodyStrong.copyWith(color: c.textPrimary),
                      ),
                    ),
                  ),
                  Switch(
                    value: _atmosphericFilter,
                    onChanged: (v) {
                      setState(() => _atmosphericFilter = v);
                      final cubit = maybeReadCubit<ProfileCubit>(context);
                      if (cubit != null) {
                        cubit.saveStyleProfile(
                          cubit.state.styleProfile.copyWith(
                            atmosphericFilterEnabled: v,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.format_quote, size: 18, color: c.accentStrong),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.tr('Stylist Note', 'ملاحظة المنسّق'),
                          style: l10n.style(
                            AppTextStyles.bodyStrong.copyWith(
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          guidance.note,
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
            const SizedBox(height: 18),
            PillButton(
              label: l10n.tr(
                'Apply Weather & Select Items',
                'تطبيق الطقس واختيار القطع',
              ),
              showArrow: true,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AiStylistScreen(
                      autoGenerate: true,
                      useWeather: _atmosphericFilter,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            Center(
              child: GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AiStylistScreen(
                      autoGenerate: true,
                      useWeather: false,
                    ),
                  ),
                ),
                child: Text(
                  l10n.tr('Skip Weather Constraint', 'تخطي قيد الطقس'),
                  style: l10n.style(
                    AppTextStyles.link.copyWith(
                      decoration: TextDecoration.none,
                      color: c.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metric(
    StyliQColors c,
    AppL10n l10n,
    IconData icon,
    String label,
    String value,
  ) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: c.surface,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 13, color: c.accentStrong),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: l10n.caps.copyWith(fontSize: 8, color: c.accentStrong),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: l10n.style(
            AppTextStyles.bodyStrong.copyWith(
              fontSize: 13,
              color: c.textPrimary,
            ),
          ),
        ),
      ],
    ),
  );
}

class _ReqRow extends StatelessWidget {
  const _ReqRow({
    required this.icon,
    required this.title,
    required this.badge,
    required this.sub,
  });
  final IconData icon;
  final String title;
  final String badge;
  final String sub;
  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: c.surface, shape: BoxShape.circle),
            child: Icon(icon, size: 17, color: c.accentStrong),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: l10n.style(
                          AppTextStyles.bodyStrong.copyWith(
                            fontSize: 13,
                            color: c.textPrimary,
                          ),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: c.chipBg,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          badge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: l10n.caps.copyWith(
                            fontSize: 8,
                            color: c.chipText,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  sub,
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
          Icon(Icons.check_circle, size: 18, color: c.accentStrong),
        ],
      ),
    );
  }
}

class _WeatherGuidance {
  const _WeatherGuidance({
    required this.badge,
    required this.headline,
    required this.summary,
    required this.outerTitle,
    required this.baseTitle,
    required this.shoesTitle,
    required this.shoesBadge,
    required this.note,
  });

  final String badge;
  final String headline;
  final String summary;
  final String outerTitle;
  final String baseTitle;
  final String shoesTitle;
  final String shoesBadge;
  final String note;
}
