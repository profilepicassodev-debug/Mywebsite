"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { vendorsApi } from "@/lib/services/api.service"
import { Truck, Plus, Phone, Mail, Edit, Trash2, Search, X } from "lucide-react"

export default function VendorsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [vendors, setVendors] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [editingId, setEditingId] = useState<string | null>(null)
  const [searchTerm, setSearchTerm] = useState("")
  const [filterServiceType, setFilterServiceType] = useState("all")
  const [formData, setFormData] = useState({
    name: "",
    contact_person: "",
    phone: "",
    email: "",
    address: "",
    service_type: ""
  })
  const hasCheckedRef = useRef(false)
  const hasFetchedRef = useRef(false)

  useEffect(() => {
    if (status === "loading") {
      hasCheckedRef.current = false
      return
    }
    
    if (hasCheckedRef.current && status === "authenticated") {
      return
    }
    
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'maintenance'] // Operations manager removed
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      if (!hasCheckedRef.current) {
        hasCheckedRef.current = true
        router.push("/login")
      }
      return
    }
    
    if (status === "authenticated" && !hasFetchedRef.current) {
      hasCheckedRef.current = true
      hasFetchedRef.current = true
      fetchVendors()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status])

  const fetchVendors = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await vendorsApi.getAll(locationParams)
      let vendorsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      // Filter by location on client side as fallback
      if (userLocationId) {
        vendorsData = vendorsData.filter((v: any) => v.location_id === userLocationId)
      }
      setVendors(vendorsData)
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status !== 401) {
        toast.error(error?.response?.data?.message || "Failed to fetch vendors")
      }
      setVendors([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Get user's location_id to include in the payload
      const userLocationId = session?.user?.location_id || null
      // Map service_type to category for backend (database uses 'category' field)
      const payload: any = {
        ...formData,
        category: formData.service_type || undefined,
      }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      // Remove service_type from payload if it exists (backend expects 'category')
      const { service_type, ...cleanPayload } = payload
      
      if (editingId) {
        await vendorsApi.update(editingId, payload)
        toast.success("Vendor updated successfully")
      } else {
        await vendorsApi.create(cleanPayload)
        toast.success("Vendor created successfully")
      }
      setShowForm(false)
      setEditingId(null)
      setFormData({ name: "", contact_person: "", phone: "", email: "", address: "", service_type: "" })
      fetchVendors()
    } catch (error: any) {
      console.error("Error:", error)
      const errorMessage = error?.response?.data?.detail || error?.response?.data?.message || "Failed to save vendor"
      toast.error(errorMessage)
    }
  }

  const handleEdit = (vendor: any) => {
    setEditingId(vendor.id)
    setFormData({
      name: vendor.name || "",
      contact_person: vendor.contact_person || "",
      phone: vendor.phone || "",
      email: vendor.email || "",
      address: vendor.address || "",
      service_type: vendor.service_type || vendor.category || ""
    })
    setShowForm(true)
  }

  const handleDelete = async (vendorId: string) => {
    if (!confirm("Are you sure you want to delete this vendor?")) return
    try {
      await vendorsApi.delete(vendorId)
      fetchVendors()
      toast.success("Vendor deleted successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to delete vendor")
    }
  }

  // Filter vendors
  const filteredVendors = vendors.filter((vendor) => {
    const matchesSearch = 
      (vendor.name || "").toLowerCase().includes(searchTerm.toLowerCase()) ||
      (vendor.contact_person || "").toLowerCase().includes(searchTerm.toLowerCase()) ||
      (vendor.phone || "").toLowerCase().includes(searchTerm.toLowerCase()) ||
      (vendor.email || "").toLowerCase().includes(searchTerm.toLowerCase()) ||
      (vendor.category || vendor.service_type || "").toLowerCase().includes(searchTerm.toLowerCase())
    
    const matchesFilter = filterServiceType === "all" || 
      (vendor.category || vendor.service_type || "").toLowerCase() === filterServiceType.toLowerCase()
    
    return matchesSearch && matchesFilter
  })

  // Get unique service types for filter (database uses 'category' field)
  const serviceTypes = Array.from(new Set(
    vendors.map(v => (v.category || v.service_type || "").toLowerCase()).filter(Boolean)
  ))

  // Calculate stats
  const totalVendors = vendors.length
  const uniqueServiceTypes = serviceTypes.length

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      {/* Header */}
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">Vendor Management</h1>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Manage all vendor contacts and information
          </p>
        </div>
        <button
          onClick={() => {
            setShowForm(true)
            setEditingId(null)
            setFormData({ name: "", contact_person: "", phone: "", email: "", address: "", service_type: "" })
          }}
          className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
        >
          <Plus size={16} className="sm:w-5 sm:h-5 mr-2" />
          Add Vendor
        </button>
      </div>

      {/* Stats Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 sm:gap-6 mb-6 sm:mb-8 auto-rows-fr">
        <div className="stat-card-premium group h-full">
          <div className="absolute top-0 right-0 w-24 h-24 sm:w-32 sm:h-32 gradient-orb-blue opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-3 sm:mb-4">
              <p className="text-xs sm:text-sm font-bold text-gray-600 uppercase tracking-wider">Total Vendors</p>
              <div className="stat-icon flex-shrink-0" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                <Truck className="h-5 w-5 sm:h-6 sm:w-6 text-[#3B82F6]" />
              </div>
            </div>
            <div className="stat-number text-2xl sm:text-3xl lg:text-4xl mb-1 break-words overflow-hidden text-ellipsis">{totalVendors}</div>
            <p className="text-xs text-gray-500 font-medium">Registered vendors</p>
          </div>
        </div>
        <div className="stat-card-premium group h-full">
          <div className="absolute top-0 right-0 w-24 h-24 sm:w-32 sm:h-32 gradient-orb-purple opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-3 sm:mb-4">
              <p className="text-xs sm:text-sm font-bold text-gray-600 uppercase tracking-wider">Service Types</p>
              <div className="stat-icon flex-shrink-0" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                <Truck className="h-5 w-5 sm:h-6 sm:w-6 text-[#8B5CF6]" />
              </div>
            </div>
            <div className="stat-number text-2xl sm:text-3xl lg:text-4xl mb-1 break-words overflow-hidden text-ellipsis">{uniqueServiceTypes}</div>
            <p className="text-xs text-gray-500 font-medium">Different categories</p>
          </div>
        </div>
      </div>

      {/* Search and Filter */}
      <div className="glass-card-premium p-4 sm:p-6 rounded-2xl border-2 border-white/60 mb-4 sm:mb-6">
        <div className="grid grid-cols-1 md:grid-cols-2 gap-3 sm:gap-4">
          <div className="relative">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={16} />
            <input
              type="text"
              placeholder="Search vendors..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="glass-input w-full pl-10 pr-4 py-2 sm:py-2.5 rounded-xl font-medium text-sm sm:text-base"
            />
          </div>
          <div>
            <select
              value={filterServiceType}
              onChange={(e) => setFilterServiceType(e.target.value)}
              className="glass-input w-full px-4 py-2 sm:py-2.5 rounded-xl font-medium appearance-none text-sm sm:text-base"
            >
              <option value="all">All Service Types</option>
              {serviceTypes.map((type) => (
                <option key={type} value={type}>
                  {type.charAt(0).toUpperCase() + type.slice(1)}
                </option>
              ))}
            </select>
          </div>
        </div>
      </div>

      {/* Add/Edit Form */}
      {showForm && (
        <div className="glass-card-premium p-4 sm:p-6 rounded-2xl border-2 border-white/60 mb-4 sm:mb-6">
          <div className="flex justify-between items-center mb-4 sm:mb-6">
            <h2 className="text-lg sm:text-xl font-black text-gray-900">
              {editingId ? "Edit Vendor" : "Add Vendor"}
            </h2>
            <button
              onClick={() => {
                setShowForm(false)
                setEditingId(null)
                setFormData({ name: "", contact_person: "", phone: "", email: "", address: "", service_type: "" })
              }}
              className="text-gray-500 hover:text-gray-700 p-1"
            >
              <X size={18} className="sm:w-5 sm:h-5" />
            </button>
          </div>
          <form onSubmit={handleSubmit} className="space-y-4 sm:space-y-5">
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4 sm:gap-5">
              <div>
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-2">Vendor Name *</label>
                <input
                  type="text"
                  required
                  value={formData.name}
                  onChange={(e) => setFormData({...formData, name: e.target.value})}
                  className="glass-input w-full px-4 py-2 sm:py-2.5 rounded-xl font-medium border-2 border-white/60 focus:border-[#87CEEB]/60 text-sm sm:text-base"
                  placeholder="Enter vendor name"
                />
              </div>
              <div>
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-2">Contact Person *</label>
                <input
                  type="text"
                  required
                  value={formData.contact_person}
                  onChange={(e) => setFormData({...formData, contact_person: e.target.value})}
                  className="glass-input w-full px-4 py-2 sm:py-2.5 rounded-xl font-medium border-2 border-white/60 focus:border-[#87CEEB]/60 text-sm sm:text-base"
                  placeholder="Enter contact person name"
                />
              </div>
              <div>
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-2">Phone *</label>
                <input
                  type="tel"
                  required
                  value={formData.phone}
                  onChange={(e) => setFormData({...formData, phone: e.target.value})}
                  className="glass-input w-full px-4 py-2 sm:py-2.5 rounded-xl font-medium border-2 border-white/60 focus:border-[#87CEEB]/60 text-sm sm:text-base"
                  placeholder="Enter phone number"
                />
              </div>
              <div>
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-2">Email</label>
                <input
                  type="email"
                  value={formData.email}
                  onChange={(e) => setFormData({...formData, email: e.target.value})}
                  className="glass-input w-full px-4 py-2 sm:py-2.5 rounded-xl font-medium border-2 border-white/60 focus:border-[#87CEEB]/60 text-sm sm:text-base"
                  placeholder="Enter email address"
                />
              </div>
              <div>
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-2">Service Type</label>
                <input
                  type="text"
                  value={formData.service_type}
                  onChange={(e) => setFormData({...formData, service_type: e.target.value})}
                  className="glass-input w-full px-4 py-2 sm:py-2.5 rounded-xl font-medium border-2 border-white/60 focus:border-[#87CEEB]/60 text-sm sm:text-base"
                  placeholder="e.g., Equipment, Supplies, Services"
                />
              </div>
              <div>
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-2">Address</label>
                <input
                  type="text"
                  value={formData.address}
                  onChange={(e) => setFormData({...formData, address: e.target.value})}
                  className="glass-input w-full px-4 py-2 sm:py-2.5 rounded-xl font-medium border-2 border-white/60 focus:border-[#87CEEB]/60 text-sm sm:text-base"
                  placeholder="Enter address"
                />
              </div>
            </div>
            <div className="flex flex-col sm:flex-row gap-3 sm:gap-4 pt-4">
              <button
                type="submit"
                className="btn-glass-primary font-bold px-4 sm:px-6 py-2 sm:py-3 text-xs sm:text-sm w-full sm:w-auto"
              >
                {editingId ? "Update" : "Create"} Vendor
              </button>
              <button
                type="button"
                onClick={() => {
                  setShowForm(false)
                  setEditingId(null)
                  setFormData({ name: "", contact_person: "", phone: "", email: "", address: "", service_type: "" })
                }}
                className="btn-glass-premium text-gray-700 font-bold px-4 sm:px-6 py-2 sm:py-3 text-xs sm:text-sm w-full sm:w-auto"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Vendors List */}
      {loading ? (
        <div className="flex justify-center items-center py-12">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-brand-light-blue"></div>
        </div>
      ) : filteredVendors.length === 0 ? (
        <div className="glass-card-premium p-12 text-center rounded-2xl border-2 border-white/60">
          <Truck className="mx-auto h-12 w-12 text-gray-400 mb-4" />
          <h3 className="text-lg font-black text-gray-900 mb-2">No vendors found</h3>
          <p className="text-sm text-gray-600 font-semibold mb-6">
            {searchTerm || filterServiceType !== "all" 
              ? "Try adjusting your search or filter criteria" 
              : "Get started by adding your first vendor"}
          </p>
          {!searchTerm && filterServiceType === "all" && (
            <button
              onClick={() => {
                setShowForm(true)
                setEditingId(null)
                setFormData({ name: "", contact_person: "", phone: "", email: "", address: "", service_type: "" })
              }}
              className="btn-glass-primary font-bold"
            >
              <Plus className="mr-2 h-5 w-5" />
              Add Vendor
            </button>
          )}
        </div>
      ) : (
        <div className="glass-card-premium overflow-hidden rounded-2xl border-2 border-white/60">
          <div className="overflow-x-auto">
            <table className="w-full min-w-[800px]">
              <thead className="bg-white/30 border-b-2 border-white/50">
                <tr>
                  <th className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Vendor Name</th>
                  <th className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Contact Person</th>
                  <th className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Phone</th>
                  <th className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Email</th>
                  <th className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Service Type</th>
                  <th className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y-2 divide-white/50">
                {filteredVendors.map((vendor) => (
                  <tr key={vendor.id} className="hover:bg-white/20 transition-colors">
                    <td className="px-4 sm:px-6 py-3 sm:py-4 whitespace-nowrap">
                      <div className="flex items-center gap-3">
                        <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                          <Truck className="h-5 w-5 text-[#3B82F6]" />
                        </div>
                        <span className="font-bold text-gray-900">{vendor.name}</span>
                      </div>
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap">
                      <span className="font-semibold text-gray-900">{vendor.contact_person}</span>
                    </td>
                    <td className="px-4 sm:px-6 py-3 sm:py-4 whitespace-nowrap">
                      <div className="flex items-center gap-2">
                        <Phone className="h-3.5 w-3.5 sm:h-4 sm:w-4 text-gray-600 flex-shrink-0" />
                        <span className="text-xs sm:text-sm font-semibold text-gray-900">{vendor.phone}</span>
                      </div>
                    </td>
                    <td className="px-4 sm:px-6 py-3 sm:py-4 whitespace-nowrap">
                      {vendor.email ? (
                        <div className="flex items-center gap-2">
                          <Mail className="h-3.5 w-3.5 sm:h-4 sm:w-4 text-gray-600 flex-shrink-0" />
                          <span className="text-xs sm:text-sm font-semibold text-gray-900 break-all">{vendor.email}</span>
                        </div>
                      ) : (
                        <span className="text-xs sm:text-sm text-gray-500 font-semibold">N/A</span>
                      )}
                    </td>
                    <td className="px-4 sm:px-6 py-3 sm:py-4 whitespace-nowrap">
                      <span className="px-2 sm:px-3 py-1 sm:py-1.5 rounded-xl text-xs font-bold border-2 bg-white/30 text-gray-900 border-white/50">
                        {vendor.category || vendor.service_type || "N/A"}
                      </span>
                    </td>
                    <td className="px-4 sm:px-6 py-3 sm:py-4 whitespace-nowrap">
                      <div className="flex gap-1.5 sm:gap-2">
                        <button
                          onClick={() => handleEdit(vendor)}
                          className="btn-glass-premium p-1.5 sm:p-2 text-brand-light-blue hover:bg-brand-light-blue/20 transition-colors"
                          title="Edit vendor"
                        >
                          <Edit className="h-3.5 w-3.5 sm:h-4 sm:w-4" />
                        </button>
                        <button
                          onClick={() => handleDelete(vendor.id)}
                          className="btn-glass-premium p-1.5 sm:p-2 text-red-600 hover:bg-red-50 transition-colors"
                          title="Delete vendor"
                        >
                          <Trash2 className="h-3.5 w-3.5 sm:h-4 sm:w-4" />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      )}
    </div>
  )
}
