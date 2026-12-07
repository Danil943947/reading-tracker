import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../models/photo_permission_exception.dart';
import '../providers/settings_provider.dart';
import '../repositories/profile_photo_service.dart';

class ProfilePhotoPicker extends StatefulWidget {
  const ProfilePhotoPicker({super.key});

  @override
  State<ProfilePhotoPicker> createState() => _ProfilePhotoPickerState();
}

class _ProfilePhotoPickerState extends State<ProfilePhotoPicker> {
  final _photos = ProfilePhotoService();
  bool _busy = false;

  Future<void> _select() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final path = await _photos.pickAndSave(source);
      if (path != null && mounted) {
        await context.read<SettingsProvider>().setProfilePhoto(path);
      }
    } on PhotoPermissionException catch (error) {
      if (mounted && error.permanentlyDenied) {
        final open = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Photo permission required'),
            content: const Text(
              'Enable photo or camera access in device settings.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Settings'),
              ),
            ],
          ),
        );
        if (open == true) await openAppSettings();
      } else if (mounted) {
        _message('Permission was not granted.');
      }
    } on Exception {
      if (mounted) _message('Unable to save the selected photo.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String value) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(value)));

  @override
  Widget build(BuildContext context) {
    final path = context.select<SettingsProvider, String?>((p) => p.photoPath);
    final file = path == null ? null : File(path);
    return Column(
      children: [
        CircleAvatar(
          radius: 42,
          foregroundImage: file != null && file.existsSync()
              ? FileImage(file)
              : null,
          child: const Icon(Icons.person_outline, size: 42),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _busy ? null : _select,
          icon: _busy
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.add_a_photo_outlined),
          label: const Text('Change profile photo'),
        ),
      ],
    );
  }
}
