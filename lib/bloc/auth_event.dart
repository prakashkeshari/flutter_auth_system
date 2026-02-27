import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AppStartEvent extends AuthEvent {
  const AppStartEvent();
}

class LoginEvent extends AuthEvent {
  final String email;
  final String password;
  final bool rememberMe;

  const LoginEvent(this.email, this.password, this.rememberMe);

  @override
  List<Object?> get props => [email, password, rememberMe];
}

class SignupEvent extends AuthEvent {
  final String name;
  final String email;
  final String password;

  const SignupEvent(this.name, this.email, this.password);

  @override
  List<Object?> get props => [name, email, password];
}

class LogoutEvent extends AuthEvent {
  const LogoutEvent();
}

class FetchProfileEvent extends AuthEvent {
  const FetchProfileEvent();
}
