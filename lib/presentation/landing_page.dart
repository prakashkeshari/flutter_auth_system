import 'package:flutter/material.dart';
import 'package:flutter_auth_system/bloc/auth_state.dart';
import 'package:flutter_auth_system/presentation/login_screen.dart';
import 'package:flutter_auth_system/presentation/profile_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthLoadingState || state is AuthInitialState) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is FetchProfileState ||
            state is AuthAuthenticatedState ||
            state is SignupSuccessState) {
          return const ProfileScreen();
        }

        return const LoginScreen();
      },
    );
  }
}
