import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/storage/secure_store.dart';

class CopyTokenTile extends StatelessWidget {
  const CopyTokenTile({super.key});

  Future<void> _copyToken(BuildContext context) async {
    final store = context.read<SecureStore>();

    final token = await store.readToken();

    if (!context.mounted) {
      return;
    }

    if (token == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('No token found')));

      return;
    }

    await Clipboard.setData(ClipboardData(text: token));

    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Token copied')));
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.copy),
      title: const Text('Copy token to clipboard'),
      onTap: () {
        _copyToken(context);
      },
    );
  }
}
