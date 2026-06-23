import 'dart:io';

import 'package:path/path.dart' as p;

import 'build_service.dart';
import 'config.dart';
import 'credentials.dart';
import 'drive_service.dart';
import 'rename_service.dart';
import 'version_service.dart';

/// Result of a release build and upload operation.
class ReleaseUploadResult {
  const ReleaseUploadResult({
    required this.localApk,
    required this.driveFileId,
    required this.version,
    required this.uploadedFileName,
  });

  final File localApk;
  final String driveFileId;
  final String version;
  final String uploadedFileName;
}

/// Builds a Flutter release APK and uploads it to Google Drive.
class ReleaseUploader {
  ReleaseUploader(this.config)
      : _buildService = BuildService(),
        _renameService = RenameService(),
        _versionService = VersionService(),
        _driveService = DriveService(
          credentials: DriveCredentials.resolve(
            override: config.credentials,
          ),
          onConsentPrompt: config.consentPrompt,
        );

  final ReleaseUploaderConfig config;
  final BuildService _buildService;
  final RenameService _renameService;
  final VersionService _versionService;
  final DriveService _driveService;

  /// Builds (when configured), renames, and uploads the release APK.
  Future<ReleaseUploadResult> uploadRelease() async {
    if (config.buildBeforeUpload) {
      await _buildService.buildApk(config.projectPath);
    }

    final version = await _versionService.getVersion(config.projectPath);
    final uploadedFileName = '${config.apkNamePrefix}_v$version.apk';

    final renamedApk = await _renameService.renameApk(
      sourcePath: RenameService.defaultApkPath(config.projectPath),
      newName: p.basenameWithoutExtension(uploadedFileName),
    );

    final driveFileId = await _driveService.uploadFile(
      filePath: renamedApk.path,
      folderId: config.driveFolderId,
      fileName: uploadedFileName,
    );

    return ReleaseUploadResult(
      localApk: renamedApk,
      driveFileId: driveFileId,
      version: version,
      uploadedFileName: uploadedFileName,
    );
  }

  /// Uploads an existing APK without building.
  Future<ReleaseUploadResult> uploadExistingApk({
    required String apkPath,
    String? fileName,
  }) async {
    final version = await _versionService.getVersion(config.projectPath);
    final uploadedFileName =
        fileName ?? '${config.apkNamePrefix}_v$version.apk';

    final driveFileId = await _driveService.uploadFile(
      filePath: apkPath,
      folderId: config.driveFolderId,
      fileName: uploadedFileName,
    );

    return ReleaseUploadResult(
      localApk: File(apkPath),
      driveFileId: driveFileId,
      version: version,
      uploadedFileName: uploadedFileName,
    );
  }
}
