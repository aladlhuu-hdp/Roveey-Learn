import 'package:flutter/material.dart';
import '../../models/user_profile.dart';
import '../../services/auth_service.dart';
import 'account_form_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({
    super.key,
    required this.onAuthenticated,
    this.authService,
  });

  final UserProfileCallback onAuthenticated;
  final AuthService? authService;

  @override
  Widget build(BuildContext context) => AccountFormScreen(
        isRegister: false,
        onAuthenticated: onAuthenticated,
        authService: authService,
      );
}

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({
    super.key,
    required this.onAuthenticated,
    this.authService,
  });

  final UserProfileCallback onAuthenticated;
  final AuthService? authService;

  @override
  Widget build(BuildContext context) => AccountFormScreen(
        isRegister: true,
        onAuthenticated: onAuthenticated,
        authService: authService,
      );
}
