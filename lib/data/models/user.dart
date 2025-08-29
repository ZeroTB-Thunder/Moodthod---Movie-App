// lib/models/user.dart
class User {
  final String name;      // Họ và tên
  final String email;     // Email
  final String phone;     // Số điện thoại
  final String birthDate; // Ngày sinh
  final String imageUrl;  // URL hình ảnh

  User({
    required this.name,
    required this.email,
    required this.phone,
    required this.birthDate,
    required this.imageUrl, // Thêm trường imageUrl
  });

  // Tạo User từ dữ liệu Firestore
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      birthDate: map['birthDate'] ?? '',
      imageUrl: map['imageUrl'] ?? '', // Thêm trường imageUrl
    );
  }

  // Chuyển User thành Map để lưu vào Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'birthDate': birthDate,
      'imageUrl': imageUrl, // Thêm trường imageUrl
    };
  }

  // Tạo bản sao với các thuộc tính có thể thay đổi
  User copyWith({
    String? name,
    String? email,
    String? phone,
    String? birthDate,
    String? imageUrl, // Thêm trường imageUrl
  }) {
    return User(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      birthDate: birthDate ?? this.birthDate,
      imageUrl: imageUrl ?? this.imageUrl, // Thêm trường imageUrl
    );
  }

  @override
  String toString() {
    return 'User  {name: $name, email: $email, phone: $phone, birthDate: $birthDate, imageUrl: $imageUrl}';
  }
}