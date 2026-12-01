import { createContext, useContext, useEffect, useState, type ReactNode } from 'react';
import { apiGet, apiPost, setToken, getToken } from '@/lib/api';

export type UserRole = 'admin' | 'doctor' | 'nurse' | 'receptionist' | 'pharmacist' | 'lab_tech' | 'accountant' | 'patient';

export interface UserProfile {
  id: string;
  email: string;
  full_name: string;
  role: UserRole;
  department: string | null;
  phone: string | null;
  status: string;
}

interface AuthContextType {
  user: UserProfile | null;
  loading: boolean;
  signIn: (email: string, password: string) => Promise<{ error: string | null }>;
  signUp: (email: string, password: string, fullName: string, role: UserRole, phone?: string) => Promise<{ error: string | null }>;
  signOut: () => Promise<void>;
}

const AuthContext = createContext<AuthContextType | undefined>(undefined);

function isActive(profile: UserProfile) {
  return profile.status.trim().toLowerCase() === 'active';
}

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<UserProfile | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    let mounted = true;

    async function restoreSession() {
      if (!getToken()) {
        setLoading(false);
        return;
      }
      try {
        const profile = await apiGet<UserProfile>('/auth/me');
        if (!mounted) return;
        if (!isActive(profile)) {
          setToken(null);
          setUser(null);
        } else {
          setUser(profile);
        }
      } catch {
        setToken(null);
      } finally {
        if (mounted) setLoading(false);
      }
    }

    void restoreSession();
    return () => { mounted = false; };
  }, []);

  async function signIn(email: string, password: string) {
    try {
      const normalizedEmail = email.trim().toLowerCase();
      const res = await apiPost<{ token: string; user: UserProfile }>('/auth/login', {
        email: normalizedEmail,
        password,
      });
      setToken(res.token);
      if (!isActive(res.user)) {
        setToken(null);
        return { error: 'Your account is inactive. Please contact an administrator.' };
      }
      setUser(res.user);
      return { error: null };
    } catch (err) {
      return { error: err instanceof Error ? err.message : 'Unable to sign in. Please try again.' };
    }
  }

  async function signUp(email: string, password: string, fullName: string, _role: UserRole, phone?: string) {
    try {
      const normalizedEmail = email.trim().toLowerCase();
      const res = await apiPost<{ token: string; user: UserProfile }>('/auth/register', {
        email: normalizedEmail,
        password,
        fullName: fullName.trim(),
        phone: phone?.trim() || null,
      });
      setToken(res.token);
      setUser(res.user);
      return { error: null };
    } catch (err) {
      return { error: err instanceof Error ? err.message : 'Unable to create account. Please try again.' };
    }
  }

  async function signOut() {
    setToken(null);
    setUser(null);
  }

  return (
    <AuthContext.Provider value={{ user, loading, signIn, signUp, signOut }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error('useAuth must be used within AuthProvider');
  return ctx;
}
