"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { ptManagerApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Package, Plus, FileText, AlertTriangle, CheckCircle } from "lucide-react"
import { format } from "date-fns"

export default function MassageStockPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [stock, setStock] = useState<any[]>([])
  const [requisitions, setRequisitions] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [activeTab, setActiveTab] = useState<'stock' | 'requisitions' | 'orders'>('stock')
  const [showForm, setShowForm] = useState(false)
  const [showRequisitionForm, setShowRequisitionForm] = useState(false)
  const [formData, setFormData] = useState({
    item_name: "",
    quantity: "",
    unit: "",
    category: "",
    description: ""
  })
  const [requisitionData, setRequisitionData] = useState({
    item_name: "",
    quantity_requested: "",
    reason: "",
    priority: "normal" // normal, urgent
  })

  const fetchData = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [stockResponse, requisitionResponse] = await Promise.all([
        ptManagerApi.getMassageStock(locationParams),
        ptManagerApi.getStockRequisition(locationParams)
      ])
      let stockData = Array.isArray(stockResponse?.data) ? stockResponse.data : (Array.isArray(stockResponse) ? stockResponse : [])
      let requisitionData = Array.isArray(requisitionResponse?.data) ? requisitionResponse.data : (Array.isArray(requisitionResponse) ? requisitionResponse : [])
      
      // Client-side filtering as fallback
      if (userLocationId) {
        stockData = stockData.filter((s: any) => s.location_id === userLocationId)
        requisitionData = requisitionData.filter((r: any) => r.location_id === userLocationId)
      }
      
      setStock(stockData)
      setRequisitions(requisitionData)
    } catch (error: any) {
      console.error("Error:", error)
      // Handle 403 errors gracefully
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view stock data.');
      } else if (error?.response?.status === 404) {
        toast.error('Resource not found. Please check your permissions.');
      } else {
        toast.error(error?.response?.data?.message || "Failed to fetch data")
      }
      setStock([])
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
    fetchData()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const handleAddStock = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      const userLocationId = session?.user?.location_id
      const payload: any = { ...formData }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await ptManagerApi.createMassageStock(payload)
      toast.success("Stock item added successfully")
      setShowForm(false)
      setFormData({
        item_name: "",
        quantity: "",
        unit: "",
        category: "",
        description: ""
      })
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to add stock items.');
      } else if (error?.response?.status === 404) {
        toast.error('Resource not found. Please check your permissions.');
      } else {
        toast.error(error?.response?.data?.message || "Failed to add stock item")
      }
    }
  }

  const handleCreateRequisition = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      await ptManagerApi.createStockRequisition(requisitionData)
      toast.success("Stock requisition created successfully")
      setShowRequisitionForm(false)
      setRequisitionData({
        item_name: "",
        quantity_requested: "",
        reason: "",
        priority: "normal"
      })
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to create requisitions.');
      } else if (error?.response?.status === 404) {
        toast.error('Resource not found. Please check your permissions.');
      } else {
        toast.error(error?.response?.data?.message || "Failed to create requisition")
      }
    }
  }

  const handleApproveRequisition = async (requisitionId: string) => {
    try {
      await ptManagerApi.approveStockRequisition(requisitionId, {
        approved_by: session?.user?.email,
        approved_at: new Date().toISOString()
      })
      toast.success("Requisition approved")
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to approve requisitions.');
      } else if (error?.response?.status === 404) {
        toast.error('Requisition not found. Please check your permissions.');
      } else {
        toast.error(error?.response?.data?.message || "Failed to approve requisition")
      }
    }
  }

  const lowStockItems = stock.filter((item: any) => (item.quantity || 0) < (item.min_quantity || 10))
  const availableStock = stock.filter((item: any) => (item.quantity || 0) > 0)

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-bold text-white tracking-tight leading-tight truncate">Massage Stock Management</h1>
          <p className="text-sm sm:text-base text-white/70 mt-2">
            Manage massage stocks, material requisitions, and available stock
          </p>
        </div>
        <div className="flex flex-col sm:flex-row gap-2 sm:gap-3 w-full sm:w-auto">
          <button
            onClick={() => setShowRequisitionForm(!showRequisitionForm)}
            className="btn-glass-secondary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
          >
            <FileText size={16} className="sm:w-4 sm:h-4 mr-2" />
            Request Stock
          </button>
          <button
            onClick={() => setShowForm(!showForm)}
            className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
          >
            <Plus size={16} className="sm:w-4 sm:h-4 mr-2" />
            Add Stock
          </button>
        </div>
      </div>

      {/* Add Stock Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-bold text-white mb-4">Add Stock Item</h2>
          <form onSubmit={handleAddStock} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-white mb-2">Item Name *</label>
                <input
                  type="text"
                  required
                  value={formData.item_name}
                  onChange={(e) => setFormData({...formData, item_name: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Category</label>
                <input
                  type="text"
                  value={formData.category}
                  onChange={(e) => setFormData({...formData, category: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="e.g., Oils, Towels, Equipment"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Quantity *</label>
                <input
                  type="number"
                  required
                  value={formData.quantity}
                  onChange={(e) => setFormData({...formData, quantity: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Unit</label>
                <input
                  type="text"
                  value={formData.unit}
                  onChange={(e) => setFormData({...formData, unit: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="e.g., bottles, pieces, kg"
                />
              </div>
            </div>
            <div>
              <label className="block text-sm font-bold text-white mb-2">Description</label>
              <textarea
                value={formData.description}
                onChange={(e) => setFormData({...formData, description: e.target.value})}
                rows={3}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              />
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Add Stock
              </button>
              <button
                type="button"
                onClick={() => setShowForm(false)}
                className="btn-glass-secondary font-bold"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Requisition Form */}
      {showRequisitionForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-bold text-white mb-4">Create Stock Requisition (Order Request Form)</h2>
          <form onSubmit={handleCreateRequisition} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-white mb-2">Item Name *</label>
                <input
                  type="text"
                  required
                  value={requisitionData.item_name}
                  onChange={(e) => setRequisitionData({...requisitionData, item_name: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Quantity Requested *</label>
                <input
                  type="number"
                  required
                  value={requisitionData.quantity_requested}
                  onChange={(e) => setRequisitionData({...requisitionData, quantity_requested: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Priority *</label>
                <select
                  required
                  value={requisitionData.priority}
                  onChange={(e) => setRequisitionData({...requisitionData, priority: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="normal">Normal</option>
                  <option value="urgent">Urgent</option>
                </select>
              </div>
            </div>
            <div>
              <label className="block text-sm font-bold text-white mb-2">Reason *</label>
              <textarea
                required
                value={requisitionData.reason}
                onChange={(e) => setRequisitionData({...requisitionData, reason: e.target.value})}
                rows={3}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Reason for requisition..."
              />
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Create Requisition
              </button>
              <button
                type="button"
                onClick={() => setShowRequisitionForm(false)}
                className="btn-glass-secondary font-bold"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Tabs */}
      <div className="glass-card-premium overflow-hidden mb-6">
        <div className="border-b-2 border-white/50">
          <nav className="flex -mb-px">
            {[
              { id: 'stock', label: 'Available Stock', count: availableStock.length },
              { id: 'requisitions', label: 'Requisitions', count: requisitions.filter((r: any) => r.status !== 'approved').length },
              { id: 'orders', label: 'Low Stock', count: lowStockItems.length },
            ].map((tab) => (
              <button
                key={tab.id}
                onClick={() => setActiveTab(tab.id as any)}
                className={`py-4 px-6 text-center border-b-2 font-bold text-sm transition-colors ${
                  activeTab === tab.id
                    ? 'glass-tab-button-active'
                    : 'glass-tab-button'
                }`}
              >
                {tab.label}
                {tab.count > 0 && (
                  <span className="ml-2 glass-badge">{tab.count}</span>
                )}
              </button>
            ))}
          </nav>
        </div>

        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : (
            <>
              {activeTab === 'stock' && (
                <div>
                  {availableStock.length === 0 ? (
                    <div className="text-center py-12">
                      <Package className="mx-auto h-12 w-12 text-white/40" />
                      <h3 className="mt-2 text-sm font-bold text-white">No stock items</h3>
                      <p className="mt-1 text-sm font-semibold text-white/70">
                        No stock items available
                      </p>
                    </div>
                  ) : (
                    <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
                      {availableStock.map((item: any) => (
                        <div key={item.id || item._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                          <div className="flex items-center gap-3 mb-2">
                            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                              <Package size={24} className="text-[#10B981]" />
                            </div>
                            <div className="flex-1">
                              <h3 className="font-bold text-lg text-white">{item.item_name}</h3>
                              <p className="text-sm text-white/70 font-semibold">
                                {item.category || 'Uncategorized'}
                              </p>
                            </div>
                          </div>
                          <div className="mt-3">
                            <p className="text-sm text-white/70 font-semibold">
                              Quantity: <span className="text-white font-bold">{item.quantity} {item.unit || ''}</span>
                            </p>
                            {item.description && (
                              <p className="text-sm text-white/70 font-semibold mt-1">{item.description}</p>
                            )}
                          </div>
                        </div>
                      ))}
                    </div>
                  )}
                </div>
              )}

              {activeTab === 'requisitions' && (
                <div>
                  {requisitions.length === 0 ? (
                    <div className="text-center py-12">
                      <FileText className="mx-auto h-12 w-12 text-white/40" />
                      <h3 className="mt-2 text-sm font-bold text-white">No requisitions</h3>
                      <p className="mt-1 text-sm font-semibold text-white/70">
                        No stock requisitions found
                      </p>
                    </div>
                  ) : (
                    <div className="space-y-4">
                      {requisitions.map((req: any) => (
                        <div key={req.id || req._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                          <div className="flex items-start justify-between">
                            <div className="flex-1">
                              <div className="flex items-center gap-3 mb-2">
                                <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                                  <FileText size={24} className="text-[#F59E0B]" />
                                </div>
                                <div>
                                  <h3 className="font-bold text-lg text-white">{req.item_name}</h3>
                                  <p className="text-sm text-white/70 font-semibold">
                                    Quantity: {req.quantity_requested} • {format(new Date(req.created_at), 'MMM dd, yyyy')}
                                  </p>
                                </div>
                              </div>
                              <div className="mt-3">
                                <p className="text-sm text-white/70 font-semibold mb-2">{req.reason}</p>
                                <div className="flex items-center gap-2">
                                  <span className={`glass-badge ${
                                    req.priority === 'urgent' ? 'bg-red-500/20 text-red-400 border-red-500/30' :
                                    'bg-yellow-500/20 text-yellow-400 border-yellow-500/30'
                                  }`}>
                                    {req.priority}
                                  </span>
                                  <span className={`glass-badge ${
                                    req.status === 'approved' ? 'bg-green-500/20 text-green-400 border-green-500/30' :
                                    'bg-gray-500/20 text-gray-400 border-gray-500/30'
                                  }`}>
                                    {req.status || 'pending'}
                                  </span>
                                </div>
                              </div>
                            </div>
                            {req.status !== 'approved' && (
                              <div className="ml-4 flex-shrink-0">
                                <button
                                  onClick={() => handleApproveRequisition(req.id || req._id)}
                                  className="btn-glass-success text-xs font-bold px-4 py-2"
                                >
                                  <CheckCircle size={14} className="mr-1" />
                                  Approve
                                </button>
                              </div>
                            )}
                          </div>
                        </div>
                      ))}
                    </div>
                  )}
                </div>
              )}

              {activeTab === 'orders' && (
                <div>
                  {lowStockItems.length === 0 ? (
                    <div className="text-center py-12">
                      <CheckCircle className="mx-auto h-12 w-12 text-green-400/40" />
                      <h3 className="mt-2 text-sm font-bold text-white">All items in stock</h3>
                      <p className="mt-1 text-sm font-semibold text-white/70">
                        No low stock items
                      </p>
                    </div>
                  ) : (
                    <div className="space-y-4">
                      {lowStockItems.map((item: any) => (
                        <div key={item.id || item._id} className="glass-card-premium p-4 border-2 border-red-500/50 hover:bg-white/30 transition-all">
                          <div className="flex items-center gap-3 mb-2">
                            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #EF444430 0%, #EF444420 100%)', border: '1px solid #EF444430' }}>
                              <AlertTriangle size={24} className="text-[#EF4444]" />
                            </div>
                            <div className="flex-1">
                              <h3 className="font-bold text-lg text-white">{item.item_name}</h3>
                              <p className="text-sm text-white/70 font-semibold">
                                {item.category || 'Uncategorized'}
                              </p>
                            </div>
                          </div>
                          <div className="mt-3">
                            <p className="text-sm text-red-400 font-bold">
                              Low Stock: {item.quantity} {item.unit || ''} remaining
                            </p>
                            <p className="text-sm text-white/70 font-semibold mt-1">
                              Minimum required: {item.min_quantity || 10} {item.unit || ''}
                            </p>
                          </div>
                        </div>
                      ))}
                    </div>
                  )}
                </div>
              )}
            </>
          )}
        </div>
      </div>
    </div>
  )
}

