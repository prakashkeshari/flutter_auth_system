import 'package:flutter/material.dart';
import 'package:flutter_auth_system/bloc/auth_bloc.dart';
import 'package:flutter_auth_system/bloc/auth_event.dart';
import 'package:flutter_auth_system/bloc/auth_state.dart';
import 'package:flutter_auth_system/core/validators.dart';
import 'package:flutter_auth_system/presentation/signup_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LoginFormWidget extends StatefulWidget {
  const LoginFormWidget({super.key});

  @override
  State<LoginFormWidget> createState() => _LoginFormWidgetState();
}

class _LoginFormWidgetState extends State<LoginFormWidget> {
  final _formKey = GlobalKey<FormState>();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _passwordFocus = FocusNode();
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _loadRememberedCredentials();
  }

  Future<void> _loadRememberedCredentials() async {
    final rememberValue = await _storage.read(key: "remember_me");
    final rememberedEmail = await _storage.read(key: "remembered_email");
    final rememberedPassword = await _storage.read(key: "remembered_password");
    final hasSavedCredentials =
        (rememberedEmail != null && rememberedEmail.isNotEmpty) ||
        (rememberedPassword != null && rememberedPassword.isNotEmpty);
    final shouldRemember = rememberValue == "true" || hasSavedCredentials;

    if (!mounted) {
      return;
    }

    setState(() {
      _rememberMe = shouldRemember;
      _emailController.text = shouldRemember ? (rememberedEmail ?? "") : "";
      _passwordController.text = shouldRemember
          ? (rememberedPassword ?? "")
          : "";
    });
  }

  Future<void> _onRememberMeChanged(bool value) async {
    setState(() {
      _rememberMe = value;
    });

    await _storage.write(key: "remember_me", value: value.toString());

    if (!value) {
      await _storage.delete(key: "remembered_email");
      await _storage.delete(key: "remembered_password");
    }
  }

  @override
  void dispose() {
    // Dispose of your specific resources here
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    // Always call super.dispose() at the end
    super.dispose();
  }

  void _clearForm() {
    _emailController.clear();
    _passwordController.clear();
    _formKey.currentState?.reset();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) async {
        if (state is AuthAuthenticatedState) {
          if (!_rememberMe) {
            _clearForm();
          }
        }
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 40),
                const Text(
                  "Welcome Back",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 32),

                // Email
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  validator: Validators.validateEmail,
                  onFieldSubmitted: (_) =>
                      FocusScope.of(context).requestFocus(_passwordFocus),
                  decoration: const InputDecoration(
                    labelText: "Email",
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                // Password
                TextFormField(
                  controller: _passwordController,
                  focusNode: _passwordFocus,
                  obscureText: true,
                  autofillHints: const [AutofillHints.password],
                  validator: Validators.validatePassword,
                  decoration: const InputDecoration(
                    labelText: "Password",
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 12),

                // Remember me
                Row(
                  children: [
                    Checkbox(
                      value: _rememberMe,
                      onChanged: (v) async {
                        final isChecked = v ?? false;
                        await _onRememberMeChanged(isChecked);
                      },
                    ),
                    const Text("Remember me"),
                  ],
                ),

                const SizedBox(height: 20),

                // Login button
                BlocBuilder<AuthBloc, AuthState>(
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
                                    LoginEvent(
                                      _emailController.text.trim(),
                                      _passwordController.text.trim(),
                                      _rememberMe,
                                    ),
                                  );
                                }
                              },
                        child: isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text("Login"),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 20),

                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SignupScreen()),
                    );
                  },
                  child: const Text("Don't have an account? Sign Up"),
                ),
                // TextButton(
                //   onPressed: () {
                //     Navigator.push(
                //       context,
                //       MaterialPageRoute(builder: (_) => const ProfileScreen()),
                //     );
                //   },
                //   child: const Text("Skip, Go to Profile"),
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
