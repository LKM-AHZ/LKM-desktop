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
 * - `ready`：已注入基址（有令牌就顺手免登；没有则落到面板登录页）。
 * - `denied`：宿主桥接不可用，直接给出错误页，避免挂载后满屏 401。
 */
export async function bootstrapPanel(): Promise<
  'standalone' | 'ready' | 'denied'
> {
  if (!hasHost()) return 'standalone';
  try {
    const session = await miniApp.panel();
    setRuntimeBase(session.apiBase);
    if (session.token) {
      localStorage.setItem('token', session.token);
      if (session.username) localStorage.setItem('user', session.username);
    }
    return 'ready';
  } catch (error) {
    console.error('Bot panel bootstrap failed:', error);
    return 'denied';
  }
}
