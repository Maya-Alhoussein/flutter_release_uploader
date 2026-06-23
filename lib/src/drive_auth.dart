import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/auth_io.dart';

import 'config.dart';
import 'credentials.dart';

class DriveAuth {
  DriveAuth({
    required this.credentials,
    this.onConsentPrompt,
  });

  final DriveCredentials credentials;
  final ConsentPrompt? onConsentPrompt;

  Future<drive.DriveApi> getDriveApi() async {
    final clientId = ClientId(
      credentials.clientId,
      credentials.clientSecret,
    );

    final client = await clientViaUserConsent(
      clientId,
      [drive.DriveApi.driveFileScope],
      onConsentPrompt ?? _defaultConsentPrompt,
    );

    return drive.DriveApi(client);
  }

  static void _defaultConsentPrompt(String url) {
    // ignore: avoid_print
    print('\nOpen this URL in your browser to authorize:\n');
    // ignore: avoid_print
    print(url);
    // ignore: avoid_print
    print('\nPaste the authorization code here after signing in:\n');
  }
}
