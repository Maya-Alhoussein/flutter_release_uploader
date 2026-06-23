# flutter_release_uploader

Build Flutter release APKs and upload them to Google Drive.

This package provides:

- A **CLI** for local or CI usage
- A **Dart library API** you can import in your own scripts and tooling

## Features

- Run `flutter build apk --release`
- Read the app version from `pubspec.yaml`
- Rename the APK with a versioned file name
- Upload the APK to a Google Drive folder via OAuth 2.0

## Requirements

- Dart SDK `^3.10.8`
- Flutter SDK installed and on your `PATH`
- A Google Cloud project with the **Google Drive API** enabled
- OAuth 2.0 **Desktop** credentials

## Google Cloud setup

1. Open [Google Cloud Console](https://console.cloud.google.com/).
2. Create or select a project.
3. Enable the **Google Drive API**.
4. Create OAuth 2.0 credentials of type **Desktop app**.
5. Copy the client ID and client secret.

Never commit credentials to source control. Use environment variables or your CI secret store.

## Installation

### As a global CLI

```bash
dart pub global activate flutter_release_uploader
```

### As a project dependency

```yaml
dependencies:
  flutter_release_uploader: ^1.0.0
```

## CLI usage

Set credentials:

```bash
export GOOGLE_CLIENT_ID=your-client-id
export GOOGLE_CLIENT_SECRET=your-client-secret
```

Build and upload:

```bash
flutter_release_uploader \
  --project-path /path/to/flutter/project \
  --folder-id YOUR_DRIVE_FOLDER_ID \
  --name-prefix ClientApp
```

Upload an existing APK without building:

```bash
flutter_release_uploader \
  --project-path /path/to/flutter/project \
  --folder-id YOUR_DRIVE_FOLDER_ID \
  --skip-build \
  --apk-path build/app/outputs/flutter-apk/app-release.apk
```

You can also pass credentials via flags:

```bash
flutter_release_uploader \
  --folder-id YOUR_DRIVE_FOLDER_ID \
  --client-id your-client-id \
  --client-secret your-client-secret
```

### CLI options

| Option | Description |
| --- | --- |
| `-p`, `--project-path` | Flutter project root (default: current directory) |
| `-f`, `--folder-id` | Google Drive folder ID (**required**) |
| `-n`, `--name-prefix` | APK name prefix (default: `app`) |
| `--skip-build` | Skip `flutter build` and upload an existing APK |
| `--apk-path` | APK path when using `--skip-build` |
| `--client-id` | OAuth client ID (or `GOOGLE_CLIENT_ID`) |
| `--client-secret` | OAuth client secret (or `GOOGLE_CLIENT_SECRET`) |

## Library usage

```dart
import 'package:flutter_release_uploader/flutter_release_uploader.dart';

Future<void> uploadMyRelease() async {
  final uploader = ReleaseUploader(
    ReleaseUploaderConfig(
      projectPath: '/path/to/flutter/project',
      driveFolderId: 'YOUR_DRIVE_FOLDER_ID',
      apkNamePrefix: 'ClientApp',
      credentials: DriveCredentials(
        clientId: 'your-client-id',
        clientSecret: 'your-client-secret',
      ),
    ),
  );

  final result = await uploader.uploadRelease();

  print('Uploaded ${result.uploadedFileName}');
  print('Drive file ID: ${result.driveFileId}');
}
```

Upload an existing APK:

```dart
final result = await uploader.uploadExistingApk(
  apkPath: '/path/to/app-release.apk',
);
```

Use individual services directly when you need finer control:

```dart
final buildService = BuildService();
final versionService = VersionService();
final driveService = DriveService(
  credentials: DriveCredentials.fromEnvironment(),
);

await buildService.buildApk(projectPath);
final version = await versionService.getVersion(projectPath);
await driveService.uploadFile(
  filePath: apkPath,
  folderId: folderId,
  fileName: 'MyApp_v$version.apk',
);
```

## Finding your Drive folder ID

Open the folder in Google Drive. The URL looks like:

```text
https://drive.google.com/drive/folders/FOLDER_ID_HERE
```

Use the `FOLDER_ID_HERE` value with `--folder-id`.

## Publishing notes

Before publishing to [pub.dev](https://pub.dev):

1. Replace the placeholder `repository` and `issue_tracker` URLs in `pubspec.yaml`.
2. Run `dart pub publish --dry-run`.
3. Run `dart test` and `dart analyze`.

## License

MIT
