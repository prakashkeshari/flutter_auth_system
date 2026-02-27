import 'package:flutter_auth_system/data/datasource/auth_remote_datasource.dart';
import 'package:flutter_auth_system/domain/entities/login.dart';
import 'package:flutter_auth_system/domain/entities/user_mapper.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/entities/user.dart';
import '../../domain/repository/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final FlutterSecureStorage secureStorage;

  AuthRepositoryImpl(this.remoteDataSource, this.secureStorage);

  @override
  Future<Login> login(String email, String password, bool rememberMe) async {
    final loginDto = await remoteDataSource.login(email, password);

    // Keep token for the active session.
    await secureStorage.write(key: "access_token", value: loginDto.accessToken);
    if (rememberMe) {
      await secureStorage.write(key: "remember_me", value: "true");
      await secureStorage.write(key: "remembered_email", value: email);
      await secureStorage.write(key: "remembered_password", value: password);
    } else {
      await secureStorage.write(key: "remember_me", value: "false");
      await secureStorage.delete(key: "remembered_email");
      await secureStorage.delete(key: "remembered_password");
    }

    return loginDto.toDomain();
  }

  @override
  Future<User> signup(String name, String email, String password) async {
    final userDto = await remoteDataSource.signup(name, email, password);
    return userDto.toDomain();
  }

  @override
  Future<User> getProfile() async {
    final userDto = await remoteDataSource.getProfile();
    return userDto.toDomain();
  }

  @override
  Future<void> logout() async {
    final rememberMe = await secureStorage.read(key: "remember_me");

    if (rememberMe != "true") {
      await secureStorage.delete(key: "remember_me");
      await secureStorage.delete(key: "remembered_email");
      await secureStorage.delete(key: "remembered_password");
    }
    await secureStorage.delete(key: "access_token");
  }
}
