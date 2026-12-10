import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/storage/local_image_storage.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/styliq_colors.dart';
import '../../../core/widgets/styliq_image.dart';
import '../../../core/widgets/styliq_widgets.dart';
import '../../home/screens/home_screen.dart' show StyliQBottomNav, StyliQTab;
import '../cubit/wardrobe_cubit.dart';
import '../models/clothing_item.dart';

/// Clothing Details — Figma node 2-6890.
/// Displays persisted SQLite garment data and supports editing, image
/// replacement, favorite toggling, and deletion.
class ClothingDetailsScreen extends StatefulWidget {
  const ClothingDetailsScreen({super.key, this.itemId});

  final int? itemId;

  @override
  State<ClothingDetailsScreen> createState() => _ClothingDetailsScreenState();
}

class _ClothingDetailsScreenState extends State<ClothingDetailsScreen> {
  ClothingItem? _resolveItem(WardrobeCubit? cubit) {
    if (cubit == null || cubit.state.items.isEmpty) return null;
    if (widget.itemId != null) {
      for (final item in cubit.state.items) {
        if (item.id == widget.itemId) return item;
      }
      // An id that is not in this account's wardrobe must not fall back to a
      // different garment.
      return null;
    }
    return cubit.state.items.first;
  }

  Future<void> _openEditModal(
    BuildContext context,
    AppL10n l10n,
    WardrobeCubit? cubit,
    ClothingItem? item,
  ) async {
    if (cubit == null || item == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.tr(
            'Open from your Wardrobe to edit persisted items.',
            'افتح القطعة من خزانتك لتعديلها.',
          )),
        ),
      );
      return;
    }

    final c = StyliQColors.of(context);
    final nameCtrl = TextEditingController(text: item.name);
    final typeCtrl = TextEditingController(text: item.itemType);
    final colorCtrl = TextEditingController(text: item.colorName);
    final brandCtrl = TextEditingController(text: item.brand);
    final sizeCtrl = TextEditingController(text: item.size);
    final materialCtrl = TextEditingController(text: item.material);
    final seasonCtrl = TextEditingController(text: item.season);
    final styleCtrl = TextEditingController(text: item.style);
    final occasionCtrl = TextEditingController(text: item.occasion);
    final notesCtrl = TextEditingController(text: item.careNotes);
    var selectedCategory = item.categorySlug;
    Uint8List? pendingImageBytes;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.card,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.tr('Edit Garment Details', 'تعديل تفاصيل القطعة'),
                  style: l10n.style(AppTextStyles.headlineSerif
                      .copyWith(fontSize: 20, color: c.textPrimary)),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () async {
                        final bytes = await LocalImageStorage.instance
                            .pickImageBytes(ImageSource.gallery);
                        if (bytes != null) {
                          setModalState(() => pendingImageBytes = bytes);
                        }
                      },
                      icon: Icon(Icons.photo_library_outlined,
                          size: 16, color: c.accentStrong),
                      label: Text(l10n.tr(
                        pendingImageBytes == null
                            ? 'Replace Photo'
                            : 'New Photo Selected',
                        pendingImageBytes == null
                            ? 'استبدال الصورة'
                            : 'تم اختيار صورة جديدة',
                      )),
                    ),
                    const Spacer(),
                    DropdownButton<String>(
                      value: const [
                        'outerwear',
                        'tops',
                        'bottoms',
                        'dresses',
                        'shoes',
                        'bags',
                        'accessories',
                      ].contains(selectedCategory)
                          ? selectedCategory
                          : 'tops',
                      items: [
                        DropdownMenuItem(
                            value: 'outerwear',
                            child: Text(l10n.tr('Outerwear', 'معاطف'))),
                        DropdownMenuItem(
                            value: 'tops',
                            child: Text(l10n.tr('Tops', 'علوي'))),
                        DropdownMenuItem(
                            value: 'bottoms',
                            child: Text(l10n.tr('Bottoms', 'سفلي'))),
                        DropdownMenuItem(
                            value: 'dresses',
                            child: Text(l10n.tr('Dresses', 'فساتين'))),
                        DropdownMenuItem(
                            value: 'shoes',
                            child: Text(l10n.tr('Shoes', 'أحذية'))),
                        DropdownMenuItem(
                            value: 'bags',
                            child: Text(l10n.tr('Bags', 'حقائب'))),
                        DropdownMenuItem(
                            value: 'accessories',
                            child: Text(l10n.tr('Accs', 'إكسسوار'))),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setModalState(() => selectedCategory = v);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.tr('Name', 'الاسم'),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: typeCtrl,
                        decoration: InputDecoration(
                          labelText: l10n.tr('Type', 'النوع'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: colorCtrl,
                        decoration: InputDecoration(
                          labelText: l10n.tr('Color', 'اللون'),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: brandCtrl,
                        decoration: InputDecoration(
                          labelText: l10n.tr('Brand', 'الماركة'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: sizeCtrl,
                        decoration: InputDecoration(
                          labelText: l10n.tr('Size', 'المقاس'),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: materialCtrl,
                        decoration: InputDecoration(
                          labelText: l10n.tr('Material', 'الخامة'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: seasonCtrl,
                        decoration: InputDecoration(
                          labelText: l10n.tr('Season', 'الموسم'),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: styleCtrl,
                        decoration: InputDecoration(
                          labelText: l10n.tr('Style', 'الأسلوب'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: occasionCtrl,
                        decoration: InputDecoration(
                          labelText: l10n.tr('Occasion', 'المناسبة'),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: notesCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: l10n.tr('Care & Notes', 'العناية والملاحظات'),
                  ),
                ),
                const SizedBox(height: 14),
                PillButton(
                  label: l10n.tr('Save Changes', 'حفظ التغييرات'),
                  onPressed: () async {
                    final nav = Navigator.of(ctx);
                    await cubit.updateItem(
                      item.copyWith(
                        name: nameCtrl.text.trim().isEmpty
                            ? item.name
                            : nameCtrl.text.trim(),
                        itemType: typeCtrl.text.trim(),
                        colorName: colorCtrl.text.trim().isEmpty
                            ? item.colorName
                            : colorCtrl.text.trim(),
                        brand: brandCtrl.text.trim(),
                        size: sizeCtrl.text.trim(),
                        material: materialCtrl.text.trim(),
                        season: seasonCtrl.text.trim(),
                        style: styleCtrl.text.trim(),
                        occasion: occasionCtrl.text.trim(),
                        careNotes: notesCtrl.text.trim(),
                      ),
                      newCategorySlug: selectedCategory,
                      newImageBytes: pendingImageBytes,
                    );
                    nav.pop();
                  },
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: () async {
                      final nav = Navigator.of(ctx);
                      final pageNav = Navigator.of(context);
                      await cubit.deleteItem(item.id!);
                      nav.pop();
                      pageNav.maybePop();
                    },
                    icon: Icon(Icons.delete_outline, color: c.error, size: 18),
                    label: Text(
                      l10n.tr('Delete Garment', 'حذف القطعة'),
                      style: TextStyle(color: c.error),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    nameCtrl.dispose();
    typeCtrl.dispose();
    colorCtrl.dispose();
    brandCtrl.dispose();
    sizeCtrl.dispose();
    materialCtrl.dispose();
    seasonCtrl.dispose();
    styleCtrl.dispose();
    occasionCtrl.dispose();
    notesCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final ar   = l10n.isArabic;
    final c    = StyliQColors.of(context);
    final cubit = maybeWatchCubit<WardrobeCubit>(context);
    final item  = _resolveItem(cubit);
    final isFav = item?.isFavorite ?? false;
    final imagePath = item?.imagePath ?? 'assets/images/wardrobe_coat.jpg';
    final categoryLabel = item != null
        ? item.categorySlug.toUpperCase()
        : l10n.tr('OUTERWEAR', 'معاطف وسترات');
    final name = item?.displayName(isArabic: ar) ??
        l10n.tr('Olive Utility Jacket', 'جاكيت عملي زيتي');
    final brandSubtitle = item != null && item.brand.isNotEmpty
        ? '${item.brand}${item.size.isNotEmpty ? ' • ${item.size}' : ''}'
        : l10n.tr('Atelier Collection / Studio Line',
            'مجموعة الأتيليه / خط الاستوديو');
    final colorValue = item?.displayColor(isArabic: ar) ??
        l10n.tr('Olive Green', 'أخضر زيتي');
    final patternValue = item?.pattern ?? l10n.tr('Solid', 'سادة');
    final materialValue = item != null && item.displayMaterial(isArabic: ar).isNotEmpty
        ? item.displayMaterial(isArabic: ar)
        : l10n.tr('100% Cotton Twill', 'قطن تويل ١٠٠٪');
    final seasonValue =
        item?.season ?? l10n.tr('Autumn / Winter', 'خريف / شتاء');
    final wearValue = item != null
        ? l10n.tr('${item.wearCount} Outfits', '${item.wearCount} إطلالات')
        : l10n.tr('14 Outfits', '١٤ إطلالة');
    final styleValue = item != null
        ? '${item.style}${item.occasion.isNotEmpty ? ' • ${item.occasion}' : ''}'
        : l10n.tr('Minimal Classic & Utility Tailoring',
            'كلاسيكي بسيط وتفصيل عملي');
    final careText = (item != null && item.careNotes.isNotEmpty)
        ? item.careNotes
        : l10n.tr(
            'Machine wash cold, hang dry. Pairs effortlessly with ivory cotton tees and straight-leg denim. Steam lightly between seasonal wears.',
            'غسيل آلي بارد وتجفيف معلقاً. يتناغم بسهولة مع تيشيرت قطني عاجي وبنطال دنيم مستقيم.',
          );
    return Scaffold(
      backgroundColor: c.background,
      bottomNavigationBar: const StyliQBottomNav(active: StyliQTab.wardrobe),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).maybePop(),
                  child: const _CircleBtn(icon: Icons.arrow_back),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.tr('Garment Detail', 'تفاصيل القطعة'),
                    style: l10n.style(AppTextStyles.headlineSerif
                        .copyWith(fontSize: 20, color: c.textPrimary)),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const LanguageToggle(compact: true),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () async {
                    final itemId = item?.id;
                    if (cubit == null || itemId == null) {
                      // Nothing persisted to favourite, so there is nothing to
                      // report as saved.
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.tr(
                            'This piece is not saved yet, so it cannot be favourited.',
                            'هذه القطعة غير محفوظة بعد، لذا لا يمكن إضافتها للمفضلة.',
                          )),
                        ),
                      );
                      return;
                    }
                    final saved = await cubit.toggleFavorite(itemId);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(saved == null
                            ? l10n.tr(
                                'Could not update favourites. Try again.',
                                'تعذّر تحديث المفضلة. حاول مرة أخرى.',
                              )
                            : saved
                                ? l10n.tr('Saved to favourites.',
                                    'تم الحفظ في المفضلة.')
                                : l10n.tr('Removed from favourites.',
                                    'تمت الإزالة من المفضلة.')),
                      ),
                    );
                  },
                  child: _CircleBtn(
                    icon: isFav ? Icons.favorite : Icons.favorite_border,
                    filled: isFav,
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.tr(
                        'Share link copied.',
                        'تم نسخ رابط المشاركة.',
                      )),
                    ),
                  ),
                  child: const _CircleBtn(icon: Icons.ios_share),
                ),
              ],
            ),
            const SizedBox(height: 12),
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
                      Icon(Icons.auto_awesome, size: 14, color: c.chipText),
                      const SizedBox(width: 6),
                      Text(
                        l10n.tr('ATELIER ARCHIVE', 'أرشيف الأتيليه'),
                        style: l10n.caps.copyWith(color: c.chipText),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Hero
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: SizedBox(
                height: (MediaQuery.sizeOf(context).height * 0.38)
                    .clamp(240.0, 340.0),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    StyliQImage(path: imagePath, fit: BoxFit.cover),
                    Align(
                      alignment: AlignmentDirectional.topStart,
                      child: _Chip(
                        dot: true,
                        text: l10n.tr('Pristine Condition', 'حالة ممتازة'),
                        margin: const EdgeInsets.all(12),
                      ),
                    ),
                    Align(
                      alignment: AlignmentDirectional.bottomEnd,
                      child: _Chip(
                        icon: Icons.rotate_90_degrees_ccw,
                        text: l10n.tr('360° STUDIO', 'استوديو ٣٦٠°'),
                        margin: const EdgeInsets.all(12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    categoryLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: l10n.caps.copyWith(color: c.accentStrong),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome, size: 12, color: c.accentStrong),
                      const SizedBox(width: 4),
                      Text(
                        l10n.tr('Top 5% Worn', 'الأكثر ارتداءً ٥٪'),
                        style: l10n.style(AppTextStyles.label
                            .copyWith(fontSize: 11, color: c.accentStrong)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              name,
              style: l10n.style(
                  AppTextStyles.headlineSerif.copyWith(color: c.textPrimary)),
            ),
            const SizedBox(height: 4),
            Text(
              brandSubtitle,
              style:
                  l10n.style(AppTextStyles.body.copyWith(color: c.textSecondary)),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.tr('Garment Specifications', 'مواصفات القطعة'),
                    overflow: TextOverflow.ellipsis,
                    style: l10n.style(AppTextStyles.headlineSerif
                        .copyWith(fontSize: 19, color: c.textPrimary)),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.tr('Verified Specs', 'مواصفات موثّقة'),
                  style: l10n.style(AppTextStyles.label
                      .copyWith(fontSize: 11, color: c.accentStrong)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _SpecTile(
                    label: l10n.tr('COLOR', 'اللون'),
                    value: colorValue,
                    sub: item?.secondaryColor.isNotEmpty == true
                        ? item!.secondaryColor
                        : l10n.tr('Warm Khaki Tone', 'درجة كاكي دافئة'),
                    dotColor: const Color(0xFF6B6248),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SpecTile(
                    label: l10n.tr('PATTERN', 'النقشة'),
                    value: patternValue,
                    sub: l10n.tr('Matte Weave', 'نسيج مطفي'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: c.border),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: c.chipBg,
                    child:
                        Icon(Icons.texture, color: c.accentStrong, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.tr('COMPOSITION', 'التكوين'),
                          style: l10n.caps
                              .copyWith(fontSize: 10, color: c.accentStrong),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          materialValue,
                          style: l10n.style(AppTextStyles.headlineSerif
                              .copyWith(fontSize: 17, color: c.textPrimary)),
                        ),
                        Text(
                          l10n.tr('Heavyweight garment-dyed weave',
                              'نسيج ثقيل مصبوغ بعناية'),
                          style: l10n.style(AppTextStyles.body
                              .copyWith(fontSize: 12, color: c.textSecondary)),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.check_circle, color: c.accentStrong, size: 20),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _SpecTile(
                    icon: Icons.ac_unit,
                    label: l10n.tr('SEASONALITY', 'الموسمية'),
                    value: seasonValue,
                    sub: l10n.tr('Thermal Weight: Heavy', 'الوزن الحراري: ثقيل'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SpecTile(
                    label: l10n.tr('WEAR METRICS', 'معدل الارتداء'),
                    value: wearValue,
                    sub: l10n.tr('Synced Locally', 'محفوظ محلياً'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  l10n.tr('STYLE ARCHETYPE', 'الطابع الأسلوبي'),
                  style: l10n.caps.copyWith(color: c.accentStrong),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    styleValue,
                    style: l10n.style(AppTextStyles.headlineSerif
                        .copyWith(fontSize: 20, color: c.textPrimary)),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: c.border),
                  ),
                  child: Text(
                    l10n.tr('Capsule\nStaple', 'قطعة\nأساسية'),
                    textAlign: TextAlign.center,
                    style: l10n.style(AppTextStyles.label
                        .copyWith(fontSize: 11, color: c.textPrimary)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.dry_cleaning,
                          size: 16, color: c.accentStrong),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.tr('GARMENT CARE & NOTES',
                              'العناية بالقطعة والملاحظات'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: l10n.caps.copyWith(color: c.accentStrong),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    careText,
                    style: l10n.style(AppTextStyles.body.copyWith(
                        fontSize: 13, color: c.textSecondary, height: 1.45)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.dry_cleaning, size: 16, color: c.textPrimary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.tr('Styling Synergy', 'تناغم التنسيق'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: l10n.style(AppTextStyles.headlineSerif
                        .copyWith(fontSize: 19, color: c.textPrimary)),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: c.chipBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    l10n.tr('2 Outfits Created', 'تم إنشاء إطلالتين'),
                    style: l10n.style(AppTextStyles.label
                        .copyWith(fontSize: 11, color: c.chipText)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _SynergyCard(
                    asset: 'assets/images/wardrobe_blouse.jpg',
                    slot: l10n.tr('Base Layer', 'الطبقة الأساسية'),
                    name: l10n.tr('Ivory Cotton Tee', 'تيشيرت قطني عاجي'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SynergyCard(
                    asset: 'assets/images/wardrobe_pants.jpg',
                    slot: l10n.tr('Tailored Layer', 'الطبقة المفصلة'),
                    name: l10n.tr('Navy Tailored Blazer', 'بليزر كحلي مفصل'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: c.accentStrong,
                  foregroundColor: c.onAccent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26)),
                ),
                onPressed: () => _openEditModal(context, l10n, cubit, item),
                icon: Icon(Icons.edit_note, color: c.onAccent),
                label: Text(
                  l10n.tr('Edit Garment Details', 'تعديل تفاصيل القطعة'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: l10n.style(
                      AppTextStyles.button.copyWith(color: c.onAccent)),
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

class _CircleBtn extends StatelessWidget {
  const _CircleBtn({required this.icon, this.filled = false});
  final IconData icon;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = StyliQColors.of(context);
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? c.accentStrong : c.card,
        border: Border.all(color: filled ? c.accentStrong : c.border),
      ),
      child: Icon(
        icon,
        size: 18,
        color: filled ? c.onAccent : c.textPrimary,
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.text,
    this.icon,
    this.dot = false,
    this.margin = EdgeInsets.zero,
  });
  final String text;
  final IconData? icon;
  final bool dot;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Container(
      margin: margin,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.card.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Icon(Icons.circle, size: 7, color: c.accentStrong),
            const SizedBox(width: 5),
          ],
          if (icon != null) ...[
            Icon(icon, size: 13, color: c.textPrimary),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: l10n.style(AppTextStyles.label
                .copyWith(fontSize: 11, color: c.textPrimary)),
          ),
        ],
      ),
    );
  }
}

class _SpecTile extends StatelessWidget {
  const _SpecTile({
    required this.label,
    required this.value,
    required this.sub,
    this.dotColor,
    this.icon,
  });
  final String label;
  final String value;
  final String sub;
  final Color? dotColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 12, color: c.accentStrong),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  label,
                  style: l10n.caps
                      .copyWith(fontSize: 10, color: c.accentStrong),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (dotColor != null) ...[
                const Spacer(),
                Icon(Icons.circle, size: 12, color: dotColor),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: l10n.style(AppTextStyles.headlineSerif
                .copyWith(fontSize: 17, color: c.textPrimary)),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            style: l10n.style(AppTextStyles.body
                .copyWith(fontSize: 11, color: c.textSecondary)),
          ),
        ],
      ),
    );
  }
}

class _SynergyCard extends StatelessWidget {
  const _SynergyCard({
    required this.asset,
    required this.slot,
    required this.name,
  });
  final String asset;
  final String slot;
  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 140,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(asset, fit: BoxFit.cover),
                Align(
                  alignment: AlignmentDirectional.topStart,
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: c.card.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      slot,
                      style: l10n.style(AppTextStyles.label
                          .copyWith(fontSize: 10, color: c.textPrimary)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Text(
              name,
              style: l10n.style(AppTextStyles.headlineSerif
                  .copyWith(fontSize: 15, color: c.textPrimary)),
            ),
          ),
        ],
      ),
    );
  }
}
