import type { RouteRecordRaw } from 'vue-router';

const UnavailableRoute: RouteRecordRaw = {
  path: '/unavailable',
  component: () => import('@/layouts/blank/BlankLayout.vue'),
  meta: {
    requiresAuth: false
  },
  children: [
    {
      name: 'Unavailable',
      path: '/unavailable',
      component: () => import('@/views/UnavailablePage.vue')
    }
  ]
};

export default UnavailableRoute;
