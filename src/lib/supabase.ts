// Compatibility shim: all pages still call `supabase.from(...)`.
// This re-exports the Express-backed api client, which speaks the same
// query-builder shape (select/insert/update/delete/eq/single).
import { api } from '@/lib/api';

export const supabase = {
  from: (table: string) => api.from(table),
  async rpc(fn: string) {
    // ID/number generators are handled server-side now; return null and let
    // the backend fill defaults where supported.
    return { data: null, error: null };
  },
};
