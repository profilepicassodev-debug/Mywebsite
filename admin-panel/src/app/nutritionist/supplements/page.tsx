"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Package, Plus, ShoppingCart } from "lucide-react"

export default function SupplementsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [stock, setStock] = useState<any[]>([])
  const [sales, setSales] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [activeTab, setActiveTab] = useState<'stock' | 'sales'>('stock')
  const [showForm, setShowForm] = useState(false)
  const hasCheckedRef = useRef(false)
  const hasFetchedRef = useRef(false)
  const [formData, setFormData] = useState({
    name: "",
    quantity: "",
    price: "",
    reorder_level: ""
  })

  useEffect(() => {
    if (status === "loading") {
      hasCheckedRef.current = false
      return
    }
    
    if (hasCheckedRef.current && status === "authenticated") {
      return
    }
    
    const allowedRoles = ['nutritionist', 'admin', 'super_admin', 'superadmin']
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
      fetchData()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status, activeTab])

  const fetchData = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      if (activeTab === 'stock') {
        const response = await nutritionistApi.getSupplementStock(locationParams).catch((err: any) => {
          if (err?.response?.status === 401) {
            console.warn("⚠️ [SUPPLEMENTS] 401 Unauthorized - session may have expired")
            return { data: [] }
          }
          throw err
        })
        let stockData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
        
        // Filter by location on client side as fallback
        if (userLocationId) {
          stockData = stockData.filter((s: any) => s.location_id === userLocationId)
        }
        
        setStock(stockData)
      } else {
        const response = await nutritionistApi.getSupplementSales(locationParams).catch((err: any) => {
          if (err?.response?.status === 401) {
            console.warn("⚠️ [SUPPLEMENTS] 401 Unauthorized - session may have expired")
            return { data: [] }
          }
          throw err
        })
        let salesData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
        
        // Filter by location on client side as fallback
        if (userLocationId) {
          salesData = salesData.filter((s: any) => s.location_id === userLocationId)
        }
        
        setSales(salesData)
      }
    } catch (error: any) {
      console.error("Error:", error)
      // Handle 403 errors gracefully
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view supplement data.');
      } else if (error?.response?.status === 404) {
        toast.error('Resource not found. Please check your permissions.');
      } else if (error?.response?.status !== 401) {
        toast.error(error?.response?.data?.message || "Failed to fetch data")
      }
      if (activeTab === 'stock') setStock([])
      else setSales([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Get user's location_id to include in the payload
      const userLocationId = session?.user?.location_id || null
      const payload: any = { ...formData }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await nutritionistApi.createSupplementStock(payload)
      setShowForm(false)
      setFormData({ name: "", quantity: "", price: "", reorder_level: "" })
      fetchData()
      toast.success("Supplement added successfully")
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to add supplements.');
      } else if (error?.response?.status === 404) {
        toast.error('Resource not found. Please check your permissions.');
      } else {
        toast.error(error?.response?.data?.message || "Failed to add supplement")
      }
    }
  }

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Supplement Management</h1>
            {userLocationName && (
              <span className="inline-block px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
                {userLocationName}
              </span>
            )}
          </div>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Manage supplement stock and sales
          </p>
        </div>
        {activeTab === 'stock' && (
          <button
            onClick={() => setShowForm(true)}
            className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 w-full sm:w-auto"
          >
            <Plus className="h-3.5 w-3.5 sm:h-4 sm:w-4 mr-1 sm:mr-2" />
            <span>Add Supplement</span>
          </button>
        )}
      </div>

      {/* Tabs */}
      <div className="glass-card-premium p-1 mb-4 sm:mb-6">
        <nav className="flex gap-1 sm:gap-2">
          <button
            onClick={() => setActiveTab('stock')}
            className={`flex-1 sm:flex-none px-4 sm:px-6 py-2 sm:py-3 rounded-lg sm:rounded-xl font-bold text-xs sm:text-sm transition-all ${
              activeTab === 'stock'
                ? 'btn-glass-primary'
                : 'btn-glass-premium text-gray-700'
            }`}
          >
            <Package className="h-3.5 w-3.5 sm:h-4 sm:w-4 inline mr-1 sm:mr-2" />
            <span>Stock</span>
          </button>
          <button
            onClick={() => setActiveTab('sales')}
            className={`flex-1 sm:flex-none px-4 sm:px-6 py-2 sm:py-3 rounded-lg sm:rounded-xl font-bold text-xs sm:text-sm transition-all ${
              activeTab === 'sales'
                ? 'btn-glass-primary'
                : 'btn-glass-premium text-gray-700'
            }`}
          >
            <ShoppingCart className="h-3.5 w-3.5 sm:h-4 sm:w-4 inline mr-1 sm:mr-2" />
            <span>Sales</span>
          </button>
        </nav>
      </div>

      {/* Add Supplement Form */}
      {showForm && activeTab === 'stock' && (
        <div className="glass-card-premium p-4 sm:p-6 mb-4 sm:mb-6">
          <h2 className="text-lg sm:text-xl font-black text-gray-900 mb-3 sm:mb-4">Add Supplement</h2>
          <form onSubmit={handleSubmit} className="space-y-3 sm:space-y-4">
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              <div>
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Name *</label>
                <input
                  type="text"
                  required
                  value={formData.name}
                  onChange={(e) => setFormData({...formData, name: e.target.value})}
                  className="glass-input w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl font-medium text-sm sm:text-base"
                />
              </div>
              <div>
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Quantity *</label>
                <input
                  type="number"
                  required
                  value={formData.quantity}
                  onChange={(e) => setFormData({...formData, quantity: e.target.value})}
                  className="glass-input w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl font-medium text-sm sm:text-base"
                />
              </div>
              <div>
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Price (₹) *</label>
                <input
                  type="number"
                  required
                  value={formData.price}
                  onChange={(e) => setFormData({...formData, price: e.target.value})}
                  className="glass-input w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl font-medium text-sm sm:text-base"
                />
              </div>
              <div>
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Reorder Level *</label>
                <input
                  type="number"
                  required
                  value={formData.reorder_level}
                  onChange={(e) => setFormData({...formData, reorder_level: e.target.value})}
                  className="glass-input w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl font-medium text-sm sm:text-base"
                />
              </div>
            </div>
            <div className="flex flex-col sm:flex-row gap-2 sm:gap-3 pt-3 sm:pt-4">
              <button
                type="submit"
                className="btn-glass-primary font-bold text-xs sm:text-sm px-4 sm:px-6 py-2 w-full sm:w-auto order-2 sm:order-1"
              >
                Add Supplement
              </button>
              <button
                type="button"
                  onClick={() => setShowForm(false)}
                className="btn-glass-premium text-gray-700 font-bold px-4 sm:px-6 py-2 text-xs sm:text-sm w-full sm:w-auto order-1 sm:order-2"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Stock/Sales Table */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[300px] sm:min-h-[400px]">
          <div className="animate-spin rounded-full h-10 w-10 sm:h-12 sm:w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : activeTab === 'stock' ? (
        <div className="glass-card-premium overflow-hidden">
          <div className="overflow-x-auto -mx-4 sm:-mx-6 px-4 sm:px-6">
            <table className="w-full min-w-[600px]">
              <thead className="bg-white/30 border-b-2 border-white/50">
                <tr>
                  <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-[10px] sm:text-xs font-black text-gray-900 uppercase tracking-wider whitespace-nowrap">Name</th>
                  <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-[10px] sm:text-xs font-black text-gray-900 uppercase tracking-wider whitespace-nowrap">Quantity</th>
                  <th className="hidden sm:table-cell px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider whitespace-nowrap">Price</th>
                  <th className="hidden md:table-cell px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider whitespace-nowrap">Reorder Level</th>
                  <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-[10px] sm:text-xs font-black text-gray-900 uppercase tracking-wider whitespace-nowrap">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y-2 divide-white/50">
                {stock.length === 0 ? (
                  <tr>
                    <td colSpan={5} className="px-6 py-8 sm:py-12 text-center">
                      <Package className="h-10 w-10 sm:h-12 sm:w-12 text-gray-400 mx-auto mb-3" />
                      <p className="text-sm sm:text-base text-gray-600 font-semibold">No stock items found</p>
                    </td>
                  </tr>
                ) : (
                  stock.map((item) => {
                    const isLowStock = item.quantity <= item.reorder_level
                    return (
                      <tr key={item.id} className="hover:bg-white/20 transition-colors">
                        <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-black text-gray-900 truncate max-w-[150px] sm:max-w-none">{item.name}</td>
                        <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-semibold text-gray-900">{item.quantity}</td>
                        <td className="hidden sm:table-cell px-6 py-4 whitespace-nowrap text-sm font-black text-gray-900">₹{parseFloat(item.price || 0).toLocaleString()}</td>
                        <td className="hidden md:table-cell px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">{item.reorder_level}</td>
                        <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap">
                          <span className={`px-2 sm:px-3 py-1 sm:py-1.5 rounded-lg sm:rounded-xl text-[10px] sm:text-xs font-bold border-2 whitespace-nowrap ${
                            isLowStock ? "bg-red-100 text-red-800 border-red-200" : "bg-green-100 text-green-800 border-green-200"
                          }`}>
                            {isLowStock ? "Low Stock" : "In Stock"}
                          </span>
                        </td>
                      </tr>
                    )
                  })
                )}
              </tbody>
            </table>
          </div>
        </div>
      ) : (
        <div className="glass-card-premium overflow-hidden">
          <div className="overflow-x-auto -mx-4 sm:-mx-6 px-4 sm:px-6">
            <table className="w-full min-w-[600px]">
              <thead className="bg-white/30 border-b-2 border-white/50">
                <tr>
                  <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-[10px] sm:text-xs font-black text-gray-900 uppercase tracking-wider whitespace-nowrap">Member ID</th>
                  <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-[10px] sm:text-xs font-black text-gray-900 uppercase tracking-wider whitespace-nowrap">Supplement</th>
                  <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-[10px] sm:text-xs font-black text-gray-900 uppercase tracking-wider whitespace-nowrap">Quantity</th>
                  <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-[10px] sm:text-xs font-black text-gray-900 uppercase tracking-wider whitespace-nowrap">Total Price</th>
                </tr>
              </thead>
              <tbody className="divide-y-2 divide-white/50">
                {sales.length === 0 ? (
                  <tr>
                    <td colSpan={4} className="px-6 py-8 sm:py-12 text-center">
                      <ShoppingCart className="h-10 w-10 sm:h-12 sm:w-12 text-gray-400 mx-auto mb-3" />
                      <p className="text-sm sm:text-base text-gray-600 font-semibold">No sales found</p>
                    </td>
                  </tr>
                ) : (
                  sales.map((sale) => (
                    <tr key={sale.id} className="hover:bg-white/20 transition-colors">
                      <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-black text-gray-900 truncate max-w-[120px] sm:max-w-none">{sale.member_id}</td>
                      <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-semibold text-gray-900 truncate max-w-[150px] sm:max-w-none">{sale.supplement_id}</td>
                      <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-semibold text-gray-900">{sale.quantity}</td>
                      <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-black text-gray-900">₹{parseFloat(sale.total_price || 0).toLocaleString()}</td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>
        </div>
      )}
    </div>
  )
}


