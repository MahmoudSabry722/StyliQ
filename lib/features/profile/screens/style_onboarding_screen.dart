import 'package:flutter/material.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/styliq_colors.dart';
import '../../../core/widgets/styliq_widgets.dart';
import '../cubit/profile_cubit.dart';
import '../style_vocabulary.dart';

/// First-run style onboarding: the six house styles, saved on the user's
/// style profile. Shown once per account, right after sign-up or the first
/// sign-in, and reachable again from Style Profile.
class StyleOnboardingScreen extends StatefulWidget {
  const StyleOnboardingScreen({super.key});

  @override
  State<StyleOnboardingScreen> createState() => _StyleOnboardingScreenState();
}

class _StyleOnboardingScreenState extends State<StyleOnboardingScreen> {
  final Set<String> _selected = {};
  bool _saving = false;

  Future<void> _save() async {
    if (_selected.isEmpty || _saving) return;
    final navigator = Navigator.of(context);
    final cubit = maybeReadCubit<ProfileCubit>(context);
    setState(() => _saving = true);
    if (cubit != null) {
      await cubit.saveStyleProfile(
        cubit.state.styleProfile.copyWith(
          preferredStyles: _selected.toList(growable: false),
          styleOnboardingCompleted: true,
        ),
      );
    }
    if (!mounted) return;
    navigator.pushNamedAndRemoveUntil('/home', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            const StyliQTopBar(),
            const SizedBox(height: 20),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ChipPill(
                label: l10n.tr('YOUR STYLE SIGNATURE', 'بصمتك الأسلوبية'),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.tr('How do you like to dress?', 'بتحبي تلبسي إزاي؟'),
              style: l10n.style(
                AppTextStyles.displayMedium.copyWith(color: c.textPrimary),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.tr(
                'Pick the styles that feel like you. StyliQ uses them to shape every outfit suggestion.',
                'اختاري الستايلات اللي بتمثلك. StyliQ بيستخدمها في كل اقتراح إطلالة.',
              ),
              style: l10n.style(
                AppTextStyles.body.copyWith(color: c.textSecondary),
              ),
            ),
            const SizedBox(height: 20),
            LayoutBuilder(
              builder: (context, constraints) {
                final cardWidth = (constraints.maxWidth - 12) / 2;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final (style, icon)
                        in StyleVocabulary.onboardingStyles)
                      SizedBox(
                        width: cardWidth,
                        child: _StyleCard(
                          label: StyleVocabulary.label(l10n, style),
                          icon: icon,
                          selected: _selected.contains(style),
                          onTap: () => setState(() {
                            if (_selected.contains(style)) {
                              _selected.remove(style);
                            } else {
                              _selected.add(style);
                            }
                          }),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.info_outline, size: 13, color: c.iconSecondary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.tr(
                      'You can change these any time in Style Profile.',
                      'تقدري تغيريها في أي وقت من ملف الأناقة.',
                    ),
                    style: l10n.style(
                      AppTextStyles.body.copyWith(
                        fontSize: 11,
                        color: c.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            PillButton(
              label: _saving
                  ? l10n.tr('Saving…', 'جارٍ الحفظ…')
                  : l10n.tr('Continue', 'متابعة'),
              showArrow: true,
              onPressed:
                  _selected.isEmpty || _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _StyleCard extends StatelessWidget {
  const _StyleCard({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
        decoration: BoxDecoration(
          color: selected ? c.accentStrong : c.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? c.accentStrong : c.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 26,
              color: selected ? c.onAccent : c.accentStrong,
            ),
            const SizedBox(height: 10),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: l10n.style(
                AppTextStyles.bodyStrong.copyWith(
                  fontSize: 13,
                  color: selected ? c.onAccent : c.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Icon(
              selected ? Icons.check_circle : Icons.circle_outlined,
              size: 15,
              color: selected ? c.onAccent : c.border,
            ),
          ],
        ),
      ),
    );
  }
}
