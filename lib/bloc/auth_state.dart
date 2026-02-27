import 'package:equatable/equatable.dart';
import 'package:flutter_auth_system/domain/entities/user.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitialState extends AuthState {
  const AuthInitialState();
}

class AuthLoadingState extends AuthState {
  const AuthLoadingState();
}

class AuthAuthenticatedState extends AuthState {
  final String token;

  const AuthAuthenticatedState(this.token);

  @override
  List<Object?> get props => [token];
}

class AuthUnauthenticatedState extends AuthState {
  const AuthUnauthenticatedState();
}

class AuthErrorState extends AuthState {
  final String message;

  const AuthErrorState(this.message);

  @override
  List<Object?> get props => [message];
}

class SignupSuccessState extends AuthState {
  final User user;

  const SignupSuccessState(this.user);

  @override
  List<Object?> get props => [user];
}

class FetchProfileState extends AuthState {
  final User user;

  const FetchProfileState(this.user);

  @override
  List<Object?> get props => [user];
}

class LogoutState extends AuthState {
  const LogoutState();
}
