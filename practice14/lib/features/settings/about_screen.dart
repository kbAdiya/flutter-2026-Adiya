import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  String _getBuildMode() {
    if (kReleaseMode) {
      return 'release';
    } else if (kProfileMode) {
      return 'profile';
    } else {
      return 'debug';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Failed to load app information'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final info = snapshot.data!;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ListTile(
                title: const Text('Version'),
                subtitle: Text('${info.version} (${info.buildNumber})'),
              ),
              ListTile(
                title: const Text('Build mode'),
                subtitle: Text(_getBuildMode()),
              ),
              const ListTile(
                title: const Text('Environment'),
                subtitle: Text(Env.name),
              ),
              const ListTile(
                title: const Text('API host'),
                subtitle: Text(Env.host),
              ),
              const Divider(),
              ListTile(
                title: const Text('Open-source licences'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  showLicensePage(context: context);
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
