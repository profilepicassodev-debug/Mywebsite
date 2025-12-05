"use client"

import React, { createContext, useContext, useState, useEffect, ReactNode } from 'react'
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
}

const LocationContext = createContext<LocationContextType | undefined>(undefined)

export function LocationProvider({ children }: { children: ReactNode }) {
  const { data: session } = useSession()
  const [selectedLocation, setSelectedLocationState] = useState<string | null>(null)
  const [locations, setLocations] = useState<Location[]>([])
  const [isLoading, setIsLoading] = useState(true)
  
  const isSuperAdmin = session?.user?.role === 'super_admin' || session?.user?.role === 'superadmin'

  // Load selected location from localStorage on mount
  useEffect(() => {
    if (isSuperAdmin) {
      const saved = localStorage.getItem('selectedLocationId')
      if (saved && saved !== 'all') {
        setSelectedLocationState(saved)
      } else {
        setSelectedLocationState(null)
      }
    }
  }, [isSuperAdmin])

  // Fetch locations for super admin
  useEffect(() => {
    if (isSuperAdmin) {
      fetchLocations()
    } else {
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

  return (
    <LocationContext.Provider
      value={{
        selectedLocation,
        setSelectedLocation,
        locations,
        isLoading,
        isSuperAdmin,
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
