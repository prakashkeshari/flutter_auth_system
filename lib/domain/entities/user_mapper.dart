import 'package:flutter_auth_system/data/models/login_dto.dart';
import 'package:flutter_auth_system/data/models/user_dto.dart';
import 'package:flutter_auth_system/domain/entities/login.dart';
import 'package:flutter_auth_system/domain/entities/user.dart';

extension UserDtoMapper on UserDto {
  User toDomain() {
    return User(
      id: id,
      name: name,
      role: role,
      email: email,
      password: password,
    );
  }
}


extension LoginDtoMapper on LoginDto {
  Login toDomain() {
    return Login(
      message: message,
      accessToken: accessToken,
    );
  }
}