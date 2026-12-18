<p align="center">
  <h1 align="center"> <code>file_saver</code> </h1>
</p>

本项目基于 [file_saver](https://pub.dev/packages/file_saver) 0.7.0 开发。

## 简介

本适配保持 `file_saver` 0.7.0 的公开 Dart API 不变，增加 OpenHarmony 原生实现。

## 1. 安装与使用

### 1.1 安装方式

进入到工程目录并在 pubspec.yaml 中添加以下依赖：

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

执行命令

```bash
flutter pub get
```

### TAG 版本对应表

| Flutter 框架版本 | TAG 名称 | 分支名 |
|---|---|---|
| 3.47 | 0.7.0-ohos.2 | feat/ohos_file_saver_0.7.0 |

<!-- tabs:end -->

### 1.2 使用案例

使用案例详见 [example](example/lib/main.dart)。

## 2. 约束与限制

### 2.1 兼容性

在以下版本中已测试通过

1. Flutter: 3.47.4-ohos-1.0.4, DevEco Studio: 26.0.0, SDK: 26.0.0(26), ROM: 7.0.0.105;

- 支持 OpenHarmony 的 Flutter SDK，验证使用 Flutter OH `3.47.4-ohos-1.0.4`（Dart `3.13.3`）。
- DevEco Studio 26.0.0 及其 HarmonyOS SDK（API 26）。
- 验证原生行为需要 HarmonyOS 真机或模拟器（本适配用华为畅享 90 Pro Max，HarmonyOS `7.0.0.105`，API 26）。

### 2.2 权限要求

无。

> 示例工程的 `module.json5` 还声明了 `ohos.permission.INTERNET`，该权限仅用于 Flutter 调试，不是本库的功能要求。

## 3. API

> [!TIP] "ohos Support"列为 yes 表示 ohos 平台支持该属性；no 则表示不支持；partially 表示部分支持。使用方法跨平台一致，效果对标 iOS 或 Android 的效果。

### file_saver

| Name | Description | Type | Input | Output | ohos Support |
|---|---|---|---|---|---|
| saveFile | 弹系统"选择路径"对话框，用户确认后把字节或源文件写入选定位置；原生实现：`picker.DocumentViewPicker.save()` | method | {required String name, Uint8List? bytes, Object? file, String? filePath, LinkDetails? link, String fileExtension = '', bool includeExtension = true, MimeType mimeType = MimeType.other, String? customMimeType, http.Client? httpClient,} | Future<String> | yes |
| saveAs | 弹系统"选择路径"对话框，用户确认后把字节或源文件写入选定位置；原生实现：`picker.DocumentViewPicker.save()` | method | {required String name, Uint8List? bytes, Object? file, String? filePath, LinkDetails? link, String fileExtension = '', bool includeExtension = true, required MimeType mimeType, String? customMimeType, String? initialDirectory, String? dialogTitle, http.Client? httpClient,} | Future<String?> | yes |
| saveToDownloads | 弹系统"选择路径"对话框，用户确认后把字节或源文件写入选定位置；原生实现：`picker.DocumentViewPicker.save()` | method | {required String name, Uint8List? bytes, Object? file, String? filePath, LinkDetails? link, String fileExtension = '', bool includeExtension = true, MimeType mimeType = MimeType.other, String? customMimeType, String? subfolder, http.Client? httpClient,} | Future<String?> | yes |
| saveToGallery | 图片/视频走相册确认式保存，其他类型落回文档保存；原生实现：`photoAccessHelper.showAssetsCreationDialog` + `copyFileSync` | method | {required String name, Uint8List? bytes, Object? file, String? filePath, LinkDetails? link, String fileExtension = '', bool includeExtension = true, required MimeType mimeType, String? customMimeType, String? album, http.Client? httpClient,} | Future<String?> | yes |
| downloadLink | 先下载到沙箱缓存，再让用户选保存位置；原生实现：`@ohos.net.http` 下载 + DocumentViewPicker 保存 | method | {required LinkDetails link, String? name,} | Future<String?> | yes |

## 4. 遗留问题

- [ ] 无

## 5. 其他

### 5.1 上游来源

- 源码仓库：https://github.com/incrediblezayed/file_saver
- 版本：`0.7.0`
- 许可证：MIT，保留上游许可证与 Git 历史。
- 适配前已在 `oh-flutter`、`hxa-flutter`、`CPF-Flutter` 三个组织用 AtomGit API 排重，未发现同名 OHOS 实现。

### 5.2 API 与原生映射

实现要点（这个库有两处必须改 Dart 层）：

1. **Dart 平台分发**：`platform_handler_all.dart` 里 `saveFile`/`saveAs`/`saveToDownloads`/`saveToGallery`/`downloadLink` 的平台判断都没有 `ohos` 分支，鸿蒙会走到 `getDirectory()` 返回 null 的分支并抛 "The path was found null or empty"。已在各分支补 `Platform.isOhos`（Flutter OH 在 `dart:io` 中提供该 getter）。
2. **Pigeon 自定义类型**：请求走 `BasicMessageChannel` + Pigeon codec，请求对象编码为类型字节 129，OHOS 的 `StandardMessageCodec` 不认（报 `Message corrupted, type=129`）。实现里写了基于 `DataView` 的最小 Pigeon 解码器，按 Flutter 标准编码规则逐个字段解析。
3. 扩展名已带点时（如 `.txt`）拼接文件名要避免出现双点。

### 5.3 真机验证：2026-10-16

- 设备：华为畅享 90 Pro Max，HarmonyOS `7.0.0.105`（API 26），HDC `6UMBB26319007180`。
- 受测代码：分支 `feat/ohos_file_saver_0.7.0`，提交 `95b5297`；TAG `0.7.0-ohos.2`。
- 验证动作与结果：

| 操作 | 结果 |
| --- | --- |
| 点击"保存文本文件" | 弹出系统"选择路径"对话框，默认文件名 `ohos_demo.txt`，默认位置 Documents |
| 点确认 | 返回 `file://docs/storage/Users/currentUser/Documents/ohos_demo.txt`；设备上 `ls -la` 确认文件真实存在（71 字节） |

结论仅覆盖上述设备与系统版本，不代表全部机型兼容。示例工程的签名须在本地 DevEco Studio 配置，仓库不包含签名凭据。

## 6. 开源协议

本项目基于 [BSD 3-Clause License](https://github.com/incrediblezayed/file_saver/blob/main/LICENSE)，请自由地享受和参与开源。
