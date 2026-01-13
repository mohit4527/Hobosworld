class UserModel {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String password;
  final String? image;
  final String? createdAt;  // ✅ New field
  final String? updatedAt;  // ✅ New field

  UserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.password,
    this.image,
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      image: json['image'],
      createdAt: json['created_at'],  // ✅ optional
      updatedAt: json['updated_at'],  // ✅ optional
    );
  }

  Map<String, dynamic> toJson() {
    final map = {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'password': password,
    };

    if (image != null) map['image'] = image!;
    if (createdAt != null) map['created_at'] = createdAt!;
    if (updatedAt != null) map['updated_at'] = updatedAt!;

    return map;
  }
}
