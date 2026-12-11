import { defineStore } from 'pinia';
import { platformAccountApi } from '@/api/platformAccounts';

export const usePermissionsStore = defineStore('permissions', {
  state: () => ({
    permissions: [] as string[],
    loaded: false,
  }),
  actions: {
    async load(): Promise<void> {
      try {
        this.permissions = await platformAccountApi.permissions();
      } catch {
        this.permissions = [];
      } finally {
        this.loaded = true;
      }
    },
    has(permission?: string): boolean {
      if (!permission) return true;
      return (
        this.permissions.includes('*') ||
        this.permissions.includes(permission)
      );
    },
  },
});
