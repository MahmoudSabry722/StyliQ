import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/locale/locale_cubit.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/styliq_colors.dart';
import '../../../core/widgets/styliq_widgets.dart';

/// Language Selection — Figma node 2-4322.
/// Wired to LocaleCubit for full EN / AR directionality and strings.
class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n     = AppL10n.of(context);
    final c        = StyliQColors.of(context);
    final isArabic = l10n.isArabic;
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).maybePop(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.card,
                      border: Border.all(color: c.border),
                    ),
                    child: Icon(Icons.arrow_back,
                        size: 18, color: c.textPrimary),
                  ),
                ),
                const Expanded(
                    child: Center(
                        child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: StyliQLogo(size: 20)))),
                GestureDetector(
                  onTap: () => Navigator.of(context).maybePop(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.card,
                      border: Border.all(color: c.border),
                    ),
                    child: Icon(Icons.close, size: 17, color: c.textPrimary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: c.chipBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome,
                          size: 13, color: c.accentStrong),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          l10n.tr('LOCALE PREFERENCES', 'تفضيلات اللغة'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: l10n.caps.copyWith(color: c.chipText),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              l10n.tr('Select Your Language', 'اختر لغتك'),
              style: l10n.style(AppTextStyles.headlineSerif
                  .copyWith(fontSize: 28, color: c.textPrimary)),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.tr(
                'Customize your StyliQ experience. You can switch between English and Arabic anytime in settings or the top header.',
                'خصّص تجربتك في StyliQ. يمكنك التبديل بين الإنجليزية والعربية في أي وقت من الإعدادات أو الشريط العلوي.',
              ),
              style: l10n.style(AppTextStyles.body.copyWith(
                  fontSize: 13, color: c.textSecondary, height: 1.45)),
            ),
            const SizedBox(height: 16),
            _LanguageCard(
              selected: !isArabic,
              badge: 'Aa',
              title: 'English',
              subtitle: l10n.tr('Default (Left to Right)',
                  'الافتراضية (من اليسار إلى اليمين)'),
              previewLabel: 'LIVE PREVIEW',
              previewTitle: 'Curated Atelier Capsules',
              previewBody:
                  'Precision styling attuned to your seasonal silhouette and aesthetic sensibility.',
              onTap: () => context.read<LocaleCubit>().setArabic(false),
            ),
            const SizedBox(height: 12),
            _LanguageCard(
              selected: isArabic,
              badge: 'ض',
              title: 'العربية',
              subtitle: 'تجربة كاملة من اليمين إلى اليسار (RTL)',
              previewLabel: 'معاينة حية للمظهر',
              previewTitle: 'تشكيلات راقية مصممة لك',
              previewBody:
                  'تنسيق ذكي فائق الدقة ينسجم مع أناقتك الفريدة وينبض ذوقك في كل مناسبة.',
              rtlPreview: true,
              onTap: () => context.read<LocaleCubit>().setArabic(true),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: c.card,
                    child: Icon(Icons.settings_outlined,
                        size: 15, color: c.accentStrong),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.tr('Native Typographic Rhythm',
                              'إيقاع طباعي أصيل'),
                          style: l10n.style(AppTextStyles.bodyStrong.copyWith(
                              fontSize: 14.5, color: c.textPrimary)),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          l10n.tr(
                            'StyliQ automatically adapts typography, layouts, and direction to provide an authentic native reading rhythm.',
                            'يتكيّف StyliQ تلقائياً مع الخطوط والتخطيطات واتجاه القراءة لتقديم تجربة طبيعية ومريحة.',
                          ),
                          style: l10n.style(AppTextStyles.body.copyWith(
                              fontSize: 12,
                              color: c.textSecondary,
                              height: 1.4)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 54,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: c.accentStrong,
                  foregroundColor: c.onAccent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(27)),
                ),
                onPressed: () => Navigator.of(context).maybePop(),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        l10n.tr('Save & Continue', 'حفظ ومتابعة'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: l10n.style(
                            AppTextStyles.button.copyWith(color: c.onAccent)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.arrow_forward, size: 16, color: c.onAccent),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                l10n.tr(
                  'Instant bi-directional synchronization active across all devices',
                  'المزامنة الفورية ثنائية الاتجاه مفعّلة عبر جميع الصفحات',
                ),
                textAlign: TextAlign.center,
                style: l10n.style(AppTextStyles.label
                    .copyWith(fontSize: 10.5, color: c.textSecondary)),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.selected,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.previewLabel,
    required this.previewTitle,
    required this.previewBody,
    required this.onTap,
    this.rtlPreview = false,
  });

  final bool selected;
  final String badge;
  final String title;
  final String subtitle;
  final String previewLabel;
  final String previewTitle;
  final String previewBody;
  final VoidCallback onTap;
  final bool rtlPreview;

  @override
  Widget build(BuildContext context) {
    final c = StyliQColors.of(context);
    final previewFont = rtlPreview ? AppTextStyles.arabic : null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? c.accentStrong : c.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: c.surface,
                  child: Text(
                    badge,
                    style: AppTextStyles.bodyStrong.copyWith(
                      fontSize: 14,
                      color: c.textPrimary,
                      fontFamily: previewFont,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.bodyStrong.copyWith(
                          fontSize: 15.5,
                          color: c.textPrimary,
                          fontFamily: previewFont,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: AppTextStyles.body.copyWith(
                          fontSize: 11,
                          color: c.textSecondary,
                          fontFamily: rtlPreview ? AppTextStyles.arabic : null,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? c.accentStrong : Colors.transparent,
                    border: Border.all(
                      color: selected ? c.accentStrong : c.border,
                      width: 1.6,
                    ),
                  ),
                  child: selected
                      ? Icon(Icons.check, size: 14, color: c.onAccent)
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Directionality(
                textDirection:
                    rtlPreview ? TextDirection.rtl : TextDirection.ltr,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_awesome,
                            size: 11, color: c.accentStrong),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            previewLabel,
                            style: AppTextStyles.caps.copyWith(
                              fontSize: 9.5,
                              color: c.accentStrong,
                              fontFamily: previewFont,
                              letterSpacing: rtlPreview ? 0 : 1.6,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      previewTitle,
                      style: AppTextStyles.headlineSerif.copyWith(
                        fontSize: 19,
                        color: c.textPrimary,
                        fontFamily: previewFont,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      previewBody,
                      style: AppTextStyles.body.copyWith(
                        fontSize: 12,
                        color: c.textSecondary,
                        height: 1.45,
                        fontFamily: previewFont,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
