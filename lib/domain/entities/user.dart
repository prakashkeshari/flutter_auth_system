class User {
  final int id;
  final String name;
  final String email;
  final String? role;
  final String? password;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.role,
    this.password,
  });
}
