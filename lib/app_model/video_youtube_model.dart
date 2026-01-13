class YoutubeModel {
  final int id;  // ✅ Changed from String to int
  final String title;
  final String? image;
  final String subtitle;
  final String description;
  final String videos;
  final String createdAt;
  final String updatedAt;

  YoutubeModel({
    required this.id,
    required this.title,
    this.image,
    required this.subtitle,
    required this.description,
    required this.videos,
    required this.createdAt,
    required this.updatedAt,
  });

  factory YoutubeModel.fromJson(Map<String, dynamic> json) {
    return YoutubeModel(
      id: json['id'] as int,  // ✅ Parse as int
      title: json['title'] ?? '',
      image: json['image'],
      subtitle: json['subtitle'] ?? '',
      description: json['description'] ?? '',
      videos: json['videos'] ?? '',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }
}