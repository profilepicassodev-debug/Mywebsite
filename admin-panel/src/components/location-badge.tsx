"use client"

import { useEffect, useState } from "react"
import { useSession } from "next-auth/react"
import { locationsApi } from "@/lib/services/api.service"
import { MapPin } from "lucide-react"
import { Badge } from "@/components/ui/badge"

export function LocationBadge() {
  const { data: session } = useSession()
  const [locationName, setLocationName] = useState<string | null>(null)

  useEffect(() => {
    if (!session?.user) return

    const userLocationId = (session.user as any)?.location_id

    // Superadmin doesn't have a specific location
    if (session.user.role === "super_admin" || !userLocationId) {
      setLocationName(null)
      return
    }

    // Fetch location name
    const fetchLocation = async () => {
      try {
        const response = await locationsApi.getById(userLocationId)
        const location = response?.data || response
        if (location?.name) {
          setLocationName(location.name)
        }
      } catch (error) {
        console.error("Error fetching location:", error)
      }
    }

    fetchLocation()
  }, [session])

  if (!locationName || session?.user?.role === "super_admin") {
    return null
  }

  return (
    <Badge variant="outline" className="flex items-center gap-1">
      <MapPin className="h-3 w-3" />
      <span className="text-xs">{locationName}</span>
    </Badge>
  )
}

