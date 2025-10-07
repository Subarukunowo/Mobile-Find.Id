class User {
  final int id;
  final String name;
  final String email;
  final String alamat;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.alamat,
  });

  // Convert JSON → User
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      alamat: json['alamat'] ?? '',
    );
  }

  // Convert User → JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'alamat': alamat,
    };
  }
}
