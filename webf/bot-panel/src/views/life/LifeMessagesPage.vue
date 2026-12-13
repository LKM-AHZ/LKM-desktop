<template>
  <LifePageShell
    v-model:message="message"
    :title="tm('messages.title')"
    :subtitle="tm('messages.subtitle')"
    :loading="loading"
    :error="error"
    @refresh="load"
  >
    <v-card variant="flat" class="life-toolbar pa-3 mb-4">
      <div class="d-flex flex-wrap ga-3 align-center">
        <v-text-field
          v-model.number="limit"
          :label="tm('messages.limit')"
          type="number"
          min="1"
          max="200"
          density="compact"
          variant="outlined"
          hide-details
          style="max-width: 120px"
          @update:model-value="load"
        />
        <v-text-field
          v-model.number="sinceMinutes"
          :label="tm('messages.sinceMinutes')"
          type="number"
          min="1"
          max="10080"
          density="compact"
          variant="outlined"
          hide-details
          style="max-width: 180px"
          @update:model-value="load"
        />
      </div>
    </v-card>

    <v-card variant="flat" class="mb-4">
      <div class="d-flex flex-wrap ga-2 align-center pa-3">
        <span class="text-subtitle-1 font-weight-medium">{{ tm('messages.sessions') }}</span>
        <template v-if="pause.enabled">
          <v-chip size="x-small" variant="tonal">
            {{ tm('messages.pauseRules') }}
          </v-chip>
          <v-chip v-if="pause.group" size="x-small" color="warning" variant="tonal">
            group
          </v-chip>
          <v-chip v-if="pause.private" size="x-small" color="warning" variant="tonal">
            private
          </v-chip>
          <v-chip
            v-for="item in pause.sessions || []"
            :key="item"
            size="x-small"
            color="warning"
            variant="tonal"
          >
            {{ item }}
          </v-chip>
        </template>
      </div>
      <v-table density="compact">
        <thead>
          <tr>
            <th>{{ tm('messages.columns.session') }}</th>
            <th>{{ tm('messages.columns.last') }}</th>
            <th>{{ tm('messages.columns.messages') }}</th>
            <th>{{ tm('messages.columns.state') }}</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="row in sessions" :key="String(row.session_key)">
            <td class="text-caption">{{ row.session_key }}</td>
            <td class="text-caption">{{ formatTs(Number(row.last_ts)) }}</td>
            <td>{{ row.messages }}</td>
            <td>
              <v-chip
                size="x-small"
                :color="row.paused ? 'warning' : 'success'"
                variant="tonal"
              >
                {{ row.paused ? tm('messages.paused') : tm('messages.notPaused') }}
              </v-chip>
            </td>
          </tr>
          <tr v-if="!sessions.length">
            <td colspan="4" class="text-center text-medium-emphasis py-6">
              {{ tm('messages.emptySessions') }}
            </td>
          </tr>
        </tbody>
      </v-table>
    </v-card>

    <v-card variant="flat">
      <div class="pa-3 text-subtitle-1 font-weight-medium">
        {{ tm('messages.recent') }}
      </div>
      <v-table density="compact">
        <thead>
          <tr>
            <th>{{ tm('messages.columns.id') }}</th>
            <th>{{ tm('messages.columns.time') }}</th>
            <th>{{ tm('messages.columns.session') }}</th>
            <th>{{ tm('messages.columns.sender') }}</th>
            <th>{{ tm('messages.columns.text') }}</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="row in messages" :key="String(row.id)">
            <td>{{ row.id }}</td>
            <td class="text-caption">{{ formatTs(Number(row.ts)) }}</td>
            <td class="text-caption">{{ row.session_key }}</td>
            <td>
              {{ row.sender_name || row.sender_id || '-' }}
            </td>
            <td class="life-content">{{ truncate(row.plain_text, 160) }}</td>
          </tr>
          <tr v-if="!messages.length">
            <td colspan="5" class="text-center text-medium-emphasis py-6">
              {{ tm('messages.emptyMessages') }}
            </td>
          </tr>
        </tbody>
      </v-table>
    </v-card>
  </LifePageShell>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue';
import { lifeApi } from '@/api/life';
import { useModuleI18n } from '@/i18n/composables';
import { formatTs, truncate } from './format';
import LifePageShell from './LifePageShell.vue';

const { tm } = useModuleI18n('features/life');

const limit = ref(50);
const sinceMinutes = ref(180);
const sessions = ref<Record<string, any>[]>([]);
const messages = ref<Record<string, any>[]>([]);
const pause = ref<Record<string, any>>({});
const loading = ref(false);
const error = ref('');
const message = ref('');

async function load() {
  loading.value = true;
  error.value = '';
  const count = Math.min(Math.max(Number(limit.value) || 50, 1), 200);
  try {
    const [messageRows, sessionPayload] = await Promise.all([
      lifeApi.messages(count),
      lifeApi.sessions({
        limit: count,
        since_minutes: Math.min(
          Math.max(Number(sinceMinutes.value) || 180, 1),
          10080,
        ),
      }),
    ]);
    messages.value = messageRows;
    sessions.value = (sessionPayload.sessions as Record<string, any>[]) || [];
    pause.value = (sessionPayload.pause as Record<string, any>) || {};
  } catch (err) {
    error.value = String(err);
  } finally {
    loading.value = false;
  }
}

onMounted(load);
</script>

<style scoped>
.life-toolbar {
  background: rgba(var(--v-theme-surface-variant), 0.25);
}
.life-content {
  max-width: 560px;
  white-space: normal;
  word-break: break-word;
}
</style>
