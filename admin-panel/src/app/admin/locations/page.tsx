"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { locationsApi } from "@/lib/services/api.service"
import { Building2, Plus, Edit, Trash2, MapPin } from "lucide-react"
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
import { CardHeader, CardTitle, CardContent } from "@/components/ui/card"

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
      <div className="p-6">
        <div className="text-center">Loading...</div>
      </div>
    )
  }

  return (
    <div className="space-y-6 p-6 animate-fade-in-up">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-black text-gray-900 tracking-tight">Locations</h1>
          <p className="text-base text-gray-600 font-semibold">
            Manage gym locations across your organization
          </p>
        </div>
        {['admin', 'super_admin', 'superadmin'].includes(session?.user?.role || '') && (
          <Button onClick={handleCreate} className="btn-glass-primary font-bold">
            <Plus className="mr-2 h-4 w-4" />
            Add Location
          </Button>
        )}
      </div>

      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
        {locations.map((location) => (
          <div key={location.id} className="glass-card-strong rounded-2xl p-6 hover:scale-[1.02] transition-all duration-300">
            <CardHeader>
              <div className="flex items-center justify-between">
                <CardTitle className="flex items-center gap-2">
                  <MapPin className="h-5 w-5" />
                  {location.name}
                </CardTitle>
                <div className="flex gap-2">
                  {(['super_admin', 'superadmin'].includes(session?.user?.role || '') || 
                    (session?.user?.role === "admin" && session?.user?.location_id === location.id)) && (
                    <>
                      <Button
                        variant="ghost"
                        size="sm"
                        onClick={() => handleEdit(location)}
                      >
                        <Edit className="h-4 w-4" />
                      </Button>
                      {['super_admin', 'superadmin'].includes(session?.user?.role || '') && (
                        <Button
                          variant="ghost"
                          size="sm"
                          onClick={() => handleDelete(location.id)}
                        >
                          <Trash2 className="h-4 w-4 text-destructive" />
                        </Button>
                      )}
                    </>
                  )}
                </div>
              </div>
            </CardHeader>
            <CardContent>
              <div className="space-y-2">
                <div>
                  <p className="text-sm font-medium">Address</p>
                  <p className="text-sm text-muted-foreground">
                    {location.address}, {location.city}
                    {location.state && `, ${location.state}`}
                  </p>
                  <p className="text-sm text-muted-foreground">{location.country}</p>
                </div>
                {location.phone && (
                  <div>
                    <p className="text-sm font-medium">Phone</p>
                    <p className="text-sm text-muted-foreground">{location.phone}</p>
                  </div>
                )}
                {location.email && (
                  <div>
                    <p className="text-sm font-medium">Email</p>
                    <p className="text-sm text-muted-foreground">{location.email}</p>
                  </div>
                )}
                <div className="flex items-center gap-2">
                  <span className="text-sm font-medium">Status:</span>
                  <span className={`text-sm ${location.is_active ? 'text-green-600' : 'text-gray-500'}`}>
                    {location.is_active ? 'Active' : 'Inactive'}
                  </span>
                </div>
              </div>
            </CardContent>
          </div>
        ))}
      </div>

      {locations.length === 0 && (
        <div className="glass-card-strong rounded-2xl p-12">
          <div className="flex flex-col items-center justify-center">
            <div className="h-16 w-16 rounded-2xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-lg mb-4">
              <Building2 className="h-8 w-8 text-white" />
            </div>
            <p className="text-gray-600 font-semibold mb-2">No locations found</p>
            {['admin', 'super_admin', 'superadmin'].includes(session?.user?.role || '') && (
              <Button onClick={handleCreate} className="btn-glass-primary mt-4">
                <Plus className="mr-2 h-4 w-4" />
                Create First Location
              </Button>
            )}
          </div>
        </div>
      )}

      <Dialog open={isDialogOpen} onOpenChange={setIsDialogOpen}>
        <DialogContent className="max-w-2xl max-h-[90vh] overflow-y-auto">
          <DialogHeader>
            <DialogTitle>
              {editingLocation ? "Edit Location" : "Create New Location"}
            </DialogTitle>
            <DialogDescription>
              {editingLocation 
                ? "Update the location details below."
                : "Fill in the details to create a new gym location."}
            </DialogDescription>
          </DialogHeader>
          <form onSubmit={handleSubmit}>
            <div className="grid gap-4 py-4">
              <div className="grid gap-2">
                <Label htmlFor="name">Location Name *</Label>
                <Input
                  id="name"
                  value={formData.name}
                  onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                  required
                />
              </div>
              <div className="grid gap-2">
                <Label htmlFor="address">Address *</Label>
                <Input
                  id="address"
                  value={formData.address}
                  onChange={(e) => setFormData({ ...formData, address: e.target.value })}
                  required
                />
              </div>
              <div className="grid grid-cols-2 gap-4">
                <div className="grid gap-2">
                  <Label htmlFor="city">City *</Label>
                  <Input
                    id="city"
                    value={formData.city}
                    onChange={(e) => setFormData({ ...formData, city: e.target.value })}
                    required
                  />
                </div>
                <div className="grid gap-2">
                  <Label htmlFor="state">State</Label>
                  <Input
                    id="state"
                    value={formData.state}
                    onChange={(e) => setFormData({ ...formData, state: e.target.value })}
                  />
                </div>
              </div>
              <div className="grid gap-2">
                <Label htmlFor="country">Country *</Label>
                <Input
                  id="country"
                  value={formData.country}
                  onChange={(e) => setFormData({ ...formData, country: e.target.value })}
                  required
                />
              </div>
              <div className="grid grid-cols-2 gap-4">
                <div className="grid gap-2">
                  <Label htmlFor="phone">Phone</Label>
                  <Input
                    id="phone"
                    type="tel"
                    value={formData.phone}
                    onChange={(e) => setFormData({ ...formData, phone: e.target.value })}
                  />
                </div>
                <div className="grid gap-2">
                  <Label htmlFor="email">Email</Label>
                  <Input
                    id="email"
                    type="email"
                    value={formData.email}
                    onChange={(e) => setFormData({ ...formData, email: e.target.value })}
                  />
                </div>
              </div>
              <div className="flex items-center gap-2">
                <input
                  type="checkbox"
                  id="is_active"
                  checked={formData.is_active}
                  onChange={(e) => setFormData({ ...formData, is_active: e.target.checked })}
                  className="h-4 w-4 rounded border-gray-300"
                />
                <Label htmlFor="is_active">Active</Label>
              </div>
            </div>
            <DialogFooter>
              <Button type="button" variant="outline" onClick={() => setIsDialogOpen(false)}>
                Cancel
              </Button>
              <Button type="submit">
                {editingLocation ? "Update" : "Create"}
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>
    </div>
  )
}

