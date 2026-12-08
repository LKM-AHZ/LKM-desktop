import { defineAsyncComponent } from 'vue';
import { setupMonaco } from '@/plugins/monaco';

/**
 * Drop-in replacement for VueMonacoEditor that loads the Monaco bundle
 * lazily on first render instead of from the entry chunk.
 */
export const LazyMonacoEditor = defineAsyncComponent(async () => {
  // WebF 的 QuickJS 没有可用 Worker，Monaco 在模块初始化阶段还会用
  // `matchMedia('(display-mode: ...) or (...)')`，WebF 的 CSS parser 直接抛错。
  // 只要跑在 WebF（methodChannel 存在）就一律用纯文本兜底。
  if (typeof Worker === 'undefined' || (window as any).webf) {
    return (await import('./MonacoFallback.vue')).default;
  }
  const { VueMonacoEditor, loader } = await import('@guolao/vue-monaco-editor');
  await setupMonaco(loader);
  return VueMonacoEditor;
});
