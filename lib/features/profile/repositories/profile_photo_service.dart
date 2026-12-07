import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/photo_permission_exception.dart';

/// Copies the selected photo to persistent application documents (not temp).
class ProfilePhotoService {
  ProfilePhotoService({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();
  final ImagePicker _picker;

  Future<String?> pickAndSave(ImageSource source) async {
    // Android image_picker uses the system photo picker for gallery images;
    // it does not need blanket READ_MEDIA_IMAGES or storage permissions.
    // Camera on Android and camera/gallery on iOS still use explicit consent.
    final needsPermission = source == ImageSource.camera || Platform.isIOS;
    if (needsPermission && (Platform.isAndroid || Platform.isIOS)) {
      final permission = source == ImageSource.camera
          ? Permission.camera
          : Permission.photos;
      final status = await permission.request();
      if (status.isPermanentlyDenied || status.isRestricted) {
        throw const PhotoPermissionException(permanentlyDenied: true);
      }
      if (!status.isGranted && !status.isLimited) {
        throw const PhotoPermissionException(permanentlyDenied: false);
      }
    }

    final selected = await _picker.pickImage(
      source: source,
      maxWidth: 1024,
      imageQuality: 82,
    );
    if (selected == null) return null; // User cancelled the system picker.
    final original = File(selected.path);
    final documents = await getApplicationDocumentsDirectory();
    final ext = selected.path.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
    final path = '${documents.path}/reading_tracker_profile.$ext';
    await original.copy(path);
    return path;
  }
}
