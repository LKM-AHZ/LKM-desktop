<template>
  <v-container fluid class="pa-0">
    <div class="d-flex align-center mb-4">
      <h2 class="text-h5">
        {{ t('core.navigation.platformAccounts') }}
      </h2>
      <v-spacer />
      <v-btn
        v-if="canManage"
        color="primary"
        prepend-icon="mdi-plus"
        variant="text"
        rounded="xl"
        @click="openCreate"
      >
        新增账号
      </v-btn>
    </div>

    <v-alert v-if="error" class="mb-4" type="error" variant="tonal">
      {{ error }}
    </v-alert>

    <v-row class="mb-2">
      <v-col cols="12" md="4">
        <v-text-field
          v-model="search"
          density="compact"
          hide-details
          label="搜索平台 ID / 显示名"
          variant="solo-filled"
          clearable
          @keyup.enter="load"
        />
      </v-col>
      <v-col cols="6" md="3">
        <v-select
          v-model="platformFilter"
          :items="platformOptions"
          density="compact"
          hide-details
          label="平台"
          variant="solo-filled"
          clearable
          @update:model-value="load"
        />
      </v-col>
      <v-col cols="6" md="3">
        <v-select
          v-model="statusFilter"
          :items="statusOptions"
          density="compact"
          hide-details
          label="状态"
          variant="solo-filled"
          clearable
          @update:model-value="load"
        />
      </v-col>
      <v-col cols="12" md="2">
        <v-btn block variant="tonal" @click="load">刷新</v-btn>
      </v-col>
    </v-row>

    <v-progress-linear v-if="loading" class="mb-2" color="primary" indeterminate />

    <v-table density="comfortable">
      <thead>
        <tr>
          <th>平台</th>
          <th>平台 ID</th>
          <th>显示名</th>
          <th>角色</th>
          <th>状态</th>
          <th>绑定社区 UID</th>
          <th class="text-right">操作</th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="row in accounts" :key="row.id">
          <td>{{ row.platform }}</td>
          <td>{{ row.platform_user_id }}</td>
          <td>{{ row.display_name || '-' }}</td>
          <td>{{ roleLabel(row.role_name) }}</td>
          <td>
            <v-chip
              :color="row.status === 'active' ? 'success' : 'default'"
              size="small"
              variant="tonal"
            >
              {{ row.status === 'active' ? '启用' : '禁用' }}
            </v-chip>
          </td>
          <td>{{ row.bound_user_id || '-' }}</td>
          <td class="text-right">
            <v-btn
              v-if="canManage"
              icon="mdi-pencil"
              size="small"
              variant="text"
              aria-label="编辑"
              @click="openEdit(row)"
            />
            <v-btn
              v-if="canManage"
              icon="mdi-delete-outline"
              size="small"
              variant="text"
              aria-label="删除"
              @click="remove(row)"
            />
          </td>
        </tr>
        <tr v-if="!loading && accounts.length === 0">
          <td class="text-center text-medium-emphasis" colspan="7">暂无平台账号</td>
        </tr>
      </tbody>
    </v-table>

    <div class="d-flex justify-end mt-3 text-body-2 text-medium-emphasis">
      共 {{ total }} 条
      <v-btn
        class="ml-4"
        :disabled="page <= 1"
        size="small"
        variant="text"
        @click="changePage(-1)"
      >
        上一页
      </v-btn>
      <v-btn
        :disabled="page * pageSize >= total"
        size="small"
        variant="text"
        @click="changePage(1)"
      >
        下一页
      </v-btn>
    </div>

    <v-dialog v-model="dialog" max-width="560">
      <v-card>
        <v-card-title>{{ editingId ? '编辑平台账号' : '新增平台账号' }}</v-card-title>
        <v-card-text>
          <v-select
            v-model="form.platform"
            :disabled="Boolean(editingId)"
            :items="platformOptions"
            label="平台"
            variant="solo-filled"
          />
          <v-text-field
            v-model="form.platform_user_id"
            :disabled="Boolean(editingId)"
            label="平台用户 ID"
            variant="solo-filled"
          />
          <v-text-field
            v-model="form.display_name"
            label="显示名"
            variant="solo-filled"
          />
          <v-select
            v-model="form.role_name"
            :items="roleOptions"
            label="角色"
            variant="solo-filled"
          />
          <v-select
            v-model="form.status"
            :items="statusOptions"
            label="状态"
            variant="solo-filled"
          />
          <v-text-field
            v-model="form.bound_user_id"
            label="绑定社区 UID（可选）"
            variant="solo-filled"
          />
        </v-card-text>
        <v-card-actions>
          <v-spacer />
          <v-btn variant="text" @click="dialog = false">取消</v-btn>
          <v-btn :loading="saving" color="primary" @click="save">保存</v-btn>
        </v-card-actions>
      </v-card>
    </v-dialog>
  </v-container>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue';
