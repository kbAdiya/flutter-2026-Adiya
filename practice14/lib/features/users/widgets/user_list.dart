import 'package:flutter/material.dart';

import '../user.dart';
import 'user_tile.dart';

class UserList extends StatelessWidget {
  final List<User> users;
  final Future<void> Function() onRefresh;

  const UserList({super.key, required this.users, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: users.length,
        separatorBuilder: (context, index) {
          return const Divider();
        },
        itemBuilder: (context, index) {
          final User user = users[index];

          return UserTile(user: user);
        },
      ),
    );
  }
}
