import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_error_mapper.dart';
import '../../models/user_profile.dart';
import '../../services/auth_service.dart';
import 'login_screen.dart';
import 'widgets/account_form_fields.dart';
import 'widgets/account_form_footer.dart';
import 'widgets/account_form_header.dart';

class AccountFormScreen extends StatefulWidget {
  const AccountFormScreen({
    super.key,
    required this.isRegister,
    required this.onAuthenticated,
    this.authService,
  });

  final bool isRegister;
  final UserProfileCallback onAuthenticated;
  final AuthService? authService;

  @override
  State<AccountFormScreen> createState() => _AccountFormScreenState();
}

class _AccountFormScreenState extends State<AccountFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmationController = TextEditingController();
  late AuthService _authService;
  bool _passwordVisible = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _authService = widget.authService ?? context.read<AuthService>();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      final profile = widget.isRegister
          ? await _authService.register(
              name: _nameController.text,
              email: _emailController.text,
              password: _passwordController.text,
            )
          : await _authService.signIn(
              email: _emailController.text,
              password: _passwordController.text,
            );
      if (!mounted) return;
      await widget.onAuthenticated(profile);
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = AppErrorMapper.toUserMessage(e));
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _continueWithoutAccount() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _showForgotPasswordNotice() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Kata sandi lokal tidak dapat dipulihkan. Kata sandi tidak disimpan oleh aplikasi.',
        ),
      ),
    );
  }

  void _switchAuthMode() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => widget.isRegister
            ? LoginScreen(
                onAuthenticated: widget.onAuthenticated,
                authService: _authService,
              )
            : RegisterScreen(
                onAuthenticated: widget.onAuthenticated,
                authService: _authService,
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRegister = widget.isRegister;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppConstants.maxAuthCardWidth),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
              children: <Widget>[
                AccountFormHeader(
                  isRegister: isRegister,
                  onBackOrClose: isRegister
                      ? () => Navigator.of(context).maybePop()
                      : _continueWithoutAccount,
                ),
                const SizedBox(height: 22),
                AccountFormFields(
                  formKey: _formKey,
                  isRegister: isRegister,
                  nameController: _nameController,
                  emailController: _emailController,
                  passwordController: _passwordController,
                  confirmationController: _confirmationController,
                  passwordVisible: _passwordVisible,
                  isSubmitting: _isSubmitting,
                  onTogglePasswordVisibility: () =>
                      setState(() => _passwordVisible = !_passwordVisible),
                  onForgotPassword: _showForgotPasswordNotice,
                  onSubmit: _submit,
                ),
                const SizedBox(height: 13),
                AccountFormFooter(
                  isRegister: isRegister,
                  errorMessage: _errorMessage,
                  onSwitchMode: _switchAuthMode,
                  onContinueWithoutAccount: _continueWithoutAccount,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
