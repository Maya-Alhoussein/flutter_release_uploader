import 'dart:io';

import 'package:path/path.dart' as p;

import 'exceptions.dart';

class VersionService {
  /// Reads the semantic version from [projectPath]/pubspec.yaml.
  Future<String> getVersion(String projectPath) async {
    final pubspec = File(p.join(projectPath, 'pubspec.yaml'));

    if (!await pubspec.exists()) {
      throw VersionNotFoundException(
        'pubspec.yaml not found in $projectPath',
      );
    }

    final content = await pubspec.readAsString();

    final match = RegExp(
      r'version:\s*([0-9]+\.[0-9]+\.[0-9]+)',
    ).firstMatch(content);

    if (match == null) {
      throw VersionNotFoundException(
        'No semantic version found in pubspec.yaml',
      );
    }

    return match.group(1)!;
  }
}
