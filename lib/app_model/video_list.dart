class VlogModel {
  final String id;
  final String title;
  final String date;
  final String thumbnail;

  VlogModel({
    required this.id,
    required this.title,
    required this.date,
    required this.thumbnail,
  });

  factory VlogModel.fromJson(Map<String, dynamic> json) {
    return VlogModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      date: json['date'] ?? '',
      thumbnail: json['thumbnail'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'date': date,
      'thumbnail': thumbnail,
    };
  }
}


// Object ko JSON me convert karne ke liye

