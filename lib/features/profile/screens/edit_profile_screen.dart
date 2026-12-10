import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/data/mock_profile.dart';
import '../../../core/locale/app_strings.dart';
import '../../../core/storage/local_image_storage.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/styliq_colors.dart';
import '../../../core/widgets/styliq_image.dart';
import '../../../core/widgets/styliq_widgets.dart';
import '../cubit/profile_cubit.dart';

/// Edit Profile — Figma node 2-6114 (390 x 984 scroll content).
/// Static mock form; no live services.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _handle;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late String _bias;
  late String _city;

  @override
  void initState() {
    super.initState();
    final profile = maybeReadCubit<ProfileCubit>(context)?.state.profile;
    _name = TextEditingController(text: profile?.name ?? MockProfile.name);
    _handle = TextEditingController(text: profile?.handle ?? MockProfile.handle);
    _email = TextEditingController(text: profile?.email ?? MockProfile.email);
    _phone = TextEditingController(text: profile?.phone ?? MockProfile.phone);
    _bias = profile?.stylingBias ?? MockProfile.bias;
    _city = profile?.city ?? MockProfile.city;
  }

  @override
  void dispose() {
    _name.dispose();
    _handle.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar(AppL10n l10n, ImageSource source) async {
    try {
      final bytes = await LocalImageStorage.instance.pickImageBytes(source);
      if (bytes == null || !mounted) return;
      final cubit = maybeReadCubit<ProfileCubit>(context);
      if (cubit != null) {
        await cubit.updateAvatarBytes(bytes);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.tr('Portrait updated.', 'تم تحديث الصورة الشخصية.')),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.tr('Unable to update image: $e', 'تعذر تحديث الصورة: $e')),
        ),
      );
    }
  }

  Future<void> _showAvatarOptions(AppL10n l10n) async {
    final c = StyliQColors.of(context);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.card,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.photo_camera_outlined, color: c.accentStrong),
              title: Text(l10n.tr('Take Photo', 'التقاط صورة')),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickAvatar(l10n, ImageSource.camera);
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library_outlined, color: c.accentStrong),
              title: Text(l10n.tr('Choose from Gallery', 'اختيار من المعرض')),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickAvatar(l10n, ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editCity(AppL10n l10n) async {
    final controller = TextEditingController(text: _city);
    final updated = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.tr('Update City', 'تحديث المدينة')),
        content: TextField(controller: controller),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.tr('Cancel', 'إلغاء')),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: Text(l10n.tr('Save', 'حفظ')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (updated != null && updated.isNotEmpty && mounted) {
      setState(() => _city = updated);
    }
  }

  /// Save writes the edits into SQLite via [ProfileCubit]; Cancel discards them.
  Future<void> _save(AppL10n l10n) async {
    final cubit = maybeReadCubit<ProfileCubit>(context);
    if (cubit != null) {
      await cubit.updateProfile(
        name: _name.text,
        handle: _handle.text,
        email: _email.text,
        phone: _phone.text,
        stylingBias: _bias,
        city: _city,
      );
    } else {
      MockProfile.name =
          _name.text.trim().isEmpty ? MockProfile.name : _name.text.trim();
      MockProfile.handle = _handle.text.trim();
      MockProfile.email =
          _email.text.trim().isEmpty ? MockProfile.email : _email.text.trim();
      MockProfile.phone = _phone.text.trim();
      MockProfile.bias = _bias;
      MockProfile.city = _city;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content:
              Text(l10n.tr('Profile changes saved.', 'تم حفظ تعديلات الحساب.'))),
    );
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    final biasOptions = [
      ('Feminine', l10n.tr('Feminine', 'نسائي')),
      ('Masculine', l10n.tr('Masculine', 'رجالي')),
      ('Fluid / All', l10n.tr('Fluid / All', 'مرن / الكل')),
    ];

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
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.tr('Edit Profile', 'تعديل الملف الشخصي'),
                    overflow: TextOverflow.ellipsis,
                    style: l10n.style(AppTextStyles.headlineSerif
                        .copyWith(fontSize: 21, color: c.textPrimary)),
                  ),
                ),
                const SizedBox(width: 8),
                const LanguageToggle(),
                const SizedBox(width: 8),
                const AvatarButton(radius: 17),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: GestureDetector(
                onTap: () => _showAvatarOptions(l10n),
                child: Stack(
                  children: [
                    StyliQAvatar(
                      avatarPath: maybeWatchCubit<ProfileCubit>(context)
                          ?.state
                          .profile
                          .avatarPath,
                      radius: 44,
                    ),
                    PositionedDirectional(
                      end: 0,
                      bottom: 2,
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: c.accentStrong,
                          border: Border.all(color: c.card, width: 2),
                        ),
                        child: Icon(Icons.photo_camera,
                            size: 12, color: c.onAccent),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: GestureDetector(
                onTap: () => _showAvatarOptions(l10n),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome, size: 12, color: c.accentStrong),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        l10n.tr('Change Atelier Portrait', 'تغيير صورة الأتيليه'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: l10n.style(AppTextStyles.label
                            .copyWith(fontSize: 11.5, color: c.textPrimary)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _FieldBlock(
              label: l10n.tr('FULL NAME', 'الاسم الكامل'),
              controller: _name,
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 12),
            _FieldBlock(
              label: l10n.tr('WARDROBE HANDLE', 'اسم المستخدم'),
              controller: _handle,
              icon: Icons.alternate_email,
            ),
            const SizedBox(height: 12),
            _FieldBlock(
              label: l10n.tr('EMAIL ADDRESS', 'البريد الإلكتروني'),
              controller: _email,
              icon: Icons.mail_outline,
              verified: true,
            ),
            const SizedBox(height: 12),
            _FieldBlock(
              label: l10n.tr('PHONE NUMBER', 'رقم الهاتف'),
              controller: _phone,
              icon: Icons.phone_outlined,
              optional: true,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.tr('STYLING & TAILORING BIAS', 'تفضيل التنسيق والقصّة'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        l10n.caps.copyWith(fontSize: 10, color: c.accentStrong),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.auto_awesome, size: 13, color: c.accentStrong),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  for (final (key, label) in biasOptions)
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _bias = key),
                        child: Container(
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _bias == key
                                ? c.accentStrong
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            label,
                            style: l10n.style(AppTextStyles.label.copyWith(
                              fontSize: 11.5,
                              color:
                                  _bias == key ? c.onAccent : c.textPrimary,
                            )),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.tr(
                'Calibrates AI fit algorithms and runway silhouette suggestions.',
                'يعاير خوارزميات الملاءمة واقتراحات القصّات المناسبة لك.',
              ),
              style: l10n.style(AppTextStyles.body
                  .copyWith(fontSize: 11.5, color: c.textSecondary)),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.tr('LOCATION & MICROCLIMATE SYNC',
                  'مزامنة الموقع والطقس المحلي'),
              style: l10n.caps.copyWith(fontSize: 10, color: c.accentStrong),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => _editCity(l10n),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: c.border),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 17,
                      backgroundColor: c.surface,
                      child: Icon(Icons.thermostat,
                          size: 15, color: c.accentStrong),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _city,
                            style: l10n.style(AppTextStyles.bodyStrong
                                .copyWith(fontSize: 14.5, color: c.textPrimary)),
                          ),
                          Text(
                            l10n.tr('CET • Mild Temperate (17°C)',
                                'توقيت وسط أوروبا • معتدل (١٧°م)'),
                            style: l10n.style(AppTextStyles.body
                                .copyWith(fontSize: 11.5, color: c.textSecondary)),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.my_location, size: 17, color: c.iconSecondary),
                  ],
                ),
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
                onPressed: () => _save(l10n),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.tr('SAVE CHANGES', 'حفظ التغييرات'),
                      style: l10n.style(AppTextStyles.button.copyWith(
                          color: c.onAccent, letterSpacing: 1.2)),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.check, size: 16, color: c.onAccent),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 50,
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: c.surface,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25)),
                ),
                onPressed: () => Navigator.of(context).maybePop(),
                child: Text(
                  l10n.tr('CANCEL', 'إلغاء'),
                  style: l10n.style(AppTextStyles.button.copyWith(
                      color: c.textPrimary, letterSpacing: 1.2)),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _FieldBlock extends StatelessWidget {
  const _FieldBlock({
    required this.label,
    required this.controller,
    required this.icon,
    this.verified = false,
    this.optional = false,
  });

  final String label;
  final TextEditingController controller;
  final IconData icon;
  final bool verified;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: l10n.caps
                      .copyWith(fontSize: 10, color: c.accentStrong)),
            ),
            const SizedBox(width: 8),
            if (verified)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.verified, size: 12, color: c.accentStrong),
                  const SizedBox(width: 3),
                  Text(
                    l10n.tr('Verified', 'موثّق'),
                    style: l10n.style(AppTextStyles.label
                        .copyWith(fontSize: 10.5, color: c.accentStrong)),
                  ),
                ],
              ),
            if (optional)
              Text(
                l10n.tr('Optional', 'اختياري'),
                style: l10n.style(AppTextStyles.label
                    .copyWith(fontSize: 10.5, color: c.textSecondary)),
              ),
          ],
        ),
        const SizedBox(height: 7),
        Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  style: l10n.style(AppTextStyles.bodyStrong.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: c.textPrimary,
                  )),
                  decoration: const InputDecoration(
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              Icon(icon, size: 17, color: c.iconSecondary),
            ],
          ),
        ),
      ],
    );
  }
}
