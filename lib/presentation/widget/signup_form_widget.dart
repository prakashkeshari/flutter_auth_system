import 'package:flutter/material.dart';
import 'package:flutter_auth_system/bloc/auth_bloc.dart';
import 'package:flutter_auth_system/bloc/auth_event.dart';
import 'package:flutter_auth_system/bloc/auth_state.dart';
import 'package:flutter_auth_system/core/validators.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SignupFormWidget extends StatefulWidget {
  const SignupFormWidget({super.key});

  @override
  State<SignupFormWidget> createState() => _SignupFormWidgetState();
}

class _SignupFormWidgetState extends State<SignupFormWidget> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  double _passwordStrength = 0;

  void _checkStrength(String value) {
    double strength = 0;
    if (value.length >= 6) strength += 0.3;
    if (value.contains(RegExp(r'[A-Z]'))) strength += 0.2;
    if (value.contains(RegExp(r'[0-9]'))) strength += 0.2;
    if (value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) strength += 0.3;

    setState(() {
      _passwordStrength = strength.clamp(0, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: "Full Name",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? "Name required" : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _emailController,
                validator: Validators.validateEmail,
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _passwordController,
                obscureText: true,
                onChanged: _checkStrength,
                validator: Validators.validatePassword,
                decoration: const InputDecoration(
                  labelText: "Password",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 8),

              LinearProgressIndicator(value: _passwordStrength),

              const SizedBox(height: 16),

              TextFormField(
                controller: _confirmController,
                obscureText: true,
                validator: (v) {
                  if (v != _passwordController.text) {
                    return "Passwords do not match";
                  }
                  return null;
                },
                decoration: const InputDecoration(
                  labelText: "Confirm Password",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 24),

              BlocConsumer<AuthBloc, AuthState>(
                listener: (context, state) {
                  if (state is SignupSuccessState) {
                    _nameController.clear();
                    _emailController.clear();
                    _passwordController.clear();
                    _confirmController.clear();
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    }
                  }
                },
                builder: (context, state) {
                  final isLoading = state is AuthLoadingState;
                  return SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: isLoading
                          ? null
                          : () {
                              if (_formKey.currentState!.validate()) {
                                context.read<AuthBloc>().add(
                                  SignupEvent(
                                    _nameController.text.trim(),
                                    _emailController.text.trim(),
                                    _passwordController.text.trim(),
                                  ),
                                );
                              }
                            },
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("Sign Up"),
                    ),
                  );
                },
              ),

              const SizedBox(height: 20),

              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("Already have an account? Login"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Dispose of your specific resources here
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();

    // Always call super.dispose() at the end
    super.dispose();
  }
}
