import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/styliq_colors.dart';
import '../../../core/widgets/styliq_widgets.dart';
import '../cubit/auth_cubit.dart';
import '../post_auth_navigation.dart';

/// Guest Mode (Figma: Guest Mode Screen, node 30-714).
class GuestModeScreen extends StatelessWidget {
  const GuestModeScreen({super.key});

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
            const SizedBox(height: 24),
            const Center(
              child: MonogramEmblem(diameter: 64, withSparkle: true),
            ),
            const SizedBox(height: 14),
            Center(
              child: Text(
                l10n.tr('STYLIQ ATELIER PREVIEW', 'معاينة أتيليه StyliQ'),
                style: l10n.style(TextStyle(
                  fontFamily: AppTextStyles.sans,
                  fontSize: 11,
                  letterSpacing: 3,
                  color: c.accentStrong,
                  fontWeight: FontWeight.w600,
                )),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.tr('Explore as Guest', 'استكشف كضيف'),
              textAlign: TextAlign.center,
              style: l10n.style(
                  AppTextStyles.displayMedium.copyWith(color: c.textPrimary)),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.tr(
                'Experience the StyliQ atelier before creating an account. Browse curated looks, try demo outfit formulas, and test our AI color matching.',
                'جرّب أتيليه StyliQ قبل إنشاء حساب. تصفح الإطلالات المختارة، وجرّب تنسيقات تجريبية وتناغم الألوان الذكي.',
              ),
              textAlign: TextAlign.center,
              style: l10n
                  .style(AppTextStyles.body.copyWith(color: c.textSecondary)),
            ),
            const SizedBox(height: 22),
            _GuestCard(
              icon: Icons.menu_book_outlined,
              title: l10n.tr(
                  'Browse Curated Capsules', 'تصفّح الكبسولات المختارة'),
              tag: l10n.tr('Archive', 'أرشيف'),
              body: l10n.tr(
                'Full public archive with season runway edits, micro-trends, and timeless foundations.',
                'أرشيف عام شامل مع تنسيقات المواسم والأساسيات الخالدة.',
              ),
            ),
            const SizedBox(height: 12),
            _GuestCard(
              icon: Icons.auto_awesome,
              title: l10n.tr('Try AI Styling Demo', 'جرّب التنسيق الذكي'),
              tag: l10n.tr('Demo', 'تجربة'),
              body: l10n.tr(
                'Preview static sample garment combinations. Real AI styling arrives with the team backend.',
                'استعرض أمثلة لتنسيق القطع. يتم ربط التنسيق الحي عند توصيل الخادم.',
              ),
            ),
            const SizedBox(height: 12),
            _GuestCard(
              icon: Icons.checkroom,
              title: l10n.tr(
                  'Preview Wardrobe Organizer', 'معاينة منظم الخزانة'),
              tag: l10n.tr('Demo', 'تجربة'),
              body: l10n.tr(
                'Explore virtual closet racks, fabric analytics, and dynamic category tags.',
                'استكشف الخزانة الافتراضية وتحليلات الأقمشة وتصنيفات القطع.',
              ),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    l10n.tr('FEATURED LOOK PREVIEWS', 'إطلالات مميزة للمعاينة'),
                    style: l10n.caps.copyWith(color: c.accentStrong),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    l10n.tr('Updated daily', 'تُحدّث يومياً'),
                    style: l10n.style(TextStyle(
                      fontFamily: AppTextStyles.sans,
                      fontSize: 12,
                      color: c.textSecondary,
                    )),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 96 / 128,
                    child: ArchImage(
                      asset: 'assets/images/guest_beige.jpg',
                      label: l10n.tr('Marigold Tracksuit', 'طقم ماريجولد'),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 96 / 128,
                    child: ArchImage(
                      asset: 'assets/images/guest_drapes.jpg',
                      label: l10n.tr('Pink Wool Coat', 'معطف صوف وردي'),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 96 / 128,
                    child: ArchImage(
                      asset: 'assets/images/guest_noir.jpg',
                      label: l10n.tr('Red Tee & Jacket', 'جاكيت أسود وقميص'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 18, color: c.accentStrong),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.tr(
                        'Note: Synchronizing personal garments and saving custom lookbooks requires an account.',
                        'ملاحظة: مزامنة ملابسك الشخصية وحفظ إطلالاتك يتطلبان إنشاء حساب.',
                      ),
                      style: l10n.style(
                          AppTextStyles.body.copyWith(color: c.textSecondary)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            BlocConsumer<AuthCubit, AuthState>(
              listener: (context, state) {
                if (state.status == AuthStatus.guest) {
                  // Guest data is its own account: reload everything so no
                  // data from the account that was open before stays on screen.
                  final navigator = Navigator.of(context);
                  reloadAccountScopedData(context).then((_) {
                    navigator.pushNamedAndRemoveUntil('/home', (r) => false);
                  });
                }
              },
              builder: (context, state) => PillButton(
                label: state.status == AuthStatus.submitting
                    ? l10n.tr('Entering…', 'جارٍ الدخول…')
                    : l10n.tr('Continue as Guest', 'المتابعة كضيف'),
                showArrow: true,
                onPressed: state.status != AuthStatus.submitting
                    ? () => context.read<AuthCubit>().continueAsGuest()
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            PillButton(
              label: l10n.tr('Create an Account', 'إنشاء حساب'),
              variant: PillVariant.surface,
              leading:
                  Icon(Icons.person_add_alt, size: 18, color: c.textPrimary),
              onPressed: () =>
                  Navigator.of(context).pushNamed('/create-account'),
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.tr('Log In to Sync Data ', 'سجّل الدخول لمزامنة بياناتك '),
                  style: l10n.style(
                      AppTextStyles.body.copyWith(color: c.textSecondary)),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pushNamed('/login'),
                  child: Icon(Icons.lock_outline,
                      size: 14, color: c.iconSecondary),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _GuestCard extends StatelessWidget {
  const _GuestCard({
    required this.icon,
    required this.title,
    required this.tag,
    required this.body,
  });
  final IconData icon;
  final String title, tag, body;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: c.chipBg,
            child: Icon(icon, size: 20, color: c.accentStrong),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: l10n.style(AppTextStyles.bodyStrong
                            .copyWith(fontSize: 15, color: c.textPrimary)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: c.chipBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        tag,
                        style: l10n.caps
                            .copyWith(fontSize: 9, color: c.chipText),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  body,
                  style: l10n.style(
                      AppTextStyles.body.copyWith(color: c.textSecondary)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
