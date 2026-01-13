class VideoModelUrl {
  final int id;
  final String title;
  final String description;
  final String image;
  final String videoUrl;


  VideoModelUrl({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.videoUrl,
  });

  factory VideoModelUrl.fromJson(Map<String, dynamic> json) {
    return VideoModelUrl(
      id: json['id'] ?? 0,
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      videoUrl: json['videos']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image': image,
      'videos': videoUrl,
    };
  }
}
