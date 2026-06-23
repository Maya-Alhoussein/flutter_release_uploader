import 'dart:io';

import 'package:args/args.dart';
import 'package:flutter_release_uploader/flutter_release_uploader.dart';
import 'package:path/path.dart' as p;

Future<void> main(List<String> arguments) async {
  final parser = ArgParser()
    ..addOption(
      'project-path',
      abbr: 'p',
      help: 'Path to the Flutter project root.',
      defaultsTo: Directory.current.path,
    )
    ..addOption(
      'folder-id',
      abbr: 'f',
      help:
          'Google Drive folder ID (from drive.google.com/drive/folders/FOLDER_ID).',
      mandatory: true,
    )
    ..addOption(
      'client-id',
      help: 'Google OAuth client ID (or set GOOGLE_CLIENT_ID).',
    )
    ..addOption(
      'client-secret',
      help: 'Google OAuth client secret (or set GOOGLE_CLIENT_SECRET).',
    )
    ..addOption(
      'name-prefix',
      abbr: 'n',
      help: 'APK file name prefix before the version.',
      defaultsTo: 'app',
    )
    ..addFlag(
      'skip-build',
      help: 'Upload an existing APK without running flutter build.',
      negatable: false,
    )
    ..addOption(
      'apk-path',
      help: 'Path to an existing APK when using --skip-build.',
    )
    ..addFlag(
      'help',
      abbr: 'h',
      help: 'Show usage information.',
      negatable: false,
    );

  late final ArgResults results;
  try {
    results = parser.parse(arguments);
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    stderr.writeln();
    _printUsage(parser);
    exitCode = 64;
    return;
  }

  if (results.flag('help')) {
    _printUsage(parser);
    return;
  }

  final projectPath = p.normalize(results.option('project-path')!);
  final folderId = results.option('folder-id')!;
  final namePrefix = results.option('name-prefix')!;
  final skipBuild = results.flag('skip-build');
  final apkPath = results.option('apk-path');

  DriveCredentials credentials;
  final clientId = results.option('client-id') ??
      Platform.environment['GOOGLE_CLIENT_ID'];
  final clientSecret = results.option('client-secret') ??
      Platform.environment['GOOGLE_CLIENT_SECRET'];

  if (clientId == null ||
      clientId.isEmpty ||
      clientSecret == null ||
      clientSecret.isEmpty) {
    stderr.writeln(
      'Missing Google OAuth credentials.\n'
      '\n'
      'Set environment variables:\n'
      '  export GOOGLE_CLIENT_ID=your-client-id\n'
      '  export GOOGLE_CLIENT_SECRET=your-client-secret\n'
      '\n'
      'Or pass CLI flags:\n'
      '  --client-id your-client-id --client-secret your-client-secret',
    );
    exitCode = 64;
    return;
  }

  credentials = DriveCredentials(
    clientId: clientId,
    clientSecret: clientSecret,
  );

  final config = ReleaseUploaderConfig(
    projectPath: projectPath,
    driveFolderId: folderId,
    credentials: credentials,
    apkNamePrefix: namePrefix,
    buildBeforeUpload: !skipBuild,
  );

  final uploader = ReleaseUploader(config);

  try {
    final ReleaseUploadResult result;

    if (skipBuild) {
      final resolvedApkPath = apkPath ?? RenameService.defaultApkPath(projectPath);
      stdout.writeln('Uploading existing APK from $resolvedApkPath...');
      result = await uploader.uploadExistingApk(apkPath: resolvedApkPath);
    } else {
      stdout.writeln('Building release APK...');
      result = await uploader.uploadRelease();
    }

    stdout.writeln('Upload complete.');
    stdout.writeln('  Version: ${result.version}');
    stdout.writeln('  Local APK: ${result.localApk.path}');
    stdout.writeln('  Drive file: ${result.uploadedFileName}');
    stdout.writeln('  Drive file ID: ${result.driveFileId}');
  } on Exception catch (error) {
    stderr.writeln('Error: $error');
    exitCode = 1;
  }
}

void _printUsage(ArgParser parser) {
  stdout.writeln('Build a Flutter release APK and upload it to Google Drive.\n');
  stdout.writeln('Usage: flutter_release_uploader [options]\n');
  stdout.writeln(parser.usage);
  stdout.writeln('\nEnvironment variables:');
  stdout.writeln('  GOOGLE_CLIENT_ID      Google OAuth client ID');
  stdout.writeln('  GOOGLE_CLIENT_SECRET  Google OAuth client secret');
  stdout.writeln('\nFolder ID:');
  stdout.writeln('  Open a folder in Google Drive and copy the ID from the URL:');
  stdout.writeln('  https://drive.google.com/drive/folders/<FOLDER_ID>');
}
