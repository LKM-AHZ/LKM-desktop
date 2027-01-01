<p align="center">
  <h1 align="center"> <code>gal</code> </h1>
</p>

This project is based on [gal](https://pub.dev/packages/gal) 2.3.3.

## Introduction

This adaptation keeps the public Dart API of `gal` 2.3.3 unchanged and adds an OpenHarmony native implementation.

## 1. Installation and Usage

### 1.1 Installation

Go to the project directory and add the following dependencies in pubspec.yaml:

<!-- tabs:start -->

#### pubspec.yaml

```yaml
...

dependencies:
  gal:
    git:
      url: https://atomgit.com/oh-flutter/gal.git
      # ref: 根据下方表格选择不同框架适配的TAG版本
      ref: 2.3.3-ohos.2
...
```

Execute command

```bash
flutter pub get
```

### TAG Version Mapping

| Flutter Framework Version | TAG Name | Branch |
|---|---|---|
| 3.47 | 2.3.3-ohos.2 | feat/ohos_gal_2.3.3 |

<!-- tabs:end -->

### 1.2 Usage

For use cases see [example](example/lib/main.dart).

## 2. Constraints

### 2.1 Compatibility

Verified on the following versions

1. Flutter: 3.47.4-ohos-1.0.4, DevEco Studio: 26.0.0, SDK: 26.0.0(26), ROM: 7.0.0.105;

- Flutter SDK with OpenHarmony support; verification uses Flutter OH `3.47.4-ohos-1.0.4` (Dart `3.13.3`).
- DevEco Studio 26.0.0 and its HarmonyOS SDK (API 26).
- Verifying native behavior requires a HarmonyOS real device or emulator (this adaptation used a Huawei Changxiang 90 Pro Max, HarmonyOS `7.0.0.105`, API 26).

### 2.2 Permissions

None.

> The example project's `module.json5` also declares `ohos.permission.INTERNET`, which is only used for Flutter debugging and is not a functional requirement of this package.

## 3. API

> [!TIP] If the value of **ohos Support** is **yes**, it means that the ohos platform supports this property; **no** means the opposite; **partially** means some capabilities of this property are supported. The usage method is the same on different platforms and the effect is the same as that of iOS or Android.

### gal

| Name | Description | Type | Input | Output | ohos Support |
|---|---|---|---|---|---|
| hasAccess | HarmonyOS's "user-confirmed save" path does not require a persistent gallery permission, so the write path is always available; native: returns `true` | method | {bool toAlbum = false} | Future<bool> | yes |
| requestAccess | Same as above; the actual authorization happens in the save dialog; native: returns `true` | method | {bool toAlbum = false} | Future<bool> | yes |
| putImage | Shows a system confirmation dialog and, after the user agrees, writes the sandbox file to the returned media URI; native: `photoAccessHelper.showAssetsCreationDialog` + `fs.copyFileSync` | method | String path, {String? album} | Future<void> | yes |
| putVideo | Shows a system confirmation dialog and, after the user agrees, writes the sandbox file to the returned media URI; native: `photoAccessHelper.showAssetsCreationDialog` + `fs.copyFileSync` | method | String path, {String? album} | Future<void> | yes |
| putImageBytes | Same as above; native: writes to the sandbox cache first, then goes through the confirmed save | method | Uint8List bytes, {String? album, String name = 'image'} | Future<void> | yes |
| open | Launches the system gallery; native: `startAbility({ bundleName: 'com.huawei.hmos.photos' })` | method | - | Future<void> | yes |

Key implementation constraints (pitfalls encountered):

## 4. Known Issues

- [ ] None

## 5. Others

### 5.1 Upstream Source

- Source repository: https://github.com/natsuk4ze/gal
- Version: `2.3.3`
- pub.dev page: https://pub.dev/packages/gal/versions/2.3.3
- License: MIT (Copyright (c) 2023 Midori Design Studio); the upstream license and Git history are retained.
- Before adaptation, a duplicate check was performed via the AtomGit API in the three organizations `oh-flutter`, `hxa-flutter`, and `CPF-Flutter`, and no OHOS implementation with the same name was found.

### 5.2 API and Native Mapping

```dart
// 检查并请求相册权限
final allowed = await Gal.hasAccess(toAlbum: true);
await Gal.requestAccess(toAlbum: true);

// 保存图片（路径需在应用沙箱内）
await Gal.putImage('${Directory.systemTemp.path}/photo.jpg');

// 打开系统图库
await Gal.open();
```


Key implementation constraints (pitfalls encountered):

1. The `srcFileUris` of `showAssetsCreationDialog` **must** be in the form `file://<bundleName>/data/storage/el2/base/haps/entry/cache/<file>`; using `file://<absolute path>` directly returns the system internal error `14000011`.
2. The source file must be located inside the app sandbox; external paths (such as `/data/local/tmp`) also fail.
3. When the user cancels the save, an empty URI list is returned, which this implementation maps to `GalException/ACCESS_DENIED`, consistent with the semantics of upstream cancelling on other platforms.

### 5.3 Real-Device Verification: 2026-10-16

- Device: Huawei Changxiang 90 Pro Max, HarmonyOS `7.0.0.105` (API 26), HDC `6UMBB26319007180`.
- Code under test: branch `feat/ohos_gal_2.3.3`, commit `aa0fcf8`; TAG `2.3.3-ohos.2`.
- Verification actions and results:

| Action | Result |
| --- | --- |
| Tap "Check Gallery Permission" | `hasAccess` returns `true` |
| Tap "Request Gallery Permission" | `requestAccess` returns `true` |
| Tap "Save Image to Gallery" | The system shows a save confirmation dialog; after allowing, a media URI is returned and the image is really written to the gallery |
| Cancel the save | Returns `GalException/ACCESS_DENIED`; success is not faked |

The conclusion covers only the above device and system version and does not imply compatibility with all models. The example project's signing must be configured locally in DevEco Studio; the repository does not include signing credentials.

## 6. License

This project is licensed under [BSD 3-Clause License](https://github.com/natsuk4ze/gal/blob/main/LICENSE).
