import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../user.dart';
import 'section_title.dart';

class PersonalInfoSection extends StatelessWidget {
  final User user;

  const PersonalInfoSection({super.key, required this.user});

  Future<void> _openUrl(BuildContext context, Uri uri) async {
    try {
      final bool success = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!context.mounted) {
        return;
      }

      if (!success) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('No app can open this')));
      }
    } catch (error) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('No app can open this')));
    }
  }

  Future<void> _openEmail(BuildContext context) async {
    final Uri uri = Uri(scheme: 'mailto', path: user.email);

    await _openUrl(context, uri);
  }

  Future<void> _openPhone(BuildContext context) async {
    final Uri uri = Uri(scheme: 'tel', path: user.phoneDigits);

    await _openUrl(context, uri);
  }

  Future<void> _openWebsite(BuildContext context) async {
    if (user.website == null) {
      return;
    }

    String url = user.website!;

    if (!url.startsWith('https://') && !url.startsWith('http://')) {
      url = 'https://$url';
    }

    final Uri uri = Uri.parse(url);

    await _openUrl(context, uri);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(title: 'Personal Information'),
        const SizedBox(height: 16),
        ListTile(
          leading: const Icon(Icons.badge),
          title: const Text('ID'),
          subtitle: Text(user.id.toString()),
        ),
        ListTile(
          leading: const Icon(Icons.person),
          title: const Text('Name'),
          subtitle: Text(user.name),
        ),
        ListTile(
          leading: const Icon(Icons.account_circle),
          title: const Text('Username'),
          subtitle: Text(user.username),
        ),
        ListTile(
          leading: const Icon(Icons.email),
          title: const Text('Email'),
          subtitle: Text(user.email),
          onTap: () {
            _openEmail(context);
          },
        ),
        ListTile(
          leading: const Icon(Icons.phone),
          title: const Text('Phone'),
          subtitle: Text(user.phone),
          onTap: () {
            _openPhone(context);
          },
        ),
        ListTile(
          leading: const Icon(Icons.language),
          title: const Text('Website'),
          subtitle: Text(user.website ?? 'Not available'),
          onTap: user.website == null
              ? null
              : () {
                  _openWebsite(context);
                },
        ),
      ],
    );
  }
}
