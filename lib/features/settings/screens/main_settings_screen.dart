import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:styliq/core/data/mock_profile.dart';
import 'package:styliq/core/locale/app_strings.dart';
import 'package:styliq/core/theme/app_text_styles.dart';
import 'package:styliq/core/theme/styliq_colors.dart';
import 'package:styliq/core/theme/theme_cubit.dart';
import 'package:styliq/core/widgets/styliq_image.dart';
import 'package:styliq/core/widgets/styliq_widgets.dart';
import 'package:styliq/features/auth/cubit/auth_cubit.dart';
import 'package:styliq/features/auth/post_auth_navigation.dart';
import 'package:styliq/features/notifications/screens/notifications_screen.dart';
import 'package:styliq/features/profile/cubit/profile_cubit.dart';
import 'package:styliq/features/profile/screens/edit_profile_screen.dart';
import 'package:styliq/features/profile/screens/language_selection_screen.dart';
import 'package:styliq/features/profile/screens/my_style_profile_screen.dart';
import 'package:styliq/features/settings/screens/appearance_settings_screen.dart';
import 'package:styliq/features/settings/screens/theme_gallery_screen.dart';
import 'package:styliq/features/wardrobe/cubit/wardrobe_cubit.dart';
import 'package:styliq/features/wardrobe/screens/camera_permission_screen.dart';
import 'package:styliq/features/wardrobe/screens/empty_favorites_screen.dart';
import 'package:styliq/features/wardrobe/screens/my_wardrobe_screen.dart';
import 'package:styliq/features/home/screens/home_screen.dart';

class MainSettingsScreen extends StatelessWidget {
  const MainSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n    = AppL10n.of(context);
    final c       = StyliQColors.of(context);
    final themeId = context.watch<ThemeCubit>().state;
    final profile = maybeWatchCubit<ProfileCubit>(context)?.state.profile;
    final wardrobeStats = maybeWatchCubit<WardrobeCubit>(context)?.state.stats;
    final userName = profile?.name ?? MockProfile.name;
    final userEmail = profile?.email ?? MockProfile.email;
    final totalPieces = wardrobeStats?.totalItems ?? 4;
    final savedCount = (wardrobeStats?.savedOutfitsCount ?? 0) +
        (wardrobeStats?.favoriteItemsCount ?? 0);
    final themeName = switch (themeId) {
      StyliQThemeId.minimalBeige => l10n.tr('Minimal Beige', 'بيج هادئ'),
      StyliQThemeId.classicDark  => l10n.tr('Classic Dark', 'كلاسيكي داكن'),
      StyliQThemeId.cutePink     => l10n.tr('Cute Pink', 'وردي ناعم'),
    };

