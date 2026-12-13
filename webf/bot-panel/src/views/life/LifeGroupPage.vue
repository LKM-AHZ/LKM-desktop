<template>
  <div class="life-group">
    <!-- Keyed by group: the four group routes reuse this instance, and Vuetify's
         tab group crashes when its items are patched in place on a group switch. -->
    <v-tabs
      :key="props.group"
      v-model="tab"
      density="compact"
      show-arrows
      class="life-group-tabs"
    >
      <v-tab v-for="item in tabs" :key="item.key" :value="item.key">
        {{ item.label }}
      </v-tab>
    </v-tabs>
    <v-divider />
    <component :is="activeComponent" v-if="activeComponent" />
  </div>
</template>

<script setup lang="ts">
import { computed, defineAsyncComponent, ref, watch, type Component } from 'vue';
import { useI18n } from '@/i18n/composables';

type LifeGroup = 'memory' | 'style' | 'activity' | 'runtime';

const props = defineProps<{ group: LifeGroup }>();

const groups: Record<LifeGroup, { key: string; label: string; component: Component }[]> = {
  memory: [
    {
      key: 'memory',
      label: 'core.navigation.life.memory',
      component: defineAsyncComponent(() => import('./LifeMemoryPage.vue')),
    },
    {
      key: 'people',
      label: 'core.navigation.life.people',
      component: defineAsyncComponent(() => import('./LifePeoplePage.vue')),
    },
  ],
  style: [
    {
      key: 'persona',
      label: 'core.navigation.life.persona',
      component: defineAsyncComponent(() => import('./LifePersonaPage.vue')),
    },
    {
      key: 'expressions',
      label: 'core.navigation.life.expressions',
      component: defineAsyncComponent(() => import('./LifeExpressionsPage.vue')),
    },
    {
      key: 'jargon',
      label: 'core.navigation.life.jargon',
      component: defineAsyncComponent(() => import('./LifeJargonPage.vue')),
    },
    {
      key: 'emojis',
      label: 'core.navigation.life.emojis',
      component: defineAsyncComponent(() => import('./LifeEmojiPage.vue')),
    },
  ],
  activity: [
    {
      key: 'messages',
      label: 'core.navigation.life.messages',
      component: defineAsyncComponent(() => import('./LifeMessagesPage.vue')),
    },
    {
      key: 'focus',
      label: 'core.navigation.life.focus',
      component: defineAsyncComponent(() => import('./LifeFocusPage.vue')),
    },
    {
      key: 'monitor',
      label: 'core.navigation.life.monitor',
      component: defineAsyncComponent(() => import('./LifeMonitorPage.vue')),
    },
  ],
  runtime: [
    {
      key: 'rollout',
      label: 'core.navigation.life.rollout',
      component: defineAsyncComponent(() => import('./LifeRolloutPage.vue')),
    },
    {
      key: 'config',
      label: 'core.navigation.life.config',
      component: defineAsyncComponent(() => import('./LifeConfigPage.vue')),
    },
    {
      key: 'migration',
      label: 'core.navigation.life.migration',
      component: defineAsyncComponent(() => import('./LifeMigrationPage.vue')),
    },
  ],
};

const { t } = useI18n();
const tab = ref('');

watch(
  () => props.group,
  (group) => {
    tab.value = groups[group]?.[0]?.key ?? '';
  },
  { immediate: true },
);

const tabs = computed(() =>
  (groups[props.group] ?? []).map((item) => ({ key: item.key, label: t(item.label) })),
);
const activeComponent = computed(() =>
  groups[props.group]?.find((item) => item.key === tab.value)?.component,
);
</script>

<style scoped>
.life-group-tabs {
  padding: 8px 12px 0;
  background: rgb(var(--v-theme-surface));
}
</style>
