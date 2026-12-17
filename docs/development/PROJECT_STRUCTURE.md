# 项目目录约定

应用沿用按功能划分的结构。先确定功能归属，再在模块内部按职责放置文件。
不额外套一层 `features/`，也不为只有少量文件的模块强制补齐空目录。

## 应用源码

`lib/main.dart` 是正式入口，`lib/route.dart` 定义路由，
`lib/firebase_options.dart` 是 Firebase 配置。`lib/debug/` 保留可独立运行的预览入口。

| 目录 | 职责 |
| --- | --- |
| `accounts/`、`auth/` | 账户、签到、关系与认证 |
| `activity/` | 活动、Pulsar 数据与桌面 RPC |
| `admin/` | 管理后台页面和页签 |
| `chat/` | 聊天、通话、同步、传输与消息展示 |
| `community/`、`discovery/`、`posts/` | 社区关系、发现搜索与内容创作 |
| `creators/`、`developers/` | 创作者和开发者功能 |
| `dashboard/`、`settings/` | 首页仪表盘和设置；原 `misc/` 已按归属拆分 |
| `editor/`、`exam/`、`files/`、`hub/` | 编辑器、考试、文件库与问答等社区资源 |
| `mini_apps/` | 内置小程序页面、清单模型与宿主桥接；源码位于 `webf/` |
| `notifications/`、`sharing/`、`stickers/`、`surveys/`、`tasks/`、`tickets/` | 对应业务模块 |
| `core/` | 应用基础设施、API、配置、主题、生命周期、导航和平台服务 |
| `shared/` | 跨功能复用的组件、hooks 和服务 |
| `data/` | 数据库、缓存持久化与导出实现 |
| `e2ee/` | MLS 引擎、身份、队列与存储；聊天适配位于 `chat/e2ee/` |

功能内部按需要使用：

```text
lib/<feature>/
  screens/    页面、路由入口
  widgets/    组件、弹窗、页签、窗口内容
  pods/       Riverpod provider、notifier、状态编排
  models/     数据结构与生成模型
  services/   业务服务、外部能力适配
  data/       本地数据访问、固定数据
  utils/      纯函数和格式化工具
```

聊天的 `backend/`、`centrifugo/`、`transport/`、`sync/`、`send/`、
`realtime/` 保留各自边界；小程序的 `host/` 保留平台条件实现。
本次整理只调整文件归属，已有混合职责文件后续可在实际修改功能时逐步拆分。

`*.g.dart`、`*.freezed.dart` 与源文件同目录；`route.gr.dart` 与路由配置同级。
移动源码后同步更新导入和条件导入，通过 `dart run build_runner build` 重新生成，
不要手工修改生成内容。

## 测试

`test/<feature>/` 跟随功能模块命名，例如 `dashboard/`、`settings/`、
`mini_apps/` 和 `chat/`。基础设施测试位于 `test/core/`，
API 和主题分别放在 `api/`、`theme/`。跨功能组件位于 `test/shared/`，
随仓包的应用侧契约测试位于 `test/packages/`。

黄金图跟随使用它的测试放在 `goldens/`，迁移测试时一并检查相对路径。
Flutter 生成的 `failures/` 是诊断产物，不应新增到版本控制。

鸿蒙 Flutter 接口测试位于 `test/platform/ohos/`；
ArkTS 后端检查位于其 `arkts/` 子目录，使用 Node 和 WebF 的 TypeScript 依赖运行。
HAP 产物校验和原生资产探针仍属于 `buildtools/ohos/`。

## 脚本、平台工程与资源

- `buildtools/setup-dev.sh`、`buildtools/env-ohos.sh` 保持开发启动入口稳定。
- `buildtools/android/`、`linux/`、`ohos/` 保存对应平台的构建和补丁工具。
- `buildtools/release/` 保存部署及分发脚本，具体命令见[脚本索引](../../buildtools/README.md)。
- `buildtools/native/` 保存构建需要的原生源码，路径与 `pubspec.yaml` 对应。
- `tool/` 保存开发辅助工具。
- 各平台工程保持 Flutter 约定的根目录位置。`setup.iss` 保持在根目录，供 Windows CI 读取应用版本和打包资源。
- `packages/` 的依赖互相使用相对路径，保持在一起；维护规则见[软件包说明](../../packages/README.md)。
- `assets/` 是运行资源，`webf/` 是小程序源码；`assets/webf/` 是构建生成物。

文档从[索引](../README.md)进入，按 `features/`、`platforms/`、
`development/`、`migrations/` 分类。图片仍集中在 `docs/images/` 和 `docs/screenshots/`。
新增、移动文件时同时更新 README、CI、根仓启动脚本及相关文档中的路径引用。
