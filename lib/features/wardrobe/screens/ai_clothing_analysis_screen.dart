import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/locale/app_strings.dart';
import '../../../core/network/ai_exception.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/styliq_colors.dart';
import '../../../core/widgets/styliq_widgets.dart';
import '../../ai/data/ai_service.dart';
import '../../ai/models/garment_analysis_result.dart';
import '../cubit/wardrobe_cubit.dart';

/// AI Clothing Analysis.
///
/// Sends the chosen photo to the StyliQ AI service (Gemini for the garment
/// description, OpenCV for the exact colours), shows the result as editable
/// fields, and saves the piece into SQLite + local image storage.
///
/// Failure paths never block the user: on any error they can retry, pick
/// another photo, or enter the details manually. Everything stays editable
/// because the AI can be wrong.
class AiClothingAnalysisScreen extends StatefulWidget {
  const AiClothingAnalysisScreen({
    super.key,
    this.stagedImageBytes,
    this.manualEntry = false,
  });

  final Uint8List? stagedImageBytes;

  /// Skip the AI and start with an empty form.
  final bool manualEntry;

  @override
  State<AiClothingAnalysisScreen> createState() =>
      _AiClothingAnalysisScreenState();
}

enum _Phase { analyzing, ready, failed }

/// (English, Arabic, hex): a small palette for manual colour picking.
const List<(String, String, String)> _palette = [
  ('Black', 'أسود', '#1A1A1A'),
  ('Charcoal', 'فحمي', '#36454F'),
  ('Grey', 'رمادي', '#808080'),
  ('White', 'أبيض', '#FFFFFF'),
  ('Ivory', 'عاجي', '#F3EBDD'),
  ('Beige', 'بيج', '#D9C3A0'),
  ('Camel', 'جملي', '#C19A6B'),
  ('Brown', 'بني', '#8B5A2B'),
  ('Navy', 'كحلي', '#1F2A44'),
  ('Blue', 'أزرق', '#2F5DA8'),
  ('Light Blue', 'أزرق فاتح', '#9CC3E6'),
  ('Green', 'أخضر', '#3E8E41'),
  ('Olive', 'زيتوني', '#6B6B2F'),
  ('Yellow', 'أصفر', '#E8C938'),
  ('Orange', 'برتقالي', '#E67E22'),
  ('Red', 'أحمر', '#C0392B'),
  ('Burgundy', 'عنابي', '#6D1F2F'),
  ('Pink', 'وردي', '#F4A6C0'),
  ('Purple', 'بنفسجي', '#7B4B94'),
];