import { useI18n } from '@/i18n/composables';
import {
  platformAccountApi,
  type PlatformAccount,
} from '@/api/platformAccounts';

interface AccountForm {
  platform: string;
  platform_user_id: string;
  display_name: string;
  role_name: string;
  status: string;
  bound_user_id: string;
}

const { t } = useI18n();

const platformOptions = ['discord', 'qq', 'webchat'];
const statusOptions = [
  { title: '启用', value: 'active' },
  { title: '禁用', value: 'disabled' },
];
const roleOptions = [
  { title: '管理员', value: 'platform:admin' },
  { title: '成员', value: 'platform:member' },
];

const accounts = ref<PlatformAccount[]>([]);
const total = ref(0);
const page = ref(1);
const pageSize = 50;
const loading = ref(false);
const saving = ref(false);
const error = ref('');
const search = ref('');
const platformFilter = ref<string | null>(null);
const statusFilter = ref<string | null>(null);
const canManage = ref(false);
const dialog = ref(false);
const editingId = ref<string | null>(null);
const form = ref<AccountForm>(emptyForm());

function emptyForm(): AccountForm {
  return {
    platform: 'discord',
    platform_user_id: '',
    display_name: '',
    role_name: 'platform:member',
    status: 'active',
    bound_user_id: '',
  };
}

function roleLabel(role: string): string {
  return role === 'platform:admin' ? '管理员' : '成员';
}

async function load(): Promise<void> {
  loading.value = true;
  error.value = '';
  try {
    const data = await platformAccountApi.list({
      platform: platformFilter.value || undefined,
      status: statusFilter.value || undefined,
      q: search.value || undefined,
      page: page.value,
      page_size: pageSize,
    });
    accounts.value = data.rows;
    total.value = data.total;
  } catch (exc) {
    error.value = exc instanceof Error ? exc.message : String(exc);
  } finally {
    loading.value = false;
  }
}

async function loadPermissions(): Promise<void> {
  try {
    const permissions = await platformAccountApi.permissions();
    canManage.value = permissions.includes('platform.account.manage');
  } catch {
    canManage.value = false;
  }
}

function openCreate(): void {
  editingId.value = null;
  form.value = emptyForm();
  dialog.value = true;
}

function openEdit(row: PlatformAccount): void {
  editingId.value = row.id;
  form.value = {
    platform: row.platform,
    platform_user_id: row.platform_user_id,
    display_name: row.display_name || '',
    role_name: row.role_name,
    status: row.status,
    bound_user_id: row.bound_user_id || '',
  };
  dialog.value = true;
}

async function save(): Promise<void> {
  saving.value = true;
  error.value = '';
  try {
    const payload = {
      display_name: form.value.display_name || null,
      role_name: form.value.role_name,
      status: form.value.status,
      bound_user_id: form.value.bound_user_id || null,
    };
    if (editingId.value) {
      await platformAccountApi.update(editingId.value, payload);
    } else {
      await platformAccountApi.create({
        platform: form.value.platform,
        platform_user_id: form.value.platform_user_id,
        ...payload,
      });
    }
    dialog.value = false;
    await load();
  } catch (exc) {
    error.value = exc instanceof Error ? exc.message : String(exc);
  } finally {
    saving.value = false;
  }
}

async function remove(row: PlatformAccount): Promise<void> {
  if (!window.confirm(`删除 ${row.platform} / ${row.platform_user_id}？`)) {
    return;
  }
  try {
    await platformAccountApi.remove(row.id);
    await load();
  } catch (exc) {
    error.value = exc instanceof Error ? exc.message : String(exc);
  }
}

function changePage(delta: number): void {
  page.value = Math.max(1, page.value + delta);
  void load();
}

onMounted(async () => {
  await Promise.all([loadPermissions(), load()]);
});
</script>
