# webf

This project is based on [webf](https://pub.dev/packages/webf) and provides webf page loading and the ability to get the app’s sandbox cache path for OHOS Flutter.

## 1. Installation and Usage

### 1.1 Installation

Go to your Flutter project directory and add the dependency in `pubspec.yaml`:

<!-- tabs:start -->

#### pubspec.yaml

```yaml
dependencies:
  webf:
    git:
      url: https://gitcode.com/CPF-Flutter/fluttertpc_webf.git
      ref: TAG # Select a TAG from the TAG version mapping table below
```

Run:

```bash
flutter pub get
```

<!-- tabs:end -->
### 1.2 TAG Version Mapping

| Flutter framework version | TAG name | Branch |
| --- | --- | --- |
| 3.27 | 0.16.3_1-ohos-1.0.0 | br_3.27 |
| 3.35 | 0.16.3_1-ohos-1.0.0  | br_3.27|
| 3.41 | 0.24.27-ohos-1.0.0  | br_3.41 |
| 3.44 | 0.24.27-ohos-1.0.0  | br_3.41 |

### 1.3 Usage example

Loading a webf page (HTML/CSS/JS rendered by the webf engine):

```dart
import 'package:flutter/material.dart';
import 'package:webf/webf.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: WebF(
          controller: WebFController(
            // Load from a remote URL, or from Flutter assets with 'assets:///assets/bundle.html'
            bundle: WebFBundle.fromUrl('https://openwebf.com'),
          ),
        ),
      ),
    );
  }
}
```

Getting the app sandbox temporary cache path:

```dart
import 'package:webf/webf.dart';

Future<void> main() async {
  final tmpPath = await getWebFTemporaryPath();
  // Read/write temporary cache files in this directory
}
```

> Tip: This directory is used for temporary cache and may be cleaned by the system. For persistent data, use the app documents directory or a database.

### 1.4 OHOS Development Environment 

> Note: when building the webf C++ core from source (a fresh clone), generate the binding code first — `src/code_gen` is not checked in:
>
> ```bash
> cd src/scripts/code_generator
> npm install && npm run build
> node bin/code_generator.js -s ../../core -d ../../code_gen
> ```
>
> (Windows is supported; a prebuilt `gperf.exe` ships in `bin/`.)

### 1.5 Version Migration Guide

- **Migrating between Flutter framework versions (e.g. 3.27 → 3.41):** switch the dependency `ref` in `pubspec.yaml` to the TAG that matches your Flutter version (see the table in [1.2](#12-tag-version-mapping)), then run `flutter pub get` followed by `flutter clean && flutter build`.
- **Upgrading from `0.16.3_1-ohos-1.0.0` to `0.24.27-ohos-1.0.0`:** the upstream webf code base is upgraded from 0.16.3+1 to 0.24.27. Read [CHANGELOG.OpenHarmony.md](CHANGELOG.OpenHarmony.md) for the full change list (DOM/CSS/rendering engine, dependency changes such as `hive_ce` and `web_socket_channel`) and check your app against the APIs mentioned there before upgrading.
- The OHOS-specific Dart API `getWebFTemporaryPath()` keeps the same signature (`Future<String>`) across these versions, so existing calls require no code change.

## 2. Constraints

### 2.1 Compatibility

Verified with:

1. Flutter: 3.27.5-ohos-0.0.1; SDK: 5.0.5(17); IDE: DevEco Studio: 6.1.1.268; ROM: 6.0.0.130 SP25;
2. Flutter: 3.35.7-ohos-0.0.1; SDK: 5.0.5(17); IDE: DevEco Studio: 6.1.1.268; ROM: 6.0.0.130 SP25;
3. Flutter: 3.41.10-ohos-1.0.0; SDK: 5.0.5(17); IDE: DevEco Studio: 6.1.1.268; ROM: 6.0.0.130 SP25;
4. Flutter: 3.44.9+ohos-0.0.1-canary1; SDK: 5.0.5(17); IDE: DevEco Studio: 6.1.1.290; ROM: 6.0.0.130 SP25;

### 2.2 OpenHarmony Notes

- The API returns the app sandbox temporary cache path and requires no extra permissions.

## 3. API

> [!TIP] In the "ohos Support" column: "yes" means supported; "no" means not supported; "partially" means partially supported.

| Name | Description | Type | Input | Output | ohos Support |
| --- | --- | --- | --- | --- | --- |
| getWebFTemporaryPath | Get the app sandbox temporary cache path | function | `void` | `Future<String>` | yes |

## 4. Known Issues

None.

## 5. License

Licensed under the [Apache License 2.0](LICENSE).
