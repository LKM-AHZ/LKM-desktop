# 官方小程序（桌面 / Web）

客户端通过 `assets/webf/manifest.json` 显示内置小程序列表，所有应用共用路由和宿主接口，通过平台容器分别在桌面和 Web 中运行。当前内置便签和番茄钟；账户页和学习看板的小程序入口均打开此列表。

## 分层架构

- **业务层**：各应用的 React/Vue/TypeScript、清单与业务数据，不依赖 Flutter 或 WebF。
- **SDK / 协议层**：`sdk.ts` 提供统一接口，`transport.ts` 在桌面使用 WebF methodChannel，在浏览器使用带请求 ID 的 postMessage。
- **宿主服务层**：`MiniAppBridge` 实现认证、请求白名单、JSON 存储；不依赖平台渲染器。
- **平台容器层**：`host/mini_app_host.dart` 条件导出原生 WebF 容器或 Web iframe 容器，共用同一份 HTML。`MiniAppBrowser` 单独负责浏览器 DOM 与消息通信，Flutter 组件只负责资源加载和视图挂载。Web 编译不导入 WebF 原生库。

Web 容器使用 `sandbox="allow-scripts"` 的不透明源 iframe，校验消息来源窗口及协议，移除容器时解除消息监听；应用无法直接访问宿主 DOM、令牌或浏览器存储。宿主自己的 Drift Web 存储使用项目已有 IndexedDB / SQLite WASM 配置。数据按部署、账户和应用隔离，但桌面本机数据和浏览器本地数据是两份存储，只有应用自己实现的服务端同步才能跨端共享。

## 新增一个小程序

只需在本目录添加 `<app-id>/`，包含：

- `manifest.json`：名称、描述、图标、版本、宿主 API 版本和允许的服务端请求。
- `main.ts`、`main.tsx`、`main.js`、`main.jsx` 中恰好一个：前端入口，支持 React、Vue 3 和原生 JS/TS。
- 应用需要的源码、样式和测试。

构建自动发现所有包含清单的一级子目录，生成 `assets/webf/<app-id>.html` 和应用目录清单。生成物不进 git，`flutter run` / `flutter build` 前必须先构建（`dev.sh` 与 `buildtools/setup-dev.sh` 会自动执行）。无需修改 Dart、路由、`pubspec.yaml`、构建脚本或 CI 的应用列表。新增内置应用仍需重新构建、发布对应的桌面或 Web 客户端。

最小清单（`id` 必须等于目录名，格式为小写字母开头的字母、数字、短横线，最长 64 字符）：

```json
{
  "id": "my-tool",
  "apiVersion": 1,
  "version": "1.0.0",
  "icon": "🔧",
  "name": {"zh-CN": "我的工具", "en-US": "My tool"},
  "description": {"zh-CN": "工具说明", "en-US": "A useful tool"}
}
```

前端通过统一 SDK 使用宿主能力：

```ts
import { miniApp } from '../sdk';

const context = await miniApp.context(); // appId / version / apiVersion / userId / locale / dark
const notes = await miniApp.load<string[]>() ?? [];
notes.push('hello');
await miniApp.save(notes);
const id = await miniApp.newId();
```

API v1 提供 `context()`、`newId()`、`load<T>()`、`save(value)`、`request<T>(name, options)`。所有调用都是 Promise，失败时抛出 Error，其 message 为 `host`、`session`、`invalid`、`forbidden`、`storage`、`offline` 或 `sync`。保存失败时应用应保留输入并允许重试；只有保存成功才显示已保存。

`load`/`save` 是每个应用自己的 JSON 快照，最大 16 MiB。数据按服务器、账户、小程序 ID 隔离，存入 Drift，独立于聊天缓存。便签和番茄钟只保存在本机；番茄钟保存截止时间，重新打开后恢复倒计时，但不提供后台系统通知。

## React 小程序

已安装并锁定 React / ReactDOM 19.3.1 和对应类型。构建使用 Vite 自带的 JSX/TSX 转译与 React 自动 JSX runtime；`check` 同时检查 `.ts`、`.tsx` 与 `.vue`，不需要按框架拆分宿主、SDK 或应用清单。

