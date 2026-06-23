import 'dart:io';

import 'exceptions.dart';

class BuildService {
  /// Runs `flutter build apk --release` in [projectPath].
  Future<void> buildApk(String projectPath) async {
    final result = await Process.run(
      'flutter',
      ['build', 'apk', '--release'],
      workingDirectory: projectPath,
    );

    final stdout = result.stdout.toString().trim();
    if (stdout.isNotEmpty) {
      // ignore: avoid_print
      print(stdout);
    }

    if (result.exitCode != 0) {
      final stderr = result.stderr.toString().trim();
      if (stderr.isNotEmpty) {
        // ignore: avoid_print
        print(stderr);
      }
      throw BuildException('Flutter APK build failed.', stderr: stderr);
    }
  }
}
