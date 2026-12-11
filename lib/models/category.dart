// One category returned by TheMealDB's categories.php endpoint.
class Category {
  const Category({
    required this.idCategory,
    required this.strCategory,
    required this.strCategoryThumb,
    required this.strCategoryDescription,
  });

  final String idCategory;
  final String strCategory;
  final String strCategoryThumb;
  final String strCategoryDescription;

  // Convert one JSON object into a Category. Missing values become empty text.
  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      idCategory: json['idCategory']?.toString() ?? '',
      strCategory: json['strCategory']?.toString() ?? '',
      strCategoryThumb: json['strCategoryThumb']?.toString() ?? '',
      strCategoryDescription:
          json['strCategoryDescription']?.toString() ?? '',
    );
  }
}
