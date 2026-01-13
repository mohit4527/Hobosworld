class IntroVideosModel {
  final bool success;
  final List<IntroVideoData> data;

  IntroVideosModel({required this.success, required this.data});

  factory IntroVideosModel.fromJson(Map<String, dynamic> json) {
    return IntroVideosModel(
      success: json['success'] ?? false,
      data:
          json['data'] != null
              ? (json['data'] as List)
                  .map((item) => IntroVideoData.fromJson(item))
                  .toList()
              : [],
    );
  }
}

class IntroVideoData {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String video;
  final String createdBy;
  final bool isAdminContent;
  final String createdAt;
  final String updatedAt;

  IntroVideoData({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.video,
    required this.createdBy,
    required this.isAdminContent,
    required this.createdAt,
    required this.updatedAt,
  });

  factory IntroVideoData.fromJson(Map<String, dynamic> json) {
    return IntroVideoData(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      subtitle: json['subtitle'] ?? '',
      description: json['description'] ?? '',
      video: json['video'] ?? '',
      createdBy: json['createdBy'] ?? '',
      isAdminContent: json['isAdminContent'] ?? false,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  // Get full video URL
  String getVideoUrl() {
    if (video.startsWith('http')) {
      return video;
    }
    return 'https://s1.gyanpith.com$video';
  }
}
