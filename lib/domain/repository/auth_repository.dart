import 'package:flutter_auth_system/domain/entities/login.dart';
import 'package:flutter_auth_system/domain/entities/user.dart';

abstract class AuthRepository {
  Future<Login> login(String email, String password, bool rememberMe);
  Future<User> signup(String name, String email, String password);
  Future<User> getProfile();
  Future<void> logout();
}
