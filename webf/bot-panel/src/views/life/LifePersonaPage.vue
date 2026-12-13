<template>
  <LifePageShell
    v-model:message="message"
    :title="tm('persona.title')"
    :subtitle="tm('persona.subtitle')"
    :loading="loading"
    :error="error"
    @refresh="load"
  >
    <template #actions>
      <v-btn variant="tonal" prepend-icon="mdi-plus" @click="openCreate">
        {{ tm('persona.create') }}
      </v-btn>
    </template>

    <v-table density="compact" class="life-table">
      <thead>
        <tr>
          <th>{{ tm('persona.columns.id') }}</th>
          <th>{{ tm('persona.columns.name') }}</th>
          <th>{{ tm('persona.columns.quote') }}</th>
          <th>{{ tm('persona.columns.segments') }}</th>
          <th>{{ tm('persona.columns.typo') }}</th>
          <th>{{ tm('persona.columns.maxChars') }}</th>
          <th>{{ tm('persona.columns.markdown') }}</th>
          <th>{{ tm('persona.columns.updated') }}</th>
          <th class="text-right">{{ tm('common.actions') }}</th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="row in rows" :key="row.persona_id || 'default'">
          <td class="font-weight-medium">
            {{ row.persona_id || tm('persona.defaultId') }}
          </td>
          <td>{{ row.display_name || '-' }}</td>
          <td>{{ row.quote_rate }}</td>
          <td>{{ row.multi_segment_prob }}</td>
          <td>{{ row.typo_rate }}</td>
          <td>{{ row.reply_max_chars }}</td>
          <td>{{ row.allow_markdown ? '✓' : '—' }}</td>
          <td class="text-caption">{{ formatTs(Number(row.updated_at)) }}</td>
          <td class="text-right">
            <v-btn size="small" variant="text" @click="openEdit(row)">
              {{ tm('persona.edit') }}
            </v-btn>
            <v-btn
              icon="mdi-delete-outline"
              size="small"
              variant="text"
              color="error"
              @click="askDelete(row)"
            />
          </td>
        </tr>
        <tr v-if="!rows.length">
          <td colspan="9" class="text-center text-medium-emphasis py-6">
            {{ tm('persona.empty') }}
          </td>
        </tr>
      </tbody>
    </v-table>

    <v-dialog v-model="editorOpen" max-width="760">
      <v-card>
        <v-card-title class="text-h6">
          {{ editing ? tm('persona.edit') : tm('persona.create') }}
        </v-card-title>
        <v-card-text>
          <v-text-field
            v-model="form.persona_id"
            :label="tm('persona.fields.id')"
            :disabled="editing !== null"
            density="compact"
            variant="outlined"
            class="mb-3"
          />
          <v-text-field
            v-model="form.display_name"
            :label="tm('persona.fields.name')"
            density="compact"
            variant="outlined"
            class="mb-3"
          />
          <v-textarea
            v-model="form.base_prompt"
            :label="tm('persona.fields.basePrompt')"
            rows="2"
            density="compact"
            variant="outlined"
            class="mb-3"
          />
          <v-textarea
            v-model="form.group_prompt"
            :label="tm('persona.fields.groupPrompt')"
            rows="2"
            density="compact"
            variant="outlined"
            class="mb-3"
          />
          <v-textarea
            v-model="form.private_prompt"
            :label="tm('persona.fields.privatePrompt')"
            rows="2"
            density="compact"
            variant="outlined"
            class="mb-3"
          />
          <v-row density="compact">
            <v-col cols="12" md="3">
              <v-text-field
                v-model.number="form.quote_rate"
                :label="tm('persona.fields.quoteRate')"
                type="number"
                step="0.01"
                min="0"
                max="1"
                density="compact"
                variant="outlined"
                hide-details
              />
            </v-col>
            <v-col cols="12" md="3">
              <v-text-field
                v-model.number="form.multi_segment_prob"
                :label="tm('persona.fields.multiSegmentProb')"
                type="number"
                step="0.01"
                min="0"
                max="1"
                density="compact"
                variant="outlined"
                hide-details
              />
            </v-col>
            <v-col cols="12" md="3">
              <v-text-field
                v-model.number="form.typo_rate"
                :label="tm('persona.fields.typoRate')"
                type="number"
                step="0.01"
                min="0"
                max="1"
                density="compact"
                variant="outlined"
                hide-details
              />
            </v-col>
            <v-col cols="12" md="3">
              <v-text-field
                v-model.number="form.reply_max_chars"
                :label="tm('persona.fields.replyMaxChars')"
                type="number"
                min="1"
                max="2000"
                density="compact"
                variant="outlined"
                hide-details
              />
            </v-col>
          </v-row>
          <v-switch
            v-model="form.allow_markdown"
            :label="tm('persona.fields.allowMarkdown')"
            density="compact"
            color="primary"
            hide-details
            class="mt-1"
          />
          <v-alert
            v-if="editorError"
            type="error"
            variant="tonal"
            density="compact"
            class="mt-3"
          >
            {{ editorError }}
          </v-alert>
        </v-card-text>
        <v-card-actions>
          <v-spacer />
          <v-btn variant="text" @click="editorOpen = false">
            {{ tm('common.cancel') }}
          </v-btn>
          <v-btn variant="tonal" :loading="saving" @click="save">
            {{ tm('persona.save') }}
          </v-btn>
        </v-card-actions>
      </v-card>
    </v-dialog>

    <LifeConfirmDialog
      v-model="confirmOpen"
      :title="tm('persona.deleteTitle')"
      :text="tm('persona.deleteHint')"
      :loading="deleting"
      @confirm="confirmDelete"
    />
  </LifePageShell>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue';
