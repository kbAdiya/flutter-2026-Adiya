import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  static const routeName = '/about';

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _packageInfo;

  @override
  void initState() {
    super.initState();
    _packageInfo = PackageInfo.fromPlatform();
  }

  String get _buildMode {
    if (kReleaseMode) {
      return 'release';
    }
    if (kProfileMode) {
      return 'profile';
    }
    return 'debug';
  }

  Widget _versionTile() {
    return FutureBuilder<PackageInfo>(
      future: _packageInfo,
      builder: (context, snapshot) {
        final info = snapshot.data;
        if (info != null) {
          return ListTile(
            title: const Text('Version'),
            subtitle: Text('${info.version} (build ${info.buildNumber})'),
          );
        }
        return ListTile(
          title: const Text('Version'),
          subtitle: Text(snapshot.hasError ? 'Unavailable' : 'Loading…'),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: SafeArea(
        child: ListView(
          children: [
            const ListTile(title: Text('BookHeaven')),
            _versionTile(),
            ListTile(
              title: const Text('Build mode'),
              subtitle: Text(_buildMode),
            ),
            const ListTile(
              title: Text('Environment'),
              subtitle: Text(Env.name),
            ),
            const ListTile(
              title: Text('API mode'),
              subtitle: Text(Env.useFakes ? 'Fake (offline)' : 'Real'),
            ),
            const ListTile(
              title: Text('Open Library host'),
              subtitle: Text(Env.catalogueHost),
            ),
            ListTile(
              title: const Text('MockAPI host'),
              subtitle: Text(Env.mockApiUri?.host ?? 'Not configured'),
            ),
            const Divider(),
            ListTile(
              title: const Text('Open-source licences'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'BookHeaven',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
