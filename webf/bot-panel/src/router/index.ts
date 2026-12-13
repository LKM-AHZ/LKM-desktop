import { createRouter, createWebHashHistory } from 'vue-router';
import MainRoutes from './MainRoutes';
import UnavailableRoute from './UnavailableRoute';
import ChatBoxRoutes from './ChatBoxRoutes';
import { useAuthStore } from '@/stores/auth';
import { useRouterLoadingStore } from '@/stores/routerLoading';

export const router = createRouter({
  history: createWebHashHistory(import.meta.env.BASE_URL),
  routes: [
    MainRoutes,
    UnavailableRoute,
    ChatBoxRoutes
  ]
});

interface AuthStore {
  logout(): void;
  has_token(): boolean;
  hydrateFromCookie(): Promise<boolean>;
}

router.beforeEach(async (to, from, next) => {
  if (from.name && from.path !== to.path) {
    const loadingStore = useRouterLoadingStore();
    loadingStore.start();
  }

  const auth: AuthStore = useAuthStore();

  if (to.matched.some((record) => record.meta.requiresAuth)) {
    if (!auth.has_token()) {
      // 内嵌面板走 SSO：会话 cookie 已由 /api/v1/auth/sso 写入，这里把它兑换成 token
      if (await auth.hydrateFromCookie()) {
        return next();
      }
      return next({ name: 'Unavailable' });
    }
    return next();
  }
  next();
});

router.afterEach(() => {
  const loadingStore = useRouterLoadingStore();
  loadingStore.finish();
});
