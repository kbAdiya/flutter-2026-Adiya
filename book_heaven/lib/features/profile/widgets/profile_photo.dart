import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../settings_model.dart';

class ProfilePhoto extends StatefulWidget {
  const ProfilePhoto({super.key});

  @override
  State<ProfilePhoto> createState() => _ProfilePhotoState();
}

class _ProfilePhotoState extends State<ProfilePhoto> {
  final _picker = ImagePicker();
  bool _busy = false;
  int _photoVersion = 0;

  Future<bool> _hasPermission(ImageSource source) async {
    Permission? permission;
    if (source == ImageSource.camera) {
      permission = Permission.camera;
    } else if (Platform.isIOS) {
      permission = Permission.photos;
    }
    if (permission == null) {
      return true;
    }

    final status = await permission.request();
    if (status.isGranted || status.isLimited) {
      return true;
    }
    if (!mounted) {
      return false;
    }
    if (status.isPermanentlyDenied) {
      await _offerSettings();
    } else if (status.isRestricted) {
      _message('Photo access is restricted on this device.');
    } else {
      _message('Photo permission was denied.');
    }
    return false;
  }

  Future<void> _offerSettings() async {
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Allow photo access'),
        content: const Text(
          'You can grant permission in your device settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (open == true && mounted && !await openAppSettings()) {
      _message('Could not open device settings.');
    }
  }

  Future<void> _choose(ImageSource source) async {
    if (_busy) {
      return;
    }
    final settings = context.read<SettingsModel>();
    setState(() => _busy = true);
    try {
      if (!await _hasPermission(source) || !mounted) {
        return;
      }
      final photo = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
        requestFullMetadata: false,
      );
      if (photo != null) {
        await settings.savePhoto(photo);
        final path = settings.photoPath;
        if (path != null) {
          await FileImage(File(path)).evict();
        }
        if (mounted) {
          setState(() => _photoVersion++);
        }
      }
    } on PlatformException {
      _message('Could not select or save the photo.');
    } on FileSystemException {
      _message('Could not save the photo.');
    } on MissingPlatformDirectoryException {
      _message('Could not open the photo storage folder.');
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  void _message(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Widget _avatar(String? path) {
    const placeholder = Center(child: Icon(Icons.person_outline, size: 48));
    return CircleAvatar(
      radius: 54,
      child: ClipOval(
        child: SizedBox.square(
          dimension: 108,
          child: path == null
              ? placeholder
              : Image.file(
                  File(path),
                  key: ValueKey((path, _photoVersion)),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => placeholder,
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return const Text('Profile photos are available in the installed app.');
    }
    final photoPath = context.watch<SettingsModel>().photoPath;
    return Column(
      children: [
        _avatar(photoPath),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _choose(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Choose photo'),
            ),
            if (Platform.isAndroid || Platform.isIOS)
              OutlinedButton.icon(
                onPressed: _busy ? null : () => _choose(ImageSource.camera),
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Take photo'),
              ),
          ],
        ),
        if (_busy) const LinearProgressIndicator(),
      ],
    );
  }
}
