import { fileURLToPath, URL } from 'url';
import { defineConfig } from 'vite';
import vue from '@vitejs/plugin-vue';
import vuetify from 'vite-plugin-vuetify';
// @ts-ignore — .mjs not in TS project scope; Vite resolves this at runtime
import { runMdiSubset } from './scripts/subset-mdi-font.mjs';

// 内嵌（webf 小程序）构建：单 chunk、资源内联、相对 base，产出可塞进一个 HTML。
const embedded = process.env.VITE_EMBEDDED === '1';

// 面板挂载的子路径前缀（构建期注入）：默认 '/'（单机根路径部署，行为与上游一致）。
// 挂在反向代理的子路径时（本部署为社区站同域 /bot/，网关剥前缀后转发）传 VITE_BASE_PATH=/bot/。
// 构建期 base 决定静态资源引用与 import.meta.env.BASE_URL（前端据此给 API/WS 补前缀，见 src/api/base.ts）。
const basePath = (() => {
  const raw = (process.env.VITE_BASE_PATH || '/').trim();
  if (!raw || raw === '/') return '/';
  return `/${raw.replace(/^\/+|\/+$/g, '')}/`;
})();
// 无尾斜杠形态（'' 或 '/bot'），用于 dev server 的中间件与 proxy 键。
const basePrefix = basePath.replace(/\/$/, '');

// Vite plugin: run MDI icon font subsetting (build only)
function mdiSubset() {
  return {
    name: 'vite-plugin-mdi-subset',
    async buildStart() {
      console.log('\n🔧 Running MDI icon font subsetting...');
      await runMdiSubset();
    },
  };
}

// https://vitejs.dev/config/
export default defineConfig(({ command }) => ({
  // 相对 base：浏览器 iframe 与原生 WebF 都按入口 URL 解析动态 chunk。
  // WebF 的 assets:// ESM 解析器会把相对 chunk 拼成 /assets:/...（引擎 bug），
  // 因此原生宿主改从回环 HTTP 源加载同一份产物（见 mini_app_bundle_server.dart）。
  base: embedded ? '' : basePath,
  plugins: [
    // Only run MDI subsetting during production builds, skip in dev server
    ...(command === 'build' ? [mdiSubset()] : []),
    {
      name: 'katex-woff2-only',
      enforce: 'pre',
      transform(source, id) {
        if (!/\/katex\/dist\/katex(?:\.min)?\.css$/.test(id.split('?')[0])) return;
        // Keep one font format per face instead of shipping three identical glyph sets.
        return source.replace(/src:[^;}]+/g, (declaration) => {
          const woff2 = declaration.match(/url\([^)]*\.woff2\)\s*format\(["']woff2["']\)/);
          return woff2 ? `src:${woff2[0]}` : declaration;
        });
      },
    },
    vue({
      template: {
        compilerOptions: {
          isCustomElement: (tag) => ['v-list-recognize-title'].includes(tag)
        }
      }
    }),
    vuetify({
      autoImport: true
    }),
  ],
  resolve: {
    alias: [
      {
        find: '@',
        replacement: fileURLToPath(new URL('./src', import.meta.url))
      }
    ]
  },
  css: {
    preprocessorOptions: {
      scss: {}
    }
  },
  build: {
    sourcemap: false,
    // 内嵌构建直接落到 assets/webf/bot-panel（多文件，保留动态 import 的懒执行）；
    // 独立构建落在 ./dist。
    outDir: process.env.VITE_OUT_DIR || (embedded ? '../../assets/webf/bot-panel' : './dist'),
    emptyOutDir: true,
    copyPublicDir: !embedded,
    assetsInlineLimit: 4096,
    cssCodeSplit: !embedded,
    // assets:// 下 preload 的 "/" + dep 不可用；动态 import 本身已足够。
    modulePreload: !embedded,
    chunkSizeWarningLimit: 32 * 1024 * 1024,
  },
  optimizeDeps: {
    exclude: ['vuetify'],
    entries: ['./src/**/*.vue']
  },
  server: {
    host: '0.0.0.0',
    port: 3000,
    proxy: {
      // 浏览器在子路径模式下请求 `${basePrefix}/api/...`；剥掉前缀后转发给面板进程
      // （与生产网关 proxy-rewrite 的行为一致，保证 dev 与线上路径语义相同）。
      [`${basePrefix}/api`]: {
        target: process.env.LKM_DASHBOARD_DEV_PROXY || 'http://127.0.0.1:6185/',
        changeOrigin: true,
        ws: true,
        rewrite: (path) =>
          basePrefix ? path.replace(new RegExp(`^${basePrefix}`), '') : path
      }
    }
  }
}));
