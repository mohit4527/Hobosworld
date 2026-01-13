class HomeIntroDetailModel {
  final int id;
  final String title;
  final String subtitle;
  final String description;
  final String videos;
  final String createdAt;
  final String updatedAt;

  HomeIntroDetailModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.videos,
    required this.createdAt,
    required this.updatedAt,
  });

  factory HomeIntroDetailModel.fromJson(Map<String, dynamic> json) {
    return HomeIntroDetailModel(
      id: json['id'],
      title: json['title'],
      subtitle: json['subtitle'],
      description: json['description'],
      videos: json['videos'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'description': description,
      'videos': videos,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}