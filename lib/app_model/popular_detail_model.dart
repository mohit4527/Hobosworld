class PopularDetailModel {
  bool? success;
  PopularDetailData? data;

  PopularDetailModel({this.success, this.data});

  PopularDetailModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    data =
        json['data'] != null ? PopularDetailData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class PopularDetailData {
  String? sId;
  String? title;
  String? img;
  double? rating;
  bool? isLoved;
  List<PopularItems>? items;
  String? createdAt;
  String? updatedAt;
  int? iV;

  PopularDetailData({
    this.sId,
    this.title,
    this.img,
    this.rating,
    this.isLoved,
    this.items,
    this.createdAt,
    this.updatedAt,
    this.iV,
  });

  PopularDetailData.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    title = json['title'];
    img = json['img'];
    rating = json['rating']?.toDouble();
    isLoved = json['isLoved'];
    if (json['items'] != null) {
      items = <PopularItems>[];
      json['items'].forEach((v) {
        items!.add(PopularItems.fromJson(v));
      });
    }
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
    if (items != null) {
      data['items'] = items!.map((v) => v.toJson()).toList();
    }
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

class PopularItems {
  String? title;
  String? subtitle;
  String? img;

  PopularItems({this.title, this.subtitle, this.img});

  PopularItems.fromJson(Map<String, dynamic> json) {
    title = json['title'];
    subtitle = json['subtitle'];
    img = json['img'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['title'] = title;
    data['subtitle'] = subtitle;
    data['img'] = img;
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
