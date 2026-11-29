import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'about_screen.dart';
import '../auth/auth_model.dart';
import '../users/users_model.dart';
import '../users/user.dart';
import 'settings_model.dart';
import '../profile/profile_screen.dart';

import 'package:flutter/foundation.dart';

import '../../core/env.dart';
import '../users/widgets/city_filter.dart';
import '../users/widgets/sign_out_tile.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  List<String> _getCities(List<User> users) {
    final List<String> cities = [];

    for (final user in users) {
      final city = user.address.city;

      if (!cities.contains(city)) {
        cities.add(city);
      }
    }

    cities.sort();

    return cities;
  }

  Future<void> _pickHost(
    BuildContext context,
    SettingsModel settings,
    UsersModel usersModel,
  ) async {
    final String? selectedHost = await showDialog<String>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text('Select API host'),
          children: [
            SimpleDialogOption(
              onPressed: () {
                Navigator.pop(context, Env.host);
              },
              child: const Text('Default: ${Env.host}'),
            ),
            SimpleDialogOption(
              onPressed: () {
                Navigator.pop(context, 'jsonplaceholder.typicode.com');
              },
              child: const Text('JSONPlaceholder'),
            ),
            SimpleDialogOption(
              onPressed: () {
                Navigator.pop(context, 'example.invalid');
              },
              child: const Text('Invalid host (test)'),
            ),
          ],
        );
      },
    );

    if (selectedHost == null || !context.mounted) {
      return;
    }

    await settings.setHost(selectedHost);

    await usersModel.load();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final usersModel = context.watch<UsersModel>();
    final auth = context.read<AuthModel>();

    final List<String> cities = _getCities(usersModel.items);

    String? selectedCity = settings.city;

    if (selectedCity != null && !cities.contains(selectedCity)) {
      selectedCity = null;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            subtitle: const Text('Enable dark theme'),
            value: settings.dark,
            onChanged: (value) {
              settings.setDark(value);
            },
          ),
          const SizedBox(height: 24),
          CityFilter(
            cities: cities,
            selectedCity: selectedCity,
            onChanged: (value) {
              settings.setCity(value);
            },
          ),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('My Profile'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return const ProfileScreen();
                  },
                ),
              );
            },
          ),
          if (kDebugMode)
            ListTile(
              leading: const Icon(Icons.developer_mode),
              title: const Text('Developer: API host'),
              subtitle: Text(settings.host),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () async {
                await _pickHost(context, settings, usersModel);
              },
            ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return const AboutScreen();
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 32),
          SignOutTile(onLogout: auth.logout),
        ],
      ),
    );
  }
}
