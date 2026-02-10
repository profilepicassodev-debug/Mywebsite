"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { operationsApi } from "@/lib/services/api.service"
import { ShoppingBag, Plus, Package, TrendingUp, DollarSign } from "lucide-react"
import { format } from "date-fns"

export default function MerchandisingPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [items, setItems] = useState<any[]>([])
  const [sales, setSales] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [activeTab, setActiveTab] = useState<'items' | 'sales' | 'stock'>('items')
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    item_name: "",
    item_type: "t-shirt", // t-shirt, bag, water_bottle, supplement
    price: "",
    stock_quantity: "",
    description: ""
  })

  const fetchData = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (operations managers are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [itemsResponse, salesResponse] = await Promise.all([
        operationsApi.getMerchandiseItems(locationParams),
        operationsApi.getMerchandiseSales(locationParams)
      ])
      let itemsData = Array.isArray(itemsResponse?.data) ? itemsResponse.data : (Array.isArray(itemsResponse) ? itemsResponse : [])
      let salesData = Array.isArray(salesResponse?.data) ? salesResponse.data : (Array.isArray(salesResponse) ? salesResponse : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        itemsData = itemsData.filter((i: any) => i.location_id === userLocationId)
        salesData = salesData.filter((s: any) => s.location_id === userLocationId)
      }
      
      setItems(itemsData)
      setSales(salesData)
    } catch (error: any) {
      console.error("Error:", error)
      // Handle 403 errors gracefully
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view merchandising data.')
      } else if (error?.response?.status === 404) {
        toast.error('Resource not found. Please check your permissions.')
      } else {
        toast.error(error?.response?.data?.message || "Failed to fetch data")
      }
      setItems([])
      setSales([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin'] // Operations manager removed
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchData()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Get user's location_id to include in the payload
      const userLocationId = session?.user?.location_id || null
      const payload = userLocationId ? { ...formData, location_id: userLocationId } : formData
      
      await operationsApi.createMerchandiseItem(payload)
      toast.success("Item created successfully")
      setShowForm(false)
      setFormData({
        item_name: "",
        item_type: "t-shirt",
        price: "",
        stock_quantity: "",
        description: ""
      })
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to create items.')
      } else if (error?.response?.status === 404) {
        toast.error('Resource not found. Please check your permissions.')
      } else {
        toast.error(error?.response?.data?.message || "Failed to create item")
      }
    }
  }

  const handleRecordSale = async (itemId: string, quantity: number, memberId?: string) => {
    try {
      // Get user's location_id to include in the payload
      const userLocationId = session?.user?.location_id || null
      const payload: any = {
        item_id: itemId,
        quantity,
        member_id: memberId,
        sale_date: format(new Date(), 'yyyy-MM-dd')
      }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await operationsApi.createMerchandiseSale(payload)
      toast.success("Sale recorded successfully")
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to record sales.')
      } else if (error?.response?.status === 404) {
        toast.error('Resource not found. Please check your permissions.')
      } else {
        toast.error(error?.response?.data?.message || "Failed to record sale")
      }
    }
  }

  const itemTypeLabels: any = {
    't-shirt': 'T-Shirt',
    'bag': 'Bag',
    'water_bottle': 'Water Bottle',
    'supplement': 'Supplement'
  }

  const totalRevenue = sales.reduce((sum, sale) => sum + (sale.amount || sale.price * sale.quantity || 0), 0)
  const totalItems = items.length
  const lowStockItems = items.filter((item: any) => (item.stock_quantity || 0) < 10)

  const userLocationName = (session?.user as any)?.location_name

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Merchandising</h1>
          {userLocationName && (
            <span className="px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
              {userLocationName}
            </span>
          )}
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
          Manage T-shirts, Bags, Water Bottles, and Supplements
        </p>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-6 mb-4 sm:mb-6">
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Items</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                <Package className="h-6 w-6 text-[#3B82F6]" />
              </div>
            </div>
            <div className="stat-number mb-3">{totalItems}</div>
          </div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Revenue</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                <DollarSign className="h-6 w-6 text-[#10B981]" />
              </div>
            </div>
            <div className="stat-number mb-3">₹{totalRevenue.toLocaleString()}</div>
          </div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-red opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Low Stock</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #EF444430 0%, #EF444420 100%)', border: '1px solid #EF444430' }}>
                <TrendingUp className="h-6 w-6 text-[#EF4444]" />
              </div>
            </div>
            <div className="stat-number mb-3">{lowStockItems.length}</div>
          </div>
        </div>
      </div>

      {/* Tabs */}
      <div className="glass-card-premium overflow-hidden mb-6">
        <div className="border-b-2 border-white/50">
          <nav className="flex -mb-px">
            {[
              { id: 'items', label: 'Items', count: items.length },
              { id: 'sales', label: 'Sales', count: sales.length },
              { id: 'stock', label: 'Stock', count: lowStockItems.length },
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
          {activeTab === 'items' && (
            <>
              <div className="flex justify-between items-center mb-4">
                <h2 className="text-xl font-black text-gray-900">Merchandise Items</h2>
                <button
                  onClick={() => setShowForm(!showForm)}
                  className="btn-glass-primary font-bold flex items-center"
                >
                  <Plus size={18} className="mr-2" />
                  Add Item
                </button>
              </div>

              {showForm && (
                <div className="glass-card-premium p-6 mb-6">
                  <h3 className="text-lg font-black text-gray-900 mb-4">Add New Item</h3>
                  <form onSubmit={handleSubmit} className="space-y-4">
                    <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
                      <div>
                        <label className="block text-sm font-bold text-gray-900 mb-2">Item Name *</label>
                        <input
                          type="text"
                          required
                          value={formData.item_name}
                          onChange={(e) => setFormData({...formData, item_name: e.target.value})}
                          className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                        />
                      </div>
                      <div>
                        <label className="block text-sm font-bold text-gray-900 mb-2">Item Type *</label>
                        <select
                          required
                          value={formData.item_type}
                          onChange={(e) => setFormData({...formData, item_type: e.target.value})}
                          className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                        >
                          <option value="t-shirt">T-Shirt</option>
                          <option value="bag">Bag</option>
                          <option value="water_bottle">Water Bottle</option>
                          <option value="supplement">Supplement</option>
                        </select>
                      </div>
                      <div>
                        <label className="block text-sm font-bold text-gray-900 mb-2">Price *</label>
                        <input
                          type="number"
                          required
                          value={formData.price}
                          onChange={(e) => setFormData({...formData, price: e.target.value})}
                          className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                        />
                      </div>
                      <div>
                        <label className="block text-sm font-bold text-gray-900 mb-2">Stock Quantity *</label>
                        <input
                          type="number"
                          required
                          value={formData.stock_quantity}
                          onChange={(e) => setFormData({...formData, stock_quantity: e.target.value})}
                          className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                        />
                      </div>
                    </div>
                    <div>
                      <label className="block text-sm font-bold text-gray-900 mb-2">Description</label>
                      <textarea
                        value={formData.description}
                        onChange={(e) => setFormData({...formData, description: e.target.value})}
                        rows={3}
                        className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                      />
                    </div>
                    <div className="flex gap-4 pt-4">
                      <button type="submit" className="btn-glass-primary font-bold">
                        Create Item
                      </button>
                      <button
                        type="button"
                        onClick={() => setShowForm(false)}
                        className="btn-glass-premium text-gray-700 font-bold px-6"
                      >
                        Cancel
                      </button>
                    </div>
                  </form>
                </div>
              )}

              {loading ? (
                <div className="flex justify-center items-center h-64">
                  <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
                </div>
              ) : items.length === 0 ? (
                <div className="text-center py-12">
                  <ShoppingBag className="mx-auto h-12 w-12 text-gray-400" />
                  <h3 className="mt-2 text-sm font-black text-gray-900">No items</h3>
                  <p className="mt-1 text-sm font-semibold text-gray-600">
                    No merchandise items found
                  </p>
                </div>
              ) : (
                <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3 sm:gap-4">
                  {items.map((item: any) => (
                    <div key={item.id || item._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                      <div className="flex items-center gap-3 mb-2">
                        <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                          <ShoppingBag size={24} className="text-[#8B5CF6]" />
                        </div>
                        <div className="flex-1">
                          <h3 className="font-black text-lg text-gray-900">{item.item_name}</h3>
                          <p className="text-sm text-gray-600 font-semibold">
                            {itemTypeLabels[item.item_type] || item.item_type}
                          </p>
                        </div>
                      </div>
                      <div className="mt-3 space-y-2">
                        <p className="text-sm text-gray-600 font-semibold">
                          Price: <span className="text-gray-900 font-black">₹{item.price}</span>
                        </p>
                        <p className="text-sm text-gray-600 font-semibold">
                          Stock: <span className={`font-black ${(item.stock_quantity || 0) < 10 ? 'text-[#EF4444]' : 'text-gray-900'}`}>
                            {item.stock_quantity || 0}
                          </span>
                        </p>
                      </div>
                      <div className="mt-4 flex gap-2">
                        <button
                          onClick={() => {
                            const quantity = prompt('Enter quantity sold:')
                            if (quantity) handleRecordSale(item.id || item._id, parseInt(quantity))
                          }}
                          className="btn-glass-primary text-xs font-bold px-3 py-1 flex-1"
                        >
                          Record Sale
                        </button>
                      </div>
                    </div>
                  ))}
                </div>
              )}
            </>
          )}

          {activeTab === 'sales' && (
            <div>
              <h2 className="text-xl font-black text-gray-900 mb-4">Sales History</h2>
              {loading ? (
                <div className="flex justify-center items-center h-64">
                  <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
                </div>
              ) : sales.length === 0 ? (
                <div className="text-center py-12">
                  <ShoppingBag className="mx-auto h-12 w-12 text-gray-400" />
                  <h3 className="mt-2 text-sm font-black text-gray-900">No sales</h3>
                  <p className="mt-1 text-sm font-semibold text-gray-600">
                    No sales recorded yet
                  </p>
                </div>
              ) : (
                <div className="space-y-4">
                  {sales.map((sale: any) => (
                    <div key={sale.id || sale._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                      <div className="flex items-center justify-between">
                        <div>
                          <h3 className="font-black text-gray-900">{sale.item_name || 'Item'}</h3>
                          <p className="text-sm text-gray-600 font-semibold">
                            {format(new Date(sale.sale_date || sale.created_at), 'MMM dd, yyyy')} • Qty: {sale.quantity}
                          </p>
                        </div>
                        <div className="text-right">
                          <p className="font-black text-gray-900">₹{sale.amount || sale.price * sale.quantity || 0}</p>
                        </div>
                      </div>
                    </div>
                  ))}
                </div>
              )}
            </div>
          )}

          {activeTab === 'stock' && (
            <div>
              <h2 className="text-xl font-black text-gray-900 mb-4">Low Stock Items</h2>
              {lowStockItems.length === 0 ? (
                <div className="text-center py-12">
                  <Package className="mx-auto h-12 w-12 text-gray-400" />
                  <h3 className="mt-2 text-sm font-black text-gray-900">All items in stock</h3>
                </div>
              ) : (
                <div className="space-y-4">
                  {lowStockItems.map((item: any) => (
                    <div key={item.id || item._id} className="glass-card-premium p-4 border-2 border-red-500/50">
                      <div className="flex items-center justify-between">
                        <div>
                          <h3 className="font-black text-gray-900">{item.item_name}</h3>
                          <p className="text-sm text-gray-600 font-semibold">
                            {itemTypeLabels[item.item_type] || item.item_type}
                          </p>
                        </div>
                        <div className="text-right">
                          <p className="text-[#EF4444] font-black">Stock: {item.stock_quantity || 0}</p>
                          <p className="text-sm text-gray-600 font-semibold">Reorder needed</p>
                        </div>
                      </div>
                    </div>
                  ))}
                </div>
              )}
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

