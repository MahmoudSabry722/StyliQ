import 'package:flutter/material.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/styliq_colors.dart';
import '../../../core/widgets/styliq_widgets.dart';
import '../../settings/screens/main_settings_screen.dart';
import '../../stylist/screens/choose_occasion_screen.dart';
import '../../wardrobe/screens/clothing_details_screen.dart';
import '../../wardrobe/screens/my_wardrobe_screen.dart';
import '../cubit/notifications_cubit.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _filter = 'all';
  bool _allRead = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final ar   = l10n.isArabic;
    final c    = StyliQColors.of(context);
    final cubit = maybeWatchCubit<NotificationsCubit>(context);
    final activeFilter = cubit?.state.filter ?? _filter;
    final unreadCount = cubit != null ? cubit.state.unreadCount : (_allRead ? 0 : 2);
    final items = cubit?.state.filteredItems;
    final showOutfits = activeFilter == 'all' || activeFilter == 'outfits';
    final showWeather = activeFilter == 'all' || activeFilter == 'weather';
    final showWardrobe = activeFilter == 'all' || activeFilter == 'wardrobe';

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            const SizedBox(height: 8),
            Row(children: [
              GestureDetector(
                onTap: () => Navigator.of(context).maybePop(),
                child: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle, color: c.card,
                    border: Border.all(color: c.border),
                  ),
                  child: Icon(Icons.arrow_back, size: 18, color: c.textPrimary),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(l10n.tr('Notifications', 'الإشعارات'),
                    overflow: TextOverflow.ellipsis,
                    style: l10n.style(AppTextStyles.headlineSerif.copyWith(
                        fontSize: 21, color: c.textPrimary))),
              ),
              const SizedBox(width: 8),
              const LanguageToggle(compact: true),
              const SizedBox(width: 8),
              const AvatarButton(radius: 17),
            ]),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: Text(l10n.tr('Inbox', 'البريد الوارد'),
                      overflow: TextOverflow.ellipsis,
                      style: l10n.style(AppTextStyles.headlineSerif.copyWith(
                          fontSize: 28, color: c.textPrimary))),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: c.chipBg, borderRadius: BorderRadius.circular(10)),
                  child: Text(l10n.tr('$unreadCount New', '$unreadCount جديد'),
                      style: l10n.style(AppTextStyles.label.copyWith(
                          fontSize: 10.5, color: c.chipText))),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: GestureDetector(
                      onTap: () {
                        if (cubit != null) {
                          cubit.markAllAsRead();
                        } else {
                          setState(() => _allRead = true);
                        }
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(l10n.tr(
                            'All notifications marked as read.',
                            'تم تحديد جميع الإشعارات كمقروءة.',
                          )),
                        ));
                      },
                      child: Text(l10n.tr('Mark all as read', 'تحديد الكل كمقروء'),
                          overflow: TextOverflow.ellipsis,
                          style: l10n.style(AppTextStyles.label.copyWith(
                              fontSize: 11.5, color: c.textPrimary))),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _InboxPill(
                    label: l10n.tr('All', 'الكل'),
                    count: cubit?.state.items.length ?? 4,
                    active: activeFilter == 'all',
                    onTap: () => cubit != null
                        ? cubit.setFilter('all')
                        : setState(() => _filter = 'all'),
                  ),
                  _InboxPill(
                    label: l10n.tr('Outfits', 'الإطلالات'),
                    active: activeFilter == 'outfits',
                    onTap: () => cubit != null
                        ? cubit.setFilter('outfits')
                        : setState(() => _filter = 'outfits'),
                  ),
                  _InboxPill(
                    label: l10n.tr('Weather', 'الطقس'),
                    active: activeFilter == 'weather',
                    onTap: () => cubit != null
                        ? cubit.setFilter('weather')
                        : setState(() => _filter = 'weather'),
                  ),
                  _InboxPill(
                    label: l10n.tr('Wardrobe', 'الخزانة'),
                    active: activeFilter == 'wardrobe',
                    onTap: () => cubit != null
                        ? cubit.setFilter('wardrobe')
                        : setState(() => _filter = 'wardrobe'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (items != null && items.isNotEmpty) ...[
              for (final n in items) ...[
                _NotificationCard(
                  icon: switch (n.category) {
                    'weather' => Icons.cloudy_snowing,
                    'wardrobe' => Icons.dry_cleaning,
                    _ => n.id == 3
                        ? Icons.calendar_month_outlined
                        : Icons.auto_awesome,
                  },
                  tag: n.displayTag(isArabic: ar),
                  time: n.displayTime(isArabic: ar),
                  unread: !n.isRead,
                  title: n.displayTitle(isArabic: ar),
                  body: n.displayBody(isArabic: ar),
                  inner: switch (n.id) {
                    1 => const _LookPreview(),
                    2 => const _WeatherStrip(),
                    3 => const _WardrobeStrip(),
                    _ => const _TaggedStrip(),
                  },
                ),
                const SizedBox(height: 12),
              ],
            ] else ...[
            if (showOutfits) ...[
              _NotificationCard(
                icon: Icons.auto_awesome,
                tag: l10n.tr('Curated Edit', 'تنسيق مختار'),
                time: l10n.tr('10m ago', 'منذ ١٠ د'),
                unread: !_allRead,
                title: l10n.tr("Curated Look for Tonight's Dinner Gala", 'إطلالة مختارة لحفل عشاء الليلة'),
                body: l10n.tr(
                  'Based on your 8 PM calendar invite, StyliQ generated a refined evening pairing.',
                  'بناءً على موعدك في الثامنة، أنشأ StyliQ تنسيقاً مسائياً أنيقاً.',
                ),
                inner: const _LookPreview(),
              ),
              const SizedBox(height: 12),
            ],
            if (showWeather) ...[
              _NotificationCard(
                icon: Icons.cloudy_snowing,
                tag: l10n.tr('Climate Sync', 'مزامنة الطقس'),
                time: l10n.tr('2h ago', 'منذ ساعتين'),
                unread: !_allRead,
                title: l10n.tr('Sudden Rain in Paris: 14°C Forecasted', 'أمطار مفاجئة في باريس: ١٤°م'),
                body: l10n.tr(
                  'We swapped your suede loafers for water-resistant Chelsea boots in today\'s rotation.',
                  'استبدلنا حذاء الشمواه ببوت تشيلسي مقاوم للماء في تنسيق اليوم.',
                ),
                inner: const _WeatherStrip(),
              ),
              const SizedBox(height: 12),
            ],
            if (showOutfits) ...[
              _NotificationCard(
                icon: Icons.calendar_month_outlined,
                tag: l10n.tr('Schedule Ready', 'الجدول جاهز'),
                time: l10n.tr('Yesterday', 'أمس'),
                unread: false,
                title: l10n.tr("Tomorrow's Schedule Ready", 'إطلالة الغد جاهزة'),
                body: l10n.tr(
                  'Executive Creative Meeting scheduled for 10:00 AM. 3 pieces pre-steamed.',
                  'اجتماع إبداعي في العاشرة. ٣ قطع جاهزة لإطلالتك.',
                ),
                inner: const _WardrobeStrip(),
              ),
              const SizedBox(height: 12),
            ],
            if (showWardrobe) ...[
              _NotificationCard(
                icon: Icons.dry_cleaning,
                tag: l10n.tr('Digital Wardrobe', 'الخزانة الرقمية'),
                time: l10n.tr('2 days ago', 'منذ يومين'),
                unread: false,
                title: l10n.tr('3 New Items Tagged Successfully', 'تم وسم ٣ قطع جديدة بنجاح'),
                body: l10n.tr(
                  'AI identified fabric compositions and auto-categorized your cashmere knits.',
                  'تعرّف الذكاء على نوعية الأقمشة وصنّف قطع الكشمير تلقائياً.',
                ),
                inner: const _TaggedStrip(),
              ),
              const SizedBox(height: 12),
            ],
            ],
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MainSettingsScreen())),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: c.surface, borderRadius: BorderRadius.circular(18)),
                child: Row(children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: c.card,
                    child: Icon(Icons.tune, size: 16, color: c.accentStrong),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.tr('Styling Alert Settings', 'إعدادات تنبيهات التنسيق'),
                          style: l10n.style(AppTextStyles.bodyStrong.copyWith(
                              fontSize: 14, color: c.textPrimary))),
                      Text(l10n.tr('Manage push & calendar alerts', 'إدارة إشعارات التنبيه والتقويم'),
                          style: l10n.style(AppTextStyles.body.copyWith(
                              fontSize: 11.5, color: c.textSecondary))),
                    ],
                  )),
                  Icon(Icons.arrow_forward_ios, size: 14, color: c.iconSecondary),
                ]),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// ── Filter pill ───────────────────────────────────────────────────────────
