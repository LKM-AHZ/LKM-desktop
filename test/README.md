# 应用测试

测试按 `lib/` 中的现有功能模块归属组织，目录说明见[项目目录约定](../docs/development/PROJECT_STRUCTURE.md)。

在 `LKM-desktop/` 根目录执行：

```bash
flutter analyze
flutter test
# 只检查一个功能
flutter test test/chat
flutter test test/dashboard test/settings
# 鸿蒙 Flutter 接口与 ArkTS 后端
flutter test test/platform/ohos
for script in test/platform/ohos/arkts/verify-ohos-*.mjs; do
  node "$script" || exit 1
done
```

浏览器测试仍使用原有入口 `node webf/test-browser.mjs`。
原生 WebF、平台服务和数据库测试保留各自的环境要求与跳过条件。
黄金图在对应功能的 `goldens/` 中；只在有意修改界面后更新。
