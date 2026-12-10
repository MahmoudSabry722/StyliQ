import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/data/mock_profile.dart';
import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/styliq_colors.dart';
import '../../../core/theme/theme_cubit.dart';
import '../../../core/widgets/styliq_image.dart';
import '../../../core/widgets/styliq_widgets.dart';
import '../../home/screens/home_screen.dart' show StyliQBottomNav, StyliQTab;
import '../../notifications/screens/notifications_screen.dart';
import '../../settings/screens/appearance_settings_screen.dart';
import '../../settings/screens/main_settings_screen.dart';
import '../../wardrobe/cubit/wardrobe_cubit.dart';
import '../../wardrobe/screens/empty_favorites_screen.dart';
import '../../wardrobe/screens/my_wardrobe_screen.dart';
import '../cubit/profile_cubit.dart';
import '../style_vocabulary.dart';
import 'edit_profile_screen.dart';
import 'language_selection_screen.dart';
import 'my_style_profile_screen.dart';

/// Profile — Figma node 2-6240.
/// Static mock profile; no live services.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _openEdit() async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const EditProfileScreen()));
    setState(() {}); // reflect saved mock edits
  }

  @override
  Widget build(BuildContext context) {
    final l10n         = AppL10n.of(context);
    final c            = StyliQColors.of(context);
    final themeId      = context.watch<ThemeCubit>().state;
    final profileState = maybeWatchCubit<ProfileCubit>(context)?.state;
    final wardrobeState = maybeWatchCubit<WardrobeCubit>(context)?.state;
    final profile      = profileState?.profile;
    final styleProfile = profileState?.styleProfile;
    final userName     = profile?.name ?? MockProfile.name;
    final userEmail    = profile?.email ?? MockProfile.email;
    final avatarPath   = profile?.avatarPath;
    final totalPieces  = wardrobeState?.stats.totalItems ?? 4;
    final savedCount   = (wardrobeState?.stats.savedOutfitsCount ?? 0) +
        (wardrobeState?.stats.favoriteItemsCount ?? 0);
    final wearRatio    = totalPieces > 0
        ? '${((wardrobeState?.items.where((i) => i.wearCount > 0).length ?? totalPieces) * 100 / totalPieces).round()}%'
        : '0%';
    final preferredStyles = StyleVocabulary.normalize(
      styleProfile?.preferredStyles ?? StyleVocabulary.defaults,
    );
    final themeChip = switch (themeId) {
      StyliQThemeId.minimalBeige => l10n.tr('Minimal Beige', 'بيج هادئ'),
      StyliQThemeId.classicDark  => l10n.tr('Classic Dark', 'كلاسيكي داكن'),
      StyliQThemeId.cutePink     => l10n.tr('Cute Pink', 'وردي ناعم'),
    };

    return Scaffold(
      backgroundColor: c.background,
      bottomNavigationBar: const StyliQBottomNav(active: StyliQTab.profile),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                const StyliQLogo(size: 20, showWordmark: false),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.tr('• Profile', '• حسابي'),
                    overflow: TextOverflow.ellipsis,
                    style: l10n.style(AppTextStyles.headlineSerif
                        .copyWith(fontSize: 20, color: c.textPrimary)),
                  ),
                ),
                const SizedBox(width: 8),
                const LanguageToggle(),
                const SizedBox(width: 8),
                const AvatarButton(radius: 16),
              ],
            ),
            const SizedBox(height: 14),
            // Identity card
            Container(
              padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: c.border),
              ),
              child: Column(
                children: [
                  Stack(
                    children: [
                      StyliQAvatar(
                        avatarPath: avatarPath,
                        radius: 42,
                      ),
                      PositionedDirectional(
                        end: 0,
                        bottom: 2,
                        child: GestureDetector(
                          onTap: _openEdit,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: c.accentStrong,
                              border: Border.all(color: c.card, width: 2),
                            ),
                            child: Icon(Icons.photo_camera,
                                size: 11, color: c.onAccent),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          userName,
                          style: l10n.style(AppTextStyles.headlineSerif
                              .copyWith(fontSize: 21, color: c.textPrimary)),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Icon(Icons.verified, size: 16, color: c.accentStrong),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    userEmail,
                    style: AppTextStyles.body
                        .copyWith(fontSize: 12, color: c.textSecondary),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: c.chipBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.diamond_outlined,
                            size: 13, color: c.chipText),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            l10n.tr(
                                'ATELIER SALON MEMBER', 'عضو صالون الأتيليه'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: l10n.caps
                                .copyWith(fontSize: 9.5, color: c.chipText),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 44,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: c.accentStrong,
                        foregroundColor: c.onAccent,
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22)),
                      ),
                      onPressed: _openEdit,
                      icon: Icon(Icons.edit_outlined,
                          size: 15, color: c.onAccent),
                      label: Text(
                        l10n.tr('Edit Profile', 'تعديل الحساب'),
                        style: l10n.style(AppTextStyles.button
                            .copyWith(color: c.onAccent, fontSize: 13)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Stats
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    value: '$totalPieces',
                    label: l10n.tr('Wardrobe Pieces', 'قطع الخزانة'),
                    dest: 'wardrobe',
                    sub: l10n.tr('Local SQLite Vault', 'محفوظة محلياً'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    value: '$savedCount',
                    label: l10n.tr('Saved Outfits', 'إطلالات محفوظة'),
                    dest: 'saved',
                    sub: l10n.tr('Saved looks & favs', 'إطلالات ومفضلات'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    value: wearRatio,
                    label: l10n.tr('Wear Ratio', 'معدل الارتداء'),
                    dest: '',
                    sub: l10n.tr('Optimal rotation', 'تدوير مثالي'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Style DNA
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
                  Row(
                    children: [
                      Icon(Icons.psychology_outlined,
                          size: 18, color: c.accentStrong),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.tr('Style DNA & Signature', 'بصمة الأناقة الخاصة'),
                          style: l10n.style(AppTextStyles.headlineSerif
                              .copyWith(fontSize: 18, color: c.textPrimary)),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const MyStyleProfileScreen()),
                        ),
                        child: Text(
                          l10n.tr('My Profile →', 'ملفي ←'),
                          style: l10n.style(AppTextStyles.label.copyWith(
                              fontSize: 11.5, color: c.accentStrong)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.tr('PREFERRED AESTHETICS', 'الجماليات المفضلة'),
                    style: l10n.caps
                        .copyWith(fontSize: 9.5, color: c.accentStrong),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final style in preferredStyles)
                        _DnaChip(StyleVocabulary.label(l10n, style)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.tr('SIGNATURE PALETTE', 'لوحة الألوان المميزة'),
                    style: l10n.caps
                        .copyWith(fontSize: 9.5, color: c.accentStrong),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _PaletteTile(
                          name: l10n.tr('Warm Camel', 'جملي دافئ'),
                          color: const Color(0xFFC9A876),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _PaletteTile(
                          name: l10n.tr('Charcoal', 'فحمي'),
                          color: const Color(0xFF3A3A3A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _PaletteTile(
                          name: l10n.tr('Ivory Silk', 'حرير عاجي'),
                          color: const Color(0xFFF3EDE2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _PaletteTile(
                          name: l10n.tr('Olive Noir', 'زيتي داكن'),
                          color: const Color(0xFF4A4A38),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _PaletteTile(
                          name: l10n.tr('Body Fit & Silhouette', 'القوام والقصة'),
                          icon: Icons.checkroom,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _PaletteTile(
                          name: l10n.tr('Fluid Relaxed Tailoring', 'قصّات مريحة منسدلة'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.tr('ATELIER PREFERENCES', 'تفضيلات الأتيليه'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: l10n.caps
                        .copyWith(fontSize: 9.5, color: c.accentStrong),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.tr('v2.4 Editorial', 'الإصدار ٢.٤'),
                  style: l10n.style(AppTextStyles.label
                      .copyWith(fontSize: 10.5, color: c.textSecondary)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: c.border),
              ),
              child: Column(
                children: [
                  _PrefRow(
                    icon: Icons.person_outline,
                    title: l10n.tr('Account Settings', 'إعدادات الحساب'),
                    subtitle: l10n.tr('Email, Security, Password', 'البريد، الأمان، كلمة المرور'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const MainSettingsScreen()),
                    ),
                  ),
                  _PrefRow(
                    icon: Icons.dry_cleaning,
                    title: l10n.tr('My Style Profile', 'ملف أسلوبي'),
                    subtitle: l10n.tr('Manage Aesthetic & Color Filters', 'إدارة الذوق وفلاتر الألوان'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const MyStyleProfileScreen()),
                    ),
                  ),
                  _PrefRow(
                    icon: Icons.contrast,
                    title: l10n.tr('Appearance & Theme', 'المظهر والسمة'),
                    subtitle: l10n.tr('Minimal Beige / Classic Dark / Cute Pink', 'بيج هادئ / كلاسيكي داكن / وردي ناعم'),
                    trailingChip: themeChip,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AppearanceSettingsScreen()),
                    ),
                  ),
                  _PrefRow(
                    icon: Icons.translate,
                    title: l10n.tr('Language & Region', 'اللغة والمنطقة'),
                    subtitle: l10n.tr('English / العربية, Metric sizing', 'English / العربية، المقاسات المترية'),
                    trailingChip: l10n.isArabic ? 'العربية' : 'EN (UK)',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const LanguageSelectionScreen()),
                    ),
                  ),
                  _PrefRow(
                    icon: Icons.notifications_outlined,
                    title: l10n.tr('Notifications & Alerts', 'الإشعارات والتنبيهات'),
                    subtitle: l10n.tr('Daily 7:00 AM Outfit Briefs', 'ملخصات الإطلالة اليومية ٧:٠٠ ص'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                    ),
                  ),
                  _PrefRow(
                    icon: Icons.lock_outline,
                    title: l10n.tr('Wardrobe Privacy & Vault', 'خصوصية الخزانة والخزنة'),
                    subtitle: l10n.tr('Biometric FaceID lock enabled', 'القفل البيومتري FaceID مفعّل'),
                    trailingIcon: Icons.fingerprint,
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.tr(
                          'Biometric settings — demo only.',
                          'إعدادات البصمة — للعرض التجريبي فقط.',
                        )),
                      ),
                    ),
                  ),
                  _PrefRow(
                    icon: Icons.support_agent,
                    title: l10n.tr('Help & Atelier Concierge', 'المساعدة وكونسيرج الأتيليه'),
                    subtitle: l10n.tr('24/7 Personal Stylist Support', 'دعم منسّق شخصي على مدار الساعة'),
                    showDivider: false,
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.tr(
                          'Concierge support — demo only.',
                          'دعم الكونسيرج — للعرض التجريبي فقط.',
                        )),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    required this.sub,
    required this.dest,
  });
  final String value;
  final String label;
  final String sub;
  final String dest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return GestureDetector(
      onTap: dest == 'wardrobe'
          ? () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const MyWardrobeScreen()))
          : dest == 'saved'
              ? () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const EmptyFavoritesScreen()))
              : null,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.border),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: AppTextStyles.headlineSerif
                  .copyWith(fontSize: 24, color: c.textPrimary),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: l10n.style(AppTextStyles.bodyStrong
                  .copyWith(fontSize: 10.5, color: c.textPrimary)),
            ),
            Text(
              sub,
              textAlign: TextAlign.center,
              style: l10n.style(AppTextStyles.body
                  .copyWith(fontSize: 9.5, color: c.textSecondary)),
            ),
          ],
        ),
      ),
    );
  }
}

