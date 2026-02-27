import 'package:flutter_auth_system/bloc/auth_event.dart';
import 'package:flutter_auth_system/bloc/auth_state.dart';
import 'package:flutter_auth_system/core/error/server_exception.dart';
import 'package:flutter_auth_system/core/error/unauthorized_exception.dart';
import 'package:flutter_auth_system/domain/repository/auth_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository repository;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  AuthBloc(this.repository) : super(AuthInitialState()) {
    on<AppStartEvent>((event, emit) async {
      emit(const AuthLoadingState());

      final token = await _storage.read(key: "access_token");
      if (token == null) {
        emit(const AuthUnauthenticatedState());
        return;
      }

      try {
        final user = await repository.getProfile();
        emit(FetchProfileState(user));
      } catch (_) {
        await _storage.delete(key: "access_token");
        emit(const AuthUnauthenticatedState());
      }
    });
    on<LoginEvent>((event, emit) async {
      emit(AuthLoadingState());
      try {
        final data = await repository.login(
          event.email,
          event.password,
          event.rememberMe,
        );
        emit(AuthAuthenticatedState(data.accessToken));
      } catch (e) {
        emit(AuthErrorState(e.toString()));
      }
    });

    on<SignupEvent>((event, emit) async {
      emit(AuthLoadingState());
      try {
        final user = await repository.signup(
          event.name,
          event.email,
          event.password,
        );
        emit(SignupSuccessState(user));
      } catch (e) {
        emit(AuthErrorState(e.toString()));
      }
    });

    on<FetchProfileEvent>((event, emit) async {
      try {
        final user = await repository.getProfile();
        emit(FetchProfileState(user));
      } on UnauthorizedException {
        emit(AuthUnauthenticatedState());
      } on ServerException catch (e) {
        emit(AuthErrorState(e.message));
      } catch (_) {
        emit(const AuthErrorState("Unable to fetch profile"));
      }
    });

    on<LogoutEvent>((event, emit) async {
      await repository.logout();
      emit(LogoutState());
    });
  }
}
