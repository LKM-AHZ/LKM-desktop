# webf

本项目基于 [webf](https://pub.dev/packages/webf) 开发，为 OpenHarmony Flutter 场景提供 webf 页面加载和获取应用内缓存的沙箱路径的功能。

## 1. 安装与使用

### 1.1 安装方式

进入工程目录并在 `pubspec.yaml` 中添加依赖：

<!-- tabs:start -->

#### pubspec.yaml

```yaml
dependencies:
  webf:
    git:
      url: https://gitcode.com/CPF-Flutter/fluttertpc_webf.git
      ref: TAG # 根据下方表格选择不同框架适配的TAG版本
```

执行命令：

```bash
flutter pub get
```

<!-- tabs:end -->
### 1.2 TAG 版本对应表

| Flutter 框架版本 | TAG 名称 | 分支名 |
| --- | --- | --- |
| 3.27 | 0.16.3_1-ohos-1.0.0 | br_3.27 |
| 3.35 | 0.16.3_1-ohos-1.0.0 | br_3.27 |
| 3.41 | 0.24.27-ohos-1.0.0  | br_3.41 |
| 3.44 | 0.24.27-ohos-1.0.0  | br_3.41 |

### 1.3 使用案例

加载 webf 页面（由 webf 引擎渲染 HTML/CSS/JS）：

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
            // 从远程 URL 加载，或从 Flutter 资源加载：'assets:///assets/bundle.html'
            bundle: WebFBundle.fromUrl('https://openwebf.com'),
          ),
        ),
      ),
    );
  }
}
```

获取应用内缓存的沙箱路径（最简单的调用方式）：

```dart
import 'package:webf/webf.dart';

Future<void> main() async {
  final tmpPath = await getWebFTemporaryPath();
  // 在该目录内读写临时缓存文件
}
```

> 提示：该目录用于临时缓存，可能会被系统清理；如需长期持久化数据，请使用应用文档目录或数据库存储。

### 1.4 OHOS 开发环境配置

> 说明：从源码（全新 clone）编译 webf C++ 核心前，需先生成绑定代码（`src/code_gen` 不入库）：
>
> ```bash
> cd src/scripts/code_generator
> npm install && npm run build
> node bin/code_generator.js -s ../../core -d ../../code_gen
> ```
>
> （支持 Windows，`bin/` 目录内置预编译 `gperf.exe`。）

### 1.5 版本升级迁移说明

- **在不同 Flutter 框架版本间迁移（如 3.27 → 3.41）**：将 `pubspec.yaml` 中的依赖 `ref` 切换为与当前 Flutter 版本对应的 TAG（见 [1.2](#12-tag-版本对应表) 表格），然后执行 `flutter pub get`，再执行 `flutter clean && flutter build` 重新编译。
- **从 `0.16.3_1-ohos-1.0.0` 升级到 `0.24.27-ohos-1.0.0`**：上游 webf 代码基线由 0.16.3+1 升级至 0.24.27，升级前请阅读 [CHANGELOG.OpenHarmony.md](CHANGELOG.OpenHarmony.md) 了解完整变更清单（DOM/CSS/渲染引擎、`hive_ce`、`web_socket_channel` 等依赖变化），并对照检查应用内相关 API 的使用情况。
- 鸿蒙化专用 Dart 接口 `getWebFTemporaryPath()` 在上述版本间签名保持不变（`Future<String>`），已有调用无需修改代码。

## 2. 约束与限制

### 2.1 兼容性

在以下版本中已测试通过：

1. Flutter: 3.27.5-ohos-0.0.1; SDK: 5.0.5(17); IDE: DevEco Studio: 6.1.1.268; ROM: 6.0.0.130 SP25;
2. Flutter: 3.35.7-ohos-0.0.1; SDK: 5.0.5(17); IDE: DevEco Studio: 6.1.1.268; ROM: 6.0.0.130 SP25;
3. Flutter: 3.41.10-ohos-1.0.0; SDK: 5.0.5(17); IDE: DevEco Studio: 6.1.1.268; ROM: 6.0.0.130 SP25;
4. Flutter: 3.44.9+ohos-0.0.1-canary1; SDK: 5.0.5(17); IDE: DevEco Studio: 6.1.1.290; ROM: 6.0.0.130 SP25;

### 2.2 OpenHarmony 平台限制说明

- 接口返回的是应用沙箱中的临时缓存路径，无需额外权限即可使用。

## 3. API

> [!TIP] “ohos Support” 列：yes 表示支持；no 表示不支持；partially 表示部分支持。

| Name | Description | Type | Input | Output | ohos Support |
| --- | --- | --- | --- | --- | --- |
| getWebFTemporaryPath | 获取应用内缓存的沙箱路径 | function | `void` | `Future<String>` | yes |

## 4. 遗留问题

无

## 5. 开源协议

本项目基于 [Apache License 2.0](LICENSE) 开源。
