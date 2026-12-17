# LKM 加载页

启动流程在 `lib/shared/widgets/app_startup_splash.dart`，界面在
`lib/shared/widgets/startup_splash_view.dart`。页面跟随应用主题，支持窄屏、
大字体、深色模式和系统的减少动态效果设置。默认图形由 Canvas 绘制，
不需要网络或额外的图片资源。上游旧加载页的内置插画已删除并移出资源清单。

## 独立预览

在 `LKM-desktop/` 下执行：

```bash
flutter run --debug -d linux -t lib/debug/startup_splash_preview.dart
```

Windows 将 `linux` 换成 `windows`。预览停留在加载页，使用内存中的设置，
不启动账户、网络或通知初始化，也不需要断点。
桌面预览与正式应用一样使用 `runMultiApp`，由它在首帧后显示原生窗口。
本项目的桌面 runner 默认隐藏主窗口，独立入口不能直接使用 `runApp`。
修改预览入口或窗口初始化后，在 `flutter run` 终端按大写 `R` 热重启；
小写 `r` 热重载不会重新执行 `main()`。

通过 Dart define 切换状态：

```bash
# 深色模式下的断网状态；点击“重试”会切回预览中的加载状态
flutter run --debug -d linux -t lib/debug/startup_splash_preview.dart \
  --dart-define=STARTUP_PREVIEW_STATE=offline \
  --dart-define=STARTUP_PREVIEW_DARK=true
```

`STARTUP_PREVIEW_STATE` 支持 `ready`（完成）、`offline`（断网）和
`skipped`（启动未完成，可继续），省略时展示加载中状态。

## 正常启动

正常应用入口仍使用实际的启动阶段进度，完成后进入应用。断网和失败提示
支持换行，操作按钮分别用于重试、继续或跳过可选阶段。
`/stargate/landing` 已缓存且符合当前屏幕方向的云端启动图，仍会显示在
插画区域；未配置或文件解码失败时显示默认轨道图形。

## 定向检查

```bash
flutter test --no-pub test/shared/widgets/startup_splash_layout_test.dart
dart analyze lib/shared/widgets/app_startup_splash.dart \
  lib/shared/widgets/startup_splash_view.dart \
  lib/shared/widgets/app_startup_progress.dart \
  lib/debug/startup_splash_preview.dart \
  test/shared/widgets/startup_splash_layout_test.dart
```
