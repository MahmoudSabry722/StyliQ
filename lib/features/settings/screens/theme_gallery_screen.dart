import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:styliq/core/locale/app_strings.dart';
import 'package:styliq/core/theme/app_text_styles.dart';
import 'package:styliq/core/theme/styliq_colors.dart';
import 'package:styliq/core/theme/theme_cubit.dart';
import 'package:styliq/core/widgets/styliq_widgets.dart';
import 'package:styliq/features/settings/screens/appearance_settings_screen.dart';
import 'package:styliq/features/settings/screens/theme_preview_screen.dart';

/// Theme gallery hub — strictly the 3 approved themes:
///   Minimal Beige (default)  •  Classic Dark  •  Cute Pink
class ThemeGalleryScreen extends StatelessWidget {
  const ThemeGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n    = AppL10n.of(context);
    final c       = StyliQColors.of(context);
    final themeId = context.watch<ThemeCubit>().state;

    final (activeName, activeDesc, activePalette) = switch (themeId) {
      StyliQThemeId.minimalBeige => (
          l10n.tr('Minimal Beige', 'بيج هادئ'),
          l10n.tr('Editorial Quiet Luxury', 'فخامة هادئة رفيعة'),
          StyliQColors.minimalBeige,
        ),
      StyliQThemeId.classicDark => (
          l10n.tr('Classic Dark', 'كلاسيكي داكن'),
          l10n.tr('Nocturne Atelier Champagne', 'أتيليه ليلي بلمسة شامبين'),
          StyliQColors.classicDark,
        ),
      StyliQThemeId.cutePink => (
          l10n.tr('Cute Pink', 'وردي ناعم'),
          l10n.tr('Soft Feminine Haute Couture', 'أناقة أنثوية ناعمة'),
          StyliQColors.cutePink,
        ),
    };

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            // ── Top bar ─────────────────────────────────────────────
            Row(children: [
              const BackCircle(),
              Expanded(
                child: Center(
                  child: Text(
                    l10n.tr('Themes', 'السمات'),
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

            // ── Current selection summary ────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: c.accentStrong, width: 1.4),
              ),
              child: Row(children: [
                _Swatch(palette: activePalette),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activeName,
                        style: l10n.style(AppTextStyles.bodyStrong
                            .copyWith(color: c.textPrimary)),
                      ),
                      Text(
                        activeDesc,
                        style: l10n.style(AppTextStyles.body.copyWith(
                            fontSize: 11, color: c.textSecondary)),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: c.chipBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: c.accentStrong,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      l10n.tr('Active', 'نشط'),
                      style: l10n.caps
                          .copyWith(fontSize: 9, color: c.chipText),
                    ),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 24),

            // ── Theme cards ──────────────────────────────────────────
            Text(
              l10n.tr('SELECT THEME', 'اختر السمة'),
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
            const SizedBox(height: 10),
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
            const SizedBox(height: 10),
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
              label: l10n.tr(
                  'Preview Theme on Live Canvas', 'معاينة السمة على الشاشة الحية'),
              variant: PillVariant.primary,
              leading: Icon(Icons.visibility_outlined,
                  size: 18, color: c.onAccent),
              showArrow: true,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ThemePreviewScreen()),
              ),
            ),
            const SizedBox(height: 12),

            PillButton(
              label: l10n.tr(
                  'Open Appearance Settings', 'فتح إعدادات المظهر'),
              variant: PillVariant.white,
              leading: Icon(Icons.tune, size: 18, color: c.textPrimary),
              showArrow: true,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const AppearanceSettingsScreen()),
              ),
            ),
          ],
        ),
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
      width: 60,
      height: 68,
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      padding: const EdgeInsets.all(6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          height: 5,
          width: 30,
          decoration: BoxDecoration(
            color: palette.textPrimary,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(height: 5),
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
                          .copyWith(fontSize: 14, color: c.textPrimary)),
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
                const SizedBox(height: 2),
                Text(
                  tagline,
                  style: l10n.style(AppTextStyles.body
                      .copyWith(fontSize: 11, color: c.textSecondary)),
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