新建 `<app-id>/manifest.json` 后，可以直接使用以下 `main.tsx`：

```tsx
import { createRoot } from 'react-dom/client';
import { useEffect, useState } from 'react';
import { miniApp } from '../sdk';

function App() {
  const [locale, setLocale] = useState('');
  useEffect(() => {
    void miniApp.context().then(context => setLocale(context.locale));
  }, []);
  return <p>当前语言：{locale}</p>;
}

createRoot(document.getElementById('app')!).render(<App />);
```

JSX 自动导入 `react/jsx-runtime`，无需添加 `import React`。React 的状态、effect、事件处理及宿主调用可参考 `notes/App.tsx`。便签采用 React 实现，沿用原来的 JSON 存储格式；番茄钟仍采用 Vue，两者由同一构建命令打包。生产单文件构建不使用 Fast Refresh，也不包含 SSR / React Server Components。

## 服务端请求

清单可声明命名接口，例如：

```json
"requests": {
  "items.list": {"method": "GET", "path": "/demo/items"}
}
```

```ts
const result = await miniApp.request('items.list', {
  query: { since: '2026-11-13T00:00:00Z' },
});
```

允许 GET/POST/PUT/PATCH/DELETE；POST 等可传 `body`。请求只能使用清单中的固定相对 API 路径，前端不能覆写 URL、方法、请求头或提供令牌。Flutter 使用当前 `ApiSession` 自动带认证、刷新令牌并解析服务端信封。清单授权的是客户端可调用接口；服务端仍须自行鉴权。新业务接口需要后端实现，但不需要为每个应用新增 Flutter 桥接代码。

这套机制用于随客户端发布的官方应用，不是第三方代码沙箱。新增宿主原生能力时仍需要升级宿主 API 和客户端。

## 构建与验证

需要 Node.js 24+ 和 pnpm 12.6.0。在桌面仓库根目录执行：

```sh
pnpm --dir webf install --frozen-lockfile --ignore-scripts
pnpm --dir webf check
pnpm --dir webf test
pnpm --dir webf build
flutter test --no-pub test/mini_apps/mini_app_manifest_test.dart test/mini_apps/mini_app_bridge_test.dart test/mini_apps/mini_apps_screen_test.dart
```

每个小程序构建为单文件 IIFE，CSS 一并内联，不允许额外模块导入或未内联的资源文件。生成的 HTML 与目录清单不提交；`flutter run` / `flutter build` 前先执行 `pnpm --dir webf build`（CI 发布构建同样先构建）。

真实引擎回归需要对应平台 WebF 动态库：设置 `WEBF_LIBRARY_PATH` 为库目录，Linux 同时把该目录加入 `LD_LIBRARY_PATH`，再运行：

```sh
flutter test --no-pub test/mini_apps/mini_app_webf_runtime_test.dart
```

未配置动态库时会跳过这两项。设置 `MINI_APP_SCREENSHOT_DIR` 可从真实引擎回归导出便签和番茄钟截图，`MINI_APPS_SCREENSHOT` 可从列表界面测试导出截图。

浏览器回归（需要 Chrome/Chromium，可通过 `CHROME_EXECUTABLE` 指定）：

```sh
node webf/test-browser.mjs
flutter build web --no-pub --no-wasm-dry-run --no-tree-shake-icons --no-web-resources-cdn
```

Flutter 浏览器测试服务器不提供应用 assets，`test-browser.mjs` 会在随机本地端口提供已构建的原始 HTML 和清单，避免把大体积 React 产物嵌入编译参数，无需维护另一份测试页面。可用 `FLUTTER_BIN` 指定 Flutter 可执行文件。

浏览器回归在真实隔离 iframe 内运行同一份 React 便签产物，通过 SDK 和宿主桥接完成保存，并验证外部窗口不能伪造小程序请求。Web 部署需继续包含 `web/DRIFT_WEB_ASSETS.md` 说明的 SQLite WASM / worker 资源。

当前原生 WebF 宿主管理器最多保留两个实例、同时挂载一个。存储采用整份快照写入，单应用多窗口并发和大型数据集需要后续扩展。

