# 构建和发布脚本

除特别说明外，以下命令均在 `LKM-desktop/` 根目录执行。

| 目录或入口 | 用途与示例 |
| --- | --- |
| `setup-dev.sh` | 开发环境检查和依赖安装：`./buildtools/setup-dev.sh` |
| `windows/build-windows.ps1` | Windows 构建；工程在中文路径时自动复制到纯 ASCII 目录后执行 `flutter build windows` |
| `env-ohos.sh` | 当前终端加载鸿蒙 SDK 环境：`source buildtools/env-ohos.sh` |
| `flutter-with-sentry.sh` | 转发 Flutter 命令的兼容入口 |
| `android/` | Gradle 配置补丁：`bash buildtools/android/patch-android-gradle-cfg.sh` |
| `linux/` | AppImage：`bash buildtools/linux/build-appimage.sh`；配置、图标和打包工具放在一起 |
| `linux/flatpak/` | Flatpak：`bash buildtools/linux/flatpak/build-flatpak.sh --build` |
| `ohos/` | SDK 补丁、原生库准备、HAP 构建与产物校验 |
| `release/` | Android/macOS/Web 发布脚本及分发上传检查；执行会产生发布或上传操作 |
| `native/sqlite3/` | `pubspec.yaml` 引用的 SQLite 原生源码 |
| `../tool/` | 开发工具：`dart run tool/pub_upgrade_all.dart --list`、`bash tool/convert-webp.sh assets/images` |

鸿蒙构建：

```bash
source buildtools/env-ohos.sh
./buildtools/ohos/build-ohos.sh --debug
python3 buildtools/ohos/verify-ohos-hap.py
```

详见[鸿蒙开发指南](../docs/platforms/ohos/HARMONYOS_DEVELOPMENT.md)。
直接验证 ArkTS 插件逻辑的脚本归属于测试，移至 `test/platform/ohos/arkts/`：

```bash
for script in test/platform/ohos/arkts/verify-ohos-*.mjs; do
  node "$script" || exit 1
done
```

它们使用 `webf/node_modules/` 中的 TypeScript；首次运行先安装 WebF 依赖。
Windows 安装器定义仍为根目录的 `setup.iss`，CI 从仓库根目录调用 Inno Setup。
