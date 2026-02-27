import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();

    final state = context.read<AuthBloc>().state;
    if (state is AuthAuthenticatedState) {
      // After login, fetch profile once.
      context.read<AuthBloc>().add(const FetchProfileEvent());
    }
  }

  String getInitials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r"\s+"))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return "?";
    }
    if (parts.length >= 2) {
      return parts[0][0] + parts[1][0];
    }
    return parts[0][0];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profile")),

      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthErrorState) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          if (state is AuthLoadingState || state is AuthAuthenticatedState) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is FetchProfileState || state is SignupSuccessState) {
            final user = state is FetchProfileState
                ? state.user
                : (state as SignupSuccessState).user;

            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    child: Text(
                      getInitials(user.name).toUpperCase(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    user.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(user.email),

                  const Spacer(),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        context.read<AuthBloc>().add(const LogoutEvent());
                      },
                      child: const Text("Logout"),
                    ),
                  ),
                ],
              ),
            );
          }

          if (state is AuthErrorState) {
            return Center(child: Text(state.message));
          }

          return const Center(
            child: Text(
              "No profiles are available for unauthorized (guest) users.",
            ),
          );
        },
      ),
    );
  }
}
