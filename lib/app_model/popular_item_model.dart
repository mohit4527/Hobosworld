class CategoryItemModel{
  final String id;
  final String title;
  final String image;
  final String price;
  final String place;
  final String shortDescription;

  CategoryItemModel({
    required this.id,
    required this.title,
    required this.image,
    required this.price,
    required this.place,
    required this.shortDescription,
  });

  factory CategoryItemModel.fromJson(Map<String, dynamic> json) {
    return CategoryItemModel(
      id: json['id'],
      title: json['title'],
      image: json['image'],
      price: json['price'],
      place: json['place'],
      shortDescription: json['short_description'],
    );
  }
}