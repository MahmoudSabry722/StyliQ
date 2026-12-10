import 'package:flutter/material.dart';
import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/styliq_colors.dart';
import '../../../core/widgets/styliq_widgets.dart';

/// Authentication Welcome (Figma: Authentication Welcome, node 30-923).
class AuthWelcomeScreen extends StatelessWidget {
  const AuthWelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          children: [
            const SizedBox(height: 8),
            const StyliQTopBar(),
            const SizedBox(height: 28),
            const Center(
              child: MonogramEmblem(diameter: 76, withSparkle: true),
            ),
            const SizedBox(height: 26),
            Text(
              l10n.tr('Elevate Your Everyday\nWardrobe',
                  'ارتقِ بإطلالتك\nاليومية كل يوم'),
              textAlign: TextAlign.center,
              style: l10n.style(
                  AppTextStyles.displayMedium.copyWith(color: c.textPrimary)),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.tr(
                'Join the private atelier of AI-curated\npersonal styling.',
                'انضم إلى الأتيليه الخاص للتنسيق\nالشخصي بالذكاء الاصطناعي.',
              ),
              textAlign: TextAlign.center,
              style: l10n
                  .style(AppTextStyles.body.copyWith(color: c.textSecondary)),
            ),
            const SizedBox(height: 16),
            Center(
              child: ChipPill(
                label: l10n.tr('BESPOKE CAPSULES • EDITION 2025',
                    'كبسولات مخصصة • إصدار ٢٠٢٥'),
              ),
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 88 / 116,
                      child: ArchImage(
                        asset: 'assets/images/auth_tailored.jpg',
                        label: l10n.tr('TAILORED', 'مفصّل'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 88 / 116,
                      child: ArchImage(
                        asset: 'assets/images/auth_curation.jpg',
                        label: l10n.tr('CURATION', 'انتقاء'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 88 / 116,
                      child: ArchImage(
                        asset: 'assets/images/auth_fit.jpg',
                        label: l10n.tr('FIT', 'تناسق'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            PillButton(
              label: l10n.tr(
                  'Continue with Email', 'المتابعة بالبريد الإلكتروني'),
              leading: Icon(Icons.mail_outline, size: 18, color: c.onAccent),
              onPressed: () =>
                  Navigator.of(context).pushNamed('/create-account'),
            ),
            const SizedBox(height: 12),
            PillButton(
              label: l10n.tr('Continue as Guest', 'المتابعة كضيف'),
              variant: PillVariant.accent,
              leading: Icon(Icons.person_outline, size: 18, color: c.chipText),
              onPressed: () => Navigator.of(context).pushNamed('/guest'),
            ),
            const SizedBox(height: 22),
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
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.tr('New to StyliQ? ', 'جديد في StyliQ؟ '),
                  style: l10n.style(
                      AppTextStyles.body.copyWith(color: c.textSecondary)),
                ),
                GestureDetector(
                  onTap: () =>
                      Navigator.of(context).pushNamed('/create-account'),
                  child: Text(
                    l10n.tr('Create Account', 'إنشاء حساب'),
                    style: l10n.style(
                        AppTextStyles.link.copyWith(color: c.textPrimary)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: l10n.style(AppTextStyles.body
                    .copyWith(fontSize: 12, color: c.textSecondary)),
                children: [
                  TextSpan(
                      text: l10n.tr('By continuing, you agree to our ',
                          'بالمتابعة، فإنك توافق على ')),
                  TextSpan(
                    text: l10n.tr('Terms of Service', 'شروط الخدمة'),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                      color: c.textPrimary,
                    ),
                  ),
                  TextSpan(text: l10n.tr(' and\n', ' و\n')),
                  TextSpan(
                    text: l10n.tr('Privacy Policy', 'سياسة الخصوصية'),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                      color: c.textPrimary,
                    ),
                  ),
                  const TextSpan(text: '.'),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
