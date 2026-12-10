import 'package:flutter/material.dart';
import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/styliq_colors.dart';
import '../../../core/widgets/styliq_widgets.dart';

/// Welcome Screen (Figma: Welcome Screen, node 30-219).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 8),
              const StyliQTopBar(
                showBack: false,
                trailing: LanguageToggle(compact: true),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: (MediaQuery.sizeOf(context).height * 0.38)
                    .clamp(220.0, 340.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/images/welcome_hero.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(color: c.surface),
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x00000000), Color(0x88000000)],
                            stops: [0.5, 1.0],
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        top: 14,
                        start: 14,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: c.card.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.auto_awesome,
                                  size: 13, color: c.accentStrong),
                              const SizedBox(width: 6),
                              Text(
                                l10n.tr('AI HAUTE ATELIER', 'أتيليه الذكاء الرفيع'),
                                style: l10n.caps.copyWith(color: c.accentStrong),
                              ),
                            ],
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        start: 18,
                        bottom: 16,
                        end: 18,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.tr('LOOK EDITION 01', 'إطلالة الإصدار ٠١'),
                              style: l10n.style(TextStyle(
                                fontFamily: AppTextStyles.sans,
                                fontSize: 10,
                                letterSpacing: 2,
                                color: c.white.withValues(alpha: 0.85),
                              )),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.tr('Neutral Fluid Tailoring',
                                  'تفصيل هادئ وانسيابي محايد'),
                              style: l10n.style(TextStyle(
                                fontFamily: AppTextStyles.serif,
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                                color: c.white,
                              )),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 16,
                    child: Divider(thickness: 1, color: c.accent),
                  ),
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        l10n.tr('HAUTE PRECISION', 'دقة رفيعة المستوى'),
                        style: l10n.caps.copyWith(color: c.accentStrong),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 16,
                    child: Divider(thickness: 1, color: c.accent),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                l10n.tr('Discover Your Personal Style', 'اكتشف أسلوبك الشخصي'),
                textAlign: TextAlign.center,
                style: l10n.style(AppTextStyles.displayMedium
                    .copyWith(color: c.textPrimary)),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.tr(
                  'Curated AI styling, smart wardrobe organization, and personalized daily looks tailored just for you.',
                  'تنسيق أزياء بالذكاء الاصطناعي، وتنظيم ذكي لخزانتك، وإطلالات يومية مخصصة لك وحدك.',
                ),
                textAlign: TextAlign.center,
                style: l10n.style(
                    AppTextStyles.body.copyWith(color: c.textSecondary)),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 18,
                    height: 6,
                    decoration: BoxDecoration(
                      color: c.accentStrong,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const _Dot(),
                  const SizedBox(width: 6),
                  const _Dot(),
                ],
              ),
              const SizedBox(height: 18),
              PillButton(
                label: l10n.tr('Get Started', 'ابدأ الآن'),
                showArrow: true,
                onPressed: () => Navigator.of(context).pushNamed('/onboarding'),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l10n.tr('Already have an account? ', 'لديك حساب بالفعل؟ '),
                    style: l10n.style(
                        AppTextStyles.body.copyWith(color: c.textSecondary)),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pushNamed('/login'),
                    child: Text(
                      l10n.tr('Log In', 'تسجيل الدخول'),
                      style: l10n.style(
                          AppTextStyles.link.copyWith(color: c.textPrimary)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) {
    final c = StyliQColors.of(context);
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
    );
  }
}
