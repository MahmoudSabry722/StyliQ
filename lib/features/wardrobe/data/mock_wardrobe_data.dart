/// Mock data for My Wardrobe Main (Figma node 2-7196).
/// Real wardrobe storage/sync arrives with the team backend.
class WardrobePiece {
  const WardrobePiece({
    required this.image,
    required this.colorLabel,
    required this.category,
    required this.name,
    required this.trait,
    required this.outfits,
  });
  final String image;
  final String colorLabel;
  final String category;
  final String name;
  final String trait;
  final int outfits;
}

class MockWardrobeRepository {
  const MockWardrobeRepository();

  String capsule({bool isArabic = false}) =>
      isArabic ? 'كبسولة الخريف والشتاء' : 'AUTUMN/WINTER CAPSULE';
  String cataloged({bool isArabic = false}) =>
      isArabic ? '٩٢٪ مفهرس' : '92% Cataloged';
  int get archived => 148;
  Map<String, int> stats({bool isArabic = false}) => isArabic
      ? const {'علوي': 42, 'سفلي': 31, 'أحذية': 24, 'إكسسوار': 51}
      : const {'Tops': 42, 'Bottoms': 31, 'Shoes': 24, 'Accs': 51};
  List<(String key, String label, int count)> filters({bool isArabic = false}) =>
      isArabic
          ? const [
              ('all', 'الكل', 148),
              ('outerwear', 'معاطف', 16),
              ('tops', 'علوي', 42),
              ('bottoms', 'سفلي', 31),
              ('bags', 'حقائب', 18),
            ]
          : const [
              ('all', 'All', 148),
              ('outerwear', 'Outerwear', 16),
              ('tops', 'Tops', 42),
              ('bottoms', 'Bottoms', 31),
              ('bags', 'Bags', 18),
            ];
  List<WardrobePiece> pieces({bool isArabic = false}) => isArabic
      ? const [
          WardrobePiece(
            image: 'assets/images/wardrobe_coat.jpg',
            colorLabel: 'أخضر زيتي',
            category: 'OUTERWEAR',
            name: 'جاكيت عملي زيتي',
            trait: 'قطن تويل',
            outfits: 3,
          ),
          WardrobePiece(
            image: 'assets/images/wardrobe_blouse.jpg',
            colorLabel: 'أبيض عاجي',
            category: 'TOPS',
            name: 'تيشيرت قطني عاجي',
            trait: 'قطن عضوي',
            outfits: 6,
          ),
          WardrobePiece(
            image: 'assets/images/wardrobe_pants.jpg',
            colorLabel: 'أزرق كحلي',
            category: 'TOPS',
            name: 'بليزر كحلي مفصل',
            trait: 'قصة محددة',
            outfits: 5,
          ),
          WardrobePiece(
            image: 'assets/images/wardrobe_bag.jpg',
            colorLabel: 'أحمر كرزي',
            category: 'BAGS',
            name: 'حقيبة يد كرزية',
            trait: 'جلد ناعم',
            outfits: 8,
          ),
        ]
      : const [
          WardrobePiece(
            image: 'assets/images/wardrobe_coat.jpg',
            colorLabel: 'Olive Green',
            category: 'OUTERWEAR',
            name: 'Olive Utility Jacket',
            trait: 'Cotton Twill',
            outfits: 3,
          ),
          WardrobePiece(
            image: 'assets/images/wardrobe_blouse.jpg',
            colorLabel: 'Ivory White',
            category: 'TOPS',
            name: 'Ivory Cotton Tee',
            trait: 'Organic Cotton',
            outfits: 6,
          ),
          WardrobePiece(
            image: 'assets/images/wardrobe_pants.jpg',
            colorLabel: 'Navy Blue',
            category: 'TOPS',
            name: 'Navy Tailored Blazer',
            trait: 'Structured Fit',
            outfits: 5,
          ),
          WardrobePiece(
            image: 'assets/images/wardrobe_bag.jpg',
            colorLabel: 'Cherry Red',
            category: 'BAGS',
            name: 'Cherry Red Handbag',
            trait: 'Smooth Leather',
            outfits: 8,
          ),
        ];
  String inspiration({bool isArabic = false}) => isArabic
      ? 'نسّق الجاكيت الزيتي العملي مع التيشيرت القطني العاجي'
      : 'Pair the Olive Utility Jacket with the Ivory Cotton Tee';
}
