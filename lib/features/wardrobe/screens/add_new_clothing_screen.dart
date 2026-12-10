import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/storage/local_image_storage.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/styliq_colors.dart';
import '../../../core/widgets/styliq_widgets.dart';
import 'ai_clothing_analysis_screen.dart';

/// Add New Clothing — Figma node 2-7058.
/// Supports picking/capturing an image locally and passing it to analysis/save.
class AddNewClothingScreen extends StatefulWidget {
  const AddNewClothingScreen({super.key});

  @override
  State<AddNewClothingScreen> createState() => _AddNewClothingScreenState();
}

class _AddNewClothingScreenState extends State<AddNewClothingScreen> {
  Uint8List? _stagedImageBytes;

  Future<void> _pickImage(AppL10n l10n, ImageSource source) async {
    try {
      final bytes = await LocalImageStorage.instance.pickImageBytes(source);
      if (bytes == null || !mounted) return;
      setState(() => _stagedImageBytes = bytes);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.tr(
            'Unable to select image: $e',
            'تعذر اختيار الصورة: $e',
          )),
        ),
      );
    }
  }

  Future<void> _openAnalysis({bool manualEntry = false}) async {
    var bytes = _stagedImageBytes;
    if (!manualEntry && bytes == null) {
      try {
        final data = await rootBundle.load('assets/images/wardrobe_blouse.jpg');
        bytes = data.buffer.asUint8List();
      } catch (_) {
        bytes = null;
      }
    }
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AiClothingAnalysisScreen(
          stagedImageBytes: bytes,
          manualEntry: manualEntry,
        ),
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
                    l10n.tr('Add Clothing', 'إضافة قطعة'),
                    overflow: TextOverflow.ellipsis,
                    style: l10n.style(AppTextStyles.headlineSerif
                        .copyWith(fontSize: 21, color: c.textPrimary)),
                  ),
                ),
                const SizedBox(width: 8),
                const LanguageToggle(),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(Icons.circle, size: 7, color: c.accentStrong),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    l10n.tr('DIGITAL WARDROBE INTAKE', 'إدخال الخزانة الرقمية'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: l10n.caps.copyWith(color: c.accentStrong),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              l10n.tr('Capture or Upload Garment', 'التقط أو ارفع صورة القطعة'),
              style: l10n.style(AppTextStyles.headlineSerif.copyWith(
                  fontSize: 27, height: 1.15, color: c.textPrimary)),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.tr(
                'Photograph your piece against a clean, neutral background for optimal AI fabric and color detection.',
                'صوّر القطعة أمام خلفية محايدة ونظيفة للحصول على أدق تحليل ذكي للقماش واللون.',
              ),
              style: l10n.style(AppTextStyles.body.copyWith(
                  fontSize: 13.5, color: c.textSecondary, height: 1.45)),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.tr('INTAKE CHANNELS', 'طرق الإدخال'),
              style: l10n.caps.copyWith(color: c.accentStrong),
            ),
            const SizedBox(height: 10),
            _IntakeRow(
              icon: Icons.photo_camera_outlined,
              title: l10n.tr('Take Photo', 'التقاط صورة'),
              chip: l10n.tr('Instant', 'فوري'),
              subtitle: l10n.tr('Instant shutter with AI auto-alignment...',
                  'التقاط فوري مع محاذاة تلقائية بالذكاء...'),
              onTap: () => _pickImage(l10n, ImageSource.camera),
            ),
            const SizedBox(height: 10),
            _IntakeRow(
              icon: Icons.photo_library_outlined,
              title: l10n.tr('Upload from Gallery', 'الرفع من المعرض'),
              subtitle: l10n.tr('Select high-resolution photos from...',
                  'اختر صوراً عالية الدقة من معرضك...'),
              onTap: () => _pickImage(l10n, ImageSource.gallery),
            ),
            const SizedBox(height: 10),
            _IntakeRow(
              icon: Icons.collections_outlined,
              title: l10n.tr('Batch Multi-Item Upload', 'رفع متعدد دفعة واحدة'),
              chip: l10n.tr('Up to 10', 'حتى ١٠'),
              subtitle: l10n.tr('Upload up to 10 garments at once for...',
                  'ارفع حتى ١٠ قطع دفعة واحدة للتحليل...'),
              onTap: () => _pickImage(l10n, ImageSource.gallery),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Flexible(
                  child: Text(
                    l10n.tr('STAGED DRAFT', 'المسودة الجاهزة'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: l10n.caps.copyWith(color: c.accentStrong),
                  ),
                ),
                const SizedBox(width: 5),
                Icon(Icons.circle, size: 6, color: c.accentStrong),
                const Spacer(),
                const SizedBox(width: 8),
                Text(
                  l10n.tr('1 item buffered', 'قطعة واحدة جاهزة'),
                  style: l10n.style(AppTextStyles.label
                      .copyWith(fontSize: 11, color: c.textSecondary)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: c.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: (MediaQuery.sizeOf(context).width * 0.54)
                        .clamp(180.0, 240.0),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (_stagedImageBytes != null)
                          Image.memory(_stagedImageBytes!, fit: BoxFit.cover)
                        else
                          Image.asset('assets/images/wardrobe_blouse.jpg',
                              fit: BoxFit.cover),
                        Align(
                          alignment: AlignmentDirectional.topStart,
                          child: Container(
                            margin: const EdgeInsets.all(10),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: c.card.withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.auto_awesome,
                                    size: 12, color: c.accentStrong),
                                const SizedBox(width: 4),
                                Text(
                                  l10n.tr('Ready for AI Scan',
                                      'جاهز للمسح الذكي'),
                                  style: l10n.style(AppTextStyles.label
                                      .copyWith(
                                          fontSize: 11, color: c.textPrimary)),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Align(
                          alignment: AlignmentDirectional.topEnd,
                          child: Container(
                            margin: const EdgeInsets.all(10),
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: c.card.withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Icon(Icons.check_box_outline_blank,
                                size: 14, color: c.textPrimary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.tr('Ivory Cotton Tee',
                                    'تيشيرت قطني عاجي'),
                                style: l10n.style(AppTextStyles.headlineSerif
                                    .copyWith(
                                        fontSize: 19, color: c.textPrimary)),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _pickImage(l10n, ImageSource.gallery),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: c.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: c.border),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.photo_camera_outlined,
                                        size: 13, color: c.textPrimary),
                                    const SizedBox(width: 4),
                                    Text(
                                      l10n.tr('Retake', 'إعادة التقاط'),
                                      style: l10n.style(AppTextStyles.label
                                          .copyWith(
                                              fontSize: 11.5,
                                              color: c.textPrimary)),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.tr('Neutral backdrop confirmed (98% confidence)',
                              'تم تأكيد الخلفية المحايدة (ثقة ٩٨٪)'),
                          style: l10n.style(AppTextStyles.body.copyWith(
                              fontSize: 12, color: c.textSecondary)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: c.chipBg,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 15,
                    backgroundColor: c.card,
                    child: Icon(Icons.lightbulb_outline,
                        size: 16, color: c.accentStrong),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.tr(
                                    'Atelier Pro-Tip', 'نصيحة الأتيليه الذهبية'),
                                style: l10n.style(AppTextStyles.headlineSerif
                                    .copyWith(
                                        fontSize: 16, color: c.chipText)),
                              ),
                            ),
                            Icon(Icons.arrow_forward,
                                size: 15, color: c.accentStrong),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          l10n.tr(
                            'Lay garments flat or hang on a wooden hanger for precise silhouette detection and weave characterization.',
                            'افرد القطع بشكل مسطح أو علّقها على شماعة خشبية لاكتشاف دقيق للقصّة ونسيج القماش.',
                          ),
                          style: l10n.style(AppTextStyles.body.copyWith(
                              fontSize: 12.5,
                              color: c.textPrimary,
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
                onPressed: () => _openAnalysis(),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.auto_awesome, size: 16, color: c.onAccent),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        l10n.tr('Analyze Garment with AI',
                            'تحليل القطعة بالذكاء الاصطناعي'),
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
            const SizedBox(height: 12),
            Center(
              child: TextButton.icon(
                onPressed: () => _openAnalysis(manualEntry: true),
                icon: Icon(Icons.playlist_add, size: 16, color: c.textPrimary),
                label: Text(
                  l10n.tr('Enter Details Manually', 'إدخال التفاصيل يدوياً'),
                  style: l10n.style(AppTextStyles.label
                      .copyWith(fontSize: 13, color: c.textPrimary)),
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

class _IntakeRow extends StatelessWidget {
  const _IntakeRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.chip,
    this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final String? chip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return GestureDetector(
      onTap: onTap ??
          () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const AiClothingAnalysisScreen()),
              ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.border),
        ),
        child: Row(
          children: [
            const SizedBox(width: 2),
            CircleAvatar(
              radius: 21,
              backgroundColor: c.surface,
              child: Icon(icon, size: 19, color: c.textPrimary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: l10n.style(AppTextStyles.headlineSerif
                              .copyWith(fontSize: 15.5, color: c.textPrimary)),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (chip != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: c.chipBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            chip!,
                            style: l10n.style(AppTextStyles.label.copyWith(
                                fontSize: 9.5, color: c.chipText)),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: l10n.style(AppTextStyles.body.copyWith(
                        fontSize: 12, color: c.textSecondary)),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 14,
              backgroundColor: c.surface,
              child: Icon(Icons.arrow_forward, size: 14, color: c.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}
