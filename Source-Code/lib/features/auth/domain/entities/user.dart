class User {
  final String id;
  final String name;
  final String role;
  final String email;
  final String phone;

  const User({
    this.id = '',
    required this.name,
    required this.role,
    required this.email,
    this.phone = '',
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? 'Responder',
        role: json['role']?.toString() ?? 'Responder',
        email: json['email']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'email': email,
        'phone': phone,
      };
}
