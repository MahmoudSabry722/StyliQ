import 'package:flutter/material.dart';
import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/styliq_colors.dart';
import '../../../core/widgets/styliq_widgets.dart';

/// Onboarding flow, 3 steps (Figma nodes 30-295, 2-5181, 30-94).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    final steps = [
      _StepData(
        stepLabel: l10n.tr('STEP 1 OF 3 • CLOSET SYNC', 'الخطوة ١ من ٣ • مزامنة الخزانة'),
        chip: l10n.tr('CLOSET SYNC', 'مزامنة الخزانة'),
        heading: l10n.tr('Your Wardrobe, Digitized', 'خزانتك، بنسخة رقمية'),
        body: l10n.tr(
          'Effortlessly snap or upload your garments. StyliQ\'s AI categorizes colors, fabrics, and silhouettes in seconds.',
          'التقط أو ارفع صور ملابسك بسهولة. يصنف ذكاء StyliQ الألوان والأقمشة والقصّات خلال ثوانٍ.',
        ),
        cta: l10n.tr('Continue', 'متابعة'),
      ),
      _StepData(
        stepLabel: l10n.tr('STEP 02 / 03', 'الخطوة ٢ من ٣'),
        chip: l10n.tr('STYLIQ ATELIER INTELLIGENCE', 'ذكاء أتيليه StyliQ'),
        heading: l10n.tr('Meet Your AI Personal Stylist', 'تعرّف على منسّقك الذكي'),
        body: l10n.tr(
          'Receive bespoke outfit formulas based on the weather, your calendar events, and your unique aesthetic signature.',
          'احصل على تنسيقات مخصصة حسب الطقس ومواعيدك وبصمتك الجمالية الفريدة.',
        ),
        cta: l10n.tr('Continue', 'متابعة'),
      ),
      _StepData(
        stepLabel: l10n.tr('STEP 3 OF 3', 'الخطوة ٣ من ٣'),
        chip: l10n.tr('PERSONAL LOOKBOOK', 'دليل الإطلالات الشخصي'),
        heading: l10n.tr('Effortless Daily Inspiration', 'إلهام يومي بلا عناء'),
        body: l10n.tr(
          'Never wonder what to wear again. Plan weekly capsule looks and discover fresh pairings from clothes you already own.',
          'لن تحتار فيما ترتديه مجدداً. خطط لإطلالاتك الأسبوعية واكتشف تنسيقات جديدة من ملابسك الحالية.',
        ),
        cta: l10n.tr('Get Started', 'ابدأ الآن'),
      ),
    ];

    final step = steps[_page];
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final pageHeight =
                (constraints.maxHeight * 0.43).clamp(270.0, 400.0);
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 48,
                          child: Row(
                            children: [
                              const Flexible(child: StyliQLogo()),
                              const SizedBox(width: 8),
                              const LanguageToggle(compact: true),
                              const SizedBox(width: 10),
                              GestureDetector(
                                onTap: () => Navigator.of(context)
                                    .pushReplacementNamed('/auth-welcome'),
                                child: Text(
                                  l10n.tr('Skip', 'تخطي'),
                                  style: l10n.style(AppTextStyles.link
                                      .copyWith(color: c.textPrimary)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Row(
                                children: List.generate(
                                  3,
                                  (i) => Expanded(
                                    child: Container(
                                      height: 4,
                                      margin: EdgeInsetsDirectional.only(
                                          end: i < 2 ? 6 : 0),
                                      decoration: BoxDecoration(
                                        color: i <= _page
                                            ? c.accentStrong
                                            : c.border,
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              flex: 4,
                              child: Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: Text(
                                  step.stepLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: l10n.caps.copyWith(
                                      color: c.textSecondary, fontSize: 10),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: pageHeight,
                          child: PageView(
                            controller: _controller,
                            onPageChanged: (i) => setState(() => _page = i),
                            children: const [
                              _WardrobeCollage(),
                              _StylistCollage(),
                              _LookbookCollage(),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const SizedBox(height: 14),
                        Center(child: ChipPill(label: step.chip)),
                        const SizedBox(height: 12),
                        Text(
                          step.heading,
                          textAlign: TextAlign.center,
                          style: l10n.style(AppTextStyles.displayMedium
                              .copyWith(color: c.textPrimary)),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          step.body,
                          textAlign: TextAlign.center,
                          style: l10n.style(AppTextStyles.body
                              .copyWith(color: c.textSecondary)),
                        ),
                        const SizedBox(height: 16),
                        PillButton(
                          label: step.cta,
                          showArrow: true,
                          onPressed: () {
                            if (_page < 2) {
                              _controller.nextPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOut,
                              );
                            } else {
                              Navigator.of(context)
                                  .pushReplacementNamed('/auth-welcome');
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () => Navigator.of(context)
                              .pushReplacementNamed('/auth-welcome'),
                          child: Text(
                            _page == 0
                                ? l10n.tr('Skip Setup for Now',
                                    'تخطي الإعداد الآن')
                                : (_page == 2
                                    ? l10n.tr('Browse Curated Aesthetics ↗',
                                        'تصفح الإطلالات المختارة ↖')
                                    : l10n.tr('Skip', 'تخطي')),
                            textAlign: TextAlign.center,
                            style: l10n.style(AppTextStyles.body
                                .copyWith(color: c.textSecondary)),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StepData {
  const _StepData({
    required this.stepLabel,
    required this.chip,
    required this.heading,
    required this.body,
    required this.cta,
  });
  final String stepLabel, chip, heading, body, cta;
}

class _FloatChip extends StatelessWidget {
  const _FloatChip({required this.text, this.sub, this.dark = false});
  final String text;
  final String? sub;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    final bg   = dark ? c.accentStrong : c.card;
    final fg   = dark ? c.onAccent : c.textPrimary;
    final iconColor = dark ? c.onAccent : c.accentStrong;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: dark ? c.accentStrong : c.border),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_awesome, size: 11, color: iconColor),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: l10n.style(AppTextStyles.label.copyWith(
                fontSize: 10,
                color: fg,
              )),
            ),
          ),
          if (sub != null) ...[
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                sub!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: l10n.caps.copyWith(
                  fontSize: 9,
                  color: dark ? c.onAccent : c.accentStrong,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _WardrobeCollage extends StatelessWidget {
  const _WardrobeCollage();

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Column(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/onboarding_closet.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      Container(color: c.deepSurface),
                ),
                PositionedDirectional(
                  top: 10,
                  start: 10,
                  end: 10,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _FloatChip(
                        text: l10n.tr('AI VISION AUTO-TAG', 'وسم تلقائي بالرؤية الذكية')),
                  ),
                ),
                PositionedDirectional(
                  top: 44,
                  start: 10,
                  end: 10,
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: _FloatChip(
                      text: l10n.tr('Tailored Blazer', 'بليزر مفصل'),
                      sub: l10n.tr('99% Match', 'تطابق ٩٩٪'),
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: 84,
                  start: 10,
                  end: 10,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _FloatChip(
                      text: l10n.tr('Silk Blouse', 'بلوزة حرير'),
                      sub: l10n.tr('Pure Mulberry', 'حرير طبيعي'),
                    ),
                  ),
                ),
                PositionedDirectional(
                  bottom: 46,
                  start: 10,
                  end: 10,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _FloatChip(
                      text: l10n.tr('Minimal Loafers', 'لوفرز بسيط'),
                      sub: l10n.tr('Tuscan Leather', 'جلد توسكان'),
                    ),
                  ),
                ),
                PositionedDirectional(
                  bottom: 10,
                  start: 10,
                  end: 10,
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: _FloatChip(
                      text: l10n.tr('42 Items Parsed', 'تم تحليل ٤٢ قطعة'),
                      dark: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: c.chipBg,
                child: Icon(Icons.crop_free, size: 18, color: c.accentStrong),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.tr('Smart Background Cleansing', 'عزل ذكي للخلفية'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: l10n.style(AppTextStyles.bodyStrong
                          .copyWith(color: c.textPrimary)),
                    ),
                    Text(
                      l10n.tr('Instant isolation of wardrobe essentials',
                          'فصل فوري لقطع الخزانة الأساسية'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: l10n.style(
                          AppTextStyles.body.copyWith(color: c.textSecondary)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StylistCollage extends StatelessWidget {
  const _StylistCollage();

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            _FloatChip(
              text: l10n.tr('Dinner Gala & Gallery Opening',
                  'عشاء رسمي وافتتاح معرض'),
            ),
            _FloatChip(text: l10n.tr('98% Match', 'تطابق ٩٨٪'), dark: true),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: ArchImage(
                  asset: 'assets/images/onboarding_stylist.jpg',
                  label: l10n.tr('SILKEN TAILORED ENSEMBLE', 'طقم حريري مفصل'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    Expanded(
                      child: ArchImage(
                        asset: 'assets/images/onboarding_heels.jpg',
                        label: l10n.tr('HEELS', 'كعب'),
                        circular: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ArchImage(
                        asset: 'assets/images/onboarding_accents.jpg',
                        label: l10n.tr('ACCENTS', 'إكسسوارات'),
                        circular: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Icon(Icons.wb_sunny_outlined, size: 18, color: c.accentStrong),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.tr('Calendar & Climate', 'التقويم والطقس'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: l10n.style(AppTextStyles.bodyStrong
                          .copyWith(color: c.textPrimary)),
                    ),
                    Text(
                      l10n.tr('21°C • Mild Breezy Evening',
                          '٢١°م • مساء لطيف بنسيم خفيف'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: l10n.style(
                          AppTextStyles.body.copyWith(color: c.textSecondary)),
                    ),
                  ],
                ),
              ),
              Switch(
                value: true,
                onChanged: null,
                activeTrackColor: c.accentStrong,
                activeThumbColor: c.onAccent,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LookbookCollage extends StatelessWidget {
  const _LookbookCollage();

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Column(
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: ArchImage(
                  asset: 'assets/images/onboarding_parisian.jpg',
                  label: l10n.tr('PARISIAN CHIC', 'أناقة باريسية'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    Expanded(
                      flex: 4,
                      child: ArchImage(
                        asset: 'assets/images/onboarding_monochrome.jpg',
                        label: l10n.tr('MONOCHROME', 'أحادي اللون'),
                        circular: true,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.tr('98% WARDROBE FIT', 'توافق ٩٨٪ مع خزانتك'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: l10n.caps
                                .copyWith(fontSize: 8.5, color: c.accentStrong),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.tr('Styled with your cashmere knit.',
                                'منسّق مع كارديجان الكشمير.'),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: l10n.style(AppTextStyles.body.copyWith(
                                fontSize: 10, color: c.textSecondary)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      flex: 3,
                      child: ArchImage(
                        asset: 'assets/images/onboarding_loafers.jpg',
                        circular: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: c.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.tr('Warm Tonal Capsule', 'كبسولة الألوان الدافئة'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: l10n.style(
                          AppTextStyles.body.copyWith(color: c.textSecondary)),
                    ),
                    Text(
                      l10n.tr('Fall / Winter', 'خريف / شتاء'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: l10n.style(AppTextStyles.bodyStrong
                          .copyWith(color: c.textPrimary)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ...[
                c.accent,
                c.accentStrong,
                c.textPrimary,
              ].map((col) => Container(
                    width: 18,
                    height: 18,
                    margin: const EdgeInsetsDirectional.only(start: 4),
                    decoration: BoxDecoration(
                      color: col,
                      shape: BoxShape.circle,
                      border: Border.all(color: c.card, width: 2),
                    ),
                  )),
            ],
          ),
        ),
      ],
    );
  }
}
