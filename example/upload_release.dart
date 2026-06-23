import 'dart:io';

import 'package:flutter_release_uploader/flutter_release_uploader.dart';

/// Example: build a release APK and upload it to Google Drive.
///
/// Set credentials before running:
/// ```bash
/// export GOOGLE_CLIENT_ID=your-client-id
/// export GOOGLE_CLIENT_SECRET=your-client-secret
/// dart run example/upload_release.dart --folder-id YOUR_FOLDER_ID
/// ```
Future<void> main(List<String> arguments) async {
  final folderId = _readFolderId(arguments);
  if (folderId == null) {
    stderr.writeln('Usage: dart run example/upload_release.dart <folder-id>');
    exitCode = 64;
    return;
  }

  final uploader = ReleaseUploader(
    ReleaseUploaderConfig(
      projectPath: Directory.current.path,
      driveFolderId: folderId,
      apkNamePrefix: 'MyApp',
    ),
  );

  final result = await uploader.uploadRelease();

  stdout.writeln('Uploaded ${result.uploadedFileName}');
  stdout.writeln('Drive file ID: ${result.driveFileId}');
}

String? _readFolderId(List<String> arguments) {
  for (final argument in arguments) {
    if (argument.startsWith('--folder-id=')) {
      return argument.split('=').last;
    }
    if (!argument.startsWith('-')) {
      return argument;
    }
  }
  return null;
}