界面截图：[小程序列表](../docs/screenshots/mini-apps/catalog.png)、[便签（React / Web）](../docs/screenshots/mini-apps/notes-react-web.png)、[番茄钟](../docs/screenshots/mini-apps/pomodoro.png)。

## 桌面小程序独立更新

Windows、Linux、macOS 宿主可以从固定 HTTPS 目录获取已签名的小程序。未配置地址或公钥的宿主只使用内置资源。浏览器、Android、iOS 仍走原有加载流程。
### 首次配置

在受信任的发布环境准备独立的 RSA 签名密钥，私钥保存在仓库和公开目录之外。下例在新目录生成密钥。已有发布密钥时请复用它，换钥需要重新发布宿主。

```bash
mkdir -m 700 "$HOME/lkm-webf-signing"
openssl genrsa -out "$HOME/lkm-webf-signing/release.pem" 3072
openssl rsa -in "$HOME/lkm-webf-signing/release.pem" -noout -modulus
```

在桌面仓库的 GitHub Actions Variables 中设置两项。Windows 和 Linux 发布工作流已读取它们。

- `WEBF_UPDATE_URL` 是静态资源目录，例如 `https://updates.example.org/webf/`，末尾保留斜线，无查询参数，不允许重定向。
- `WEBF_UPDATE_RSA_N` 是上面命令输出中 `Modulus=` 后的十六进制公钥模数。支持 2048、3072 或 4096 位 RSA，指数为 65537。不要把私钥放进 Flutter 或公开目录。

手动构建时在原有 `flutter build` 命令上追加两个参数，例如从桌面仓库根目录执行以下命令。先按常规流程构建内置资源。

```bash
pnpm --dir webf build
flutter build linux --no-tree-shake-icons \
  --dart-define=WEBF_UPDATE_URL="$WEBF_UPDATE_URL" \
  --dart-define=WEBF_UPDATE_RSA_N="$WEBF_UPDATE_RSA_N"
```

### 单独发布

1. 修改目标小程序的 `manifest.json`，将 `version` 提高到大于内置版本及已发布版本的三段数字版本，例如从 `1.0.0` 升至 `1.0.1`。同一版本不可重复使用。
2. 在桌面仓库根目录使用 Node 24、Python 3.10+ 和 OpenSSL。首次安装 WebF 依赖。只有自带 Vite 工程的小程序需要额外安装该工程的依赖。
3. 运行打包命令。`--min-host` 填入支持该版本的最低 Flutter 应用版本号，不含构建号。脚本只构建目标小程序，不改写内置目录，也不调用 Flutter。

```bash
pnpm --dir webf install --frozen-lockfile
pnpm --dir webf/bot-panel install --frozen-lockfile
python3 webf/package_update.py bot-panel --min-host 0.1.2 \
  --key "$HOME/lkm-webf-signing/release.pem" \
  --output "$HOME/webf-public"
```

4. 先上传 `<sha256>.zip`，再上传 `bot-panel.json` 到同一 HTTPS 目录。ZIP 可以长期缓存，JSON 建议设置 `Cache-Control: no-cache`。保留旧 ZIP 供仍在下载的客户端使用。发布其他小程序时替换命令中的 ID。

宿主每次打开小程序都从本地选择可用版本，后台检查该 ID 的清单。首次下载完成后下次打开生效，运行中的页面不会混用新版懒加载资源。客户端下载前检查签名、ID、入口、Bridge API 和最低宿主版本。下载后及每次启动时校验 SHA-256。资源包上限 32 MiB，解压后总计 96 MiB，最多 4096 个文件。小程序只能使用宿主内置清单授予的权限和接口。新增小程序、改入口、扩权或更新原生 Bridge 需要发布宿主。

下载或验证失败时保留本地版本。WebF 启动报错或 30 秒内没有完成加载时，本次回退内置版本，标记失败版本，下次优先选用保留的上一版。启动完成后的业务异常不会触发回滚。远端撤回故障版本时，请用更高版本号重新发布上一版代码。可通过 SDK 的 `miniApp.context()` 查看实际运行的版本。
