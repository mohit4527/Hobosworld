class PopularCategoryModel {
  final int id;  // Changed from String to int
  final String title;
  final String image;
  final String category;

  PopularCategoryModel({
    required this.id,
    required this.title,
    required this.image,
    required this.category,
  });

  factory PopularCategoryModel.fromJson(Map<String, dynamic> json) {
    return PopularCategoryModel(
      id: json['id'] as int,  // Parse as int
      title: json['title'] ?? '',
      image: json['image'] ?? '',
      category: json['category'] ?? '',  // This field isn't in your API response
    );
  }
}