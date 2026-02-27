class UserDto {
  final int id;
  final String name;
  final String email;
  final String? role;
  final String? password;

  const UserDto({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.password,
  });

  factory UserDto.fromJson(Map<String, dynamic> json) {
    return UserDto(
      id: json["id"],
      name: json["name"],
      email: json["email"],
      role: json["role"]?.toString(),
      password: json["password"]?.toString(),
    );
  }
}
