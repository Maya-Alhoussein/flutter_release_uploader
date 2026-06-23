/// Thrown when a Flutter APK build fails.
class BuildException implements Exception {
  BuildException(this.message, {this.stderr});

  final String message;
  final String? stderr;

  @override
  String toString() => 'BuildException: $message';
}

/// Thrown when the expected APK file cannot be found.
class ApkNotFoundException implements Exception {
  ApkNotFoundException(this.path);

  final String path;

  @override
  String toString() => 'ApkNotFoundException: APK not found at $path';
}

/// Thrown when [pubspec.yaml] is missing or has no version field.
class VersionNotFoundException implements Exception {
  VersionNotFoundException(this.message);

  final String message;

  @override
  String toString() => 'VersionNotFoundException: $message';
}

/// Thrown when Google Drive credentials are missing or invalid.
class CredentialsException implements Exception {
  CredentialsException(this.message);

  final String message;

  @override
  String toString() => 'CredentialsException: $message';
}
