// Response of GET /api/categories (see api-contract.md, Categories).
// Named ListingCategory because Flutter already has a class called Category.
class ListingCategory {
  const ListingCategory({
    required this.code,
    required this.name,
    required this.imageUrl,
    required this.subcategories,
  });

  final String code; // use for logic, never the name
  final String name; // already in the app language
  final String? imageUrl;
  final List<Subcategory> subcategories;

  factory ListingCategory.fromJson(Map<String, dynamic> json) {
    return ListingCategory(
      code: json['code'] as String,
      name: json['name'] as String,
      imageUrl: json['imageUrl'] as String?,
      subcategories: (json['subcategories'] as List)
          .map((e) => Subcategory.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Subcategory {
  const Subcategory({
    required this.code,
    required this.name,
    required this.defaultPriceUnit,
  });

  final String code;
  final String name;
  final String defaultPriceUnit; // HOUR, DAY, NIGHT or MONTH

  factory Subcategory.fromJson(Map<String, dynamic> json) {
    return Subcategory(
      code: json['code'] as String,
      name: json['name'] as String,
      defaultPriceUnit: json['defaultPriceUnit'] as String,
    );
  }
}
