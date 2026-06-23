import 'dart:io';

import 'package:path/path.dart' as p;

import 'exceptions.dart';

class VersionService {
  /// Reads the full version from [projectPath]/pubspec.yaml.
  ///
  /// Returns values like `1.2.0` or `1.2.0+5` (version + build number).
  Future<String> getVersion(String projectPath) async {
    final pubspec = File(p.join(projectPath, 'pubspec.yaml'));

    if (!await pubspec.exists()) {
      throw VersionNotFoundException(
        'pubspec.yaml not found in $projectPath',
      );
    }

    final content = await pubspec.readAsString();

    final match = RegExp(
      r'^version:\s*(\S+)',
      multiLine: true,
    ).firstMatch(content);

    if (match == null) {
      throw VersionNotFoundException(
        'No version found in pubspec.yaml',
      );
    }

    return match.group(1)!;
  }
}