class _DnaChip extends StatelessWidget {
  const _DnaChip(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: l10n.style(AppTextStyles.label
            .copyWith(fontSize: 11.5, color: c.textPrimary)),
      ),
    );
  }
}

class _PaletteTile extends StatelessWidget {
  const _PaletteTile({required this.name, this.color, this.icon});
  final String name;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          if (color != null) ...[
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                border: Border.all(color: c.border),
              ),
            ),
            const SizedBox(width: 8),
          ],
          if (icon != null) ...[
            Icon(icon, size: 14, color: c.accentStrong),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              name,
              style: l10n.style(AppTextStyles.label
                  .copyWith(fontSize: 11, color: c.textPrimary)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _PrefRow extends StatelessWidget {
  const _PrefRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailingChip,
    this.trailingIcon,
    this.showDivider = true,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? trailingChip;
  final IconData? trailingIcon;
  final bool showDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: showDivider
              ? BorderRadius.zero
              : const BorderRadius.vertical(bottom: Radius.circular(22)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: c.surface,
                  child: Icon(icon, size: 16, color: c.accentStrong),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: l10n.style(AppTextStyles.bodyStrong
                            .copyWith(fontSize: 14, color: c.textPrimary)),
                      ),
                      Text(
                        subtitle,
                        style: l10n.style(AppTextStyles.body
                            .copyWith(fontSize: 11, color: c.textSecondary)),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (trailingChip != null) ...[
                  Flexible(
                    flex: 0,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 110),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: c.chipBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        trailingChip!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: l10n.style(AppTextStyles.label
                            .copyWith(fontSize: 9.5, color: c.chipText)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                if (trailingIcon != null) ...[
                  Icon(trailingIcon, size: 16, color: c.accentStrong),
                  const SizedBox(width: 6),
                ],
                Icon(Icons.arrow_forward_ios,
                    size: 13, color: c.iconSecondary),
              ],
            ),
          ),
        ),
        if (showDivider)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Divider(height: 1, color: c.border),
          ),
      ],
    );
  }
}
