// class HomeIntroVideoDetailModel {
//   final int id;
//   final String userId;
//   final String title;
//   final String subtitle;
//   final String image;
//   final String description;
//   final String videos;
//   final String createdAt;
//   final String updatedAt;
//
//   HomeIntroVideoDetailModel({
//     required this.id,
//     required this.userId,
//     required this.title,
//     required this.subtitle,
//     required this.image,
//     required this.description,
//     required this.videos,
//     required this.createdAt,
//     required this.updatedAt,
//   });
//
//   factory HomeIntroVideoDetailModel.fromJson(Map<String, dynamic> json) {
//     return HomeIntroVideoDetailModel(
//       id: json['id'] ?? 0,
//       userId: json['user_id'] ?? '',
//       title: json['title'] ?? '',
//       subtitle: json['subtitle'] ?? '',
//       image: json['image'] ?? '',
//       description: json['description'] ?? '',
//       videos: json['videos'] ?? '',
//       createdAt: json['created_at'] ?? '',
//       updatedAt: json['updated_at'] ?? '',
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'user_id': userId,
//       'title': title,
//       'subtitle': subtitle,
//       'image': image,
//       'description': description,
//       'videos': videos,
//       'created_at': createdAt,
//       'updated_at': updatedAt,
//     };
//   }
// }


class HomeIntroVideoDetailModel {
  final int id;
  final String videoUrl;
  final String title;
  final String subtitle;
  final String description;
  final String created;
  final String updated; // ✅ Added this

  HomeIntroVideoDetailModel({
    required this.id,
    required this.videoUrl,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.created,
    required this.updated, // ✅ Also in constructor
  });

  factory HomeIntroVideoDetailModel.fromJson(Map<String, dynamic> json) {
    return HomeIntroVideoDetailModel(
      id: json['id'] ?? 0,
      videoUrl: json['videos']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      created: json['created_at']?.toString() ?? '', // ✅ Corrected key
      updated: json['updated_at']?.toString() ?? '', // ✅ New field
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'videos': videoUrl,
      'title': title,
      'subtitle': subtitle,
      'description': description, // ✅ Fixed spelling
      'created_at': created,      // ✅ Correct key
      'updated_at': updated,      // ✅ New key
    };
  }
}
