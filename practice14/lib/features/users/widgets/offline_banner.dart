import 'package:flutter/material.dart';

class OfflineBanner extends StatelessWidget {
  final Future<void> Function() onRetry;

  const OfflineBanner({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return MaterialBanner(
      content: const Text('Saved data · no connection'),
      leading: const Icon(Icons.wifi_off, color: Colors.orange),
      actions: [TextButton(onPressed: onRetry, child: const Text('Retry'))],
    );
  }
}
