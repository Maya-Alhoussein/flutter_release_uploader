import 'dart:io';

import 'package:path/path.dart' as p;

import 'exceptions.dart';

class RenameService {
  /// Default release APK path for a Flutter project.
  static String defaultApkPath(String projectPath) {
    return p.join(
      projectPath,
      'build',
      'app',
      'outputs',
      'flutter-apk',
      'app-release.apk',
    );
  }

  /// Copies the release APK to [outputDirectory] with [newName].apk.
  Future<File> renameApk({
    required String sourcePath,
    required String newName,
    String? outputDirectory,
  }) async {
    final source = File(sourcePath);

    if (!source.existsSync()) {
      throw ApkNotFoundException(sourcePath);
    }

    final directory = outputDirectory ?? p.dirname(sourcePath);
    final destination = File(p.join(directory, '$newName.apk'));

    return source.copy(destination.path);
  }
}
