import { useMemo, useState } from 'react';
import type { UserRole } from '../types/domain';

export function useAuth() {
  const [role, setRole] = useState<UserRole | null>(null);

  return useMemo(
    () => ({
      role,
      isClient: role === 'client',
      isCFP: role === 'cfp',
      setRole,
    }),
    [role],
  );
}
