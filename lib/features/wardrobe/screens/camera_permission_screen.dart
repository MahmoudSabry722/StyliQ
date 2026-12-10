import 'package:flutter/material.dart';
import 'package:styliq/core/locale/app_strings.dart';
import 'package:styliq/core/theme/app_text_styles.dart';
import 'package:styliq/core/theme/styliq_colors.dart';
import 'package:styliq/core/widgets/styliq_widgets.dart';
import 'package:styliq/features/wardrobe/screens/add_new_clothing_screen.dart';

class CameraPermissionScreen extends StatelessWidget {
  const CameraPermissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            const Row(
              children: [
                BackCircle(icon: Icons.close),
                Spacer(),
                LanguageToggle(compact: true),
                SizedBox(width: 8),
                AvatarButton(radius: 16),
              ],
            ),
            const SizedBox(height: 24),
            Center(
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.surface,
                      border: Border.all(color: c.border),
                    ),
                  ),
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: c.accentStrong,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.photo_camera_outlined,
                        size: 28, color: c.onAccent),
                  ),
                  PositionedDirectional(
                    top: -4,
                    end: -4,
                    child: Icon(Icons.auto_awesome,
                        size: 18, color: c.accentStrong),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: ChipPill(
                label: l10n.tr('ATELIER VISION AI', 'رؤية أتيليه الذكاء'),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.tr('Enable Camera for Instant Garment Cataloging',
                  'فعّل الكاميرا لفهرسة الملابس فوراً'),
              style: l10n.style(
                  AppTextStyles.displayMedium.copyWith(color: c.textPrimary)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              l10n.tr(
                'StyliQ utilizes high-precision neural computer vision to analyze fabric weaves, identify precise hex shades, and catalog silhouette structures directly from your studio photographs.',
                'يستخدم StyliQ رؤية حاسوبية دقيقة لتحليل أنسجة الأقمشة وتحديد درجات الألوان وتصنيف القصّات مباشرة من صورك.',
              ),
              style: l10n
                  .style(AppTextStyles.body.copyWith(color: c.textSecondary)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  ArchImage(
                    asset: 'assets/images/wardrobe_blouse.jpg',
                    width: 74,
                    height: 74,
                    label: l10n.tr('COTTON WEAVE', 'نسيج قطني'),
                    circular: true,
                    labelSize: 7,
                  ),
                  const SizedBox(width: 8),
                  ArchImage(
                    asset: 'assets/images/wardrobe_coat.jpg',
                    width: 74,
                    height: 74,
                    label: l10n.tr('SILHOUETTE', 'القصّة'),
                    circular: true,
                    labelSize: 7,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Text(
                            l10n.tr('CHROMA', 'اللون'),
                            style: l10n.caps
                                .copyWith(fontSize: 10, color: c.accentStrong),
                          ),
                          const Spacer(),
                          Icon(Icons.open_in_full,
                              size: 13, color: c.accentStrong),
                        ]),
                        const SizedBox(height: 8),
                        Row(children: [
                          _Dot(c.deepSurface),
                          const SizedBox(width: 5),
                          _Dot(c.accent),
                          const SizedBox(width: 5),
                          _Dot(c.textPrimary),
                        ]),
                        const SizedBox(height: 8),
                        Text(
                          '#C5A880 • 99%',
                          style: AppTextStyles.caps
                              .copyWith(fontSize: 10, color: c.accentStrong),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _FeatureRow(
              icon: Icons.texture,
              title: l10n.tr('Automatic Fabric & Texture Recognition',
                  'التعرّف التلقائي على القماش والملمس'),
              body: l10n.tr(
                'Microscopic grain and weave classification across wool, raw linen, mulberry silk, and denim.',
                'تصنيف دقيق للأنسجة والخامات من الصوف والكتان الطبيعي إلى الحرير والدنيم.',
              ),
            ),
            const SizedBox(height: 10),
            _FeatureRow(
              icon: Icons.palette_outlined,
              title: l10n.tr('Precise Chroma & Color Harmony Extraction',
                  'استخراج دقيق لدرجات الألوان وتناغمها'),
              body: l10n.tr(
                'Accurate hex shade calibration under fluctuating environmental lighting for tailored palette pairings.',
                'معايرة دقيقة لدرجات الألوان في الإضاءات المختلفة لتنسيقات متكاملة.',
              ),
            ),
            const SizedBox(height: 10),
            _FeatureRow(
              icon: Icons.shield_outlined,
              title: l10n.tr(
                  'Encrypted Private Wardrobe Vault', 'خزنة ملابس خاصة مشفرة'),
              badge: l10n.tr('On-Device', 'على الجهاز'),
              body: l10n.tr(
                'All cataloged photos remain strictly confidential and encrypted on your personal device.',
                'تبقى جميع صورك المفهرسة سرية تماماً ومشفرة على جهازك الشخصي.',
              ),
            ),
            const SizedBox(height: 20),
            PillButton(
              label: l10n.tr('Grant Camera Access', 'منح إذن الكاميرا'),
              leading: Icon(Icons.photo_camera_outlined,
                  size: 18, color: c.onAccent),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => const AddNewClothingScreen()),
                );
              },
            ),
            const SizedBox(height: 12),
            PillButton(
              label: l10n.tr('Select Photos from Gallery Instead',
                  'اختيار صور من المعرض بدلاً من ذلك'),
              variant: PillVariant.white,
              leading: Icon(Icons.photo_library_outlined,
                  size: 18, color: c.textPrimary),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => const AddNewClothingScreen()),
                );
              },
            ),
            const SizedBox(height: 14),
            Center(
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.settings_outlined,
                    size: 14, color: c.iconSecondary),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    l10n.tr('Manage Permissions in Device Settings',
                        'إدارة الأذونات من إعدادات الجهاز'),
                    style: l10n.style(AppTextStyles.body
                        .copyWith(fontSize: 12, color: c.textSecondary)),
                  ),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.color);
  final Color color;
  @override
  Widget build(BuildContext context) {
    final c = StyliQColors.of(context);
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: c.border),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.body,
    this.badge,
  });
  final IconData icon;
  final String title;
  final String body;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(color: c.surface, shape: BoxShape.circle),
          child: Icon(icon, size: 18, color: c.accentStrong),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Flexible(
                  child: Text(
                    title,
                    style: l10n.style(AppTextStyles.bodyStrong
                        .copyWith(color: c.textPrimary)),
                  ),
                ),
                if (badge != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: c.chipBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      badge!,
                      style:
                          l10n.caps.copyWith(fontSize: 9, color: c.chipText),
                    ),
                  ),
                ],
              ]),
              const SizedBox(height: 4),
              Text(
                body,
                style: l10n.style(AppTextStyles.body
                    .copyWith(fontSize: 12, color: c.textSecondary)),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}
