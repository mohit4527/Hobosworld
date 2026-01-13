class BannerModel {
  bool? success;
  List<BannerData>? data;

  BannerModel({this.success, this.data});

  BannerModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    if (json['data'] != null) {
      data = <BannerData>[];
      json['data'].forEach((v) {
        data!.add(BannerData.fromJson(v));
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

class BannerData {
  String? sId;
  String? title;
  String? description;
  String? img;
  String? createdAt;
  String? updatedAt;
  int? iV;

  BannerData({
    this.sId,
    this.title,
    this.description,
    this.img,
    this.createdAt,
    this.updatedAt,
    this.iV,
  });

  BannerData.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    title = json['title'];
    description = json['description'];
    img = json['img'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['title'] = title;
    data['description'] = description;
    data['img'] = img;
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
