import 'package:flutter_auth_system/data/models/login_dto.dart';
import 'package:flutter_auth_system/data/models/user_dto.dart';

abstract class AuthRemoteDataSource {
  Future<LoginDto> login(String email, String password);
  Future<UserDto> signup(String name, String email, String password);
  Future<UserDto> getProfile();
}
