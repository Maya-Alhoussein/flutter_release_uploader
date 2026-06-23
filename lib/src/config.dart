import 'credentials.dart';

typedef ConsentPrompt = void Function(String authorizationUrl);

/// Configuration for [ReleaseUploader].
class ReleaseUploaderConfig {
  const ReleaseUploaderConfig({
    required this.projectPath,
    required this.driveFolderId,
    this.credentials,
    this.apkNamePrefix = 'app',
    this.buildBeforeUpload = true,
    this.consentPrompt,
  });

  /// Path to the root of the Flutter project.
  final String projectPath;

  /// Google Drive folder ID where the APK will be uploaded.
  final String driveFolderId;

  /// OAuth credentials. When omitted, [DriveCredentials.fromEnvironment] is used.
  final DriveCredentials? credentials;

  /// Prefix for the uploaded APK file name. The version from pubspec.yaml is appended.
  ///
  /// Example: `ClientApp` produces `ClientApp_v1.2.3.apk`.
  final String apkNamePrefix;

  /// Whether to run `flutter build apk --release` before uploading.
  final bool buildBeforeUpload;

  /// Custom handler shown when the user must authorize in a browser.
  ///
  /// Defaults to printing the authorization URL to stdout.
  final ConsentPrompt? consentPrompt;
}
