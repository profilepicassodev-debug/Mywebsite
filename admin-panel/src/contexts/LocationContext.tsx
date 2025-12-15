"use client"

import React, { createContext, useContext, useState, useEffect, useMemo, useRef, ReactNode } from 'react'
import { useSession } from 'next-auth/react'
import { locationsApi } from '@/lib/services/api.service'

interface Location {
  id: string
  name: string
  city?: string
  state?: string
}

interface LocationContextType {
  selectedLocation: string | null
  setSelectedLocation: (locationId: string | null) => void
  locations: Location[]
  isLoading: boolean
  isSuperAdmin: boolean
  userLocationName: string | null
}

const LocationContext = createContext<LocationContextType | undefined>(undefined)

export function LocationProvider({ children }: { children: ReactNode }) {
  const { data: session, status } = useSession()
  const [selectedLocation, setSelectedLocationState] = useState<string | null>(null)
  const [locations, setLocations] = useState<Location[]>([])
  const [isLoading, setIsLoading] = useState(true)
  const hasFetchedRef = React.useRef(false)
  
  // Only check role once when session is loaded, not on every session update
  const isSuperAdmin = React.useMemo(() => {
    if (status !== 'authenticated') return false
    return session?.user?.role === 'super_admin' || session?.user?.role === 'superadmin'
  }, [status, session?.user?.role])

  // For location admins, automatically set their location_id
  useEffect(() => {
    if (status === 'authenticated' && session?.user?.role === 'admin' && session?.user?.location_id) {
      // Admin users are locked to their location
      setSelectedLocationState(session.user.location_id)
      localStorage.setItem('selectedLocationId', session.user.location_id)
    }
  }, [status, session?.user?.role, session?.user?.location_id])

  // Load selected location from localStorage on mount (only once) - for super admin only
  useEffect(() => {
    if (isSuperAdmin && !hasFetchedRef.current) {
      const saved = localStorage.getItem('selectedLocationId')
      if (saved && saved !== 'all') {
        setSelectedLocationState(saved)
      } else {
        setSelectedLocationState(null)
      }
    }
  }, [isSuperAdmin])

  // Fetch locations for super admin (only once)
  useEffect(() => {
    if (isSuperAdmin && !hasFetchedRef.current) {
      hasFetchedRef.current = true
      fetchLocations()
    } else if (!isSuperAdmin) {
      setIsLoading(false)
    }
  }, [isSuperAdmin])

  const fetchLocations = async () => {
    try {
      setIsLoading(true)
      const response = await locationsApi.getAll()
      const data = Array.isArray(response?.data) 
        ? response.data 
        : (Array.isArray(response) ? response : [])
      setLocations(data)
    } catch (error) {
      console.error('Error fetching locations:', error)
    } finally {
      setIsLoading(false)
    }
  }

  const setSelectedLocation = (locationId: string | null) => {
    setSelectedLocationState(locationId)
    if (locationId) {
      localStorage.setItem('selectedLocationId', locationId)
    } else {
      localStorage.removeItem('selectedLocationId')
    }
  }

  // Get user's location name
  const userLocationName = useMemo(() => {
    if (status !== 'authenticated' || !session?.user?.location_id) return null
    const userLocationId = session.user.location_id
    const location = locations.find(l => l.id === userLocationId)
    return location?.name || null
  }, [status, session?.user?.location_id, locations])

  return (
    <LocationContext.Provider
      value={{
        selectedLocation,
        setSelectedLocation,
        locations,
        isLoading,
        isSuperAdmin,
        userLocationName,
      }}
    >
      {children}
    </LocationContext.Provider>
  )
}

export function useLocation() {
  const context = useContext(LocationContext)
  if (context === undefined) {
    throw new Error('useLocation must be used within a LocationProvider')
  }
  return context
}
