import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:styliq/core/locale/app_strings.dart';
import 'package:styliq/core/theme/app_text_styles.dart';
import 'package:styliq/core/theme/styliq_colors.dart';
import 'package:styliq/core/theme/theme_cubit.dart';
import 'package:styliq/core/widgets/styliq_widgets.dart';
import 'package:styliq/features/settings/screens/theme_preview_screen.dart';

/// Lets the user choose between the three approved StyliQ themes:
///   • Minimal Beige (Default)
///   • Classic Dark
///   • Cute Pink
class AppearanceSettingsScreen extends StatelessWidget {
  const AppearanceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n    = AppL10n.of(context);
    final c       = StyliQColors.of(context);
    final themeId = context.watch<ThemeCubit>().state;

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            // ── Top bar ───────────────────────────────────────────────
            Row(children: [
              const BackCircle(),
              Expanded(
                child: Center(
                  child: Text(
                    l10n.tr('Appearance', 'المظهر'),
                    style: l10n.style(AppTextStyles.bodyStrong
                        .copyWith(color: c.textPrimary)),
                  ),
                ),
              ),
              const LanguageToggle(compact: true),
              const SizedBox(width: 8),
              const AvatarButton(radius: 16),
            ]),
            const SizedBox(height: 20),

            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ChipPill(
                label: l10n.tr('ATELIER APPEARANCE', 'مظهر الأتيليه'),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.tr('Choose Your Theme', 'اختر سمتك المفضلة'),
              style: l10n.style(AppTextStyles.displayMedium
                  .copyWith(color: c.textPrimary)),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.tr(
                'Select one of StyliQ\'s curated visual identities. Changes apply instantly everywhere.',
                'اختر إحدى الهويات البصرية المعتمدة في StyliQ. تُطبّق التغييرات فوراً على كل الشاشات.',
              ),
              style: l10n.style(AppTextStyles.body
                  .copyWith(color: c.textSecondary)),
            ),
            const SizedBox(height: 22),

            // ── Approved 3 Themes ─────────────────────────────────────
            Text(
              l10n.tr('APPROVED THEMES', 'السمات المعتمدة'),
              style: l10n.caps.copyWith(color: c.accentStrong),
            ),
            const SizedBox(height: 10),
            _ThemeCard(
              id: StyliQThemeId.minimalBeige,
              name: l10n.tr('Minimal Beige', 'بيج هادئ'),
              tagline: l10n.tr('Editorial Quiet Luxury', 'فخامة هادئة رفيعة'),
              isDefault: true,
              palette: StyliQColors.minimalBeige,
              selected: themeId == StyliQThemeId.minimalBeige,
              c: c,
              l10n: l10n,
            ),
            const SizedBox(height: 12),
            _ThemeCard(
              id: StyliQThemeId.classicDark,
              name: l10n.tr('Classic Dark', 'كلاسيكي داكن'),
              tagline: l10n.tr('Nocturne Atelier Champagne', 'أتيليه ليلي بلمسة شامبين'),
              isDefault: false,
              palette: StyliQColors.classicDark,
              selected: themeId == StyliQThemeId.classicDark,
              c: c,
              l10n: l10n,
            ),
            const SizedBox(height: 12),
            _ThemeCard(
              id: StyliQThemeId.cutePink,
              name: l10n.tr('Cute Pink', 'وردي ناعم'),
              tagline: l10n.tr('Soft Feminine Haute Couture', 'أناقة أنثوية ناعمة'),
              isDefault: false,
              palette: StyliQColors.cutePink,
              selected: themeId == StyliQThemeId.cutePink,
              c: c,
              l10n: l10n,
            ),
            const SizedBox(height: 22),

            PillButton(
              label: l10n.tr('Preview Active Theme', 'معاينة السمة الحالية'),
              variant: PillVariant.white,
              leading: Icon(Icons.visibility_outlined,
                  size: 18, color: c.textPrimary),
              showArrow: true,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ThemePreviewScreen()),
              ),
            ),
            const SizedBox(height: 20),

            // ── Info banner ───────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: c.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 16, color: c.accentStrong),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.tr(
                        'Changes apply immediately across all screens. Your selection is saved automatically.',
                        'تُطبَّق التغييرات فوراً على جميع الشاشات وتُحفظ تلقائياً.',
                      ),
                      style: l10n.style(AppTextStyles.body
                          .copyWith(fontSize: 12, color: c.textSecondary)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({
    required this.id,
    required this.name,
    required this.tagline,
    required this.isDefault,
    required this.palette,
    required this.selected,
    required this.c,
    required this.l10n,
  });

  final StyliQThemeId id;
  final String name;
  final String tagline;
  final bool isDefault;
  final StyliQColors palette;
  final bool selected;
  final StyliQColors c;
  final AppL10n l10n;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.read<ThemeCubit>().setThemeId(id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? c.accentStrong : c.border,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(children: [
          _Swatch(palette: palette),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Flexible(
                    child: Text(
                      name,
                      style: l10n.style(AppTextStyles.bodyStrong
                          .copyWith(fontSize: 14.5, color: c.textPrimary)),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isDefault) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: c.chipBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        l10n.tr('Default', 'افتراضي'),
                        style: l10n.caps
                            .copyWith(fontSize: 8, color: c.chipText),
                      ),
                    ),
                  ],
                ]),
                const SizedBox(height: 3),
                Text(
                  tagline,
                  style: l10n.style(AppTextStyles.body
                      .copyWith(fontSize: 11.5, color: c.textSecondary)),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (selected)
            Icon(Icons.check_circle_rounded, size: 22, color: c.accentStrong)
          else
            Icon(Icons.radio_button_off, size: 22, color: c.border),
        ]),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.palette});
  final StyliQColors palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 68,
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      padding: const EdgeInsets.all(7),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          height: 5,
          width: 32,
          decoration: BoxDecoration(
            color: palette.textPrimary,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 18,
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: palette.border),
          ),
        ),
        const SizedBox(height: 5),
        Container(
          height: 12,
          decoration: BoxDecoration(
            color: palette.accentStrong,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      ]),
    );
  }
}
