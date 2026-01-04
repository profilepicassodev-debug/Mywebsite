import { useQuery, UseQueryOptions } from "@tanstack/react-query"
import { useSession } from "next-auth/react"

/**
 * Reusable hook for real-time data fetching with React Query
 * Automatically handles polling, caching, and error handling
 * 
 * @param queryKey - Unique key for the query
 * @param queryFn - Function that fetches the data
 * @param options - Additional React Query options
 * @returns Query result with real-time polling enabled
 */
export function useRealtimeQuery<TData = unknown, TError = unknown>(
  queryKey: (string | number | boolean | null | undefined)[],
  queryFn: () => Promise<TData>,
  options?: Omit<UseQueryOptions<TData, TError>, 'queryKey' | 'queryFn'>
) {
  const { status } = useSession()

  return useQuery<TData, TError>({
    queryKey,
    queryFn,
    enabled: status === "authenticated" && (options?.enabled !== false),
    refetchInterval: 10000, // Poll every 10 seconds for real-time updates
    refetchIntervalInBackground: true, // Continue polling even when tab is in background
    staleTime: 5 * 1000, // Consider data stale after 5 seconds
    gcTime: 5 * 60 * 1000, // Keep in cache for 5 minutes (gcTime replaces cacheTime in React Query v5)
    refetchOnWindowFocus: true, // Refetch when window regains focus
    refetchOnReconnect: true, // Refetch when network reconnects
    retry: 1, // Retry failed requests once
    ...options, // Allow overriding defaults
  })
}

