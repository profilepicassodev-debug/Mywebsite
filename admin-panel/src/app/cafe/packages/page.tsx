"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { cafeApi } from "@/lib/services/api.service"
import { Package, Plus, Edit, Trash2, Calendar, DollarSign, Percent } from "lucide-react"
import { format } from "date-fns"
import { StatusBadge } from "@/components/ui/status-badge"

export default function CafePackagesPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [packages, setPackages] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [editingPackage, setEditingPackage] = useState<any>(null)
  const [formData, setFormData] = useState({
    name: "",
    description: "",
    items: [] as any[],
    original_price: "",
    package_price: "",
    discount_percentage: "",
    valid_from: "",
    valid_to: "",
    max_orders_per_day: "",
    is_active: true
  })

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['cafe_staff', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchPackages()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status])

  const fetchPackages = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId, active_only: false } : { active_only: false }
      const response = await cafeApi.getPackages(locationParams)
      const packagesData = Array.isArray(response) ? response : (Array.isArray(response?.data) ? response.data : [])
      setPackages(packagesData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch packages")
      setPackages([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      const userLocationId = session?.user?.location_id
      const payload: any = {
        name: formData.name,
        description: formData.description,
        items: formData.items,
        original_price: formData.original_price ? parseFloat(formData.original_price) : null,
        package_price: parseFloat(formData.package_price),
        discount_percentage: formData.discount_percentage ? parseFloat(formData.discount_percentage) : null,
        valid_from: formData.valid_from || null,
        valid_to: formData.valid_to || null,
        max_orders_per_day: formData.max_orders_per_day ? parseInt(formData.max_orders_per_day) : null,
        is_active: formData.is_active
      }
      if (userLocationId) {
        payload.location_id = userLocationId
      }

      if (editingPackage) {
        await cafeApi.updatePackage(editingPackage.id || editingPackage._id, payload)
        toast.success("Package updated successfully")
      } else {
        await cafeApi.createPackage(payload)
        toast.success("Package created successfully")
      }
      
      setShowForm(false)
      setEditingPackage(null)
      setFormData({
        name: "",
        description: "",
        items: [],
        original_price: "",
        package_price: "",
        discount_percentage: "",
        valid_from: "",
        valid_to: "",
        max_orders_per_day: "",
        is_active: true
      })
      fetchPackages()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to save package")
    }
  }

  const handleEdit = (pkg: any) => {
    setEditingPackage(pkg)
    setFormData({
      name: pkg.name || "",
      description: pkg.description || "",
      items: pkg.items || [],
      original_price: pkg.original_price?.toString() || "",
      package_price: pkg.package_price?.toString() || "",
      discount_percentage: pkg.discount_percentage?.toString() || "",
      valid_from: pkg.valid_from || "",
      valid_to: pkg.valid_to || "",
      max_orders_per_day: pkg.max_orders_per_day?.toString() || "",
      is_active: pkg.is_active !== false
    })
    setShowForm(true)
  }

  const handleDelete = async (pkg: any) => {
    if (!confirm("Are you sure you want to delete this package?")) return
    try {
      await cafeApi.deletePackage(pkg.id || pkg._id)
      toast.success("Package deleted successfully")
      fetchPackages()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to delete package")
    }
  }

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl sm:text-3xl font-black text-gray-900">Cafe Packages</h1>
          <p className="text-sm sm:text-base text-gray-600 font-semibold mt-1">
            Manage meal packages and combo offers
          </p>
        </div>
        <button
          onClick={() => {
            setEditingPackage(null)
            setFormData({
              name: "",
              description: "",
              items: [],
              original_price: "",
              package_price: "",
              discount_percentage: "",
              valid_from: "",
              valid_to: "",
              max_orders_per_day: "",
              is_active: true
            })
            setShowForm(true)
          }}
          className="btn-glass-primary flex items-center gap-2"
        >
          <Plus className="h-4 w-4" />
          <span>New Package</span>
        </button>
      </div>

      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">
            {editingPackage ? "Edit Package" : "Create New Package"}
          </h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-700 mb-2">Package Name *</label>
                <input
                  type="text"
                  required
                  value={formData.name}
                  onChange={(e) => setFormData({...formData, name: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="e.g., Breakfast Combo"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-700 mb-2">Package Price (₹) *</label>
                <input
                  type="number"
                  step="0.01"
                  required
                  value={formData.package_price}
                  onChange={(e) => setFormData({...formData, package_price: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="0.00"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-700 mb-2">Original Price (₹)</label>
                <input
                  type="number"
                  step="0.01"
                  value={formData.original_price}
                  onChange={(e) => setFormData({...formData, original_price: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="0.00"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-700 mb-2">Discount (%)</label>
                <input
                  type="number"
                  step="0.01"
                  value={formData.discount_percentage}
                  onChange={(e) => setFormData({...formData, discount_percentage: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="0.00"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-700 mb-2">Valid From</label>
                <input
                  type="date"
                  value={formData.valid_from}
                  onChange={(e) => setFormData({...formData, valid_from: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-700 mb-2">Valid To</label>
                <input
                  type="date"
                  value={formData.valid_to}
                  onChange={(e) => setFormData({...formData, valid_to: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-700 mb-2">Max Orders Per Day</label>
                <input
                  type="number"
                  value={formData.max_orders_per_day}
                  onChange={(e) => setFormData({...formData, max_orders_per_day: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Unlimited if empty"
                />
              </div>
              <div className="flex items-center gap-2">
                <input
                  type="checkbox"
                  id="is_active"
                  checked={formData.is_active}
                  onChange={(e) => setFormData({...formData, is_active: e.target.checked})}
                  className="h-4 w-4 rounded"
                />
                <label htmlFor="is_active" className="text-sm font-bold text-gray-700">
                  Active
                </label>
              </div>
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-700 mb-2">Description</label>
              <textarea
                value={formData.description}
                onChange={(e) => setFormData({...formData, description: e.target.value})}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                rows={3}
                placeholder="Package description..."
              />
            </div>
            <div className="flex gap-2">
              <button type="submit" className="btn-glass-primary">
                {editingPackage ? "Update" : "Create"} Package
              </button>
              <button
                type="button"
                onClick={() => {
                  setShowForm(false)
                  setEditingPackage(null)
                }}
                className="btn-glass-secondary"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {loading ? (
        <div className="text-center py-12">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-brand-light-blue mx-auto"></div>
        </div>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-6">
          {packages.map((pkg: any) => (
            <div key={pkg.id || pkg._id} className="glass-card-premium p-6">
              <div className="flex items-start justify-between mb-4">
                <div className="flex-1">
                  <h3 className="text-lg font-black text-gray-900 mb-1">{pkg.name}</h3>
                  <StatusBadge value={pkg.is_active ? "active" : "inactive"} map={{ active: "green", inactive: "gray" }} />
                </div>
                <div className="flex gap-2">
                  <button
                    onClick={() => handleEdit(pkg)}
                    className="p-2 hover:bg-white/20 rounded-lg transition-colors"
                  >
                    <Edit className="h-4 w-4 text-brand-light-blue" />
                  </button>
                  <button
                    onClick={() => handleDelete(pkg)}
                    className="p-2 hover:bg-white/20 rounded-lg transition-colors"
                  >
                    <Trash2 className="h-4 w-4 text-red-500" />
                  </button>
                </div>
              </div>
              
              {pkg.description && (
                <p className="text-sm text-gray-600 font-semibold mb-3">{pkg.description}</p>
              )}
              
              <div className="space-y-2 mb-4">
                <div className="flex items-center justify-between text-sm">
                  <span className="text-gray-600 font-semibold">Package Price:</span>
                  <span className="font-black text-gray-900">₹{pkg.package_price?.toFixed(2) || "0.00"}</span>
                </div>
                {pkg.original_price && (
                  <div className="flex items-center justify-between text-sm">
                    <span className="text-gray-600 font-semibold">Original Price:</span>
                    <span className="text-gray-500 line-through">₹{pkg.original_price.toFixed(2)}</span>
                  </div>
                )}
                {pkg.discount_percentage && (
                  <div className="flex items-center justify-between text-sm">
                    <span className="text-gray-600 font-semibold">Discount:</span>
                    <span className="font-black text-green-600">{pkg.discount_percentage}%</span>
                  </div>
                )}
                {pkg.valid_from && pkg.valid_to && (
                  <div className="flex items-center gap-2 text-xs text-gray-600 mt-2">
                    <Calendar className="h-3 w-3" />
                    <span>
                      {format(new Date(pkg.valid_from), "MMM dd")} - {format(new Date(pkg.valid_to), "MMM dd, yyyy")}
                    </span>
                  </div>
                )}
                {pkg.max_orders_per_day && (
                  <div className="flex items-center gap-2 text-xs text-gray-600">
                    <Package className="h-3 w-3" />
                    <span>Max {pkg.max_orders_per_day} orders/day</span>
                  </div>
                )}
              </div>
            </div>
          ))}
          {packages.length === 0 && (
            <div className="col-span-full text-center py-12 text-gray-500">
              No packages found. Create your first package!
            </div>
          )}
        </div>
      )}
    </div>
  )
}