class _InboxPill extends StatelessWidget {
  const _InboxPill({required this.label, this.count, this.active = false, this.onTap});
  final String label;
  final int? count;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsetsDirectional.only(end: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? c.accentStrong : c.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: active ? c.accentStrong : c.border),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(label,
              style: l10n.style(AppTextStyles.label.copyWith(
                  fontSize: 12, color: active ? c.onAccent : c.textPrimary))),
          if (count != null) ...[
            const SizedBox(width: 4),
            Text('($count)',
                style: l10n.style(AppTextStyles.label.copyWith(
                    fontSize: 12, color: active ? c.onAccent : c.textPrimary))),
          ],
        ]),
      ),
    );
  }
}

// ── Notification card ─────────────────────────────────────────────────────
class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.icon, required this.tag, required this.time,
    required this.unread, required this.title, required this.body, this.inner,
  });
  final IconData icon;
  final String tag, time, title, body;
  final bool unread;
  final Widget? inner;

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
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(
            radius: 18, backgroundColor: c.surface,
            child: Icon(icon, size: 16, color: c.accentStrong),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(color: c.chipBg, borderRadius: BorderRadius.circular(10)),
              child: Text(tag,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: l10n.style(AppTextStyles.label.copyWith(
                      fontSize: 10, color: c.chipText))),
            ),
          ),
          const SizedBox(width: 8),
          const Spacer(),
          if (unread) ...[
            Icon(Icons.circle, size: 7, color: c.accentStrong),
            const SizedBox(width: 4),
          ],
          Text(time, style: l10n.style(AppTextStyles.label.copyWith(
              fontSize: 10.5, color: c.textSecondary))),
        ]),
        const SizedBox(height: 10),
        Text(title, style: l10n.style(AppTextStyles.headlineSerif.copyWith(
            fontSize: 18, height: 1.2, color: c.textPrimary))),
        const SizedBox(height: 5),
        Text(body, style: l10n.style(AppTextStyles.body.copyWith(
            fontSize: 12.5, color: c.textSecondary, height: 1.4))),
        if (inner != null) ...[const SizedBox(height: 10), inner!],
      ]),
    );
  }
}

