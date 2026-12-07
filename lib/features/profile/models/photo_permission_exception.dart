class PhotoPermissionException implements Exception {
  const PhotoPermissionException({required this.permanentlyDenied});
  final bool permanentlyDenied;

  @override
  String toString() => permanentlyDenied
      ? 'Photo access is disabled in device settings.'
      : 'Permission was not granted.';
}
