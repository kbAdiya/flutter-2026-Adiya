import 'package:flutter/material.dart';

class SaveUserButton extends StatelessWidget {
  final bool saving;
  final Future<void> Function() onSave;

  const SaveUserButton({super.key, required this.saving, required this.onSave});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: saving ? null : onSave,
      child: saving
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Text('Save'),
    );
  }
}
