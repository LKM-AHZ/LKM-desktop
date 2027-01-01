# 理科迷社区桌面端

## 目录

- [项目结构](#项目结构)
- [功能特性](#功能特性)
- [开始使用](#开始使用)
  - [普通用户](#普通用户)
  - [开发者](#开发者)
- [软件包](#软件包)
- [服务端](#服务端)
- [技术栈](#技术栈)
- [参与贡献](#参与贡献)

---

## 项目结构

| 目录 | 用途 |
| --- | --- |
| `lib/` | 按功能划分的 Flutter 源码；各模块内使用 `screens/`、`widgets/`、`pods/`、`models/`、`services/` 等目录 |
| `test/` | 对应功能的测试与黄金图；平台插件检查在 `test/platform/` |
| `packages/` | 随仓维护的路径依赖和平台插件分支 |
| `webf/` | 内置小程序源码及前端工具链 |
| `assets/` | 字体、图片、翻译等资源；`assets/webf/` 为生成物 |
| `buildtools/` | 按平台和发布用途分组的构建脚本 |
| `tool/` | 依赖升级、图片转换等开发工具 |
| `docs/` | 功能、平台、开发和迁移文档 |
| `android/`、`ios/`、`linux/`、`macos/`、`ohos/`、`web/`、`windows/` | Flutter 平台工程 |

详细归属和新增文件规则见[目录约定](docs/development/PROJECT_STRUCTURE.md)，
构建命令见[脚本索引](buildtools/README.md)，专题文档见[文档索引](docs/README.md)。

## 功能特性

### 已上线功能

| 功能 | 状态 | 描述 |
|---------|--------|-------------|
| 时间线 | 已完成 | 按时间顺序展示动态 |
| 帖子、文章与博客 | 已完成 | 多种内容类型满足不同需求 |
| 帖子链 | 已完成 | 将相关帖子串联成线程 |
| 即时通讯 | 已完成 | 实时聊天，支持群组、语音消息、表情回应与已读回执 |
| 端到端加密 | 已完成 | 基于 MLS 的加密消息 |
| 领域 | 已完成 | 按共同兴趣组织的社区 |
| OAuth 集成 | 已完成 | 安全的第三方认证 |
| 通行密钥 | 已完成 | 使用 WebAuthn 通行密钥免密登录 |
| 签到 | 已完成 | 位置和状态分享 |
| 倒计时 | 已完成 | 追踪特殊日期和节日 |
| 活动日历 | 已完成 | 与社区一起规划和分享活动 |
| 天气 | 已完成 | 仪表盘上的天气预报 |
| 钱包 | 已完成 | 积分、兑换、订单与账单 |
| 贴纸 | 已完成 | 用自定义贴纸表达自我 |
| 富文本编辑器 | 已完成 | 基于 Markdown，支持扩展语法 |
| 社交功能 | 已完成 | 好友、黑名单与屏蔽管理 |
| 文件管理 | 已完成 | 上传和管理文件 |
| 工单 | 已完成 | 客服工单与问题追踪 |
| 主页面板 | 已完成 | 个人主页上的自定义小组件 |
| 工作区 | 已完成 | 共享协作空间 |
| 成就与进度 | 已完成 | 记录你在理科迷的一点一滴 |

---

## 开始使用

### 普通用户

1. **下载应用**
   - 还未开发完成，暂时不提供打包应用

2. 敬请期待

### 开发者

#### 前置要求

先运行引导脚本。它会检查 Flutter 工具链、执行 `flutter pub get`，并核对当前平台的构建依赖：

```bash
cd LKM-desktop
./buildtools/setup-dev.sh             # 只检查并拉取依赖
./buildtools/setup-dev.sh --install   # Linux：额外用 apt-get 安装缺失的系统包（非debian系需按照提示手动安装）
```

Windows/macOS 上 `--install` 不会改动系统，只打印需要手动执行的命令。脚本覆盖不到时按下面的清单手动安装：

- 桌面端基线是 Flutter 3.50.3（Dart 3.14.3）：Windows/macOS 开发、测试和 CI 使用标准 Flutter 3.50.3，请确保 `flutter` 在 PATH 中。Linux 的鸿蒙 HAP 构建使用固定在 [.flutter-version](.flutter-version) 的 [OH-Flutter SDK](https://atomgit.com/oh-flutter/flutter_flutter)，初始化与主机限制见[跨平台插件替换进度](docs/platforms/ohos/HARMONYOS_PLUGIN_REPLACEMENTS.md#sdk-切换状态)。
- 共享与 vendored Dart 代码不要直接引用 `TargetPlatform.ohos` 等 OH-Flutter 专属符号；平台判断通过 `platform_compat.dart` 的 `effectiveTargetPlatform` / `effectiveDefaultTargetPlatform` 归一化，保证标准 Flutter 可编译。鸿蒙专属测试位于 `test_ohos/`，跨平台测试仍在 `test/`。
- 鸿蒙 HAP 要求在 Linux 本机构建。已安装工具的终端可执行 `source buildtools/env-ohos.sh`；安装、三种模式的最小 HAP 验证及业务应用状态见 [Linux 本机构建记录](docs/platforms/ohos/HARMONYOS_LINUX_BUILD.md)。
- Windows 开发需要 Visual Studio 2022 Build Tools（勾选“使用 C++ 的桌面开发”及 Windows SDK）、Node.js 24 + pnpm 和 Rust 工具链（`winget install Rustlang.Rustup`）。工程路径含中文时，Flutter/CMake 可能读取 `app.dill` 失败，可用 `powershell -File buildtools/windows/build-windows.ps1` 自动复制到纯 ASCII 目录构建。
- 所有桌面平台都需要 Rust 工具链（[rustup](https://rustup.rs) + stable `cargo`/`rustc`）。`super_native_extensions` 通过 cargokit 在应用构建期编译 Rust；`openmls` 默认下载预编译库，只有鸿蒙或本地调试才自行编译。
- macOS 开发请保持 Rust `stable` 工具链为最新（`rustup update stable`）。当 `stable` 低于 1.98 时，从 Xcode 归档会报 `E0463: can't find crate for proc_macro_error_attr`——Xcode 的 `MACOSX_DEPLOYMENT_TARGET`（13.5）会使链接器生成旧版 rustc 无法读取的 chained-fixups proc-macro dylib。
- Linux 开发需要安装额外依赖（其中的 clang/cmake/ninja 是 Flutter Linux 桌面工具链的必需项）：

```bash
sudo apt-get update -y
sudo apt-get install -y \
  ninja-build cmake clang pkg-config \
  libgtk-3-dev libmpv-dev mpv \
  libayatana-appindicator3-dev libkeybinder-3.0-dev \
  libnotify-dev libsecret-1-dev libcurl4-openssl-dev \
  libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev \
  gstreamer1.0-plugins-base
```

不要用 `gstreamer-1.0` 或 `keybinder-3.0` 这两个虚拟包名：apt 会把它们解析到无关的 Qt5 包。

#### 运行应用

```bash
# 安装依赖并构建内置小程序资源（首次或依赖变更后）
./buildtools/setup-dev.sh --install

# 以调试模式运行
flutter run

# 构建发布版本
flutter build <platform>
```

`assets/webf/` 是生成物、不进 git；修改 `webf/` 下源码后先执行 `pnpm --dir webf build` 再重新运行。

更多构建选项请查看 [Flutter 官方文档](https://docs.flutter.dev)。

鸿蒙 NEXT 原生 HAP 的准备工作见 [OH-Flutter 插件兼容性审计](docs/platforms/ohos/HARMONYOS_PLUGIN_AUDIT.md)和[跨平台插件替换进度](docs/platforms/ohos/HARMONYOS_PLUGIN_REPLACEMENTS.md)。各平台使用同一份依赖配置；替换进度记录了固定源码提交、配套依赖和待验证项。

---


## 技术栈

| 层级 | 技术 |
|-------|------------|
| **前端** | Flutter - 跨平台 UI 框架 |
| **后端** | Python + PostgreSQL 数据库 |
| **协议** | WebSockets、REST API 和 GraphQL |

---

## 许可协议

本项目采用 GNU Affero 通用公共许可证 v3.0（AGPL-3.0）授权。
如果您重新分发本软件的修改版本，则必须遵守 AGPL-3.0 许可条款，包括：

- 包含原始许可协议的副本
- 保留现有的版权声明和署名
- 明确说明您所做的任何修改
- 向通过网络与服务交互的用户提供相应的源代码（包括提供 API）

本项目fork自[Solsynth/Solian](https://github.com/Solsynth/Solian)


参见：

- [LICENSE.txt](LICENSE.txt)
- [assets/LICENSE.md](assets/icons/LICENSE.md)（如适用）

## LKM 服务地址

项目没有预设正式域名。LKM 服务默认连接 `http://127.0.0.1:8000`，可在设置中修改，或构建时指定 `--dart-define=LKM_SERVER_URL=<服务地址>`。网页跳转、分享链接和账户二维码跟随当前服务的 origin，不自动生成域名别名。

保留的旧平台服务独立使用 `--dart-define=NETWORK_SERVER_URL=<服务地址>`，默认同为本机地址。Android HTTPS 应用链接的主机通过 Gradle property 或环境变量 `LKM_APP_LINK_HOST` 指定，默认 `localhost`；打包时应与 LKM 服务主机一致，更改主机后需重新打包。

```bash
# 第三方 mock 服务器（Prism 按 OpenAPI 生成 / WireMock 回放真实录制）
../tools/mock/mock.sh prism     # http://127.0.0.1:4010
../tools/mock/mock.sh record    # http://127.0.0.1:8080，反代真后端录制
../tools/mock/mock.sh replay    # 离线回放

flutter run -d linux \
  --dart-define=MOCK_EXTERNAL=true \
  --dart-define=MOCK_SERVER_URL=http://127.0.0.1:4010
```

`MOCK_EXTERNAL=true` 不安装 Dio 拦截器，请求直接打到 mock 服务器；模拟登录会话与本地 WebSocket 仍保留，所以无需认证和网关即可启动。Prism 以 `--errors` 启动：与契约不符的请求/响应直接回 4xx/5xx（典型是未声明请求体的写接口回 415），不静默兜底。Prism 对 `additionalProperties: true` 的裸端点默认只能回 `{}`；跑过一次 `record` 后，`prism` 会把 `recordings/` 里的真实响应转成示例（包括契约里没有的端点），裸端点和原本 404 的端点也会返回真实数据，并带上录制到的 `X-Total`。

录制时反过来：按正常方式启动（不带 `MOCK_EXTERNAL`），服务器地址填 `http://127.0.0.1:8080` 并登录真实账号，WireMock 会把经过的请求响应录进 `tools/mock/recordings/`；之后 `replay` 离线回放。录制内容含真实 token 与用户数据，该目录已 gitignore。