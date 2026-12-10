import 'package:flutter/material.dart';
import 'auth_text_field.dart';

class AccountFormFields extends StatelessWidget {
  const AccountFormFields({
    super.key,
    required this.formKey,
    required this.isRegister,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.confirmationController,
    required this.passwordVisible,
    required this.isSubmitting,
    required this.onTogglePasswordVisibility,
    required this.onForgotPassword,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final bool isRegister;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmationController;
  final bool passwordVisible;
  final bool isSubmitting;
  final VoidCallback onTogglePasswordVisibility;
  final VoidCallback onForgotPassword;
  final VoidCallback onSubmit;

  Widget _buildVisibilityButton() {
    return IconButton(
      tooltip: passwordVisible ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi',
      onPressed: onTogglePasswordVisibility,
      icon: Icon(
        passwordVisible ? Icons.visibility_off_rounded : Icons.visibility_rounded,
        size: 20,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        children: <Widget>[
          if (isRegister) ...<Widget>[
            AuthTextField(
              label: 'Nama lengkap',
              icon: Icons.person_outline_rounded,
              controller: nameController,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.name],
              validator: (value) => (value == null || value.trim().length < 2)
                  ? 'Masukkan nama minimal 2 karakter.'
                  : null,
            ),
            const SizedBox(height: 14),
          ],
          AuthTextField(
            label: 'Email',
            icon: Icons.mail_outline_rounded,
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.email],
            validator: (value) {
              final email = value?.trim() ?? '';
              return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
                  ? null
                  : 'Masukkan alamat email yang valid.';
            },
          ),
          const SizedBox(height: 14),
          AuthTextField(
            label: 'Kata sandi',
            icon: Icons.lock_outline_rounded,
            controller: passwordController,
            textInputAction: isRegister ? TextInputAction.next : TextInputAction.done,
            autofillHints: <String>[
              isRegister ? AutofillHints.newPassword : AutofillHints.password,
            ],
            obscureText: !passwordVisible,
            suffixIcon: _buildVisibilityButton(),
            validator: (value) =>
                (value == null || value.length < 8) ? 'Kata sandi minimal 8 karakter.' : null,
          ),
          if (isRegister) ...<Widget>[
            const SizedBox(height: 14),
            AuthTextField(
              label: 'Ulangi kata sandi',
              icon: Icons.lock_reset_rounded,
              controller: confirmationController,
              textInputAction: TextInputAction.done,
              obscureText: !passwordVisible,
              suffixIcon: _buildVisibilityButton(),
              validator: (value) =>
                  value != passwordController.text ? 'Kata sandi belum cocok.' : null,
            ),
          ],
          if (!isRegister)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onForgotPassword,
                child: const Text('Lupa kata sandi?'),
              ),
            )
          else
            const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: isSubmitting ? null : onSubmit,
              child: isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(isRegister ? 'Buat akun' : 'Masuk'),
            ),
          ),
        ],
      ),
    );
  }
}
