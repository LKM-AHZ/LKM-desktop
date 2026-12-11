import { apiV1Client } from './http';

export interface PlatformAccount {
  id: string;
  platform: string;
  platform_user_id: string;
  display_name?: string | null;
  role_name: string;
  status: string;
  bound_user_id?: string | null;
  created_by?: string | null;
  created_at?: string;
  updated_at?: string;
}

export interface PlatformAccountList {
  rows: PlatformAccount[];
  total: number;
}

export interface PlatformAccountInput {
  platform?: string;
  platform_user_id?: string;
  display_name?: string | null;
  role_name?: string;
  status?: string;
  bound_user_id?: string | null;
}

export const platformAccountApi = {
  async list(params: Record<string, unknown> = {}): Promise<PlatformAccountList> {
    const response = await apiV1Client.get<{ data: PlatformAccountList }>(
      '/platform-accounts',
      { params },
    );
    return response.data.data;
  },
  async create(body: PlatformAccountInput): Promise<PlatformAccount> {
    const response = await apiV1Client.post<{ data: PlatformAccount }>(
      '/platform-accounts',
      body,
    );
    return response.data.data;
  },
  async update(
    accountId: string,
    body: PlatformAccountInput,
  ): Promise<PlatformAccount> {
    const response = await apiV1Client.patch<{ data: PlatformAccount }>(
      `/platform-accounts/${accountId}`,
      body,
    );
    return response.data.data;
  },
  async remove(accountId: string): Promise<void> {
    await apiV1Client.delete(`/platform-accounts/${accountId}`);
  },
  async permissions(): Promise<string[]> {
    const response = await apiV1Client.get<{ permissions: string[] }>(
      '/auth/permissions',
    );
    return response.data.permissions ?? [];
  },
};
