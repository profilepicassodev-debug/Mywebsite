'use client';

import { ReactNode } from 'react';

interface DashboardLoaderProps {
  isLoading: boolean;
  children: ReactNode;
  minLoadTime?: number; // Deprecated - kept for backwards compatibility
}

/**
 * Simplified DashboardLoader - removed video and artificial delays
 * Now just a pass-through wrapper for instant loading
 */
export function DashboardLoader({ children }: DashboardLoaderProps) {
  return <>{children}</>;
}

