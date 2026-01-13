class VideoData {
  final int id;
  final String userId;
  final String title;
  final String subtitle;
  final String description;
  final String imgThumnail;
  final String videoUrl;
  final String created;
  final String updated;
  final String? originalBlogId; // 🆆 ORIGINAL MONGODB _ID FOR REPORT API!

  VideoData({
    required this.id,
    required this.userId,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.imgThumnail,
    required this.videoUrl,
    required this.created,
    required this.updated,
    this.originalBlogId, // 🆆 OPTIONAL - FOR BLOG VIDEOS ONLY
  });

  factory VideoData.fromJson(Map<String, dynamic> json) {
    // Base URL for constructing full URLs
    const String baseUrl = 'https://s1.gyanpith.com';

    // Handle both My Videos API format and regular API format
    String videoPath = '';
    String thumbnailPath = '';
    int videoId = 0;
    String userIdStr = '';
    String createdAtStr = '';
    String? originalBlogId; // 🆔 STORE ORIGINAL MONGODB ID

    // Check if this is Blog API response format (has _id field)
    if (json.containsKey('_id')) {
      // 🎯 BLOG API FORMAT - CAPTURE ORIGINAL MONGODB ID!
      originalBlogId = json['_id']?.toString();
      videoId =
          json['_id']?.toString().hashCode ?? 0; // Convert ObjectId to int

      // Check if it's My Videos format or regular blog format
      if (json.containsKey('video')) {
        // My Videos API format
        userIdStr = json['user']?.toString() ?? '';
        videoPath = json['video']?.toString() ?? '';
        thumbnailPath = json['thumbnail']?.toString() ?? '';
        createdAtStr = json['createdAt']?.toString() ?? '';
      } else {
        // Regular Blog API format from home screen
        userIdStr = json['user']?['_id']?.toString() ?? '';
        videoPath = json['video']?.toString() ?? '';
        thumbnailPath = json['thumbnail']?.toString() ?? '';
        createdAtStr = json['createdAt']?.toString() ?? '';
      }
    } else {
      // Regular API format (non-blog videos)
      originalBlogId = null; // No original blog ID for regular videos
      videoId = json['id'] ?? 0;
      userIdStr = json['user_id']?.toString() ?? '';
      videoPath = json['videos']?.toString() ?? '';
      thumbnailPath = json['image']?.toString() ?? '';
      createdAtStr = json['created_at']?.toString() ?? '';
    }

    // Construct full URLs if paths are relative
    String fullVideoUrl = '';
    if (videoPath.isNotEmpty) {
      fullVideoUrl =
          videoPath.startsWith('http') ? videoPath : '$baseUrl$videoPath';
    }

    String fullThumbnailUrl = '';
    if (thumbnailPath.isNotEmpty) {
      fullThumbnailUrl =
          thumbnailPath.startsWith('http')
              ? thumbnailPath
              : '$baseUrl$thumbnailPath';
    }

    // 🐛 DEBUG: Log original blog ID capture
    if (originalBlogId != null) {
      print(
        '🎯 VideoData created with originalBlogId: $originalBlogId (Title: ${json['title']})',
      );
    } else {
      print(
        '⚠️ VideoData created WITHOUT originalBlogId (Title: ${json['title']})',
      );
    }

    return VideoData(
      id: videoId,
      userId: userIdStr,
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      imgThumnail: fullThumbnailUrl,
      videoUrl: fullVideoUrl,
      created: createdAtStr,
      updated:
          json['updated']?.toString() ?? json['updatedAt']?.toString() ?? '',
      originalBlogId: originalBlogId, // 🎯 PASS ORIGINAL BLOG ID!
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'subtitle': subtitle,
      'description': description,
      'img_thumnail': imgThumnail,
      'video_url': videoUrl,
      'created': created,
      'updated': updated,
    };
  }
}
