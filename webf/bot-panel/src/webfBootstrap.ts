import { miniApp } from '../../sdk';
import { setRuntimeBase } from './api/base';

/** 当前是否跑在 webf 宿主里（WebF methodChannel 或浏览器 sandbox iframe）。 */
function hasHost(): boolean {
  return typeof window !== 'undefined'
    && (Boolean((window as unknown as { webf?: unknown }).webf)
      || window.parent !== window);
}

/**
 * 内嵌启动引导：向宿主要 bot API 基址与面板令牌。
 *
 * - `standalone`：独立 dev server / 独立部署，沿用构建期 base 与面板自带登录。
 * - `ready`：宿主已注入后台换来的面板令牌。
 * - `denied`：宿主桥接不可用，或后台未签发令牌（未登录后台 / 无 admin.bot_panel /
 *   换票失败）。内嵌面板不再回落到自带密码登录：面板身份只由社区后台决定。
 */
export async function bootstrapPanel(): Promise<
  'standalone' | 'ready' | 'denied'
> {
  if (!hasHost()) return 'standalone';
  try {
    const session = await miniApp.panel();
    setRuntimeBase(session.apiBase);
    if (!session.token) return 'denied';
    localStorage.setItem('token', session.token);
    if (session.username) localStorage.setItem('user', session.username);
    return 'ready';
  } catch (error) {
    console.error('Bot panel bootstrap failed:', error);
    return 'denied';
  }
}
