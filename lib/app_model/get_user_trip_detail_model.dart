class GetUserTripDetailModel {
  final int? id;
  final List<String>? images;
  final String? address;
  final String? name;
  final String? description;
  final String? createdAt;
  final String? updatedAt;

  GetUserTripDetailModel({
    this.id,
    this.images,
    this.address,
    this.name,
    this.description,
    this.createdAt,
    this.updatedAt,
  });

  factory GetUserTripDetailModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    if (data == null) {
      return GetUserTripDetailModel();
    }
    return GetUserTripDetailModel(
      id: data['id'],
      images: List<String>.from(data['images'] ?? []),
      address: data['address'],
      name: data['name'],
      description: data['description'],
      createdAt: data['created_at'],
      updatedAt: data['updated_at'],
    );
  }
}
