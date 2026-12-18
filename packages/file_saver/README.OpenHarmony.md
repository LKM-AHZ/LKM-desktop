<p align="center">
  <h1 align="center"> <code>file_saver</code> </h1>
</p>

This project is based on [file_saver](https://pub.dev/packages/file_saver) 0.7.0.

## Introduction

This adaptation keeps the public Dart API of `file_saver` 0.7.0 unchanged and adds an OpenHarmony native implementation.

## 1. Installation and Usage

### 1.1 Installation

Go to the project directory and add the following dependencies in pubspec.yaml:

<!-- tabs:start -->

#### pubspec.yaml

```yaml
...

dependencies:
  file_saver:
    git:
      url: https://atomgit.com/oh-flutter/file_saver.git
      # ref: 根据下方表格选择不同框架适配的TAG版本
      ref: 0.7.0-ohos.2
...
```

Execute command

```bash
flutter pub get
```

### TAG Version Mapping

| Flutter Framework Version | TAG Name | Branch |
|---|---|---|
| 3.47 | 0.7.0-ohos.2 | feat/ohos_file_saver_0.7.0 |

<!-- tabs:end -->

### 1.2 Usage

For use cases see [example](example/lib/main.dart).

## 2. Constraints

### 2.1 Compatibility

Verified on the following versions

1. Flutter: 3.47.4-ohos-1.0.4, DevEco Studio: 26.0.0, SDK: 26.0.0(26), ROM: 7.0.0.105;

- A Flutter SDK that supports OpenHarmony; verification used Flutter OH `3.47.4-ohos-1.0.4` (Dart `3.13.3`).
- DevEco Studio 26.0.0 and its HarmonyOS SDK (API 26).
- Verifying native behavior requires a HarmonyOS real device or emulator (this adaptation used a Huawei Changxiang 90 Pro Max, HarmonyOS `7.0.0.105`, API 26).

### 2.2 Permissions

None.

> The example project's `module.json5` also declares `ohos.permission.INTERNET`, which is only used for Flutter debugging and is not a functional requirement of this package.

## 3. API

> [!TIP] If the value of **ohos Support** is **yes**, it means that the ohos platform supports this property; **no** means the opposite; **partially** means some capabilities of this property are supported. The usage method is the same on different platforms and the effect is the same as that of iOS or Android.

### file_saver

| Name | Description | Type | Input | Output | ohos Support |
|---|---|---|---|---|---|
| saveFile | Opens the system "select path" dialog and, after the user confirms, writes the bytes or source file to the selected location; native: `picker.DocumentViewPicker.save()` | method | {required String name, Uint8List? bytes, Object? file, String? filePath, LinkDetails? link, String fileExtension = '', bool includeExtension = true, MimeType mimeType = MimeType.other, String? customMimeType, http.Client? httpClient,} | Future<String> | yes |
| saveAs | Opens the system "select path" dialog and, after the user confirms, writes the bytes or source file to the selected location; native: `picker.DocumentViewPicker.save()` | method | {required String name, Uint8List? bytes, Object? file, String? filePath, LinkDetails? link, String fileExtension = '', bool includeExtension = true, required MimeType mimeType, String? customMimeType, String? initialDirectory, String? dialogTitle, http.Client? httpClient,} | Future<String?> | yes |
| saveToDownloads | Opens the system "select path" dialog and, after the user confirms, writes the bytes or source file to the selected location; native: `picker.DocumentViewPicker.save()` | method | {required String name, Uint8List? bytes, Object? file, String? filePath, LinkDetails? link, String fileExtension = '', bool includeExtension = true, MimeType mimeType = MimeType.other, String? customMimeType, String? subfolder, http.Client? httpClient,} | Future<String?> | yes |
| saveToGallery | Images/videos go through confirmation-based saving to the gallery, while other types fall back to document saving; native: `photoAccessHelper.showAssetsCreationDialog` + `copyFileSync` | method | {required String name, Uint8List? bytes, Object? file, String? filePath, LinkDetails? link, String fileExtension = '', bool includeExtension = true, required MimeType mimeType, String? customMimeType, String? album, http.Client? httpClient,} | Future<String?> | yes |
| downloadLink | Downloads to the sandbox cache first, then lets the user choose the save location; native: `@ohos.net.http` download + DocumentViewPicker save | method | {required LinkDetails link, String? name,} | Future<String?> | yes |

## 4. Known Issues

- [ ] None

## 5. Others

### 5.1 Upstream Source

- Source repository: https://github.com/incrediblezayed/file_saver
- Version: `0.7.0`
- License: MIT; the upstream license and Git history are preserved.
- Before adapting, a duplicate check was performed via the AtomGit API in the three organizations `oh-flutter`, `hxa-flutter`, and `CPF-Flutter`, and no OHOS implementation with the same name was found.

### 5.2 API and Native Mapping

Implementation notes (this package requires changes to the Dart layer in two places):

1. **Dart platform dispatch**: In `platform_handler_all.dart`, the platform checks of `saveFile`/`saveAs`/`saveToDownloads`/`saveToGallery`/`downloadLink` have no `ohos` branch, so on HarmonyOS execution falls into the branch where `getDirectory()` returns null and throws "The path was found null or empty". `Platform.isOhos` has been added to each branch (Flutter OH provides this getter in `dart:io`).
2. **Pigeon custom types**: Requests go through `BasicMessageChannel` + Pigeon codec, and the request object is encoded with type byte 129, which OHOS's `StandardMessageCodec` does not recognize (reporting `Message corrupted, type=129`). The implementation includes a minimal `DataView`-based Pigeon decoder that parses each field one by one according to Flutter's standard encoding rules.
3. When the extension already contains a dot (such as `.txt`), joining the file name must avoid a double dot.

### 5.3 Real-Device Verification: 2026-10-16

- Device: Huawei Changxiang 90 Pro Max, HarmonyOS `7.0.0.105` (API 26), HDC `6UMBB26319007180`.
- Tested code: branch `feat/ohos_file_saver_0.7.0`, commit `95b5297`; TAG `0.7.0-ohos.2`.
- Verification actions and results:

| Operation | Result |
| --- | --- |
| Tap "Save text file" | The system "select path" dialog opens, with the default file name `ohos_demo.txt` and the default location Documents |
| Tap confirm | Returns `file://docs/storage/Users/currentUser/Documents/ohos_demo.txt`; `ls -la` on the device confirms that the file actually exists (71 bytes) |

The conclusion covers only the above device and system version and does not imply compatibility with all models. The example project's signature must be configured locally in DevEco Studio; the repository does not include signing credentials.

## 6. License

This project is licensed under [BSD 3-Clause License](https://github.com/incrediblezayed/file_saver/blob/main/LICENSE).
