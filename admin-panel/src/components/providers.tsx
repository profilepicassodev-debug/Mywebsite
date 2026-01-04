"use client"

import { QueryClient, QueryClientProvider } from "@tanstack/react-query"
import { ThemeProvider } from "next-themes"
import { SessionProvider } from "next-auth/react"
import { LocationProvider } from "@/contexts/LocationContext"
import { useState } from "react"

export function Providers({ children }: { children: React.ReactNode }) {
  const [queryClient] = useState(() => new QueryClient({
    defaultOptions: {
      queries: {
        staleTime: 30 * 1000, // 30 seconds - data is considered fresh for 30s
        gcTime: 5 * 60 * 1000, // 5 minutes - keep in cache (gcTime replaces cacheTime in React Query v5)
        refetchOnWindowFocus: true, // Refetch when window regains focus
        refetchOnReconnect: true, // Refetch when network reconnects
        retry: 1, // Retry failed requests once
      },
    },
  }))

  return (
    <SessionProvider 
      refetchInterval={0} // Disable automatic refetching - tokens last 24 hours, refresh handled by API interceptors
      refetchOnWindowFocus={true} // Refetch on window focus to keep session fresh when switching tabs
      refetchWhenOffline={false} // Don't refetch when coming back online
      basePath="/api/auth" // Ensure correct base path for NextAuth
    >
      <QueryClientProvider client={queryClient}>
        <ThemeProvider attribute="class" defaultTheme="light" enableSystem>
          <LocationProvider>
          {children}
          </LocationProvider>
        </ThemeProvider>
      </QueryClientProvider>
    </SessionProvider>
  )
}
