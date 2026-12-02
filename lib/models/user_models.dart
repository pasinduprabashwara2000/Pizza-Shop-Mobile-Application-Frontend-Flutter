class UserModels {
  final String id;
  final String name;
  final String email;

  UserModels({
    required this.id,
    required this.name,
    required this.email,
  });

  factory UserModels.fromJson(Map<String, dynamic> json) {
    return UserModels(
      id: json['id'].toString(),
      name: json['name'],
      email: json['email'],
    );
  }
}