Color _hexToColor(String hex) {
  try {
    return Color(int.parse('FF${hex.replaceFirst('#', '')}', radix: 16));
  } catch (_) {
    return const Color(0xFF808080);
  }
}

class _AiClothingAnalysisScreenState extends State<AiClothingAnalysisScreen> {
  _Phase _phase = _Phase.ready;
  AiException? _error;
  bool _aiFilled = false;
  bool _saving = false;

  /// Incremented on every request so a late answer to an old one is ignored.
  int _attempt = 0;

  /// Fields the user changed after the AI filled them.
  final Set<String> _edited = {};

  String _name = '';
  String _nameAr = '';
  String _categorySlug = 'tops';
  String _itemType = '';
  String _colorName = '';
  String _colorNameAr = '';
  String _colorHex = GarmentAnalysisResult.defaultHex;
  String _secondaryColor = '';
  String _pattern = 'Solid';
  String _material = '';
  String _materialAr = '';
  final String _brand = '';
  String _size = 'M';
  String _style = 'Minimal Classic';
  String _season = 'All-Season';
  String _occasion = '';

  @override
  void initState() {
    super.initState();
    final hasPhoto = widget.stagedImageBytes != null;
    if (hasPhoto && !widget.manualEntry) {
      _phase = _Phase.analyzing;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _analyze();
      });
    }
  }

  AiService _aiService() {
    try {
      return context.read<AiService>();
    } catch (_) {
      return AiService();
    }
  }

  Future<void> _analyze() async {
    final bytes = widget.stagedImageBytes;
    if (bytes == null) return;
    final attempt = ++_attempt;
    setState(() {
      _phase = _Phase.analyzing;
      _error = null;
    });
    final service = _aiService();
    try {
      final result = await service
          .analyzeGarment(bytes)
          .timeout(const Duration(seconds: 65));
      if (!mounted || attempt != _attempt) return;
      setState(() {
        _apply(result);
        _aiFilled = true;
        _edited.clear();
        _phase = _Phase.ready;
      });
    } on TimeoutException catch (e) {
      if (!mounted || attempt != _attempt) return;
      setState(() {
        _error = AiException(AiErrorKind.timeout, e.message ?? 'timeout');
        _phase = _Phase.failed;
      });
    } on AiException catch (e) {
      if (!mounted || attempt != _attempt) return;
      setState(() {
        _error = e;
        _phase = _Phase.failed;
      });
    } catch (e) {
      if (!mounted || attempt != _attempt) return;
      setState(() {
        _error = AiException(AiErrorKind.unknown, '$e');
        _phase = _Phase.failed;
      });
    }
  }

  void _apply(GarmentAnalysisResult r) {
    _name = r.name.isNotEmpty
        ? r.name
        : (r.itemType.isNotEmpty ? r.itemType : 'Garment');
    _nameAr = r.nameAr;
    _categorySlug = r.categorySlug;
    _itemType = r.itemType;
    _colorName = r.colorName.isNotEmpty ? r.colorName : 'Neutral';
    _colorNameAr = r.colorNameAr;
    _colorHex = r.colorHex;
    _secondaryColor = r.secondaryColor;
    _pattern = r.pattern;
    _material = r.material;
    _materialAr = r.materialAr;
    _style = r.style;
    _season = r.season;
    _occasion = r.occasion;
  }

  void _enterManually() {
    _attempt++; // drop any in-flight analysis
    setState(() {
      _aiFilled = false;
      _error = null;
      _phase = _Phase.ready;
    });
  }

  String _shown(AppL10n l10n, String en, String ar) =>
      l10n.isArabic && ar.isNotEmpty ? ar : en;

  Future<void> _editField({
    required AppL10n l10n,
    required String title,
    required String currentValue,
    required ValueChanged<String> onChanged,
  }) async {
    final controller = TextEditingController(text: currentValue);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(controller: controller, autofocus: true),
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
    if (result != null && result.isNotEmpty && mounted) {
      setState(() => onChanged(result));
    }
  }

  Future<void> _pickColor(AppL10n l10n) async {
    final selected = await showDialog<(String, String, String)>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l10n.tr('Main Color', 'اللون الرئيسي')),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final entry in _palette)
                  GestureDetector(
                    onTap: () => Navigator.of(ctx).pop(entry),
                    child: SizedBox(
                      width: 62,
                      child: Column(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: _hexToColor(entry.$3),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.black26),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.tr(entry.$1, entry.$2),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    if (selected != null && mounted) {
      setState(() {
        _colorName = selected.$1;
        _colorNameAr = selected.$2;
        _colorHex = selected.$3;
        _edited.add('color');
      });
    }
  }

  Future<void> _pickCategory(AppL10n l10n) async {
    final options = [
      ('tops', l10n.tr('Tops', 'علوي')),
      ('outerwear', l10n.tr('Outerwear', 'معاطف')),
      ('bottoms', l10n.tr('Bottoms', 'سفلي')),
      ('dresses', l10n.tr('Dresses', 'فساتين')),
      ('shoes', l10n.tr('Shoes', 'أحذية')),
      ('bags', l10n.tr('Bags', 'حقائب')),
      ('accessories', l10n.tr('Accessories', 'إكسسوار')),
    ];
    final selected = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l10n.tr('Select Category', 'اختر الفئة')),
        children: [
          for (final (slug, label) in options)
            SimpleDialogOption(
              onPressed: () => Navigator.of(ctx).pop(slug),
              child: Text(label),
            ),
        ],
      ),
    );
    if (selected != null && mounted) {
      setState(() {
        if (selected != _categorySlug) {
          _itemType = '';
        }
        _categorySlug = selected;
        _edited.add('category');
      });
    }
  }

  String _categoryLabel(AppL10n l10n) {
    switch (_categorySlug) {
      case 'outerwear':
        return l10n.tr('Outerwear', 'معاطف');
      case 'bottoms':
        return l10n.tr('Bottoms', 'سفلي');
      case 'dresses':
        return l10n.tr('Dresses', 'فساتين');
      case 'shoes':
        return l10n.tr('Shoes', 'أحذية');
      case 'bags':
        return l10n.tr('Bags', 'حقائب');
      case 'accessories':
        return l10n.tr('Accessories', 'إكسسوار');
      default:
        return l10n.tr('Tops', 'علوي');
    }
  }

  Future<void> _saveToWardrobe(AppL10n l10n) async {
    if (_saving) return;
    if (_name.trim().isEmpty || _colorName.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.tr(
              'Please add a name and a main color first.',
              'أضف اسماً ولوناً رئيسياً أولاً.',
            ),
          ),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final cubit = maybeReadCubit<WardrobeCubit>(context);
      if (cubit != null) {
        final saved = await cubit.addItem(
          name: _name,
          nameAr: _nameAr,
          categorySlug: _categorySlug,
          itemType: _itemType,
          colorName: _colorName,
          colorNameAr: _colorNameAr,
          colorHex: _colorHex,
          secondaryColor: _secondaryColor,
          brand: _brand,
          size: _size,
          material: _material,
          materialAr: _materialAr,
          pattern: _pattern,
          season: _season,
          style: _style,
          occasion: _occasion.isEmpty ? 'Everyday' : _occasion,
          imagePath: 'assets/images/wardrobe_blouse.jpg',
          isAssetImage: widget.stagedImageBytes == null,
          imageBytes: widget.stagedImageBytes,
        );
        if (!mounted) return;
        if (saved == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                l10n.tr(
                  'Could not save garment. Please try again.',
                  'تعذّر حفظ القطعة. حاول مرة أخرى.',
                ),
              ),
            ),
          );
          return;
        }
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.tr(
              'Garment saved to your wardrobe.',
              'تم حفظ القطعة في خزانتك.',
            ),
          ),
        ),
      );
      Navigator.of(context).maybePop();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.tr(
              'Could not save garment. Please try again.',
              'تعذّر حفظ القطعة. حاول مرة أخرى.',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Badge shown on each row: where the value came from.
  (String, IconData) _badge(AppL10n l10n, String key) {
    if (_edited.contains(key)) {
      return (l10n.tr('Edited', 'معدّل'), Icons.edit_outlined);
    }
    if (_aiFilled) {
      return (l10n.tr('AI', 'ذكاء'), Icons.auto_awesome);
    }
    return (l10n.tr('Manual', 'يدوي'), Icons.edit_note);
  }

  Widget _row(
    AppL10n l10n, {
    required String key,
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
    Color? swatch,
    bool showDivider = true,
  }) {
    final (badgeLabel, badgeIcon) = _badge(l10n, key);
    return _PropertyRow(
      icon: icon,
      label: label,
      value: value.isEmpty ? l10n.tr('Tap to add', 'اضغط للإضافة') : value,
      badgeLabel: badgeLabel,
      badgeIcon: badgeIcon,
      swatch: swatch,
      showDivider: showDivider,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    final ready = _phase == _Phase.ready;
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
                    child: Icon(
                      Icons.arrow_back,
                      size: 18,
                      color: c.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.tr('AI Analysis', 'تحليل الذكاء'),
                    overflow: TextOverflow.ellipsis,
                    style: l10n.style(
                      AppTextStyles.headlineSerif.copyWith(
                        fontSize: 21,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const LanguageToggle(compact: true),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => Navigator.of(context).maybePop(),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.card,
                      border: Border.all(color: c.border),
                    ),
                    child: Icon(Icons.close, size: 16, color: c.textPrimary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.circle, size: 7, color: c.accentStrong),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    _aiFilled || _phase == _Phase.analyzing
                        ? l10n.tr('AI VISION', 'الرؤية الذكية')
                        : l10n.tr('GARMENT DETAILS', 'تفاصيل القطعة'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: l10n.caps.copyWith(color: c.accentStrong),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _PhotoCard(
              bytes: widget.stagedImageBytes,
              analyzing: _phase == _Phase.analyzing,
              aiFilled: _aiFilled,
            ),
            const SizedBox(height: 14),
            _StatusCard(
              phase: _phase,
              aiFilled: _aiFilled,
              error: _error,
              hasPhoto: widget.stagedImageBytes != null,
              onRetry: _analyze,
              onManual: _enterManually,
              onChoosePhoto: () => Navigator.of(context).maybePop(),
            ),
            if (ready) ...[
              const SizedBox(height: 16),
              Text(
                _aiFilled
                    ? l10n.tr('REVIEW & EDIT', 'راجع وعدّل')
                    : l10n.tr('ENTER DETAILS', 'أدخل التفاصيل'),
                style: l10n.caps.copyWith(
                  fontSize: 10.5,
                  color: c.accentStrong,
                ),
              ),
              const SizedBox(height: 10),
              _row(
                l10n,
                key: 'name',
                icon: Icons.label_outline,
                label: l10n.tr('Garment Name', 'اسم القطعة'),
                value: _shown(l10n, _name, _nameAr),
                onTap: () => _editField(
                  l10n: l10n,
                  title: l10n.tr('Garment Name', 'اسم القطعة'),
                  currentValue: _shown(l10n, _name, _nameAr),
                  onChanged: (v) {
                    if (l10n.isArabic && _nameAr.isNotEmpty) {
                      _nameAr = v;
                    } else {
                      _name = v;
                      _nameAr = ''; // the old Arabic name no longer matches
                    }
                    _edited.add('name');
                  },
                ),
              ),
              _row(
                l10n,
                key: 'category',
                icon: Icons.checkroom,
                label: l10n.tr('Category', 'الفئة'),
                value: _itemType.isEmpty
                    ? _categoryLabel(l10n)
                    : '${_categoryLabel(l10n)} → $_itemType',
                onTap: () => _pickCategory(l10n),
              ),
              _row(
                l10n,
                key: 'color',
                icon: Icons.circle,
                swatch: _colorName.isEmpty ? null : _hexToColor(_colorHex),
                label: l10n.tr('Main Color', 'اللون الرئيسي'),
                value: _shown(l10n, _colorName, _colorNameAr),
                onTap: () => _pickColor(l10n),
              ),
              _row(
                l10n,
                key: 'secondary',
                icon: Icons.brush_outlined,
                label: l10n.tr('Secondary Color', 'اللون الثانوي'),
                value: _secondaryColor,
                onTap: () => _editField(
                  l10n: l10n,
                  title: l10n.tr('Secondary Color', 'اللون الثانوي'),
                  currentValue: _secondaryColor,
                  onChanged: (v) {
                    _secondaryColor = v;
                    _edited.add('secondary');
                  },
                ),
              ),
              _row(
                l10n,
                key: 'pattern',
                icon: Icons.texture,
                label: l10n.tr('Pattern', 'النقشة'),
                value: _pattern,
                onTap: () => _editField(
                  l10n: l10n,
                  title: l10n.tr('Pattern', 'النقشة'),
                  currentValue: _pattern,
                  onChanged: (v) {
                    _pattern = v;
                    _edited.add('pattern');
                  },
                ),
              ),
              _row(
                l10n,
                key: 'material',
                icon: Icons.settings_suggest_outlined,
                label: l10n.tr('Material (estimate)', 'الخامة (تقديرية)'),
                value: _shown(l10n, _material, _materialAr),
                onTap: () => _editField(
                  l10n: l10n,
                  title: l10n.tr('Material', 'الخامة'),
                  currentValue: _shown(l10n, _material, _materialAr),
                  onChanged: (v) {
                    if (l10n.isArabic && _materialAr.isNotEmpty) {
                      _materialAr = v;
                    } else {
                      _material = v;
                      _materialAr = '';
                    }
                    _edited.add('material');
                  },
                ),
              ),
              _row(
                l10n,
                key: 'size',
                icon: Icons.straighten,
                label: l10n.tr('Brand & Size', 'الماركة والمقاس'),
                value: _brand.isEmpty ? _size : '$_brand • $_size',
                onTap: () => _editField(
                  l10n: l10n,
                  title: l10n.tr('Size', 'المقاس'),
                  currentValue: _size,
                  onChanged: (v) {
                    _size = v;
                    _edited.add('size');
                  },
                ),
              ),
              _row(
                l10n,
                key: 'style',
                icon: Icons.home_outlined,
                label: l10n.tr('Style Vibe', 'الطابع الأسلوبي'),
                value: _style,
                onTap: () => _editField(
                  l10n: l10n,
                  title: l10n.tr('Style Vibe', 'الطابع الأسلوبي'),
                  currentValue: _style,
                  onChanged: (v) {
                    _style = v;
                    _edited.add('style');
                  },
                ),
              ),
              _row(
                l10n,
                key: 'season',
                icon: Icons.wb_sunny_outlined,
                label: l10n.tr('Seasonality', 'الموسمية'),
                value: _season,
                onTap: () => _editField(
                  l10n: l10n,
                  title: l10n.tr('Seasonality', 'الموسمية'),
                  currentValue: _season,
                  onChanged: (v) {
                    _season = v;
                    _edited.add('season');
                  },
                ),
              ),
              _row(
                l10n,
                key: 'occasion',
                icon: Icons.calendar_month_outlined,
                label: l10n.tr('Occasions', 'المناسبات'),
                value: _occasion,
                showDivider: false,
                onTap: () => _editField(
                  l10n: l10n,
                  title: l10n.tr('Occasions', 'المناسبات'),
                  currentValue: _occasion,
                  onChanged: (v) {
                    _occasion = v;
                    _edited.add('occasion');
                  },
                ),
              ),
              const SizedBox(height: 16),
              PillButton(
                label: _saving
                    ? l10n.tr('Saving…', 'جارٍ الحفظ…')
                    : l10n.tr('Save to Wardrobe', 'حفظ في الخزانة'),
                showArrow: true,
                onPressed: _saving ? null : () => _saveToWardrobe(l10n),
              ),
            ],
            const SizedBox(height: 10),
            SizedBox(
              height: 50,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  backgroundColor: c.surface,
                  side: BorderSide(color: c.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                onPressed: () => Navigator.of(context).maybePop(),
                icon: Icon(
                  Icons.cancel_outlined,
                  size: 16,
                  color: c.textPrimary,
                ),
                label: Text(
                  l10n.tr('Cancel', 'إلغاء'),
                  style: l10n.style(
                    AppTextStyles.button.copyWith(
                      color: c.textPrimary,
                      fontSize: 13.5,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (widget.stagedImageBytes != null)
              Center(
                child: Text(
                  l10n.tr(
                    'The photo is sent to the AI service to analyze this garment.',
                    'تُرسل الصورة إلى خدمة الذكاء الاصطناعي لتحليل هذه القطعة.',
                  ),
                  textAlign: TextAlign.center,
                  style: l10n.style(
                    AppTextStyles.label.copyWith(
                      fontSize: 10.5,
                      color: c.textSecondary,
                    ),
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

class _PhotoCard extends StatelessWidget {
  const _PhotoCard({
    required this.bytes,
    required this.analyzing,
    required this.aiFilled,
  });

  final Uint8List? bytes;
  final bool analyzing;
  final bool aiFilled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        height: (MediaQuery.sizeOf(context).width * 0.72).clamp(220.0, 310.0),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (bytes != null)
              Image.memory(bytes!, fit: BoxFit.cover)
            else
              Image.asset(
                'assets/images/wardrobe_blouse.jpg',
                fit: BoxFit.cover,
              ),
            if (analyzing)
              Container(
                color: Colors.black.withValues(alpha: 0.35),
                child: Center(
                  child: CircularProgressIndicator(
                    color: c.white,
                    strokeWidth: 3,
                  ),
                ),
              ),
            if (aiFilled)
              PositionedDirectional(
                top: 12,
                start: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: c.card.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome, size: 12, color: c.accentStrong),
                      const SizedBox(width: 5),
                      Text(
                        l10n.tr('AI ANALYSIS', 'تحليل ذكي'),
                        style: l10n.caps.copyWith(
                          fontSize: 9,
                          color: c.textPrimary,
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

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.phase,
    required this.aiFilled,
    required this.error,
    required this.hasPhoto,
    required this.onRetry,
    required this.onManual,
    required this.onChoosePhoto,
  });

  final _Phase phase;
  final bool aiFilled;
  final AiException? error;
  final bool hasPhoto;
  final VoidCallback onRetry;
  final VoidCallback onManual;
  final VoidCallback onChoosePhoto;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);

    late final IconData icon;
    late final String title;
    late final String body;
    var isError = false;

    switch (phase) {
      case _Phase.analyzing:
        icon = Icons.blur_circular;
        title = l10n.tr(
          'StyliQ is analyzing your clothing...',
          'يقوم StyliQ بتحليل قطعتك...',
        );
        body = l10n.tr(
          'Identifying the type, colors and style. This takes a few seconds.',
          'نتعرّف على النوع والألوان والأسلوب. يستغرق ذلك ثوانٍ قليلة.',
        );
      case _Phase.failed:
        isError = true;
        icon = Icons.cloud_off_outlined;
        title = l10n.tr('Analysis unavailable', 'تعذّر التحليل');
        body = (error ?? const AiException(AiErrorKind.unknown)).message(
          isArabic: l10n.isArabic,
        );
      case _Phase.ready:
        if (aiFilled) {
          icon = Icons.check_circle_outline;
          title = l10n.tr('Analysis complete', 'اكتمل التحليل');
          body = l10n.tr(
            'Review the details below and fix anything that looks off.',
            'راجع التفاصيل أدناه وصحّح أي شيء غير دقيق.',
          );
        } else {
          icon = Icons.edit_note;
          title = l10n.tr('Manual entry', 'إدخال يدوي');
          body = hasPhoto
              ? l10n.tr(
                  'Fill in the details of this garment yourself.',
                  'أدخل تفاصيل هذه القطعة بنفسك.',
                )
              : l10n.tr(
                  'Add the details of your garment.',
                  'أضف تفاصيل قطعتك.',
                );
        }
    }

    final retryable = error?.isRetryable ?? false;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: isError
            ? Border.all(color: c.error.withValues(alpha: 0.5))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: isError ? c.error : c.accentStrong),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: l10n.style(
                    AppTextStyles.headlineSerif.copyWith(
                      fontSize: 15.5,
                      color: c.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (phase == _Phase.analyzing) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                minHeight: 6,
                backgroundColor: c.border,
                valueColor: AlwaysStoppedAnimation(c.accentStrong),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            body,
            style: l10n.style(
              AppTextStyles.body.copyWith(fontSize: 12, color: c.textSecondary),
            ),
          ),
          if (phase == _Phase.failed) ...[
            const SizedBox(height: 12),
            if (retryable) ...[
              PillButton(
                label: l10n.tr('Try again', 'حاول مرة أخرى'),
                onPressed: hasPhoto ? onRetry : null,
              ),
              const SizedBox(height: 8),
            ],
            PillButton(
              label: l10n.tr('Enter details manually', 'أدخل التفاصيل يدوياً'),
              variant: PillVariant.white,
              onPressed: onManual,
            ),
            const SizedBox(height: 6),
            Center(
              child: TextButton(
                onPressed: onChoosePhoto,
                child: Text(
                  l10n.tr('Choose another photo', 'اختر صورة أخرى'),
                  style: l10n.style(
                    AppTextStyles.label.copyWith(
                      fontSize: 12,
                      color: c.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PropertyRow extends StatelessWidget {
  const _PropertyRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.badgeLabel,
    required this.badgeIcon,
    this.swatch,
    this.showDivider = true,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final String badgeLabel;
  final IconData badgeIcon;
  final Color? swatch;
  final bool showDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: c.surface,
                  child: swatch != null
                      ? Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: swatch,
                            shape: BoxShape.circle,
                            border: Border.all(color: c.border),
                          ),
                        )
                      : Icon(icon, size: 15, color: c.accentStrong),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: l10n.style(
                          AppTextStyles.body.copyWith(
                            fontSize: 11,
                            color: c.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        value,
                        style: l10n.style(
                          AppTextStyles.bodyStrong.copyWith(
                            fontSize: 14.5,
                            color: c.textPrimary,
                          ),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: c.chipBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(badgeIcon, size: 11, color: c.accentStrong),
                      const SizedBox(width: 3),
                      Text(
                        badgeLabel,
                        style: l10n.style(
                          AppTextStyles.label.copyWith(
                            fontSize: 10,
                            color: c.chipText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (showDivider) Divider(height: 1, color: c.border),
      ],
    );
  }
}
