import 'package:flutter/material.dart';

import '../../settings/settings_screen.dart';
import '../new_user_screen.dart';

class UsersHeader extends StatelessWidget implements PreferredSizeWidget {
  final Future<void> Function() onRefresh;

  const UsersHeader({super.key, required this.onRefresh});

  @override
  Size get preferredSize {
    return const Size.fromHeight(kToolbarHeight);
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('Users'),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.settings),
          tooltip: 'Settings',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return const SettingsScreen();
                },
              ),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.refresh),
          tooltip: 'Refresh users',
          onPressed: () {
            onRefresh();
          },
        ),
        IconButton(
          icon: const Icon(Icons.add),
          tooltip: 'New User',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return const NewUserScreen();
                },
              ),
            );
          },
        ),
      ],
    );
  }
}
