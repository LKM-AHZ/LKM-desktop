import { defineStore } from 'pinia';
import { useCustomizerStore } from '@/stores/customizer';
import { router } from '@/router';
import { authApi } from '@/api/v1';
import { httpClient } from '@/api/http';
import { useProviderModelSelection } from '@/composables/useProviderModelSelection';

export const useAuthStore = defineStore("auth", {
  state: () => ({
    // @ts-ignore
    username: '',
  }),
  actions: {
    /**
     * 会话水合：社区后台 SSO 免登只写 httpOnly cookie（见后端 `auth_sso`），而面板的路由守卫
     * 与 WebSocket/SSE 都依赖 `localStorage.token`，故首次进入内嵌面板时用既有 cookie 换 token。
     *
     * 返回是否水合成功（false = 确实未登录，调用方按未登录处理；网络异常同样返回 false，
     * 由后续请求各自报错，不在此处吞掉错误语义）。
     */
    async hydrateFromCookie(): Promise<boolean> {
      try {
        const res = await httpClient.get('/api/v1/auth/session');
        const data: any = res?.data?.data;
        const token = String(data?.token || '');
        if (!token) return false;
        localStorage.setItem('token', token);
        this.username = String(data?.username || '');
        if (this.username) {
          localStorage.setItem('user', this.username);
        }
        return true;
      } catch {
        return false;
      }
    },
    logout() {
      this.username = '';
      useProviderModelSelection().resetSelection();
      useCustomizerStore().chatNavigationInSidebar = false;
      try {
        localStorage.removeItem('user');
        localStorage.removeItem('token');
        localStorage.removeItem('change_pwd_hint');
        localStorage.removeItem('md5_pwd_hint');
        localStorage.removeItem('password_upgrade_required');
      } catch {
        // Storage availability must not prevent logout or the in-memory reset.
      }
      void authApi.logout().catch(() => undefined);
      router.push({ name: 'Unavailable' });
    },
    has_token(): boolean {
      return !!localStorage.getItem('token');
    }
  }
});
