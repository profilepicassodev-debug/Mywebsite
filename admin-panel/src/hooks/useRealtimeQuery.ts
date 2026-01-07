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
    refetchInterval: false, // Disable auto-polling - use manual refresh instead
    refetchIntervalInBackground: false, // Disable background polling
    staleTime: 30 * 1000, // Consider data stale after 30 seconds (reduced overhead)
    gcTime: 10 * 60 * 1000, // Keep in cache for 10 minutes
    refetchOnWindowFocus: true, // Refetch when window regains focus
    refetchOnReconnect: true, // Refetch when network reconnects
    retry: 1, // Retry failed requests once
    ...options, // Allow overriding defaults
  })
}

