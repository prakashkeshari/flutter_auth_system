import 'package:flutter_auth_system/data/models/user_dto.dart';

class SignupResponseDto {
  final String message;
  final String accessToken;
  final UserDto user;

  SignupResponseDto({
    required this.message,
    required this.accessToken,
    required this.user,
  });

  factory SignupResponseDto.fromJson(Map<String, dynamic> json) {
    final rawUser = json["data"] ?? json["user"] ?? json;
    final userMap = Map<String, dynamic>.from(rawUser as Map);
    return SignupResponseDto(
      message: (json["message"] ?? "").toString(),
      accessToken: (json["access_token"] ?? json["accessToken"] ?? "")
          .toString(),
      user: UserDto.fromJson(userMap),
    );
  }
}