class _LookPreview extends StatelessWidget {
  const _LookPreview();
  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.asset('assets/images/wardrobe_coat.jpg',
              width: 46, height: 46, fit: BoxFit.cover),
        ),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l10n.tr('Olive Jacket & Cotton Tee', 'جاكيت زيتي وتيشيرت قطني'),
              style: l10n.style(AppTextStyles.bodyStrong.copyWith(
                  fontSize: 12.5, color: c.textPrimary)),
              overflow: TextOverflow.ellipsis),
          Text(l10n.tr('3 pieces matched', '٣ قطع متطابقة'),
              style: l10n.style(AppTextStyles.body.copyWith(
                  fontSize: 11, color: c.textSecondary))),
        ])),
        GestureDetector(
          onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ClothingDetailsScreen())),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(color: c.accentStrong, borderRadius: BorderRadius.circular(16)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(l10n.tr('View Look', 'عرض الإطلالة'),
                  style: l10n.style(AppTextStyles.label.copyWith(
                      fontSize: 10.5, color: c.onAccent))),
              const SizedBox(width: 4),
              Icon(Icons.arrow_forward, size: 11, color: c.onAccent),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _WeatherStrip extends StatelessWidget {
  const _WeatherStrip();
  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        Icon(Icons.thermostat, size: 15, color: c.accentStrong),
        const SizedBox(width: 6),
        Expanded(child: Text(
            l10n.tr('14°C · Rain shower at 4 PM', '١٤°م · زخات مطر الساعة ٤ عصراً'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: l10n.style(AppTextStyles.label.copyWith(
                fontSize: 11.5, color: c.textPrimary)))),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ChooseOccasionScreen())),
          child: Text(l10n.tr('Update Look', 'تحديث الإطلالة'),
              style: l10n.style(AppTextStyles.label.copyWith(
                  fontSize: 11.5, color: c.accentStrong))),
        ),
      ]),
    );
  }
}

class _WardrobeStrip extends StatelessWidget {
  const _WardrobeStrip();
  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        ClipRRect(borderRadius: BorderRadius.circular(8),
            child: Image.asset('assets/images/wardrobe_blouse.jpg',
                width: 30, height: 30, fit: BoxFit.cover)),
        const SizedBox(width: 6),
        ClipRRect(borderRadius: BorderRadius.circular(8),
            child: Image.asset('assets/images/wardrobe_pants.jpg',
                width: 30, height: 30, fit: BoxFit.cover)),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: GestureDetector(
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MyWardrobeScreen())),
              child: Text(l10n.tr('Check Wardrobe', 'فحص الخزانة'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: l10n.style(AppTextStyles.label.copyWith(
                      fontSize: 11.5, color: c.textPrimary))),
            ),
          ),
        ),
      ]),
    );
  }
}

class _TaggedStrip extends StatelessWidget {
  const _TaggedStrip();
  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        Icon(Icons.done_all, size: 14, color: c.accentStrong),
        const SizedBox(width: 6),
        Expanded(child: Text(
            l10n.tr('Synced to Capsule Fall', 'متزامن مع كبسولة الخريف'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: l10n.style(AppTextStyles.label.copyWith(
                fontSize: 11.5, color: c.textPrimary)))),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const MyWardrobeScreen())),
          child: Text(l10n.tr('View Closet', 'عرض الخزانة'),
              style: l10n.style(AppTextStyles.label.copyWith(
                  fontSize: 11.5, color: c.textPrimary))),
        ),
      ]),
    );
  }
}
