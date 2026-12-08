/**
 * 面板子路径 / 运行时 API 基址工具。
 *
 * 两种运行形态：
 *
 * 1. **独立部署**：面板挂在社区站同域 `/bot/` 子路径（网关 `proxy-rewrite` 剥前缀）。
 *    前缀来自构建期 `import.meta.env.BASE_URL`（由 `vite.config.ts` 的 `base` 决定）。
 *    此时所有绝对路径补 `/bot`，其余行为与上游一致。
 * 2. **webf 内嵌**：面板作为桌面/Web 客户端的小程序运行在 `assets://` 或沙箱 iframe，
 *    网页源与 bot 不同源。宿主通过 `panel` 桥接给出完整 API 基址（如
 *    `https://community.example/bot`），由 `setRuntimeBase()` 注入；所有路径改写成绝对
 *    URL，axios/fetch/WS/SSE 直接打到 bot。未注入时退回形态 1。
 *
 * 纯函数在 `basePath.ts`（不引 `import.meta.env`，便于 node 测试直接 import）。
 */
// 显式带 .ts 扩展名：本模块链（http.ts → base.ts → basePath.ts）会被 node 原生测试
// （tests/httpAuth.test.mjs）直接 import，而 node 的 ESM 解析不做扩展名补全。
import { applyBase, removeBase, resolveBase } from './basePath.ts';

/**
 * 规范化后的子路径前缀：`''`（根路径）或 `'/bot'`（无尾斜杠）。
 *
 * 内嵌构建的 Vite base 是 `''`，故 `BASE_URL` 为空；运行时基址由宿主注入。
 */
export const BASE = resolveBase(import.meta.env?.BASE_URL);

/**
 * 内嵌宿主注入的绝对 API 基址（无尾斜杠），例如 `https://community.example/bot`。
 * `null` 表示独立部署形态，走构建期 `BASE`。
 */
let runtimeBase: string | null = null;

/** 注入/清除内嵌 API 基址；只接受 http(s) 绝对地址，其他值忽略以防把请求带偏。 */
export function setRuntimeBase(raw: string | null | undefined): void {
  const value = (raw ?? '').trim().replace(/\/+$/, '');
  if (!value) {
    runtimeBase = null;
    return;
  }
  try {
    const url = new URL(value);
    runtimeBase = url.protocol === 'http:' || url.protocol === 'https:'
      ? `${url.origin}${url.pathname.replace(/\/+$/, '')}`
      : null;
  } catch {
    runtimeBase = null;
  }
}

/** 当前是否处于内嵌形态（宿主已注入基址）。 */
export function hasRuntimeBase(): boolean {
  return runtimeBase !== null;
}

/** 给面板内的绝对路径补上基址（幂等）。内嵌形态返回绝对 URL。 */
export function withBase(path: string): string {
  if (path.startsWith('/') && runtimeBase) {
    return `${runtimeBase}${path}`;
  }
  return applyBase(path, BASE);
}

/** 去掉前缀，还原成面板后端视角的路径（用于与后端路径常量做比较）。 */
export function stripBase(path: string): string {
  if (runtimeBase && path.startsWith(runtimeBase)) {
    return path.slice(runtimeBase.length) || '/';
  }
  return removeBase(path, BASE);
}

/** 直连 URL（WS/SSE/iframe/下载）专用别名：语义上强调"这是给浏览器用的地址"。 */
export function apiUrl(path: string): string {
  return withBase(path);
}

/**
 * 该请求是否属于面板自身的后端（用于只给自家请求附加凭据）。
 *
 * 内嵌形态下 bot 与页面不同源，不能再按 `window.location.origin` 判断。
 */
export function isPanelUrl(rawUrl: string): boolean {
  let resolved: URL;
  try {
    resolved = new URL(rawUrl, window.location.href);
  } catch {
    return false;
  }
  if (runtimeBase) {
    return resolved.href === runtimeBase
      || resolved.href.startsWith(`${runtimeBase}/`);
  }
  return resolved.origin === window.location.origin;
}

/** 由 HTTP 路径构造 WebSocket 地址（沿用当前基址的 scheme 与 host）。 */
export function wsUrl(path: string): string {
  const url = new URL(withBase(path), window.location.href);
  url.protocol = url.protocol === 'https:' ? 'wss:' : 'ws:';
  return url.toString();
}
