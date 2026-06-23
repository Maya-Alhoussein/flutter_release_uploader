import 'dart:io';

import 'exceptions.dart';

/// Google OAuth 2.0 credentials for Drive API access.
///
/// Create credentials in [Google Cloud Console](https://console.cloud.google.com/)
/// with the Drive API enabled and an OAuth 2.0 Desktop client.
class DriveCredentials {
  const DriveCredentials({
    required this.clientId,
    required this.clientSecret,
  });

  final String clientId;
  final String clientSecret;

  /// Reads credentials from environment variables:
  /// - `GOOGLE_CLIENT_ID`
  /// - `GOOGLE_CLIENT_SECRET`
  factory DriveCredentials.fromEnvironment() {
    final clientId = Platform.environment['GOOGLE_CLIENT_ID'];
    final clientSecret = Platform.environment['GOOGLE_CLIENT_SECRET'];

    if (clientId == null ||
        clientId.isEmpty ||
        clientSecret == null ||
        clientSecret.isEmpty) {
      throw CredentialsException(
        'Missing GOOGLE_CLIENT_ID or GOOGLE_CLIENT_SECRET environment variables.',
      );
    }

    return DriveCredentials(
      clientId: clientId,
      clientSecret: clientSecret,
    );
  }

  /// Returns [override] when provided, otherwise reads from the environment.
  factory DriveCredentials.resolve({DriveCredentials? override}) {
    if (override != null) {
      return override;
    }
    return DriveCredentials.fromEnvironment();
  }
}
