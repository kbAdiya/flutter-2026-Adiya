import 'package:flutter/material.dart';

class SignOutTile extends StatelessWidget {
  final Future<void> Function() onLogout;

  const SignOutTile({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.logout, color: Colors.red),
      title: const Text('Sign out'),
      onTap: () async {
        await onLogout();

        if (!context.mounted) {
          return;
        }

        Navigator.pop(context);
      },
    );
  }
}
