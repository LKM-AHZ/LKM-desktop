<template>
  <LifePageShell
    v-model:message="message"
    :title="tm('config.title')"
    :subtitle="tm('config.subtitle')"
    :loading="loading"
    :error="error"
    @refresh="load"
  >
    <v-card variant="flat" class="life-toolbar pa-4">
      <div class="d-flex align-center justify-end mb-2">
        <v-btn
          variant="tonal"
          prepend-icon="mdi-content-save-outline"
          :loading="saving"
          @click="save"
        >
          {{ tm('config.save') }}
        </v-btn>
      </div>
      <v-textarea
        v-model="text"
        variant="outlined"
        density="compact"
        rows="24"
        spellcheck="false"
        class="life-config-editor"
        :error-messages="parseError ? [parseError] : []"
      />
    </v-card>
  </LifePageShell>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue';
import { lifeApi } from '@/api/life';
import { useModuleI18n } from '@/i18n/composables';
import LifePageShell from './LifePageShell.vue';

const { tm } = useModuleI18n('features/life');

const text = ref('');
const loading = ref(false);
const saving = ref(false);
const error = ref('');
const message = ref('');
const parseError = ref('');

async function load() {
  loading.value = true;
  error.value = '';
  try {
    text.value = JSON.stringify(await lifeApi.config(), null, 2);
  } catch (err) {
    error.value = String(err);
  } finally {
    loading.value = false;
  }
}

async function save() {
  parseError.value = '';
  let parsed: Record<string, unknown>;
  try {
    parsed = JSON.parse(text.value);
  } catch {
    parseError.value = tm('config.invalid');
    return;
  }
  saving.value = true;
  try {
    const result = await lifeApi.saveConfig(parsed);
    message.value = result.restart_required
      ? tm('config.saved')
      : tm('config.savedNow');
    await load();
  } catch (err) {
    error.value = String(err);
  } finally {
    saving.value = false;
  }
}

onMounted(load);
</script>

<style scoped>
.life-toolbar {
  background: rgba(var(--v-theme-surface-variant), 0.25);
}
.life-config-editor :deep(textarea) {
  font-family: 'Consolas', 'Monaco', monospace;
  font-size: 12px;
  line-height: 1.5;
}
</style>
