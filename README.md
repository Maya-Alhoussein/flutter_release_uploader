# flutter_release_uploader

Build Flutter release APKs and upload them to Google Drive.

This package provides:

- A **CLI** for local or CI usage
- A **Dart library API** you can import in your own scripts and tooling

## Features

- Run `flutter build apk --release`
- Read the app version from the Flutter project's `pubspec.yaml` (e.g. `1.2.0+5`)
- Rename the APK with a versioned file name (e.g. `ClientApp_v1.2.0+5.apk`)
- Upload the APK to a Google Drive folder via OAuth 2.0

## Requirements

- Dart SDK `^3.10.8`
- Flutter SDK installed and on your `PATH`
- A Google Cloud project with the **Google Drive API** enabled
- OAuth 2.0 **Desktop** credentials
- A **Google Drive folder** where APKs will be uploaded (see [CLI options](#cli-options-explained))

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

### CLI options explained

| Option | Required | Description |
| --- | --- | --- |
| `-f`, `--folder-id` | **Yes** | The Google Drive folder ID where the APK will be uploaded. See [below](#what-is-the-drive-folder-id) |
| `-p`, `--project-path` | No | Path to your Flutter project root. Defaults to the current directory. Must contain `pubspec.yaml`. |
| `-n`, `--name-prefix` | No | Prefix for the uploaded APK file name. The app version from `pubspec.yaml` is appended. Default: `app` → `app_v1.2.0+5.apk` |
| `--skip-build` | No | Skip `flutter build apk --release` and upload an APK that already exists on disk. |
| `--apk-path` | No | Path to an existing APK. Only used with `--skip-build`. Defaults to `build/app/outputs/flutter-apk/app-release.apk` inside the project. |
| `--client-id` | No* | Google OAuth client ID. Can also be set with `GOOGLE_CLIENT_ID`. |
| `--client-secret` | No* | Google OAuth client secret. Can also be set with `GOOGLE_CLIENT_SECRET`. |
| `-h`, `--help` | No | Show usage help. |

\* Credentials are required for upload, but can come from environment variables instead of CLI flags.

#### What is the Drive folder ID?

The **folder ID** (`--folder-id`) tells the CLI **which Google Drive folder** to upload your APK into.

It is **not** your Google account email, and it is **not** the APK file name. It is a unique ID that Google assigns to every folder in Drive — similar to a folder's address on Drive.

##### How to find your folder ID

1. Open [Google Drive](https://drive.google.com) in your browser.
2. Create a folder for your releases (for example: `App Releases`).
3. Open that folder.
4. Look at the URL in your browser's address bar:

```text
https://drive.google.com/drive/folders/1nDyZuf472ccwOtGWSG9WF9UPoQw_j7vh
                                      └──────────────────────────────────┘
                                              this is your folder ID
```

5. Copy only the long string **after** `/folders/`.

In this example, the folder ID is:

```text
1nDyZuf472ccwOtGWSG9WF9UPoQw_j7vh
```

Use that value with `--folder-id`:

```bash
flutter_release_uploader --folder-id 1nDyZuf472ccwOtGWSG9WF9UPoQw_j7vh ...
```

##### Tips

- The Google account you sign in with during OAuth must have **permission to upload** to that folder.
- If the folder is inside a shared drive or shared with you, make sure you have **Editor** access.
- You can reuse the same folder ID for every release — each upload creates a new file in that folder.
- Keep the folder ID in an environment variable or CI secret if you use automation:

```bash
export DRIVE_FOLDER_ID=1nDyZuf472ccwOtGWSG9WF9UPoQw_j7vh
flutter_release_uploader --folder-id "$DRIVE_FOLDER_ID" ...
```

#### `--project-path`

Points to the Flutter app you want to build and upload.

**Example:**

```bash
--project-path /Users/me/projects/my_flutter_app
```

If you run the command from inside your Flutter project, you can omit this flag.

#### `--name-prefix`

Controls the uploaded file name. The version is read automatically from `pubspec.yaml`.

| `pubspec.yaml` version | `--name-prefix` | Uploaded file name |
| --- | --- | --- |
| `1.2.0+5` | `ClientApp` | `ClientApp_v1.2.0+5.apk` |
| `1.0.0+1` | `untitled_App` | `untitled_App_v1.0.0+1.apk` |

#### `--skip-build` and `--apk-path`

Use these when you already built an APK and only want to upload it:

```bash
flutter_release_uploader \
  --folder-id YOUR_DRIVE_FOLDER_ID \
  --skip-build \
  --apk-path build/app/outputs/flutter-apk/app-release.apk
```

#### `--client-id` and `--client-secret`

Your Google OAuth **Desktop app** credentials. Prefer environment variables so secrets are not saved in shell history:

```bash
export GOOGLE_CLIENT_ID=820197701305-xxxxx.apps.googleusercontent.com
export GOOGLE_CLIENT_SECRET=GOCSPX-xxxxx
```

### Full example

```bash
export GOOGLE_CLIENT_ID=your-client-id
export GOOGLE_CLIENT_SECRET=your-client-secret

flutter_release_uploader \
  --project-path /path/to/flutter/project \
  --folder-id 1nDyZuf472ccwOtGWSG9WF9UPoQw_j7vh \
  --name-prefix ClientApp
```

Expected output after a successful upload:

```text
Building release APK...
Upload complete.
  Version: 1.2.0+5
  Local APK: /path/to/ClientApp_v1.2.0+5.apk
  Drive file: ClientApp_v1.2.0+5.apk
  Drive file ID: 1abcXYZ...
```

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

## License

MIT
