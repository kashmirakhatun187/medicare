const API_URL = import.meta.env.VITE_API_URL || '/api';

let authToken: string | null = localStorage.getItem('auth_token');

export function setToken(token: string | null) {
  authToken = token;
  if (token) localStorage.setItem('auth_token', token);
  else localStorage.removeItem('auth_token');
}

export function getToken() {
  return authToken;
}

export class ApiError extends Error {
  status: number;
  constructor(message: string, status: number) {
    super(message);
    this.status = status;
  }
}

async function request<T>(path: string, options: RequestInit = {}): Promise<T> {
  const headers: Record<string, string> = {
    'Content-Type': 'application/json',
    ...(options.headers as Record<string, string>),
  };
  if (authToken) headers['Authorization'] = `Bearer ${authToken}`;

  const res = await fetch(`${API_URL}${path}`, { ...options, headers });
  const text = await res.text();
  const data = text ? JSON.parse(text) : null;

  if (!res.ok) {
    throw new ApiError(data?.error || `Request failed (${res.status})`, res.status);
  }
  return data as T;
}

// Supabase-style helper so existing page code keeps working with minimal change:
// supabase.from('patients').select() -> api.from('patients').select()
// .eq('x', v).single() / .maybeSingle() / .insert(obj) / .update(obj).eq() / .delete().eq()
function buildQueryChain<T>(path: string, params: URLSearchParams, isSingle = false) {
  const qs = params.toString();
  const fullPath = qs ? `${path}?${qs}` : path;

  type Result = { data: T | null; error: { message: string } | null };

  const execute = async (method: string, body?: unknown): Promise<Result> => {
    try {
      const data = await request<T>(fullPath, { method, body: body ? JSON.stringify(body) : undefined });
      return { data, error: null };
    } catch (err) {
      return { data: null, error: { message: err instanceof Error ? err.message : 'Request failed' } };
    }
  };

  return {
    select(_columns?: string) {
      return execute('GET');
    },
    insert(body: Record<string, unknown> | Record<string, unknown>[]) {
      return execute('POST', body);
    },
    update(body: Record<string, unknown>) {
      return {
        async eq(col: string, val: unknown): Promise<Result> {
          params.set(col, String(val));
          const q = params.toString();
          try {
            const data = await request<T>(q ? `${path}?${q}` : path, { method: 'PUT', body: JSON.stringify(body) });
            return { data, error: null };
          } catch (err) {
            return { data: null, error: { message: err instanceof Error ? err.message : 'Request failed' } };
          }
        },
      };
    },
    delete() {
      return {
        async eq(col: string, val: unknown): Promise<Result> {
          params.set(col, String(val));
          const q = params.toString();
          try {
            const data = await request<{ ok: boolean }>(q ? `${path}?${q}` : path, { method: 'DELETE' });
            return { data, error: null };
          } catch (err) {
            return { data: null, error: { message: err instanceof Error ? err.message : 'Request failed' } };
          }
        },
      };
    },
    eq(col: string, val: unknown) {
      params.set(col, String(val));
      return buildQueryChain<T>(path, params, isSingle);
    },
    order(_col: string, _opts?: { ascending?: boolean }) {
      return buildQueryChain<T>(path, params, isSingle);
    },
    limit(n: number) {
      params.set('limit', String(n));
      return buildQueryChain<T>(path, params, isSingle);
    },
    async single(): Promise<Result> {
      try {
        const data = await request<T>(fullPath, { method: 'GET' });
        return { data, error: null };
      } catch (err) {
        return { data: null, error: { message: err instanceof Error ? err.message : 'Request failed' } };
      }
    },
    async maybeSingle(): Promise<Result> {
      try {
        const data = await request<T>(fullPath, { method: 'GET' });
        return { data, error: null };
      } catch {
        return { data: null, error: null };
      }
    },
    async then(resolve?: (r: Result) => unknown, reject?: (e: unknown) => unknown) {
      const result = await execute('GET');
      if (resolve) return resolve(result);
      return result;
    },
  };
}

export const api = {
  from(table: string) {
    return buildQueryChain<unknown>(`/${table}`, new URLSearchParams());
  },
};

// Raw fetch helpers for pages that need full control
export const apiGet = <T>(path: string) => request<T>(path, { method: 'GET' });
export const apiPost = <T>(path: string, body: unknown) =>
  request<T>(path, { method: 'POST', body: JSON.stringify(body) });
export const apiPut = <T>(path: string, body: unknown) =>
  request<T>(path, { method: 'PUT', body: JSON.stringify(body) });
export const apiDelete = <T>(path: string) => request<T>(path, { method: 'DELETE' });
export { API_URL };
