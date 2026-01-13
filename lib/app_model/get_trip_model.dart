class GetTripModel {
  final int id;
  final String image;
  final String address;
  final String name;
  final String description;
  final String createdAt;
  final String updatedAt;

  GetTripModel({
    required this.id,
    required this.image,
    required this.address,
    required this.name,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  factory GetTripModel.fromJson(Map<String, dynamic> json) {
    return GetTripModel(
      id: json['id'] ?? 0,
      image: json['image1']?.toString() ??'',
      address: json['address']?.toString() ??'',
      name: json['name']?.toString() ??'',
      description: json['description']?.toString() ??'',
      createdAt: json['created_at']?.toString()??'',
      updatedAt: json['updated_at']?.toString() ??'',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image': image,
      'address': address,
      'name': name,
      'description': description,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}


