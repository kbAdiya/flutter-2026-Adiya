import 'package:flutter/material.dart';

class LoginButton extends StatelessWidget {
  final bool loading;
  final Future<void> Function() onLogin;

  const LoginButton({super.key, required this.loading, required this.onLogin});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: loading ? null : onLogin,
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Login'),
      ),
    );
  }
}
