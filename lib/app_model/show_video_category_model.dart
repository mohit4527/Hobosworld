class ShowVideoCategoryModel {
  final String id;
  final String userId;
  final String categoryId;
  final String title;
  final String subtitle;
  final String image;
  final String description;
  final String videos;
  final String createdAt;
  final String updatedAt;
  final String categoryName;
  final String userName;

  ShowVideoCategoryModel({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.title,
    required this.subtitle,
    required this.image,
    required this.description,
    required this.videos,
    required this.createdAt,
    required this.updatedAt,
    required this.categoryName,
    required this.userName,
  });

  factory ShowVideoCategoryModel.fromJson(Map<String, dynamic> json) {
    return ShowVideoCategoryModel(
      id: json['id'],
      userId: json['user_id'],
      categoryId: json['category_id'],
      title: json['title'],
      subtitle: json['subtitle'],
      image: json['image'],
      description: json['description'],
      videos: json['videos'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      categoryName: json['category_name'],
      userName: json['user_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'category_id': categoryId,
      'title': title,
      'subtitle': subtitle,
      'image': image,
      'description': description,
      'videos': videos,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'category_name': categoryName,
      'user_name': userName,
    };
  }
}