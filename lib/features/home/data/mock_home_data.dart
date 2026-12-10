/// Mock data for the Home screen (Figma node 30-1023).
/// The team replaces this with the real wardrobe/styling backend later.
class OutfitPiece {
  const OutfitPiece(this.name, this.detail);
  final String name;
  final String detail;
}

class StudioTile {
  const StudioTile(this.title, this.subtitle);
  final String title;
  final String subtitle;
}

class CuratedLook {
  const CuratedLook(this.image, this.matchPct, this.tag, this.title, this.detail);
  final String image;
  final int matchPct;
  final String tag;
  final String title;
  final String detail;
}

class ScheduledEnsemble {
  const ScheduledEnsemble(this.weekday, this.day, this.title, this.detail);
  final String weekday;
  final String day;
  final String title;
  final String detail;
}

class MockHomeRepository {
  const MockHomeRepository();

  String greeting({bool isArabic = false}) =>
      isArabic ? 'صباح الخير، أليكس' : 'Good Morning, Alex';
  String weatherLine({bool isArabic = false}) => isArabic
      ? '١٨°م نسيم خريف لطيف • الكبسولة متزامنة'
      : '18°C Mild Autumn Breeze • Capsule Synced';
  String styleTag({bool isArabic = false}) =>
      isArabic ? 'كلاسيكي بسيط' : 'Minimal Classic';
  String pickChip({bool isArabic = false}) =>
      isArabic ? 'اختيار اليوم' : "TODAY'S PICK";
  String pickOccasion({bool isArabic = false}) =>
      isArabic ? 'غداء عمل وزيارة معرض' : 'Executive & Gallery Lunch';
  String pickTitle({bool isArabic = false}) =>
      isArabic ? 'إطلالة البونشو الكريمي المحبوك' : 'The Cream Crochet Poncho Look';
  List<String> palette({bool isArabic = false}) => isArabic
      ? const ['عاجي', 'كريمي', 'رملي']
      : const ['Ivory', 'Cream', 'Sand'];
  List<OutfitPiece> pieces({bool isArabic = false}) => isArabic
      ? const [
          OutfitPiece('بونشو كروشيه محبوك', 'حواف عاجية مزينة'),
          OutfitPiece('تيشيرت مضلع أساسي', 'أبيض ناعم'),
          OutfitPiece('دنيم بقصة مستقيمة', 'درجة فاتحة'),
          OutfitPiece('بوت شمواه قصير', 'رملي دافئ'),
        ]
      : const [
          OutfitPiece('Crochet Knit Poncho', 'Ivory Fringe Hem'),
          OutfitPiece('Ribbed Base Tee', 'Soft White'),
          OutfitPiece('Straight-Leg Denim', 'Light Wash'),
          OutfitPiece('Suede Ankle Boots', 'Warm Sand'),
        ];
  List<StudioTile> studioTiles({bool isArabic = false}) => isArabic
      ? const [
          StudioTile('خزانتي', '١٤٨ قطعة مفهرسة'),
          StudioTile('المنسّق الذكي', 'تنسيقات حسب المناسبة'),
          StudioTile('إضافة قطعة', 'تحليل القماش والوسم الذكي'),
          StudioTile('المخطط', 'جداول الأسبوع'),
        ]
      : const [
          StudioTile('My Wardrobe', '148 garments indexed'),
          StudioTile('AI Stylist', 'Occasion formulas'),
          StudioTile('Add Piece', 'AI tag & fabric scan'),
          StudioTile('Planner', 'Weekly schedules'),
        ];
  List<CuratedLook> curated({bool isArabic = false}) => isArabic
      ? const [
          CuratedLook('assets/images/auth_curation.jpg', 97, 'أناقة عملية',
              'جاكيت زيتي وبنطال دنيم', 'قطن تويل، قبعة محبوكة، دنيم رمادي'),
          CuratedLook('assets/images/guest_beige.jpg', 95, 'أحادي جريء',
              'طقم صوف ماريجولد', 'صوف مشرق وبوت أبيض قصير'),
        ]
      : const [
          CuratedLook('assets/images/auth_curation.jpg', 97, 'STREET UTILITY',
              'Olive Field Jacket & Denim', 'Cotton twill, ribbed beanie, grey denim'),
          CuratedLook('assets/images/guest_beige.jpg', 95, 'BOLD MONOCHROME',
              'Marigold Fleece Tracksuit', 'Sunshine fleece, white ankle boots'),
        ];
  List<ScheduledEnsemble> ensembles({bool isArabic = false}) => isArabic
      ? const [
          ScheduledEnsemble('أربعاء', '١٦', 'افتتاح معرض خاص',
              'بدلة حرير منسدلة • حذاء مخملي'),
          ScheduledEnsemble('خميس', '١٧', 'استوديو الأتيليه اليومي',
              'كنزة واسعة • دنيم ياباني فاخر'),
        ]
      : const [
          ScheduledEnsemble('WED', '16', 'Private Gallery Opening',
              'Silk Drape Tuxedo • Velvet Flats'),
          ScheduledEnsemble('THU', '17', 'Casual Atelier Studio',
              'Oversized Knit • Japanese Selvedge Denim'),
        ];
  String proTipTitle({bool isArabic = false}) =>
      isArabic ? 'نصيحة المنسّق الذهبية' : "Stylist's Pro Tip";
  String proTipBody({bool isArabic = false}) => isArabic
      ? 'الطبقات الخفيفة هي مفتاح اليوم. ألقِ البونشو الكروشيه على كتفيك أثناء جولة المعرض بعد الظهر لإطلالة عصرية انسيابية.'
      : 'Light layering is the move today. Drape the crochet poncho over your '
          'shoulders during the afternoon gallery walk for natural editorial '
          'movement.';
}
