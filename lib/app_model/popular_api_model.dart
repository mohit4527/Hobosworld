class PopularModel {
  bool? success;
  List<PopularData>? data;

  PopularModel({this.success, this.data});

  PopularModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    if (json['data'] != null) {
      data = <PopularData>[];
      json['data'].forEach((v) {
        data!.add(PopularData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class PopularData {
  String? sId;
  String? title;
  String? img;
  double? rating;
  bool? isLoved;
  String? createdAt;
  String? updatedAt;
  int? iV;

  PopularData({
    this.sId,
    this.title,
    this.img,
    this.rating,
    this.isLoved,
    this.createdAt,
    this.updatedAt,
    this.iV,
  });

  PopularData.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    title = json['title'];
    img = json['img'];
    rating = json['rating']?.toDouble();
    isLoved = json['isLoved'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['title'] = title;
    data['img'] = img;
    data['rating'] = rating;
    data['isLoved'] = isLoved;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    return data;
  }

  // Helper method to get full image URL
  String getImageUrl() {
    if (img != null && img!.isNotEmpty) {
      // If it's already a full URL, return as is
      if (img!.startsWith('http')) {
        return img!;
      }
      // Otherwise, construct full URL with base URL
      return 'https://s1.gyanpith.com/$img';
    }
    return ''; // Return empty string if no image
  }
}
