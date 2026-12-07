import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../library/reading_status.dart';
import 'auth_model.dart';
import 'settings_model.dart';
import 'widgets/profile_photo.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  static const routeName = '/profile';

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _saving = false;

  Future<void> _saveSetting(Future<void> Function() save) async {
    if (_saving) {
      return;
    }
    setState(() => _saving = true);
    try {
      await save();
    } on PlatformException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save the setting.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Widget _preferences() {
    final settings = context.watch<SettingsModel>();
    final auth = context.watch<AuthModel>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Dark mode'),
          value: settings.darkMode,
          onChanged: _saving
              ? null
              : (value) => _saveSetting(() => settings.setDarkMode(value)),
        ),
        const SizedBox(height: 12),
        const Text('Default My Library filter'),
        DropdownButton<ReadingStatus>(
          isExpanded: true,
          value: settings.defaultFilter,
          hint: const Text('All books'),
          items: [
            const DropdownMenuItem(child: Text('All books')),
            for (final status in ReadingStatus.values)
              DropdownMenuItem(value: status, child: Text(status.label)),
          ],
          onChanged: _saving
              ? null
              : (value) => _saveSetting(() => settings.setDefaultFilter(value)),
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: auth.busy ? null : auth.signOut,
          icon: const Icon(Icons.logout),
          label: Text(auth.busy ? 'Signing out…' : 'Sign out'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final preferences = _preferences();
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: constraints.maxWidth >= 600
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Expanded(child: ProfilePhoto()),
                        const SizedBox(width: 24),
                        Expanded(child: preferences),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const ProfilePhoto(),
                        const SizedBox(height: 24),
                        preferences,
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }
}
