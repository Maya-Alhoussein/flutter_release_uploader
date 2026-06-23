import 'dart:io';

import 'package:googleapis/drive/v3.dart' as drive;
import 'package:path/path.dart' as p;

import 'config.dart';
import 'credentials.dart';
import 'drive_auth.dart';
import 'exceptions.dart';

class DriveService {
  DriveService({
    required DriveCredentials credentials,
    ConsentPrompt? onConsentPrompt,
  }) : _auth = DriveAuth(
          credentials: credentials,
          onConsentPrompt: onConsentPrompt,
        );

  final DriveAuth _auth;

  /// Uploads [filePath] to the Google Drive folder identified by [folderId].
  ///
  /// [fileName] overrides the uploaded file name. Defaults to the local
  /// file's base name.
  Future<String> uploadFile({
    required String filePath,
    required String folderId,
    String? fileName,
  }) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      throw ApkNotFoundException(filePath);
    }

    final api = await _auth.getDriveApi();

    final driveFile = drive.File()
      ..name = fileName ?? p.basename(filePath)
      ..parents = [folderId];

    final response = await api.files.create(
      driveFile,
      uploadMedia: drive.Media(
        file.openRead(),
        file.lengthSync(),
      ),
      $fields: 'id',
    );

    return response.id ?? '';
  }
}