    return Scaffold(
      backgroundColor: c.background,
      bottomNavigationBar: const StyliQBottomNav(active: StyliQTab.profile),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Row(
              children: [
                const BackCircle(),
                Expanded(
                  child: Center(
                    child: Text(
                      l10n.tr('Atelier Settings', 'إعدادات الأتيليه'),
                      style: l10n.style(AppTextStyles.bodyStrong
                          .copyWith(color: c.textPrimary)),
                    ),
                  ),
                ),
                const LanguageToggle(compact: true),
                const SizedBox(width: 8),
                const AvatarButton(radius: 16),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: c.border),
              ),
              child: Row(children: [
                StyliQAvatar(
                  avatarPath: profile?.avatarPath,
                  radius: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Flexible(
                          child: Text(
                            userName,
                            style: l10n.style(AppTextStyles.bodyStrong
                                .copyWith(color: c.textPrimary)),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.verified, size: 15, color: c.accentStrong),
                      ]),
                      const SizedBox(height: 2),
                      Text(
                        userEmail,
                        style: AppTextStyles.body
                            .copyWith(fontSize: 11, color: c.textSecondary),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: c.chipBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          l10n.tr('HAUTE VIP TIER', 'عضوية VIP الرفيعة'),
                          style: l10n.caps
                              .copyWith(fontSize: 9, color: c.chipText),
                        ),
                      ),
                    ],
                  ),
                ),
                Column(children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: c.border),
                    ),
                    child: Icon(Icons.qr_code_2, size: 22, color: c.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.tr('Synchronized Vault', 'خزنة متزامنة'),
                    style: l10n.caps
                        .copyWith(fontSize: 7, color: c.accentStrong),
                  ),
                ]),
              ]),
            ),
            const SizedBox(height: 20),
            _Section(l10n.tr('ACCOUNT', 'الحساب'), [
              ('personal_info', Icons.person_outline, l10n.tr('Personal Information', 'المعلومات الشخصية'), l10n.tr('Full name, email & verified status', 'الاسم الكامل والبريد وحالة التوثيق')),
              ('edit_profile', Icons.edit_outlined, l10n.tr('Edit Profile', 'تعديل الملف الشخصي'), l10n.tr('Update portrait, handle & styling bio', 'تحديث الصورة واسم المستخدم والذوق')),
              ('password', Icons.lock_outline, l10n.tr('Password & Security', 'كلمة المرور والأمان'), l10n.tr('Biometric FaceID, passcode & login activity', 'البصمة ورمز الدخول ونشاط الحساب')),
            ]),
            _Section(l10n.tr('APPEARANCE & PERSONALIZATION', 'المظهر والتخصيص'), [
              ('appearance', Icons.contrast, l10n.tr('Appearance', 'المظهر'), themeName),
              ('themes', Icons.palette_outlined, l10n.tr('Themes', 'السمات'), themeName),
              ('language', Icons.translate, l10n.tr('Language & Region', 'اللغة والمنطقة'), l10n.tr('English / العربية regional sizing & metrics', 'English / العربية والمقاسات الإقليمية')),
              ('style_prefs', Icons.auto_awesome, l10n.tr('Style Preferences', 'تفضيلات الأسلوب'), l10n.tr('Aesthetic DNA, excluded colors & silhouettes', 'البصمة الجمالية والألوان المستبعدة')),
            ]),
            _Section(l10n.tr('APP PREFERENCES', 'تفضيلات التطبيق'), [
              ('notifications', Icons.notifications_outlined, l10n.tr('Notifications', 'الإشعارات'), l10n.tr('Style alerts, weather triggers & daily briefs', 'تنبيهات الأسلوب والطقس والملخص اليومي')),
              ('privacy', Icons.privacy_tip_outlined, l10n.tr('Privacy Settings', 'إعدادات الخصوصية'), l10n.tr('Chosen encryption, vault visibility & sync', 'التشفير ورؤية الخزنة والمزامنة')),
              ('permissions', Icons.phonelink_lock_outlined, l10n.tr('Device Permissions', 'أذونات الجهاز'), l10n.tr('Camera, studio, photo library & microphone', 'الكاميرا والاستوديو ومكتبة الصور')),
            ]),
            _Section(l10n.tr('MY ACTIVITY', 'نشاطي'), [
              ('wardrobe', Icons.checkroom, l10n.tr('My Wardrobe', 'خزانتي'), l10n.tr('$totalPieces archived pieces', '$totalPieces قطعة مؤرشفة')),
              ('favorites', Icons.favorite_border, l10n.tr('Favorite Outfits', 'الإطلالات المفضلة'), l10n.tr('$savedCount saved combinations & favorites', '$savedCount تنسيقاً ومفضلة محفوظة')),
              ('calendar', Icons.calendar_month_outlined, l10n.tr('Outfit Calendar', 'تقويم الإطلالات'), l10n.tr('Scheduled looks for upcoming occasions', 'إطلالات مجدولة للمناسبات القادمة')),
              ('recent', Icons.history, l10n.tr('Recently Viewed', 'شوهد مؤخراً'), l10n.tr('Recently viewed formulas & silhouettes', 'التنسيقات والقصّات المشاهدة مؤخراً')),
            ]),
            _Section(l10n.tr('SUPPORT & ABOUT', 'الدعم وحول التطبيق'), [
              ('help', Icons.help_outline, l10n.tr('Help Center & FAQs', 'مركز المساعدة والأسئلة الشائعة'), l10n.tr('Stylist AI guidance & wardrobe tagging', 'إرشادات المنسّق الذكي ووسم الملابس')),
              ('concierge', Icons.headset_mic_outlined, l10n.tr('Contact StyliQ Concierge', 'تواصل مع كونسيرج StyliQ'), l10n.tr('24/7 personal styling support', 'دعم تنسيق شخصي على مدار الساعة')),
              ('about', Icons.info_outline, l10n.tr('About StyliQ', 'حول StyliQ'), l10n.tr('Version 2.4.0 Haute Atelier Edition', 'الإصدار ٢.٤.٠ نسخة الأتيليه')),
              ('terms', Icons.description_outlined, l10n.tr('Terms & Privacy', 'الشروط والخصوصية'), l10n.tr('Legal agreements & biometric policy', 'الاتفاقيات القانونية وسياسة الخصوصية')),
            ]),
            const SizedBox(height: 6),
            Text(
              l10n.tr('ACCOUNT ACTIONS', 'إجراءات الحساب'),
              style: l10n.caps.copyWith(color: c.accentStrong),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: c.border),
              ),
              child: Column(children: [
                _ActionRow(
                  actionKey: 'logout',
                  icon: Icons.logout,
                  label: l10n.tr('Log Out', 'تسجيل الخروج'),
                  color: c.textPrimary,
                ),
                Divider(height: 1, color: c.border, indent: 56),
                _ActionRow(
                  actionKey: 'delete',
                  icon: Icons.delete_outline,
                  label: l10n.tr('Delete Account', 'حذف الحساب'),
                  color: c.error,
                ),
              ]),
            ),
            const SizedBox(height: 22),
            Center(
              child: Text(
                l10n.tr('ENCRYPTED PERSONAL VAULT', 'خزنة شخصية مشفرة'),
                style: l10n.caps.copyWith(fontSize: 9, color: c.accentStrong),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                l10n.tr('StyliQ Haute Couture AI • Release 2.4.0',
                    'StyliQ ذكاء الأزياء الرفيعة • الإصدار ٢.٤.٠'),
                style: l10n.style(AppTextStyles.body
                    .copyWith(fontSize: 11, color: c.textSecondary)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _openSettingsRow(
    BuildContext context, String key, String displayLabel) {
  final l10n = AppL10n.read(context);
  final Widget? dest = switch (key) {
    'personal_info' => const EditProfileScreen(),
    'edit_profile'  => const EditProfileScreen(),
    'appearance'    => const AppearanceSettingsScreen(),
    'themes'        => const ThemeGalleryScreen(),
    'language'      => const LanguageSelectionScreen(),
    'style_prefs'   => const MyStyleProfileScreen(),
    'notifications' => const NotificationsScreen(),
    'permissions'   => const CameraPermissionScreen(),
    'wardrobe'      => const MyWardrobeScreen(),
    'favorites'     => const EmptyFavoritesScreen(),
    _               => null,
  };
  if (dest != null) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => dest));
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.tr(
          '"$displayLabel" — coming in the next release.',
          '«$displayLabel» — سيتوفر في الإصدار القادم.',
        )),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.rows);
  final String title;
  final List<(String, IconData, String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: l10n.caps.copyWith(color: c.accentStrong)),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: c.border),
          ),
          child: Column(children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) Divider(height: 1, color: c.border, indent: 56),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () =>
                    _openSettingsRow(context, rows[i].$1, rows[i].$3),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                  child: Row(children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: c.surface,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(rows[i].$2, size: 16, color: c.accentStrong),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            rows[i].$3,
                            style: l10n.style(AppTextStyles.bodyStrong
                                .copyWith(fontSize: 13, color: c.textPrimary)),
                          ),
                          Text(
                            rows[i].$4,
                            style: l10n.style(AppTextStyles.body.copyWith(
                                fontSize: 11, color: c.textSecondary)),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios,
                        size: 13, color: c.iconSecondary),
                  ]),
                ),
              ),
            ],
          ]),
        ),
      ]),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.actionKey,
    required this.icon,
    required this.label,
    required this.color,
  });
  final String actionKey;
  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (actionKey == 'logout') {
          _logOut(context);
        } else if (actionKey == 'delete') {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: Text(l10n.tr('Delete Account', 'حذف الحساب')),
              content: Text(l10n.tr(
                'This action is irreversible and will reset your local profile details.',
                'هذا الإجراء نهائي وسيؤدي لإعادة ضبط بيانات ملفك الشخصي.',
              )),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.tr('Cancel', 'إلغاء')),
                ),
                TextButton(
                  onPressed: () => _deleteAccount(context),
                  child: Text(
                    l10n.tr('Delete', 'حذف'),
                    style: TextStyle(color: c.error),
                  ),
                ),
              ],
            ),
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: l10n.style(AppTextStyles.bodyStrong
                  .copyWith(fontSize: 13, color: color)),
            ),
          ),
          Icon(Icons.arrow_forward_ios, size: 13, color: color),
        ]),
      ),
    );
  }
}

/// Signs the account out, reloads every account-scoped cubit so no data from
/// the previous account stays on screen, then returns to the login screen.
Future<void> _logOut(BuildContext context) async {
  final navigator = Navigator.of(context);
  await maybeReadCubit<AuthCubit>(context)?.signOut();
  if (!context.mounted) return;
  await reloadAccountScopedData(context);
  if (!context.mounted) return;
  navigator.pushNamedAndRemoveUntil('/login', (route) => false);
}

/// Deletes the account's wardrobe, outfits, notifications and profile row,
/// signs it out, then reloads the now-empty data before returning to login.
Future<void> _deleteAccount(BuildContext context) async {
  final navigator = Navigator.of(context);
  navigator.pop();
  await maybeReadCubit<ProfileCubit>(context)?.deleteAccount();
  if (!context.mounted) return;
  await maybeReadCubit<AuthCubit>(context)?.signOut();
  if (!context.mounted) return;
  await reloadAccountScopedData(context);
  if (!context.mounted) return;
  navigator.pushNamedAndRemoveUntil('/login', (route) => false);
}
