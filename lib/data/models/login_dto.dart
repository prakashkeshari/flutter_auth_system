class LoginDto {
  final String message;
  final String accessToken;

  LoginDto({required this.message, required this.accessToken});

  factory LoginDto.fromJson(Map<String, dynamic> json) {
    return LoginDto(
      message: json['message'] ?? '',
      accessToken: json['access_token'] ?? '',
    );
  }
}
