"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { locationsApi } from "@/lib/services/api.service"
import { Building2, Plus, Edit, Trash2, MapPin, Phone, Mail, CheckCircle2, XCircle } from "lucide-react"
import { Button } from "@/components/ui/button"
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from "@/components/ui/dialog"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"

interface Location {
  id: string;
  name: string;
  address: string;
  city: string;
  state?: string;
  country: string;
  phone?: string;
  email?: string;
  is_active: boolean;
  created_at?: string;
  updated_at?: string;
}

export default function LocationsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [locations, setLocations] = useState<Location[]>([])
  const [loading, setLoading] = useState(true)
  const [isDialogOpen, setIsDialogOpen] = useState(false)
  const [editingLocation, setEditingLocation] = useState<Location | null>(null)
  const [formData, setFormData] = useState({
    name: "",
    address: "",
    city: "",
    state: "",
    country: "India",
    phone: "",
    email: "",
    is_active: true,
  })

  useEffect(() => {
    if (status === "loading") return
    
    if (status === "unauthenticated") {
      router.push("/login")
      return
    }
    
    if (!['admin', 'super_admin', 'superadmin'].includes(session?.user?.role || '')) {
      router.push("/admin/dashboard")
      return
    }
    
    fetchLocations()
  }, [session, status, router])

  const fetchLocations = async () => {
    try {
      setLoading(true)
      const response = await locationsApi.getAll()
      const data = Array.isArray(response?.data) 
        ? response.data 
        : (Array.isArray(response) ? response : [])
      setLocations(data)
    } catch (error: any) {
      console.error("Error fetching locations:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch locations")
    } finally {
      setLoading(false)
    }
  }

  const handleCreate = () => {
    setEditingLocation(null)
    setFormData({
      name: "",
      address: "",
      city: "",
      state: "",
      country: "India",
      phone: "",
      email: "",
      is_active: true,
    })
    setIsDialogOpen(true)
  }

  const handleEdit = (location: Location) => {
    setEditingLocation(location)
    setFormData({
      name: location.name,
      address: location.address,
      city: location.city,
      state: location.state || "",
      country: location.country || "India",
      phone: location.phone || "",
      email: location.email || "",
      is_active: location.is_active,
    })
    setIsDialogOpen(true)
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      if (editingLocation) {
        await locationsApi.update(editingLocation.id, formData)
        toast.success("Location updated successfully")
      } else {
        await locationsApi.create(formData)
        toast.success("Location created successfully")
      }
      setIsDialogOpen(false)
      fetchLocations()
    } catch (error: any) {
      console.error("Error saving location:", error)
      toast.error(error?.response?.data?.message || "Failed to save location")
    }
  }

  const handleDelete = async (id: string) => {
    if (!confirm("Are you sure you want to delete this location? This action cannot be undone.")) {
      return
    }
    try {
      await locationsApi.delete(id)
      toast.success("Location deleted successfully")
      fetchLocations()
    } catch (error: any) {
      console.error("Error deleting location:", error)
      toast.error(error?.response?.data?.message || "Failed to delete location")
    }
  }

  if (loading) {
    return (
      <div className="p-6 min-h-screen flex items-center justify-center">
        <div className="glass-card-premium p-8 rounded-2xl border-2 border-white/60">
          <div className="flex flex-col items-center gap-4">
            <div className="h-12 w-12 rounded-xl glass-card-subtle flex items-center justify-center border-2 border-[#87CEEB]/40 animate-pulse">
              <Building2 className="h-6 w-6 text-[#87CEEB]" />
            </div>
            <p className="text-gray-600 font-bold">Loading locations...</p>
          </div>
        </div>
      </div>
    )
  }

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up min-h-screen">
      {/* Header Section */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div className="relative flex-1 min-w-0">
          <div className="absolute top-0 right-0 w-24 sm:w-32 h-24 sm:h-32 gradient-orb-blue opacity-30"></div>
          <div className="relative z-10">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight mb-2 leading-tight truncate">Locations</h1>
            <p className="text-sm sm:text-base text-gray-600 font-semibold">
              Manage gym locations across your organization
            </p>
          </div>
        </div>
        {['admin', 'super_admin', 'superadmin'].includes(session?.user?.role || '') && (
          <button 
            onClick={handleCreate} 
            className="btn-glass-primary flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
          >
            <Plus className="mr-2 h-4 w-4 sm:h-5 sm:w-5" />
            Add Location
          </button>
        )}
      </div>

      {/* Locations Grid */}
      <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-3 auto-rows-fr">
        {locations.map((location) => (
          <div 
            key={location.id} 
            className="glass-card-premium p-6 rounded-2xl cursor-pointer transition-all duration-300 hover:shadow-2xl hover:scale-[1.02] hover:-translate-y-1 group relative overflow-hidden border-2 border-white/60 h-full flex flex-col"
          >
            {/* Gradient orb background */}
            <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-40 group-hover:opacity-60 transition-opacity"></div>

            {/* Shimmer effect */}
            <div className="absolute inset-0 bg-gradient-to-r from-transparent via-white/20 to-transparent -translate-x-full group-hover:translate-x-full transition-transform duration-1000"></div>

            <div className="relative z-10 flex-1 flex flex-col">
              {/* Header */}
              <div className="flex items-start justify-between mb-5">
                <div className="flex items-start gap-3 flex-1 min-w-0">
                  <div className="h-12 w-12 rounded-xl glass-card-subtle flex items-center justify-center border-2 border-[#87CEEB]/40 group-hover:border-[#87CEEB]/60 transition-all group-hover:scale-110 group-hover:rotate-6 flex-shrink-0">
                    <MapPin className="h-6 w-6 text-[#87CEEB] group-hover:scale-110 transition-transform" />
                  </div>
                  <div className="flex-1 min-w-0">
                    <h3 className="font-black text-gray-900 text-lg group-hover:text-[#87CEEB] transition-colors mb-1 truncate">
                      {location.name}
                    </h3>
                    <div className="flex items-center gap-2">
                      {location.is_active ? (
                        <span className="inline-flex items-center gap-1 px-2 py-0.5 rounded-lg bg-green-100/80 border border-green-300/50">
                          <CheckCircle2 className="h-3 w-3 text-green-600" />
                          <span className="text-xs font-bold text-green-700">Active</span>
                        </span>
                      ) : (
                        <span className="inline-flex items-center gap-1 px-2 py-0.5 rounded-lg bg-gray-100/80 border border-gray-300/50">
                          <XCircle className="h-3 w-3 text-gray-500" />
                          <span className="text-xs font-bold text-gray-600">Inactive</span>
                        </span>
                      )}
                    </div>
                  </div>
                </div>
                <div className="flex gap-2 flex-shrink-0">
                  {(['super_admin', 'superadmin'].includes(session?.user?.role || '') || 
                    (session?.user?.role === "admin" && session?.user?.location_id === location.id)) && (
                    <>
                      <button
                        onClick={(e) => {
                          e.stopPropagation()
                          handleEdit(location)
                        }}
                        className="h-8 w-8 rounded-lg glass-card-subtle flex items-center justify-center border border-gray-200/50 hover:border-[#87CEEB]/50 hover:bg-[#87CEEB]/10 transition-all group/btn"
                      >
                        <Edit className="h-4 w-4 text-gray-600 group-hover/btn:text-[#87CEEB] transition-colors" />
                      </button>
                      {['super_admin', 'superadmin'].includes(session?.user?.role || '') && (
                        <button
                          onClick={(e) => {
                            e.stopPropagation()
                            handleDelete(location.id)
                          }}
                          className="h-8 w-8 rounded-lg glass-card-subtle flex items-center justify-center border border-red-200/50 hover:border-red-400/50 hover:bg-red-50/50 transition-all group/btn"
                        >
                          <Trash2 className="h-4 w-4 text-red-500 group-hover/btn:text-red-600 transition-colors" />
                        </button>
                      )}
                    </>
                  )}
                </div>
              </div>

              {/* Content */}
              <div className="space-y-4 flex-1">
                {/* Address */}
                <div className="glass-card-subtle p-4 rounded-xl border-2 border-gray-100/50 hover:border-[#87CEEB]/30 transition-all">
                  <div className="flex items-start gap-2">
                    <MapPin className="h-4 w-4 text-gray-400 mt-0.5 flex-shrink-0" />
                    <div className="flex-1 min-w-0">
                      <p className="text-xs font-bold text-gray-500 uppercase tracking-wide mb-1">Address</p>
                      <p className="text-sm text-gray-700 font-semibold leading-relaxed">
                        {location.address}, {location.city}
                        {location.state && `, ${location.state}`}
                      </p>
                      <p className="text-sm text-gray-600 font-medium mt-1">{location.country}</p>
                    </div>
                  </div>
                </div>

                {/* Contact Info */}
                <div className="space-y-2">
                  {location.phone && (
                    <div className="glass-card-subtle p-3 rounded-xl border border-gray-100/50 hover:border-[#87CEEB]/30 transition-all flex items-center gap-3">
                      <div className="h-8 w-8 rounded-lg glass-card-subtle flex items-center justify-center border border-gray-200/50">
                        <Phone className="h-4 w-4 text-gray-500" />
                      </div>
                      <div className="flex-1 min-w-0">
                        <p className="text-xs font-bold text-gray-500 uppercase tracking-wide">Phone</p>
                        <p className="text-sm text-gray-700 font-semibold truncate">{location.phone}</p>
                      </div>
                    </div>
                  )}
                  {location.email && (
                    <div className="glass-card-subtle p-3 rounded-xl border border-gray-100/50 hover:border-[#87CEEB]/30 transition-all flex items-center gap-3">
                      <div className="h-8 w-8 rounded-lg glass-card-subtle flex items-center justify-center border border-gray-200/50">
                        <Mail className="h-4 w-4 text-gray-500" />
                      </div>
                      <div className="flex-1 min-w-0">
                        <p className="text-xs font-bold text-gray-500 uppercase tracking-wide">Email</p>
                        <p className="text-sm text-gray-700 font-semibold truncate">{location.email}</p>
                      </div>
                    </div>
                  )}
                </div>
              </div>
            </div>
          </div>
        ))}
      </div>

      {/* Empty State */}
      {locations.length === 0 && (
        <div className="glass-card-premium rounded-2xl p-12 border-2 border-dashed border-gray-200/50 relative overflow-hidden">
          <div className="absolute top-0 right-0 w-40 h-40 gradient-orb-blue opacity-20"></div>
          <div className="relative z-10 flex flex-col items-center justify-center">
            <div className="h-20 w-20 rounded-2xl glass-card-subtle flex items-center justify-center mb-6 border-2 border-gray-200/50">
              <Building2 className="h-10 w-10 text-gray-400" />
            </div>
            <p className="text-gray-600 font-black text-xl mb-2">No locations found</p>
            <p className="text-gray-500 font-medium text-sm mb-6 text-center max-w-md">
              Get started by adding your first gym location to manage members, staff, and operations.
            </p>
            {['admin', 'super_admin', 'superadmin'].includes(session?.user?.role || '') && (
              <button 
                onClick={handleCreate} 
                className="btn-glass-primary flex items-center"
              >
                <Plus className="mr-2 h-5 w-5" />
                Create First Location
              </button>
            )}
          </div>
        </div>
      )}

      <Dialog open={isDialogOpen} onOpenChange={setIsDialogOpen}>
        <DialogContent className="max-w-2xl max-h-[90vh] overflow-y-auto glass-card-premium border-2 border-white/60 rounded-2xl">
          <DialogHeader className="relative">
            <div className="absolute top-0 right-0 w-24 h-24 gradient-orb-blue opacity-30"></div>
            <DialogTitle className="text-2xl font-black text-gray-900 relative z-10">
              {editingLocation ? "Edit Location" : "Create New Location"}
            </DialogTitle>
            <DialogDescription className="text-gray-600 font-medium relative z-10">
              {editingLocation 
                ? "Update the location details below."
                : "Fill in the details to create a new gym location."}
            </DialogDescription>
          </DialogHeader>
          <form onSubmit={handleSubmit} className="relative z-10">
            <div className="grid gap-5 py-4">
              <div className="grid gap-2">
                <Label htmlFor="name" className="text-sm font-bold text-gray-700">Location Name *</Label>
                <Input
                  id="name"
                  value={formData.name}
                  onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                  required
                  className="glass-input rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60"
                  placeholder="Enter location name"
                />
              </div>
              <div className="grid gap-2">
                <Label htmlFor="address" className="text-sm font-bold text-gray-700">Address *</Label>
                <Input
                  id="address"
                  value={formData.address}
                  onChange={(e) => setFormData({ ...formData, address: e.target.value })}
                  required
                  className="glass-input rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60"
                  placeholder="Enter full address"
                />
              </div>
              <div className="grid grid-cols-2 gap-4">
                <div className="grid gap-2">
                  <Label htmlFor="city" className="text-sm font-bold text-gray-700">City *</Label>
                  <Input
                    id="city"
                    value={formData.city}
                    onChange={(e) => setFormData({ ...formData, city: e.target.value })}
                    required
                    className="glass-input rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60"
                    placeholder="Enter city"
                  />
                </div>
                <div className="grid gap-2">
                  <Label htmlFor="state" className="text-sm font-bold text-gray-700">State</Label>
                  <Input
                    id="state"
                    value={formData.state}
                    onChange={(e) => setFormData({ ...formData, state: e.target.value })}
                    className="glass-input rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60"
                    placeholder="Enter state"
                  />
                </div>
              </div>
              <div className="grid gap-2">
                <Label htmlFor="country" className="text-sm font-bold text-gray-700">Country *</Label>
                <Input
                  id="country"
                  value={formData.country}
                  onChange={(e) => setFormData({ ...formData, country: e.target.value })}
                  required
                  className="glass-input rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60"
                  placeholder="Enter country"
                />
              </div>
              <div className="grid grid-cols-2 gap-4">
                <div className="grid gap-2">
                  <Label htmlFor="phone" className="text-sm font-bold text-gray-700">Phone</Label>
                  <Input
                    id="phone"
                    type="tel"
                    value={formData.phone}
                    onChange={(e) => setFormData({ ...formData, phone: e.target.value })}
                    className="glass-input rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60"
                    placeholder="Enter phone number"
                  />
                </div>
                <div className="grid gap-2">
                  <Label htmlFor="email" className="text-sm font-bold text-gray-700">Email</Label>
                  <Input
                    id="email"
                    type="email"
                    value={formData.email}
                    onChange={(e) => setFormData({ ...formData, email: e.target.value })}
                    className="glass-input rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60"
                    placeholder="Enter email address"
                  />
                </div>
              </div>
              <div className="glass-card-subtle p-4 rounded-xl border-2 border-gray-100/50 flex items-center gap-3">
                <input
                  type="checkbox"
                  id="is_active"
                  checked={formData.is_active}
                  onChange={(e) => setFormData({ ...formData, is_active: e.target.checked })}
                  className="h-5 w-5 rounded border-2 border-gray-300 checked:bg-[#87CEEB] checked:border-[#87CEEB] focus:ring-2 focus:ring-[#87CEEB]/20 transition-all"
                />
                <Label htmlFor="is_active" className="text-sm font-bold text-gray-700 cursor-pointer">
                  Location is active
                </Label>
              </div>
            </div>
            <DialogFooter className="gap-3 mt-6">
              <Button 
                type="button" 
                variant="outline" 
                onClick={() => setIsDialogOpen(false)}
                className="glass-card-subtle rounded-xl border-2 border-gray-200/50 hover:border-gray-300/50 font-bold px-6 py-2"
              >
                Cancel
              </Button>
              <Button 
                type="submit"
                className="btn-glass-primary flex items-center"
              >
                {editingLocation ? "Update Location" : "Create Location"}
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>
    </div>
  )
}

