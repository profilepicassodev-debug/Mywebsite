"use client"

import { useEffect, useState } from "react"
import { useSession } from "next-auth/react"
import { locationsApi } from "@/lib/services/api.service"
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select"
import { MapPin } from "lucide-react"
import { useRouter } from "next/navigation"

export function LocationSelector() {
  const { data: session } = useSession()
  const router = useRouter()
  const [locations, setLocations] = useState<any[]>([])
  const [selectedLocationId, setSelectedLocationId] = useState<string | null>(null)

  useEffect(() => {
    if (session?.user?.role === "super_admin") {
      fetchLocations()
    }
  }, [session])

  useEffect(() => {
    // Load selected location from localStorage
    const saved = localStorage.getItem("selectedLocationId")
    if (saved) {
      setSelectedLocationId(saved)
    }
  }, [])

  const fetchLocations = async () => {
    try {
      const response = await locationsApi.getAll()
      const data = Array.isArray(response?.data) 
        ? response.data 
        : (Array.isArray(response) ? response : [])
      setLocations(data)
    } catch (error) {
      console.error("Error fetching locations:", error)
    }
  }

  const handleLocationChange = (locationId: string) => {
    setSelectedLocationId(locationId)
    localStorage.setItem("selectedLocationId", locationId)
    // Optionally reload the page or update context
    router.refresh()
  }

  // Only show for superadmin
  if (session?.user?.role !== "super_admin") {
    return null
  }

  return (
    <div className="flex items-center gap-2 px-4 py-2 border-b border-gray-200/50">
      <MapPin className="h-4 w-4 text-gray-500" />
      <Select
        value={selectedLocationId || "all"}
        onValueChange={(value) => {
          if (value === "all") {
            localStorage.removeItem("selectedLocationId")
            setSelectedLocationId(null)
            router.refresh()
          } else {
            handleLocationChange(value)
          }
        }}
      >
        <SelectTrigger className="w-[200px]">
          <SelectValue placeholder="Select Location" />
        </SelectTrigger>
        <SelectContent>
          <SelectItem value="all">All Locations</SelectItem>
          {locations.map((location) => (
            <SelectItem key={location.id} value={location.id}>
              {location.name}
            </SelectItem>
          ))}
        </SelectContent>
      </Select>
    </div>
  )
}

