import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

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

  Future<void> _setDarkMode(bool enabled) async {
    if (_saving) {
      return;
    }
    final settings = context.read<SettingsModel>();
    setState(() => _saving = true);
    try {
      await settings.setDarkMode(enabled);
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
          onChanged: _saving ? null : _setDarkMode,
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
