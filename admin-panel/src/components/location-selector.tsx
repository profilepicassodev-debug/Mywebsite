"use client"

import { useLocation } from "@/contexts/LocationContext"
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select"
import { MapPin, Globe } from "lucide-react"
import { useRouter } from "next/navigation"

export function LocationSelector() {
  const { selectedLocation, setSelectedLocation, locations, isLoading, isSuperAdmin } = useLocation()
  const router = useRouter()

  // Only show for superadmin
  if (!isSuperAdmin) {
    return null
  }

  const handleLocationChange = (value: string) => {
    if (value === "all") {
      setSelectedLocation(null)
    } else {
      setSelectedLocation(value)
    }
    // Don't refresh - let the LocationContext handle updates
    // router.refresh() causes infinite refresh loops
  }

  const currentLocationName = selectedLocation 
    ? locations.find(l => l.id === selectedLocation)?.name || 'All Locations'
    : 'All Locations'

  return (
    <div className="flex items-center gap-2 px-4 py-2 border-b border-gray-200/50 glass-card-subtle rounded-lg">
      {selectedLocation ? (
        <MapPin className="h-4 w-4 text-[#5FB8E8]" />
      ) : (
        <Globe className="h-4 w-4 text-[#5FB8E8]" />
      )}
      <Select
        value={selectedLocation || "all"}
        onValueChange={handleLocationChange}
        disabled={isLoading}
      >
        <SelectTrigger className="w-[200px] border-2 border-gray-200 bg-white/50 backdrop-blur-sm">
          <SelectValue placeholder={isLoading ? "Loading..." : "Select Location"} />
        </SelectTrigger>
        <SelectContent>
          <SelectItem value="all">All Locations</SelectItem>
          {locations.map((location) => (
            <SelectItem key={location.id} value={location.id}>
              {location.name} {location.city && `(${location.city})`}
            </SelectItem>
          ))}
        </SelectContent>
      </Select>
    </div>
  )
}

