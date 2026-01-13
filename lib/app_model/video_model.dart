// class VideoModel {
//   String imageUrl;
//   String title;
//   DateTime date;
//   String description;
//
//   VideoModel({
//     required this.imageUrl,
//     required this.title,
//     required this.date,
//     required this.description,
//   });
//
//   // JSON se object banane ke liye
//   factory VideoModel.fromJson(Map<String, dynamic> json) {
//     return VideoModel(
//       imageUrl: json['imageUrl'],
//       title: json['title'],
//       date: DateTime.parse(json['date']),
//       description: json['description'],
//     );
//   }
//
//   // Object ko JSON me convert karne ke liye
//   Map<String, dynamic> toJson() {
//     return {
//       'imageUrl': imageUrl,
//       'title': title,
//       'date': date.toIso8601String(),
//       'description': description,
//     };
//   }
// }

