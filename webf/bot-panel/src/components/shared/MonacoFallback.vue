<script setup lang="ts">
/**
 * Monaco 需要 Web Worker；WebF 内嵌容器没有 Worker，用等价的纯文本编辑框兜底。
 * 只保证读写、不提供语法高亮/补全——这些配置编辑是低频操作，降级可接受。
 */
defineProps<{ value?: string }>();
const emit = defineEmits<{ 'update:value': [string]; change: [] }>();

function onInput(event: Event) {
  emit('update:value', (event.target as HTMLTextAreaElement).value);
  emit('change');
}
</script>

<template>
  <textarea
    class="monaco-fallback"
    :value="value"
    spellcheck="false"
    @input="onInput"
  />
</template>

<style scoped>
.monaco-fallback {
  width: 100%;
  height: 100%;
  resize: none;
  border: 0;
  outline: 0;
  padding: 12px;
  font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
  font-size: 13px;
  line-height: 1.5;
  color: inherit;
  background: transparent;
}
</style>
