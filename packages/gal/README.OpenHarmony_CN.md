<p align="center">
  <h1 align="center"> <code>gal</code> </h1>
</p>

本项目基于 [gal](https://pub.dev/packages/gal) 2.3.3 开发。

## 简介

本适配保持 `gal` 2.3.3 的公开 Dart API 不变，增加 OpenHarmony 原生实现。

## 1. 安装与使用

### 1.1 安装方式

进入到工程目录并在 pubspec.yaml 中添加以下依赖：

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

执行命令

```bash
flutter pub get
```

### TAG 版本对应表

| Flutter 框架版本 | TAG 名称 | 分支名 |
|---|---|---|
| 3.47 | 2.3.3-ohos.2 | feat/ohos_gal_2.3.3 |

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

### gal

| Name | Description | Type | Input | Output | ohos Support |
|---|---|---|---|---|---|
| hasAccess | 鸿蒙的"用户确认式保存"链路不需要常驻相册权限，写入链路始终可用；原生实现：返回 `true` | method | {bool toAlbum = false} | Future<bool> | yes |
| requestAccess | 同上；真正的授权发生在保存对话框；原生实现：返回 `true` | method | {bool toAlbum = false} | Future<bool> | yes |
| putImage | 弹系统确认框，用户同意后把沙箱文件写入返回的媒体 URI；原生实现：`photoAccessHelper.showAssetsCreationDialog` + `fs.copyFileSync` | method | String path, {String? album} | Future<void> | yes |
| putVideo | 弹系统确认框，用户同意后把沙箱文件写入返回的媒体 URI；原生实现：`photoAccessHelper.showAssetsCreationDialog` + `fs.copyFileSync` | method | String path, {String? album} | Future<void> | yes |
| putImageBytes | 同上；原生实现：先写沙箱缓存，再走确认式保存 | method | Uint8List bytes, {String? album, String name = 'image'} | Future<void> | yes |
| open | 拉起系统图库；原生实现：`startAbility({ bundleName: 'com.huawei.hmos.photos' })` | method | - | Future<void> | yes |

## 4. 遗留问题

- [ ] 无

## 5. 其他

### 5.1 上游来源

- 源码仓库：https://github.com/natsuk4ze/gal
- 版本：`2.3.3`
- pub.dev 页面：https://pub.dev/packages/gal/versions/2.3.3
- 许可证：MIT（Copyright (c) 2023 Midori Design Studio），保留上游许可证与 Git 历史。
- 适配前已在 `oh-flutter`、`hxa-flutter`、`CPF-Flutter` 三个组织用 AtomGit API 排重，未发现同名 OHOS 实现。

### 5.2 API 与原生映射

```dart
// 检查并请求相册权限
final allowed = await Gal.hasAccess(toAlbum: true);
await Gal.requestAccess(toAlbum: true);

// 保存图片（路径需在应用沙箱内）
await Gal.putImage('${Directory.systemTemp.path}/photo.jpg');

// 打开系统图库
await Gal.open();
```


关键实现约束（踩过的坑）：

1. `showAssetsCreationDialog` 的 `srcFileUris` **必须**是 `file://<bundleName>/data/storage/el2/base/haps/entry/cache/<file>` 形式；直接用 `file://<绝对路径>` 会返回系统内部错误 `14000011`。
2. 源文件必须位于应用沙箱内，外部路径（如 `/data/local/tmp`）同样会失败。
3. 用户取消保存时返回空 URI 列表，本实现映射为 `GalException/ACCESS_DENIED`，与上游在其他平台取消时的语义一致。

### 5.3 真机验证：2026-10-16

- 设备：华为畅享 90 Pro Max，HarmonyOS `7.0.0.105`（API 26），HDC `6UMBB26319007180`。
- 受测代码：分支 `feat/ohos_gal_2.3.3`，提交 `aa0fcf8`；TAG `2.3.3-ohos.2`。
- 验证动作与结果：

| 操作 | 结果 |
| --- | --- |
| 点击"检查相册权限" | `hasAccess` 返回 `true` |
| 点击"请求相册权限" | `requestAccess` 返回 `true` |
| 点击"保存图片到相册" | 系统弹出保存确认框；允许后返回媒体 URI，图片真实写入图库 |
| 取消保存 | 返回 `GalException/ACCESS_DENIED`，不伪造成功 |

结论仅覆盖上述设备与系统版本，不代表全部机型兼容。示例工程的签名须在本地 DevEco Studio 配置，仓库不包含签名凭据。

## 6. 开源协议

本项目基于 [BSD 3-Clause License](https://github.com/natsuk4ze/gal/blob/main/LICENSE)，请自由地享受和参与开源。