import { lifeApi } from '@/api/life';
import { useModuleI18n } from '@/i18n/composables';
import { formatTs } from './format';
import LifeConfirmDialog from './LifeConfirmDialog.vue';
import LifePageShell from './LifePageShell.vue';

const { tm } = useModuleI18n('features/life');

const rows = ref<Record<string, any>[]>([]);
const loading = ref(false);
const error = ref('');
const message = ref('');
const saving = ref(false);

const editorOpen = ref(false);
const editorError = ref('');
const editing = ref<Record<string, any> | null>(null);
const form = reactive({
  persona_id: '',
  display_name: '',
  base_prompt: '',
  group_prompt: '',
  private_prompt: '',
  quote_rate: 0.2,
  multi_segment_prob: 0.15,
  typo_rate: 0.02,
  reply_max_chars: 120,
  allow_markdown: false,
});

const confirmOpen = ref(false);
const deleting = ref(false);
const pendingDelete = ref<Record<string, any> | null>(null);

async function load() {
  loading.value = true;
  error.value = '';
  try {
    const payload = await lifeApi.personaList();
    rows.value = (payload.profiles as Record<string, any>[]) || [];
  } catch (err) {
    error.value = String(err);
  } finally {
    loading.value = false;
  }
}

function openCreate() {
  editing.value = null;
  editorError.value = '';
  Object.assign(form, {
    persona_id: '',
    display_name: '',
    base_prompt: '',
    group_prompt: '',
    private_prompt: '',
    quote_rate: 0.2,
    multi_segment_prob: 0.15,
    typo_rate: 0.02,
    reply_max_chars: 120,
    allow_markdown: false,
  });
  editorOpen.value = true;
}

function openEdit(row: Record<string, any>) {
  editing.value = row;
  editorError.value = '';
  Object.assign(form, {
    persona_id: row.persona_id || 'default',
    display_name: row.display_name || '',
    base_prompt: row.base_prompt || '',
    group_prompt: row.group_prompt || '',
    private_prompt: row.private_prompt || '',
    quote_rate: row.quote_rate ?? 0.2,
    multi_segment_prob: row.multi_segment_prob ?? 0.15,
    typo_rate: row.typo_rate ?? 0.02,
    reply_max_chars: row.reply_max_chars ?? 120,
    allow_markdown: !!row.allow_markdown,
  });
  editorOpen.value = true;
}

async function save() {
  const id = (editing.value?.persona_id || form.persona_id).trim();
  if (!id) {
    editorError.value = tm('persona.idRequired');
    return;
  }
  saving.value = true;
  editorError.value = '';
  try {
    await lifeApi.personaSave(id, {
      display_name: form.display_name,
      base_prompt: form.base_prompt,
      group_prompt: form.group_prompt,
      private_prompt: form.private_prompt,
      quote_rate: Number(form.quote_rate),
      multi_segment_prob: Number(form.multi_segment_prob),
      typo_rate: Number(form.typo_rate),
      reply_max_chars: Number(form.reply_max_chars),
      allow_markdown: !!form.allow_markdown,
      // Keep knobs written by other stages instead of wiping them.
      extra: editing.value?.extra ?? {},
    });
    message.value = tm('persona.saved');
    editorOpen.value = false;
    await load();
  } catch (err) {
    editorError.value = String(err);
  } finally {
    saving.value = false;
  }
}

function askDelete(row: Record<string, any>) {
  pendingDelete.value = row;
  confirmOpen.value = true;
}

async function confirmDelete() {
  const row = pendingDelete.value;
  if (!row) return;
  deleting.value = true;
  try {
    await lifeApi.personaDelete(row.persona_id || 'default');
    message.value = tm('persona.deleted');
    confirmOpen.value = false;
    await load();
  } catch (err) {
    error.value = String(err);
  } finally {
    deleting.value = false;
  }
}

onMounted(load);
</script>
