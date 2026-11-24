import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../settings/settings_model.dart';

import 'user.dart';
import 'users_model.dart';

import 'widgets/users_header.dart';
import 'widgets/user_list.dart';
import 'widgets/error_view.dart';
import 'widgets/empty_state.dart';
import 'widgets/offline_banner.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  List<User> _filterUsers(List<User> users, String? city) {
    final List<User> filteredUsers = [];

    for (final user in users) {
      if (city == null || user.address.city == city) {
        filteredUsers.add(user);
      }
    }

    return filteredUsers;
  }

  Widget _getContent(UsersModel model, List<User> filteredUsers) {
    return switch (model.error) {
      null =>
        filteredUsers.isEmpty
            ? const EmptyState()
            : UserList(users: filteredUsers, onRefresh: model.load),

      NoConnectionException() => ErrorView(
        message: 'No internet connection',
        onRetry: model.load,
      ),

      NotFoundException() => ErrorView(
        message: 'Users not found',
        onRetry: model.load,
      ),

      UnauthorizedException() => ErrorView(
        message: 'Unauthorized access',
        onRetry: model.load,
      ),

      ServerException(:final status) => ErrorView(
        message: 'Server error: $status',
        onRetry: model.load,
      ),

      BadResponseException() => const ErrorView(
        message: 'Invalid server response',
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final UsersModel model = context.watch<UsersModel>();
    final SettingsModel settings = context.watch<SettingsModel>();

    if (model.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final List<User> filteredUsers = _filterUsers(model.items, settings.city);

    return Scaffold(
      appBar: UsersHeader(onRefresh: model.load),
      body: Column(
        children: [
          if (model.fromCache && model.error == null)
            OfflineBanner(onRetry: model.load),

          Expanded(child: _getContent(model, filteredUsers)),
        ],
      ),
    );
  }
}
