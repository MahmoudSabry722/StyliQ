import 'package:flutter/material.dart';
import 'package:styliq/core/locale/app_strings.dart';
import 'package:styliq/core/theme/app_text_styles.dart';
import 'package:styliq/core/theme/styliq_colors.dart';
import 'package:styliq/core/widgets/styliq_widgets.dart';
import 'package:styliq/features/profile/cubit/profile_cubit.dart';
import 'package:styliq/features/stylist/screens/ai_stylist_screen.dart';
import 'package:styliq/features/stylist/screens/outfit_preferences_screen.dart';

class ChooseOccasionScreen extends StatefulWidget {
  const ChooseOccasionScreen({super.key});

  @override
  State<ChooseOccasionScreen> createState() => _ChooseOccasionScreenState();
}

class _ChooseOccasionScreenState extends State<ChooseOccasionScreen> {
  static const _occasionKeys = [
    'Work & Executive',
    'University & Campus',
    'Job Interview',
    'Casual Outing',
    'Romantic Date',
    'Party & Soirée',
    'Travel & Transit',
    'Athletic & Club',
    'Special Cultural Event',
    'Black Tie Gala',
    'Intimate Soirée',
  ];

  int _selected = 0;

  @override
  void initState() {
    super.initState();
    final saved =
        maybeReadCubit<ProfileCubit>(context)?.state.styleProfile.selectedOccasion;
    if (saved != null) {
      final idx = _occasionKeys.indexOf(saved);
      if (idx >= 0) _selected = idx;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    final cards = [
      (Icons.work_outline, l10n.tr('Work & Executive', 'العمل والاجتماعات'), l10n.tr('Tailored, authoritative, chic boardroom poise.', 'أناقة رسمية متقنة تمنحك حضوراً واثقاً.'), l10n.tr('WOOL & SILK', 'صوف وحرير')),
      (Icons.school_outlined, l10n.tr('University & Campus', 'الجامعة والحرم الجامعي'), l10n.tr('Smart casual, effortless collegiate comfort.', 'كاجوال أنيق ومريح طوال اليوم.'), l10n.tr('COTTON KNIT', 'قطن محبوك')),
      (Icons.badge_outlined, l10n.tr('Job Interview', 'مقابلة عمل'), l10n.tr('Polished, confident, impeccably structured.', 'إطلالة مرتبة وواثقة بقصّة محددة.'), l10n.tr('SHARP LAPELS', 'قصّات رسمية')),
      (Icons.local_cafe_outlined, l10n.tr('Casual Outing', 'خروجة كاجوال'), l10n.tr('Relaxed refinement, café terraces & weekend.', 'بساطة راقية للمقاهي ونهاية الأسبوع.'), l10n.tr('LINEN & DENIM', 'كتان ودنيم')),
      (Icons.favorite_border, l10n.tr('Romantic Date', 'موعد مسائي'), l10n.tr('Elevated elegance, subtle silk slip allure.', 'نعومة حريرية وأناقة راقية.'), l10n.tr('CHAMPAGNE SATIN', 'ساتان شامبين')),
      (Icons.nightlife_outlined, l10n.tr('Party & Soirée', 'حفل وسهرة'), l10n.tr('Statement silhouettes, modern evening glam.', 'قصّات لافتة وبريق مسائي عصري.'), l10n.tr('HIGH SHEEN', 'لمعة فاخرة')),
      (Icons.flight_takeoff, l10n.tr('Travel & Transit', 'السفر والتنقل'), l10n.tr('Wrinkle-resistant luxury, layered jetset travel.', 'أناقة مريحة مقاومة للتجعد للسفر.'), l10n.tr('MERINO WOOL', 'صوف ميرينو')),
      (Icons.fitness_center, l10n.tr('Athletic & Club', 'النادي والرياضة'), l10n.tr('Performance luxury, ergonomic studio polish.', 'أداء مريح وأناقة رياضية عصرية.'), l10n.tr('TECHNICAL KNIT', 'نسيج تقني')),
      (Icons.museum_outlined, l10n.tr('Special Cultural Event', 'فعالية ثقافية خاصة'), l10n.tr('Art gallery private viewings, symposiums & theater.', 'معارض الفنون والمسرح والندوات.'), l10n.tr('SILK JACQUARD', 'جاكار حريري')),
      (Icons.diamond_outlined, l10n.tr('Black Tie Gala', 'حفل رسمي فاخر'), l10n.tr('Black tie, couture-level evening tailoring.', 'فخامة مسائية وتفصيل راقٍ للمناسبات الكبرى.'), l10n.tr('VELVET & SATIN', 'مخمل وساتان')),
      (Icons.candlestick_chart_outlined, l10n.tr('Intimate Soirée', 'أمسية خاصة'), l10n.tr('Intimate soirée, refined candlelit elegance.', 'أمسية هادئة بأناقة راقية.'), l10n.tr('SILK CHIFFON', 'شيفون حرير')),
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
                      l10n.tr('Choose Occasion', 'اختر المناسبة'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: l10n.style(AppTextStyles.bodyStrong
                          .copyWith(color: c.textPrimary)),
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
                  child: Icon(Icons.phone_iphone,
                      size: 18, color: c.iconPrimary),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: Text(
                  l10n.tr('STEP 1 OF 4 • EVENT & CONTEXT',
                      'الخطوة ١ من ٤ • المناسبة والسياق'),
                  overflow: TextOverflow.ellipsis,
                  style: l10n.caps.copyWith(fontSize: 9, color: c.accentStrong),
                ),
              ),
              const SizedBox(width: 8),
              ChipPill(label: l10n.tr('Contextual AI', 'ذكاء السياق')),
            ]),
            const SizedBox(height: 12),
            Text(
              l10n.tr('What is your sartorial destination today?',
                  'ما وجهتك الأنيقة اليوم؟'),
              style: l10n.style(
                  AppTextStyles.displayMedium.copyWith(color: c.textPrimary)),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.tr(
                'Curating silhouettes calibrated to your ambiance, posture, and daylight.',
                'ننسّق قصّات تناسب أجواء المكان ووقتك وإطلالتك.',
              ),
              style: l10n
                  .style(AppTextStyles.body.copyWith(color: c.textSecondary)),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: c.border),
              ),
              child: Row(children: [
                const ArchImage(
                  asset: 'assets/images/onboarding_stylist.jpg',
                  width: 52,
                  height: 64,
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
                        Flexible(
                          child: Text(
                            l10n.tr('ATELIER MOODBOARD', 'لوحة إلهام الأتيليه'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: l10n.caps
                                .copyWith(fontSize: 9, color: c.accentStrong),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 3),
                      Text(
                        l10n.tr('Warm Minimalism FW25',
                            'بساطة دافئة خريف وشتاء ٢٥'),
                        style: l10n.style(AppTextStyles.bodyStrong
                            .copyWith(color: c.textPrimary)),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.tr('Elegance in tailored texture & cashmere repose',
                            'أناقة في الخامات المفصلة والكشمير الهادئ'),
                        style: l10n.style(AppTextStyles.body.copyWith(
                            fontSize: 11, color: c.textSecondary)),
                      ),
                    ],
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 18),
            Row(children: [
              Expanded(
                child: Text(
                  l10n.tr('ATMOSPHERIC ARCHETYPES', 'أنماط الأجواء'),
                  overflow: TextOverflow.ellipsis,
                  style: l10n.caps.copyWith(color: c.accentStrong),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.tr('1 Selected', 'تم اختيار ١'),
                style:
                    l10n.caps.copyWith(fontSize: 9, color: c.textSecondary),
              ),
            ]),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio:
                  MediaQuery.sizeOf(context).width < 360 ? 0.80 : 0.94,
              children: [
                for (var i = 0; i < cards.length; i++)
                  GestureDetector(
                    onTap: () {
                      setState(() => _selected = i);
                      final cubit = maybeReadCubit<ProfileCubit>(context);
                      if (cubit != null) {
                        cubit.saveStyleProfile(
                          cubit.state.styleProfile.copyWith(
                            selectedOccasion: _occasionKeys[i],
                          ),
                        );
                      }
                    },
                    child: _OccasionCard(
                      icon: cards[i].$1,
                      title: cards[i].$2,
                      desc: cards[i].$3,
                      tag: cards[i].$4,
                      selected: i == _selected,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            PillButton(
              label: l10n.tr(
                  'Continue to Preferences', 'المتابعة إلى التفضيلات'),
              showArrow: true,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => const OutfitPreferencesScreen()),
                );
              },
            ),
            const SizedBox(height: 14),
            Center(
              child: GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AiStylistScreen()),
                ),
                child: Text(
                  l10n.tr('Skip Context for now', 'تخطي السياق الآن'),
                  style: l10n.style(AppTextStyles.link.copyWith(
                    decoration: TextDecoration.none,
                    color: c.textSecondary,
                  )),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OccasionCard extends StatelessWidget {
  const _OccasionCard({
    required this.icon,
    required this.title,
    required this.desc,
    required this.tag,
    required this.selected,
  });
  final IconData icon;
  final String title;
  final String desc;
  final String tag;
  final bool selected;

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
          color: selected ? c.accentStrong : c.border,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: c.surface, shape: BoxShape.circle),
            child: Icon(icon, size: 16, color: c.accentStrong),
          ),
          const Spacer(),
          if (selected)
            Icon(Icons.check_circle, size: 17, color: c.accentStrong),
        ]),
        const SizedBox(height: 8),
        Text(
          title,
          style: l10n.style(AppTextStyles.bodyStrong
              .copyWith(fontSize: 13, color: c.textPrimary)),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 3),
        Expanded(
          child: Text(
            desc,
            style: l10n.style(AppTextStyles.body
                .copyWith(fontSize: 10.5, color: c.textSecondary)),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(height: 6),
        Row(children: [
          Icon(Icons.link, size: 10, color: c.accentStrong),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              tag,
              style: l10n.caps.copyWith(fontSize: 8, color: c.accentStrong),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ]),
      ]),
    );
  }
}
