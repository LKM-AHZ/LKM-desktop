# LKM 首页

![首页预览](../images/home-dashboard.png)

首页入口为 `lib/dashboard/screens/dash.dart`，紧凑功能导航位于
`home_navigation.dart`，社区数据及卡片位于 `community_cards.dart`。

首页移除宣传横幅，直接提供问答、专栏、项目、竞赛四个入口，并展示社区内容。
页面使用应用主题，按实际内容区域宽度切换单列、双列和三列。
原有移动端、桌面端卡片顺序和时钟设置继续生效，右上角的调节按钮打开自定义面板。
社区数据仍来自现有 provider，各区块单独加载、重试；访客可浏览公共内容。
天气、聊天和通知卡片默认加入首页，上一版默认布局会自动补齐这三项，
也可在自定义面板调整顺序或隐藏。
访客的聊天和通知卡片显示登录入口，不启动私人数据请求。
首页已移除运势、今日神谕等旧组件；历史运势配置会被过滤，全旧配置回退到新首页默认布局。
签到页面本身不受影响。

## 独立预览

在 `LKM-desktop/` 目录下运行：

```bash
flutter run --debug -d linux -t lib/debug/home_preview.dart
```

Windows 将 `linux` 换成 `windows`。若当前正在运行加载页预览，先按 `q`
退出，再运行上面的首页入口；热重启不会更换入口文件。

此入口使用 `home_preview_data.dart` 中的本地示例和内存设置，不需要启动后端。
桌面窗口通过 `runMultiApp` 在首帧后显示。拖动窗口即可查看不同宽度。
添加 `--dart-define=HOME_PREVIEW_CLOCK=true` 可显示时钟。
快捷入口和内容链接进入用于检查导航目标的预览页；正式应用仍打开真实功能页面。
登录按钮使用正式登录面板，需要后端才能完成登录。

```bash
# 深色主题，问答区显示加载失败；其他区块继续展示
flutter run --debug -d linux -t lib/debug/home_preview.dart \
  --dart-define=HOME_PREVIEW_DARK=true \
  --dart-define=HOME_PREVIEW_STATE=offline
```

## 定向检查

```bash
flutter test --no-pub test/dashboard/dashboard_home_test.dart \
  test/dashboard/dashboard_content_test.dart \
  test/dashboard/dashboard_unauthorized_test.dart
```

`dashboard_home_test.dart` 覆盖小窗口、横屏、深色大字体、快捷导航、保存的卡片顺序
和区块失败隔离。设置 `HOME_SCREENSHOT_DIR` 可将布局检查截图输出至已有目录。
