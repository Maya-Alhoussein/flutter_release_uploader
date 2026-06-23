import 'dart:io';

import 'package:flutter_release_uploader/flutter_release_uploader.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  group('VersionService', () {
    late Directory tempDir;
    late VersionService service;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('fru_test_');
      service = VersionService();
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('reads full version including build number from pubspec.yaml', () async {
      final pubspec = File(p.join(tempDir.path, 'pubspec.yaml'));
      await pubspec.writeAsString('''
name: demo
version: 2.4.7+12
environment:
  sdk: ^3.0.0
''');

      final version = await service.getVersion(tempDir.path);

      expect(version, '2.4.7+12');
    });

    test('throws when pubspec.yaml is missing', () {
      expect(
        () => service.getVersion(tempDir.path),
        throwsA(isA<VersionNotFoundException>()),
      );
    });

    test('throws when version field is missing', () async {
      final pubspec = File(p.join(tempDir.path, 'pubspec.yaml'));
      await pubspec.writeAsString('name: demo\n');

      expect(
        () => service.getVersion(tempDir.path),
        throwsA(isA<VersionNotFoundException>()),
      );
    });
  });

  group('RenameService', () {
    late Directory tempDir;
    late RenameService service;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('fru_test_');
      service = RenameService();
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('copies apk with a new name', () async {
      final source = File(p.join(tempDir.path, 'app-release.apk'));
      await source.writeAsString('fake apk');

      final renamed = await service.renameApk(
        sourcePath: source.path,
        newName: 'ClientApp_v1.0.0',
      );

      expect(await renamed.exists(), isTrue);
      expect(p.basename(renamed.path), 'ClientApp_v1.0.0.apk');
      expect(await renamed.readAsString(), 'fake apk');
    });

    test('throws when source apk is missing', () {
      expect(
        () => service.renameApk(
          sourcePath: p.join(tempDir.path, 'missing.apk'),
          newName: 'app',
        ),
        throwsA(isA<ApkNotFoundException>()),
      );
    });
  });

  group('DriveCredentials', () {
    test('resolve returns override when provided', () {
      const credentials = DriveCredentials(
        clientId: 'id',
        clientSecret: 'secret',
      );

      expect(
        DriveCredentials.resolve(override: credentials),
        same(credentials),
      );
    });
  });
}
