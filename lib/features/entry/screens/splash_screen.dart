import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/styliq_colors.dart';
import '../../../core/widgets/styliq_widgets.dart';
import '../../profile/cubit/profile_cubit.dart';
import '../../wardrobe/cubit/wardrobe_cubit.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _crestFade;
  late final Animation<double> _crestScale;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _cardsFade;
  late final Animation<Offset> _cardsSlide;
  late final Animation<double> _ctaFade;

  @override
  void initState() {
    super.initState();
    // Finite entrance animation so widget tests using pumpAndSettle finish cleanly.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    _crestFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );
    _crestScale = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
      ),
    );
    _titleFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.20, 0.65, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.14),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.20, 0.65, curve: Curves.easeOutCubic),
      ),
    );
    _cardsFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.35, 0.85, curve: Curves.easeOut),
    );
    _cardsSlide = Tween<Offset>(
      begin: const Offset(0, 0.10),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.35, 0.85, curve: Curves.easeOutCubic),
      ),
    );
    _ctaFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.55, 1.0, curve: Curves.easeOut),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _resolveSyncProgress(BuildContext context) {
    final wardrobe = maybeWatchCubit<WardrobeCubit>(context);
    final profile = maybeWatchCubit<ProfileCubit>(context);

    if (wardrobe == null && profile == null) {
      return 1.0;
    }

    var readyParts = 0;
    if (profile == null || profile.state.status == ProfileStatus.ready) {
      readyParts++;
    }
    if (wardrobe == null || wardrobe.state.status == WardrobeStatus.ready) {
      readyParts++;
    }
    if (readyParts == 2) return 1.0;
    if (readyParts == 1) return 0.78;
    return 0.46;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    final syncProgress = _resolveSyncProgress(context);
    final isReady = syncProgress >= 1.0;
    final pctLabel = '${(syncProgress * 100).round()}%';

    return Scaffold(
      backgroundColor: c.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _AtelierBackdropPainter(
                  accent: c.accent,
                  border: c.border,
                ),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isCompactWidth = constraints.maxWidth < 350;
                final horizontalPad = isCompactWidth ? 18.0 : 24.0;

                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: [
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: ChipPill(
                                    label: l10n.tr(
                                      'HAUTE AI ATELIER',
                                      'أتيليه الذكاء الرفيع',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const LanguageToggle(compact: true),
                              ],
                            ),
                            const SizedBox(height: 22),
                            FadeTransition(
                              opacity: _crestFade,
                              child: ScaleTransition(
                                scale: _crestScale,
                                child: _CoutureCrest(
                                  diameter: isCompactWidth ? 78 : 88,
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            FadeTransition(
                              opacity: _titleFade,
                              child: SlideTransition(
                                position: _titleSlide,
                                child: Column(
                                  children: [
                                    Text(
                                      'StyliQ',
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.displayLarge.copyWith(
                                        fontSize: isCompactWidth ? 36 : 42,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.0,
                                        color: c.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SizedBox(
                                          width: 18,
                                          child: Divider(
                                            thickness: 1,
                                            color: c.accent,
                                          ),
                                        ),
                                        Flexible(
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                            ),
                                            child: Text(
                                              l10n.tr(
                                                'INTELLIGENCE COUTURE',
                                                'أناقة ذكية مُصمَّمة لك',
                                              ),
                                              textAlign: TextAlign.center,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: l10n.style(
                                                TextStyle(
                                                  fontFamily: AppTextStyles.sans,
                                                  fontSize: 10.5,
                                                  letterSpacing:
                                                      l10n.isArabic ? 0.5 : 3.4,
                                                  color: c.accentStrong,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 18,
                                          child: Divider(
                                            thickness: 1,
                                            color: c.accent,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      l10n.tr(
                                        '"Your Style. Your Rules."',
                                        '«أسلوبكِ. قواعدكِ.»',
                                      ),
                                      textAlign: TextAlign.center,
                                      style: l10n.style(
                                        AppTextStyles.headlineSerif.copyWith(
                                          fontSize: isCompactWidth ? 18 : 20,
                                          fontStyle: FontStyle.italic,
                                          fontWeight: FontWeight.w500,
                                          color: c.textPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 320,
                                      ),
                                      child: Text(
                                        l10n.tr(
                                          'Curating timeless elegance calibrated to your silhouette and aesthetic intuition.',
                                          'تنسيق أناقة خالدة مُعايرة بدقة لتناسب قوامك وحدسك الجمالي.',
                                        ),
                                        textAlign: TextAlign.center,
                                        style: l10n.style(
                                          AppTextStyles.body.copyWith(
                                            fontSize: 13,
                                            color: c.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          child: FadeTransition(
                            opacity: _cardsFade,
                            child: SlideTransition(
                              position: _cardsSlide,
                              child: _EditorialShowcasePair(
                                isCompact: isCompactWidth,
                              ),
                            ),
                          ),
                        ),
                        FadeTransition(
                          opacity: _ctaFade,
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: c.card.withValues(alpha: 0.78),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: c.border),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          isReady
                                              ? Icons.auto_awesome
                                              : Icons.circle,
                                          size: isReady ? 13 : 7,
                                          color: c.accentStrong,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            isReady
                                                ? l10n.tr(
                                                    'Atelier Vault Ready',
                                                    'خزانة الأناقة جاهزة',
                                                  )
                                                : l10n.tr(
                                                    'Synchronizing Style Vault',
                                                    'جارٍ مزامنة خزانة الأناقة',
                                                  ),
                                            style: l10n.style(
                                              AppTextStyles.label.copyWith(
                                                fontSize: 12,
                                                color: c.textSecondary,
                                              ),
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          pctLabel,
                                          style: AppTextStyles.label.copyWith(
                                            fontSize: 12,
                                            color: c.accentStrong,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: TweenAnimationBuilder<double>(
                                        tween: Tween<double>(
                                          begin: 0.35,
                                          end: syncProgress,
                                        ),
                                        duration: const Duration(
                                          milliseconds: 450,
                                        ),
                                        curve: Curves.easeOutCubic,
                                        builder: (context, value, _) =>
                                            LinearProgressIndicator(
                                          value: value,
                                          minHeight: 4,
                                          backgroundColor: c.border,
                                          valueColor: AlwaysStoppedAnimation(
                                            c.accentStrong,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              PillButton(
                                label: l10n.tr(
                                  'Explore The Atelier',
                                  'استكشف الأتيليه',
                                ),
                                showArrow: true,
                                onPressed: () => Navigator.of(context)
                                    .pushReplacementNamed('/welcome'),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                l10n.tr(
                                  'Crafted with precision for mindful wardrobes.',
                                  'صُمِّم بدقة لخزانة ملابس واعية.',
                                ),
                                textAlign: TextAlign.center,
                                style: l10n.style(
                                  TextStyle(
                                    fontFamily: AppTextStyles.sans,
                                    fontSize: 11.5,
                                    color: c.textSecondary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AtelierBackdropPainter extends CustomPainter {
  const _AtelierBackdropPainter({
    required this.accent,
    required this.border,
  });

  final Color accent;
  final Color border;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.22);
    final glowRadius = math.max(size.width, size.height) * 0.45;
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          accent.withValues(alpha: 0.14),
          accent.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: glowRadius));
    canvas.drawCircle(center, glowRadius, glowPaint);

    // Subtle couture frame lines inset from the edges.
    final linePaint = Paint()
      ..color = border.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    final insetRect = Rect.fromLTWH(
      14,
      14,
      math.max(0, size.width - 28),
      math.max(0, size.height - 28),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(insetRect, const Radius.circular(28)),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _AtelierBackdropPainter oldDelegate) =>
      oldDelegate.accent != accent || oldDelegate.border != border;
}

class _CoutureCrest extends StatelessWidget {
  const _CoutureCrest({required this.diameter});

  final double diameter;

  @override
  Widget build(BuildContext context) {
    final c = StyliQColors.of(context);
    return SizedBox(
      width: diameter + 18,
      height: diameter + 18,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: diameter * 0.88,
              height: diameter * 0.88,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: c.accent.withValues(alpha: 0.45),
                  width: 1,
                ),
              ),
            ),
          ),
          Container(
            width: diameter + 10,
            height: diameter + 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: c.border,
                width: 1.1,
              ),
            ),
          ),
          Container(
            width: diameter,
            height: diameter,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  c.card,
                  c.surface,
                ],
              ),
              border: Border.all(
                color: c.accent.withValues(alpha: 0.6),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: c.accentStrong.withValues(alpha: 0.14),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.dry_cleaning,
                  size: diameter * 0.36,
                  color: c.textPrimary,
                ),
                const SizedBox(height: 2),
                Text(
                  'SQ',
                  style: AppTextStyles.caps.copyWith(
                    fontSize: 9,
                    letterSpacing: 2.2,
                    color: c.accentStrong,
                  ),
                ),
              ],
            ),
          ),
          PositionedDirectional(
            top: 2,
            end: 4,
            child: Container(
              width: diameter * 0.30,
              height: diameter * 0.30,
              decoration: BoxDecoration(
                color: c.accentStrong,
                shape: BoxShape.circle,
                border: Border.all(color: c.background, width: 2),
              ),
              child: Icon(
                Icons.auto_awesome,
                size: diameter * 0.15,
                color: c.onAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditorialShowcasePair extends StatelessWidget {
  const _EditorialShowcasePair({required this.isCompact});

  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: c.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: c.accentStrong,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  l10n.tr("ATELIER '26  •  CURATED EDIT", "أتيليه ٢٠٢٦ • مختارات خاصة"),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: l10n.caps.copyWith(
                    fontSize: 9,
                    color: c.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _SplashCard(
                asset: 'assets/images/splash_cashmere.jpg',
                tag: l10n.tr('CAPSULE AI', 'كبسولة ذكية'),
                title: l10n.tr('Edition 01', 'الإصدار ٠١'),
                subtitle: l10n.tr('Nordic Cashmere', 'كشمير نورديك'),
                isCompact: isCompact,
              ),
            ),
            SizedBox(width: isCompact ? 10 : 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 18),
                child: _SplashCard(
                  asset: 'assets/images/splash_silk.jpg',
                  tag: l10n.tr('CHROMA MOOD', 'تناغم الألوان'),
                  title: l10n.tr('Atelier Match', 'تطابق الأتيليه'),
                  subtitle: l10n.tr('Champagne Silk', 'حرير شامبين'),
                  isCompact: isCompact,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SplashCard extends StatelessWidget {
  const _SplashCard({
    required this.asset,
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.isCompact,
  });

  final String asset;
  final String tag;
  final String title;
  final String subtitle;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(88),
          bottom: Radius.circular(22),
        ),
        border: Border.all(color: c.border),
        boxShadow: [
          BoxShadow(
            color: c.textPrimary.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 164),
            child: AspectRatio(
              aspectRatio: 128 / 146,
              child: Stack(
                children: [
                  ArchImage(asset: asset),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(80),
                          bottom: Radius.circular(18),
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.48),
                          ],
                          stops: const [0.55, 1.0],
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: 8,
                    bottom: 8,
                    end: 8,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: c.accentStrong,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          tag,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: l10n.caps.copyWith(
                            color: c.onAccent,
                            fontSize: 8,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: l10n.caps.copyWith(
              color: c.textSecondary,
              fontSize: 8.5,
            ),
          ),
          const SizedBox(height: 2),
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: l10n.style(
                AppTextStyles.headlineSerif.copyWith(
                  fontSize: isCompact ? 14 : 15.5,
                  color: c.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
