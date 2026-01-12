"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { ptManagerApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Button } from "@/components/ui/button"
import { Package, Plus, AlertCircle, CheckCircle, Clock, MapPin } from "lucide-react"
import { format } from "date-fns"

export default function MassageMaterialRequisitionPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [requisitions, setRequisitions] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    item_name: "",
    quantity: "",
    unit: "",
    purpose: "",
    priority: "medium",
    required_date: format(new Date(), 'yyyy-MM-dd'),
    notes: ""
  })

  const fetchRequisitions = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      const response = await ptManagerApi.getStockRequisition(locationParams)
      let requisitionsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Client-side filtering as fallback
      if (userLocationId) {
        requisitionsData = requisitionsData.filter((r: any) => r.location_id === userLocationId)
      }
      
      setRequisitions(requisitionsData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch requisitions")
      setRequisitions([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['pt_manager', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchRequisitions()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      const userLocationId = session?.user?.location_id
      const payload: any = {
        ...formData,
        quantity: parseInt(formData.quantity) || 0,
        status: 'pending'
      }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await ptManagerApi.createStockRequisition(payload)
      toast.success("Material requisition created successfully")
      setShowForm(false)
      setFormData({
        item_name: "",
        quantity: "",
        unit: "",
        purpose: "",
        priority: "medium",
        required_date: format(new Date(), 'yyyy-MM-dd'),
        notes: ""
      })
      fetchRequisitions()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create requisition")
    }
  }

  const stats = {
    pending: requisitions.filter((r: any) => r.status === 'pending').length,
    approved: requisitions.filter((r: any) => r.status === 'approved').length
  }

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
          <div className="flex-1 min-w-0">
            <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
              <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Massage Material Requisition</h1>
              {userLocationName && (
                <span className="glass-badge flex items-center gap-1.5 px-2 sm:px-3 py-1 rounded-lg sm:rounded-full text-xs sm:text-sm font-bold w-fit">
                  <MapPin size={12} className="sm:w-3.5 sm:h-3.5 text-gray-600" />
                  <span className="text-gray-900 truncate">{userLocationName}</span>
                </span>
              )}
            </div>
            <p className="text-sm sm:text-base text-gray-600 font-semibold">
              Request materials for massage therapy department
            </p>
          </div>
          <button
            onClick={() => setShowForm(!showForm)}
            className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
          >
            <Plus className="h-4 w-4 mr-2" />
            {showForm ? 'Cancel' : 'New Requisition'}
          </button>
        </div>
      </div>
      <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mb-6">
        <div className="stat-card-premium p-4">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm font-bold text-gray-600">Pending</p>
              <p className="text-2xl font-black text-gray-900 stat-number">{stats.pending}</p>
            </div>
            <Clock className="h-8 w-8 text-yellow-400" />
          </div>
        </div>
        <div className="stat-card-premium p-4">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm font-bold text-gray-600">Approved</p>
              <p className="text-2xl font-black text-gray-900 stat-number">{stats.approved}</p>
            </div>
            <CheckCircle className="h-8 w-8 text-green-400" />
          </div>
        </div>
      </div>

      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <div className="glass-card-strong p-6">
            <h2 className="text-xl font-bold text-white mb-4">New Requisition</h2>
            <form onSubmit={handleSubmit} className="space-y-4">
              <div>
                <label className="block text-sm font-medium text-white/90 mb-2">Item Name *</label>
                <input
                  type="text"
                  required
                  value={formData.item_name}
                  onChange={(e) => setFormData({...formData, item_name: e.target.value})}
                  className="w-full px-4 py-2 glass-input rounded-lg text-white"
                  placeholder="Enter item name"
                />
              </div>
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm font-medium text-white/90 mb-2">Quantity *</label>
                  <input
                    type="number"
                    required
                    value={formData.quantity}
                    onChange={(e) => setFormData({...formData, quantity: e.target.value})}
                    className="w-full px-4 py-2 glass-input rounded-lg text-white"
                    placeholder="Enter quantity"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium text-white/90 mb-2">Unit</label>
                  <input
                    type="text"
                    value={formData.unit}
                    onChange={(e) => setFormData({...formData, unit: e.target.value})}
                    className="w-full px-4 py-2 glass-input rounded-lg text-white"
                    placeholder="e.g., kg, L"
                  />
                </div>
              </div>
              <div>
                <label className="block text-sm font-medium text-white/90 mb-2">Purpose *</label>
                <textarea
                  required
                  value={formData.purpose}
                  onChange={(e) => setFormData({...formData, purpose: e.target.value})}
                  className="w-full px-4 py-2 glass-input rounded-lg text-white"
                  rows={2}
                  placeholder="Enter purpose"
                />
              </div>
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm font-medium text-white/90 mb-2">Priority</label>
                  <select
                    value={formData.priority}
                    onChange={(e) => setFormData({...formData, priority: e.target.value})}
                    className="w-full px-4 py-2 glass-input rounded-lg text-white"
                  >
                    <option value="low">Low</option>
                    <option value="medium">Medium</option>
                    <option value="high">High</option>
                  </select>
                </div>
                <div>
                  <label className="block text-sm font-medium text-white/90 mb-2">Required Date *</label>
                  <input
                    type="date"
                    required
                    value={formData.required_date}
                    onChange={(e) => setFormData({...formData, required_date: e.target.value})}
                    className="w-full px-4 py-2 glass-input rounded-lg text-white"
                  />
                </div>
              </div>
              <div>
                <label className="block text-sm font-medium text-white/90 mb-2">Notes</label>
                <textarea
                  value={formData.notes}
                  onChange={(e) => setFormData({...formData, notes: e.target.value})}
                  className="w-full px-4 py-2 glass-input rounded-lg text-white"
                  rows={3}
                  placeholder="Enter notes"
                />
              </div>
              <div className="flex gap-3">
                <Button type="submit" className="btn-glass-primary">Submit</Button>
                <Button type="button" variant="outline" onClick={() => setShowForm(false)}>
                  Cancel
                </Button>
              </div>
            </form>
          </div>
        </div>
      )}

      <div className="glass-card-premium p-6">
        <h2 className="text-xl font-black text-gray-900 mb-4">Requisitions</h2>
        {loading ? (
          <div className="text-center py-12">
            <div className="inline-block animate-spin rounded-full h-8 w-8 border-t-2 border-b-2 border-[#87CEEB]"></div>
          </div>
        ) : requisitions.length === 0 ? (
          <div className="glass-card-premium p-12 text-center">
            <Package className="h-16 w-16 mx-auto mb-4 text-gray-400" />
            <p className="text-gray-600 font-semibold">No requisitions found</p>
          </div>
        ) : (
          <div className="grid gap-4">
            {requisitions.map((req: any) => (
              <div key={req.id || req._id} className="glass-card-premium p-6">
                <div className="flex items-start justify-between">
                  <div className="flex items-start space-x-4">
                    <div className="p-3 bg-brand-light-blue/20 rounded-xl">
                      <Package className="h-6 w-6 text-brand-light-blue" />
                    </div>
                    <div>
                      <h3 className="text-lg font-black text-gray-900 mb-1">{req.item_name}</h3>
                      <p className="text-sm text-gray-600 mb-2 font-semibold">
                        {req.quantity} {req.unit}
                      </p>
                      <div className="flex flex-wrap gap-4 text-sm">
                        <span className="text-gray-600 font-semibold">Purpose: {req.purpose}</span>
                        <span className="text-gray-600 font-semibold">
                          Required: {req.required_date ? format(new Date(req.required_date), 'dd MMM yyyy') : 'N/A'}
                        </span>
                      </div>
                      {req.notes && (
                        <p className="text-sm text-gray-600 mt-2 font-semibold">{req.notes}</p>
                      )}
                    </div>
                  </div>
                  <div className="flex flex-col items-end gap-2">
                    <span className={`px-3 py-1 rounded-full text-xs font-semibold ${
                      req.status === 'approved'
                        ? 'bg-green-400/20 text-green-400'
                        : req.status === 'rejected'
                        ? 'bg-red-400/20 text-red-400'
                        : 'bg-yellow-400/20 text-yellow-400'
                    }`}>
                      {req.status?.toUpperCase() || 'PENDING'}
                    </span>
                    <span className={`px-3 py-1 rounded-full text-xs font-semibold ${
                      req.priority === 'high'
                        ? 'bg-red-400/20 text-red-400'
                        : req.priority === 'medium'
                        ? 'bg-yellow-400/20 text-yellow-400'
                        : 'bg-blue-400/20 text-blue-400'
                    }`}>
                      {req.priority?.toUpperCase() || 'MEDIUM'}
                    </span>
                  </div>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  )
}

