import 'package:flutter/material.dart';
import 'package:styliq/core/locale/app_strings.dart';
import 'package:styliq/core/theme/app_text_styles.dart';
import 'package:styliq/core/theme/styliq_colors.dart';
import 'package:styliq/core/widgets/styliq_widgets.dart';
import 'package:styliq/features/wardrobe/screens/my_wardrobe_screen.dart';

class NetworkErrorScreen extends StatefulWidget {
  const NetworkErrorScreen({super.key});

  @override
  State<NetworkErrorScreen> createState() => _NetworkErrorScreenState();
}

class _NetworkErrorScreenState extends State<NetworkErrorScreen> {
  bool _retrying = false;

  Future<void> _retry(AppL10n l10n) async {
    setState(() => _retrying = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _retrying = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.tr(
          'Still offline (demo): reconnect the network to sync the vault.',
          'لا يزال غير متصل (تجريبي): أعد الاتصال بالشبكة لمزامنة الخزنة.',
        )),
      ),
    );
  }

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
            Row(
              children: [
                const BackCircle(icon: Icons.close),
                const SizedBox(width: 8),
                Expanded(
                  child: Center(
                    child: Text(
                      l10n.tr('Atelier Connection', 'اتصال الأتيليه'),
                      style: l10n.style(AppTextStyles.bodyStrong
                          .copyWith(color: c.textPrimary)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const LanguageToggle(compact: true),
              ],
            ),
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: c.chipBg,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.bolt, size: 12, color: c.chipText),
                  const SizedBox(width: 4),
                  Text(
                    l10n.tr('CACHED SYNC', 'مزامنة مخبأة'),
                    style: l10n.caps.copyWith(fontSize: 9, color: c.chipText),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.surface,
                  border: Border.all(color: c.border),
                ),
                child: Center(
                  child: Icon(Icons.wifi_off_rounded,
                      size: 52, color: c.accentStrong),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: ChipPill(
                label: l10n.tr('SYSTEM OFFLINE • TELEMETRY PAUSED',
                    'النظام غير متصل • توقف التحديث'),
                icon: Icons.sensors_off,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.tr('Wardrobe Vault Disconnected', 'انقطع اتصال خزنة الملابس'),
              style: l10n.style(
                  AppTextStyles.displayMedium.copyWith(color: c.textPrimary)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              l10n.tr(
                'Unable to reach the StyliQ neural styling servers. Please check your cellular data or Wi-Fi connection to synchronize your capsule and generate live outfit recommendations.',
                'تعذر الوصول إلى خوادم التنسيق الذكي لـ StyliQ. يرجى التحقق من اتصال الإنترنت لمزامنة كبسولتك وإنشاء التوصيات.',
              ),
              style: l10n
                  .style(AppTextStyles.body.copyWith(color: c.textSecondary)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: c.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: c.chipBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.check_circle_outline,
                          size: 18, color: c.accentStrong),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.tr('Offline Mode Active',
                            'وضع عدم الاتصال مفعّل'),
                        style: l10n.style(AppTextStyles.bodyStrong
                            .copyWith(color: c.textPrimary)),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        l10n.tr('Synced 14m ago', 'متزامن منذ ١٤ د'),
                        style: l10n.caps
                            .copyWith(fontSize: 9, color: c.accentStrong),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  Text(
                    l10n.tr(
                      'You can still view your 148 locally archived wardrobe pieces and previously downloaded outfit formulas.',
                      'لا يزال بإمكانك عرض قطع خزانتك الـ ١٤٨ المحفوظة محلياً وتنسيقات الإطلالات السابقة.',
                    ),
                    style: l10n.style(
                        AppTextStyles.body.copyWith(color: c.textSecondary)),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: ArchImage(
                          asset: 'assets/images/wardrobe_coat.jpg',
                          height: 118,
                          label: l10n.tr('UTILITY COAT', 'معطف عملي'),
                          circular: true,
                          labelSize: 8,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ArchImage(
                          asset: 'assets/images/wardrobe_blouse.jpg',
                          height: 118,
                          label: l10n.tr('WHITE TEE', 'تيشيرت أبيض'),
                          circular: true,
                          labelSize: 8,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ArchImage(
                          asset: 'assets/images/wardrobe_bag.jpg',
                          height: 118,
                          label: l10n.tr('ATELIER TOTE', 'حقيبة الأتيليه'),
                          circular: true,
                          labelSize: 8,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            PillButton(
              label: _retrying
                  ? l10n.tr('Retrying…', 'جارٍ إعادة المحاولة…')
                  : l10n.tr('Try Reconnecting', 'إعادة محاولة الاتصال'),
              leading: Icon(Icons.refresh, size: 18, color: c.onAccent),
              onPressed: _retrying ? null : () => _retry(l10n),
            ),
            const SizedBox(height: 12),
            PillButton(
              label: l10n.tr('Explore Cached Wardrobe',
                  'استكشف الخزانة المحفوظة'),
              variant: PillVariant.white,
              leading: Icon(Icons.checkroom, size: 18, color: c.textPrimary),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MyWardrobeScreen()),
                );
              },
            ),
            const SizedBox(height: 20),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: c.accentStrong,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l10n.tr('Paris Atelier Neural Node',
                          'عقدة أتيليه باريس الذكية'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: l10n.caps
                          .copyWith(fontSize: 9, color: c.accentStrong),
                    ),
                  ),
                ]),
                const SizedBox(height: 4),
                Text(
                  l10n.tr('Server Status: Operational • Retry Code #STQ-408',
                      'حالة الخادم: متاح • رمز المحاولة #STQ-408'),
                  style: l10n.style(AppTextStyles.body
                      .copyWith(fontSize: 11, color: c.textSecondary)),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
