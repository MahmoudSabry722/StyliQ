import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:styliq/core/locale/app_strings.dart';
import 'package:styliq/core/theme/app_text_styles.dart';
import 'package:styliq/core/theme/styliq_colors.dart';
import 'package:styliq/core/theme/theme_cubit.dart';
import 'package:styliq/core/widgets/styliq_widgets.dart';

/// Live canvas preview — lets the user inspect and switch between the three
/// approved themes in real time.
class ThemePreviewScreen extends StatelessWidget {
  const ThemePreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n    = AppL10n.of(context);
    final themeId = context.watch<ThemeCubit>().state;
    final c       = StyliQColors.of(context);

    final themeName = switch (themeId) {
      StyliQThemeId.minimalBeige => l10n.tr('Minimal Beige', 'بيج هادئ'),
      StyliQThemeId.classicDark  => l10n.tr('Classic Dark', 'كلاسيكي داكن'),
      StyliQThemeId.cutePink     => l10n.tr('Cute Pink', 'وردي ناعم'),
    };

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            // ── Top bar ─────────────────────────────────────────────
            Row(children: [
              const BackCircle(),
              Expanded(
                child: Center(
                  child: Text(
                    l10n.tr('Theme Preview', 'معاينة السمة'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: l10n.style(AppTextStyles.bodyStrong
                        .copyWith(color: c.textPrimary)),
                  ),
                ),
              ),
              const LanguageToggle(compact: true),
              const SizedBox(width: 8),
              const AvatarButton(radius: 16),
            ]),
            const SizedBox(height: 16),

            // ── Quick 3-theme switcher ───────────────────────────────
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: c.border),
              ),
              child: Row(children: [
                _themeSwitch(
                  context, c, l10n,
                  StyliQThemeId.minimalBeige,
                  l10n.tr('Minimal Beige', 'بيج هادئ'),
                  themeId == StyliQThemeId.minimalBeige,
                ),
                _themeSwitch(
                  context, c, l10n,
                  StyliQThemeId.classicDark,
                  l10n.tr('Classic Dark', 'كلاسيكي داكن'),
                  themeId == StyliQThemeId.classicDark,
                ),
                _themeSwitch(
                  context, c, l10n,
                  StyliQThemeId.cutePink,
                  l10n.tr('Cute Pink', 'وردي ناعم'),
                  themeId == StyliQThemeId.cutePink,
                ),
              ]),
            ),
            const SizedBox(height: 14),

            // ── Preview banner ───────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: c.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Icon(Icons.auto_awesome, size: 15, color: c.accentStrong),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${l10n.tr('Previewing:', 'معاينة:')} $themeName',
                        style: l10n.style(AppTextStyles.bodyStrong
                            .copyWith(color: c.textPrimary)),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 6),
                  Text(
                    l10n.tr(
                      'Live canvas showing how cards, typography, and accents adapt to this theme.',
                      'معاينة حية لكيفية تكيّف البطاقات والنصوص والألوان مع هذه السمة.',
                    ),
                    style: l10n.style(AppTextStyles.body
                        .copyWith(fontSize: 12, color: c.textSecondary)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ── Fake tab bar ─────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: c.border),
              ),
              child: Row(children: [
                _seg(c, l10n, l10n.tr('Home', 'الرئيسية'), true),
                _seg(c, l10n, l10n.tr('Wardrobe', 'الخزانة'), false),
                _seg(c, l10n, l10n.tr('Profile', 'حسابي'), false),
                _seg(c, l10n, l10n.tr('Settings', 'الإعدادات'), false),
              ]),
            ),
            const SizedBox(height: 14),

            // ── Mock home card ───────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: c.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                      child: Text(
                        l10n.tr('ATELIER DAILY', 'الأتيليه اليومي'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: l10n.caps
                            .copyWith(fontSize: 9, color: c.accentStrong),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: c.chipBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        l10n.tr('Live Palette', 'لوحة حية'),
                        style: l10n.caps
                            .copyWith(fontSize: 8, color: c.chipText),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 6),
                  Text(
                    l10n.tr('Good Morning, Alex', 'صباح الخير، أليكس'),
                    style: l10n.style(AppTextStyles.headlineSerif
                        .copyWith(color: c.textPrimary, fontSize: 20)),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(children: [
                      const ArchImage(
                        asset: 'assets/images/wardrobe_coat.jpg',
                        width: 52,
                        height: 64,
                        circular: true,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.tr("TODAY'S PICK", 'اختيار اليوم'),
                              style: l10n.caps
                                  .copyWith(fontSize: 8, color: c.accentStrong),
                            ),
                            Text(
                              l10n.tr('Utility Coat & Knit', 'معطف عملي وكنزة'),
                              style: l10n.style(AppTextStyles.bodyStrong
                                  .copyWith(fontSize: 13, color: c.textPrimary)),
                            ),
                            Text(
                              l10n.tr('98% Match', '٩٨٪ تطابق'),
                              style: l10n.style(AppTextStyles.body.copyWith(
                                  fontSize: 11, color: c.textSecondary)),
                            ),
                          ],
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                      child: _stat(
                        c, l10n,
                        l10n.tr('Palette', 'لوحة الألوان'),
                        l10n.tr('Synced', 'متزامنة'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _stat(
                        c, l10n,
                        l10n.tr('Stylist', 'المنسق'),
                        l10n.tr('Active', 'نشط'),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    height: 46,
                    decoration: BoxDecoration(
                      color: c.accentStrong,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          l10n.tr('Generate Ensemble →', 'أنشئ الإطلالة ←'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: l10n.style(AppTextStyles.button
                              .copyWith(color: c.onAccent, fontSize: 14)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Palette breakdown ─────────────────────────────────────
            Row(children: [
              Expanded(
                child: Text(
                  l10n.tr('Palette Breakdown', 'تفصيل لوحة الألوان'),
                  overflow: TextOverflow.ellipsis,
                  style: l10n.style(AppTextStyles.bodyStrong
                      .copyWith(fontSize: 16, color: c.textPrimary)),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.tr('TONAL MAP', 'خريطة الدرجات'),
                style: l10n.caps.copyWith(fontSize: 9, color: c.accentStrong),
              ),
            ]),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: c.border),
              ),
              child: Column(children: [
                _toneRow(l10n, c, l10n.tr('Background', 'الخلفية'), c.background),
                const SizedBox(height: 8),
                _toneRow(l10n, c, l10n.tr('Card', 'البطاقة'), c.card),
                const SizedBox(height: 8),
                _toneRow(l10n, c, l10n.tr('Surface', 'السطح'), c.surface),
                const SizedBox(height: 8),
                _toneRow(l10n, c, l10n.tr('Accent', 'التمييز'), c.accent),
                const SizedBox(height: 8),
                _toneRow(l10n, c, l10n.tr('Strong Accent', 'تمييز قوي'), c.accentStrong),
                const SizedBox(height: 8),
                _toneRow(l10n, c, l10n.tr('Primary Text', 'النص الرئيسي'), c.textPrimary),
              ]),
            ),
            const SizedBox(height: 18),
          ],
        ),
      ),
    );
  }

  Widget _themeSwitch(
    BuildContext context,
    StyliQColors c,
    AppL10n l10n,
    StyliQThemeId id,
    String label,
    bool active,
  ) =>
      Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => context.read<ThemeCubit>().setThemeId(id),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
            decoration: BoxDecoration(
              color: active ? c.accentStrong : Colors.transparent,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: l10n.style(AppTextStyles.label.copyWith(
                fontSize: 11.5,
                color: active ? c.onAccent : c.textSecondary,
              )),
            ),
          ),
        ),
      );

  Widget _seg(StyliQColors c, AppL10n l10n, String label, bool active) =>
      Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active ? c.card : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: l10n.style(AppTextStyles.label.copyWith(
              fontSize: 12,
              color: active ? c.textPrimary : c.textSecondary,
            )),
          ),
        ),
      );

  Widget _stat(StyliQColors c, AppL10n l10n, String k, String v) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(k, style: l10n.caps.copyWith(fontSize: 8, color: c.accentStrong)),
          const SizedBox(height: 2),
          Text(
            v,
            style: l10n.style(AppTextStyles.label
                .copyWith(fontSize: 12, color: c.textPrimary)),
          ),
        ]),
      );

  Widget _toneRow(AppL10n l10n, StyliQColors c, String name, Color color) =>
      Row(children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: c.border),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            name,
            style: l10n.style(AppTextStyles.label
                .copyWith(fontSize: 13, color: c.textPrimary)),
          ),
        ),
        Text(
          '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
          style: AppTextStyles.caps
              .copyWith(fontSize: 10, color: c.textSecondary),
        ),
      ]);
}
