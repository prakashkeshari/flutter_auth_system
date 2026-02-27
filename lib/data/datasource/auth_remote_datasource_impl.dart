import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_auth_system/core/error/server_exception.dart';
import 'package:flutter_auth_system/core/error/unauthorized_exception.dart';
import 'package:flutter_auth_system/core/network/api_endpoints.dart';
import 'package:flutter_auth_system/data/datasource/auth_remote_datasource.dart';
import 'package:flutter_auth_system/data/models/login_dto.dart';
import 'package:flutter_auth_system/data/models/signup_response_dto.dart';
import 'package:flutter_auth_system/data/models/user_dto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSourceImpl(this.dio);

  @override
  Future<LoginDto> login(String email, String password) async {
    try {
      final response = await dio.post(
        ApiEndpoints.baseUrl + ApiEndpoints.login,
        data: {"email": email, "password": password},
      );

      final raw = response.data;
      final Map<String, dynamic> data = raw is String
          ? jsonDecode(raw) as Map<String, dynamic>
          : Map<String, dynamic>.from(raw);

      final hasToken = (data['access_token'] ?? '').toString().isNotEmpty;

      if (hasToken) {
        return LoginDto.fromJson(data);
      } else {
        throw ServerException(
          data['message']?.toString() ??
              "Login failed, token missing: ${!hasToken}",
        );
      }
    } on DioException catch (e) {
      final errorData = e.response?.data;
      final message = errorData is Map<String, dynamic>
          ? (errorData["message"]?.toString() ?? "Network error")
          : "Network error";
      throw ServerException(message);
    }
  }

  @override
  Future<UserDto> signup(String name, String email, String password) async {
    try {
      final response = await dio.post(
        ApiEndpoints.baseUrl + ApiEndpoints.signup,
        data: {"name": name, "email": email, "password": password},
      );

      final raw = response.data;
      final Map<String, dynamic> data = raw is String
          ? jsonDecode(raw) as Map<String, dynamic>
          : Map<String, dynamic>.from(raw);
      final statusCode = response.statusCode ?? 0;
      final isSuccess = statusCode >= 200 && statusCode < 300;

      if (isSuccess) {
        final result = SignupResponseDto.fromJson(data);

        // Some backends return user only on signup, without token.
        if (result.accessToken.isNotEmpty) {
          await FlutterSecureStorage().write(
            key: "access_token",
            value: result.accessToken,
          );
        }

        return result.user;
      }

      throw ServerException(
        data["message"]?.toString() ?? "Signup failed",
      );
    } on DioException catch (e) {
      final errorData = e.response?.data;
      final message = errorData is String
          ? errorData
          : errorData is Map<String, dynamic>
          ? (errorData["message"]?.toString() ?? "Network error")
          : "Network error";
      throw ServerException(message);
    }
  }

  @override
  Future<UserDto> getProfile() async {
    try {
      final response = await dio.get(
        ApiEndpoints.baseUrl + ApiEndpoints.profile,
      );

      if (response.statusCode == 200) {
        return UserDto.fromJson(response.data);
      } else {
        throw ServerException("Profile fetch failed");
      }
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final errorData = e.response?.data;
      final message = errorData is Map<String, dynamic>
          ? (errorData["message"]?.toString() ?? "Network error")
          : "Network error";

      if (statusCode == 401) {
        throw UnauthorizedException(message);
      }
      throw ServerException(message);
    }
  }
}
