class PopularModel {
  final String id;
  final String categoriesId;
  final String tripName;
  final String tripDescription;
  final String tripImage;
  final String createdAt;
  final String updatedAt;

  PopularModel({
    required this.id,
    required this.categoriesId,
    required this.tripName,
    required this.tripDescription,
    required this.tripImage,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PopularModel.fromJson(Map<String, dynamic> json) {
    return PopularModel(
      id: json['id'],
      categoriesId: json['categories_id'].toString().trim(), // \r\n remove kar diya
      tripName: json['trip_name'],
      tripDescription: json['trip_description'],
      tripImage: json['trip_image'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'categories_id': categoriesId,
      'trip_name': tripName,
      'trip_description': tripDescription,
      'trip_image': tripImage,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
