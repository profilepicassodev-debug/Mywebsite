"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { merchandiseApi } from "@/lib/services/api.service"
import { ShoppingBag, Plus, Package, TrendingUp, Edit, Trash2, Search, X, DollarSign } from "lucide-react"
import { format } from "date-fns"

export default function MerchandisePage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [products, setProducts] = useState<any[]>([])
  const [sales, setSales] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [activeTab, setActiveTab] = useState<'products' | 'sales' | 'inventory'>('products')
  const [showForm, setShowForm] = useState(false)
  const [editingId, setEditingId] = useState<string | null>(null)
  const [formData, setFormData] = useState({
    name: "",
    category: "",
    price: "",
    stock_quantity: "",
    description: ""
  })
  const [searchTerm, setSearchTerm] = useState("")
  const [filterCategory, setFilterCategory] = useState("all")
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
    
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'accountant'] // Operations manager removed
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
  }, [status]) // Only depend on status

  useEffect(() => {
    if (hasFetchedRef.current && status === "authenticated") {
      fetchData()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [activeTab])

  const fetchData = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      if (activeTab === 'products' || activeTab === 'inventory') {
        const response = await merchandiseApi.getProducts(locationParams)
        let productsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
        // Filter by location on client side as fallback
        if (userLocationId) {
          productsData = productsData.filter((p: any) => p.location_id === userLocationId)
        }
        setProducts(productsData)
      } else {
        const response = await merchandiseApi.getSales(locationParams)
        let salesData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
        // Filter by location on client side as fallback
        if (userLocationId) {
          salesData = salesData.filter((s: any) => s.location_id === userLocationId)
        }
        setSales(salesData)
      }
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status !== 401) {
        toast.error(error?.response?.data?.message || "Failed to fetch data")
      }
      if (activeTab === 'products' || activeTab === 'inventory') setProducts([])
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
      const payload: any = {
        ...formData,
        price: parseFloat(formData.price),
        stock_quantity: parseInt(formData.stock_quantity)
      }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      if (editingId) {
        await merchandiseApi.updateProduct(editingId, payload)
        toast.success("Product updated successfully")
      } else {
        await merchandiseApi.createProduct(payload)
        toast.success("Product created successfully")
      }
      setShowForm(false)
      setEditingId(null)
      setFormData({ name: "", category: "", price: "", stock_quantity: "", description: "" })
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      const errorMessage = error?.response?.data?.detail || error?.response?.data?.message || "Failed to save product"
      toast.error(errorMessage)
    }
  }

  const handleEdit = (product: any) => {
    setEditingId(product.id)
    setFormData({
      name: product.name || "",
      category: product.category || "",
      price: product.price?.toString() || "",
      stock_quantity: (product.quantity || product.stock_quantity || 0).toString(),
      description: product.description || ""
    })
    setShowForm(true)
  }

  const handleDelete = async (productId: string) => {
    if (!confirm("Are you sure you want to delete this product?")) return
    try {
      await merchandiseApi.deleteProduct(productId)
      fetchData()
      toast.success("Product deleted successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to delete product")
    }
  }

  // Filter products
  const filteredProducts = products.filter((product) => {
    const matchesSearch = 
      (product.name || "").toLowerCase().includes(searchTerm.toLowerCase()) ||
      (product.category || "").toLowerCase().includes(searchTerm.toLowerCase())
    
    const matchesCategory = filterCategory === "all" || 
      (product.category || "").toLowerCase() === filterCategory.toLowerCase()
    
    return matchesSearch && matchesCategory
  })

  // Get unique categories
  const categories = Array.from(new Set(
    products.map(p => p.category).filter(Boolean)
  ))

  // Calculate stats
  const totalRevenue = sales.reduce((sum, s) => sum + (parseFloat(s.amount || 0)), 0)
  const totalProducts = products.length
  const lowStockProducts = products.filter(p => {
    const qty = p.quantity || p.stock_quantity || 0
    return qty <= 5
  }).length

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      {/* Header */}
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">Merchandise Management</h1>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Manage products, sales, and inventory
          </p>
        </div>
        {activeTab === 'products' && (
          <button
            onClick={() => {
              setShowForm(true)
              setEditingId(null)
              setFormData({ name: "", category: "", price: "", stock_quantity: "", description: "" })
            }}
            className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
          >
            <Plus size={16} className="sm:w-5 sm:h-5 mr-2" />
            Add Product
          </button>
        )}
      </div>

      {/* Stats Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-6 mb-6 sm:mb-8 auto-rows-fr">
        <div className="stat-card-premium group h-full">
          <div className="absolute top-0 right-0 w-24 h-24 sm:w-32 sm:h-32 gradient-orb-blue opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-3 sm:mb-4">
              <p className="text-xs sm:text-sm font-bold text-gray-600 uppercase tracking-wider">Total Products</p>
              <div className="stat-icon flex-shrink-0" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                <Package className="h-5 w-5 sm:h-6 sm:w-6 text-[#3B82F6]" />
              </div>
            </div>
            <div className="stat-number text-2xl sm:text-3xl lg:text-4xl mb-1 break-words overflow-hidden text-ellipsis">{totalProducts}</div>
            <p className="text-xs text-gray-500 font-medium">Active products</p>
          </div>
        </div>
        <div className="stat-card-premium group h-full">
          <div className="absolute top-0 right-0 w-24 h-24 sm:w-32 sm:h-32 gradient-orb-yellow opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-3 sm:mb-4">
              <p className="text-xs sm:text-sm font-bold text-gray-600 uppercase tracking-wider">Total Revenue</p>
              <div className="stat-icon flex-shrink-0" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                <DollarSign className="h-5 w-5 sm:h-6 sm:w-6 text-[#F59E0B]" />
              </div>
            </div>
            <div className="stat-number text-xl sm:text-2xl lg:text-3xl mb-1 break-words overflow-hidden text-ellipsis">₹{totalRevenue.toLocaleString()}</div>
            <p className="text-xs text-gray-500 font-medium">From all sales</p>
          </div>
        </div>
        <div className="stat-card-premium group h-full">
          <div className="absolute top-0 right-0 w-24 h-24 sm:w-32 sm:h-32 gradient-orb-red opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-3 sm:mb-4">
              <p className="text-xs sm:text-sm font-bold text-gray-600 uppercase tracking-wider">Low Stock</p>
              <div className="stat-icon flex-shrink-0" style={{ background: 'linear-gradient(135deg, #EF444430 0%, #EF444420 100%)', border: '1px solid #EF444430' }}>
                <TrendingUp className="h-5 w-5 sm:h-6 sm:w-6 text-[#EF4444]" />
              </div>
            </div>
            <div className="stat-number text-2xl sm:text-3xl lg:text-4xl mb-1 break-words overflow-hidden text-ellipsis">{lowStockProducts}</div>
            <p className="text-xs text-gray-500 font-medium">Items need restocking</p>
          </div>
        </div>
      </div>

      {/* Tabs */}
      <div className="glass-card-premium mb-4 sm:mb-6 rounded-2xl border-2 border-white/60 overflow-hidden">
        <div className="border-b-2 border-white/50">
          <nav className="flex flex-wrap space-x-4 sm:space-x-8 px-4 sm:px-6">
            <button
              onClick={() => setActiveTab('products')}
              className={`py-2.5 sm:py-4 px-1 border-b-2 font-bold text-xs sm:text-sm transition-colors ${
                activeTab === 'products'
                  ? 'border-[#87CEEB] text-[#87CEEB]'
                  : 'border-transparent text-gray-600 hover:text-gray-900'
              }`}
            >
              <Package className="h-3.5 w-3.5 sm:h-4 sm:w-4 inline mr-1.5 sm:mr-2" />
              Products
            </button>
            <button
              onClick={() => setActiveTab('sales')}
              className={`py-2.5 sm:py-4 px-1 border-b-2 font-bold text-xs sm:text-sm transition-colors ${
                activeTab === 'sales'
                  ? 'border-[#87CEEB] text-[#87CEEB]'
                  : 'border-transparent text-gray-600 hover:text-gray-900'
              }`}
            >
              <TrendingUp className="h-3.5 w-3.5 sm:h-4 sm:w-4 inline mr-1.5 sm:mr-2" />
              Sales
            </button>
            <button
              onClick={() => setActiveTab('inventory')}
              className={`py-2.5 sm:py-4 px-1 border-b-2 font-bold text-xs sm:text-sm transition-colors ${
                activeTab === 'inventory'
                  ? 'border-[#87CEEB] text-[#87CEEB]'
                  : 'border-transparent text-gray-600 hover:text-gray-900'
              }`}
            >
              <ShoppingBag className="h-3.5 w-3.5 sm:h-4 sm:w-4 inline mr-1.5 sm:mr-2" />
              Inventory
            </button>
          </nav>
        </div>
      </div>

      {/* Search and Filter */}
      {(activeTab === 'products' || activeTab === 'inventory') && (
        <div className="glass-card-premium p-4 sm:p-6 mb-4 sm:mb-6 rounded-2xl border-2 border-white/60 flex flex-col sm:flex-row items-center gap-3 sm:gap-4">
          <div className="relative w-full sm:w-1/2">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={16} />
            <input
              type="text"
              placeholder="Search products..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="glass-input pl-10 pr-4 py-2 sm:py-2.5 rounded-xl font-medium w-full text-sm sm:text-base"
            />
          </div>
          <div className="relative w-full sm:w-1/2">
            <select
              value={filterCategory}
              onChange={(e) => setFilterCategory(e.target.value)}
              className="glass-input pl-4 pr-4 py-2 sm:py-2.5 rounded-xl font-medium w-full appearance-none text-sm sm:text-base"
            >
              <option value="all">All Categories</option>
              {categories.map(cat => (
                <option key={cat} value={cat}>{cat}</option>
              ))}
            </select>
          </div>
        </div>
      )}

      {/* Add/Edit Product Form */}
      {showForm && activeTab === 'products' && (
        <div className="glass-card-premium p-4 sm:p-6 mb-4 sm:mb-6 rounded-2xl border-2 border-white/60">
          <h2 className="text-lg sm:text-xl font-black text-gray-900 mb-3 sm:mb-4">
            {editingId ? "Edit Product" : "Add Product"}
          </h2>
          <form onSubmit={handleSubmit} className="space-y-4 sm:space-y-5">
            <div className="grid grid-cols-1 md:grid-cols-2 gap-3 sm:gap-4">
              <div>
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-2">Product Name *</label>
                <input
                  type="text"
                  required
                  value={formData.name}
                  onChange={(e) => setFormData({...formData, name: e.target.value})}
                  className="glass-input w-full px-4 py-2 sm:py-2.5 rounded-xl font-medium text-sm sm:text-base"
                />
              </div>
              <div>
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-2">Category *</label>
                <select
                  required
                  value={formData.category}
                  onChange={(e) => setFormData({...formData, category: e.target.value})}
                  className="glass-input w-full px-4 py-2 sm:py-2.5 rounded-xl font-medium text-sm sm:text-base"
                >
                  <option value="">Select Category</option>
                  <option value="bags">Bags</option>
                  <option value="t-shirts">T-Shirts</option>
                  <option value="accessories">Accessories</option>
                  <option value="supplements">Supplements</option>
                  <option value="other">Other</option>
                </select>
              </div>
              <div>
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-2">Price (₹) *</label>
                <input
                  type="number"
                  required
                  min="0"
                  step="0.01"
                  value={formData.price}
                  onChange={(e) => setFormData({...formData, price: e.target.value})}
                  className="glass-input w-full px-4 py-2 sm:py-2.5 rounded-xl font-medium text-sm sm:text-base"
                />
              </div>
              <div>
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-2">Stock Quantity *</label>
                <input
                  type="number"
                  required
                  min="0"
                  value={formData.stock_quantity}
                  onChange={(e) => setFormData({...formData, stock_quantity: e.target.value})}
                  className="glass-input w-full px-4 py-2 sm:py-2.5 rounded-xl font-medium text-sm sm:text-base"
                />
              </div>
            </div>
            <div>
              <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-2">Description</label>
              <textarea
                value={formData.description}
                onChange={(e) => setFormData({...formData, description: e.target.value})}
                className="glass-input w-full px-4 py-2 sm:py-2.5 rounded-xl font-medium border-2 border-black text-sm sm:text-base"
                rows={3}
              />
            </div>
            <div className="flex flex-col sm:flex-row gap-3 sm:gap-4 pt-4">
              <button
                type="submit"
                className="btn-glass-primary font-bold px-4 sm:px-6 py-2 sm:py-3 text-xs sm:text-sm w-full sm:w-auto"
              >
                {editingId ? "Update" : "Create"} Product
              </button>
              <button
                type="button"
                onClick={() => {
                  setShowForm(false)
                  setEditingId(null)
                }}
                className="btn-glass-premium text-gray-700 font-bold px-4 sm:px-6 py-2 sm:py-3 text-xs sm:text-sm w-full sm:w-auto"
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
      ) : activeTab === 'products' || activeTab === 'inventory' ? (
        filteredProducts.length === 0 ? (
          <div className="glass-card-premium p-12 text-center rounded-2xl border-2 border-white/60">
            <Package className="mx-auto h-12 w-12 text-gray-400 mb-4" />
            <h3 className="text-lg font-black text-gray-900 mb-2">No products found</h3>
            <p className="text-sm text-gray-600 font-semibold">
              Get started by adding a new product.
            </p>
          </div>
        ) : (
          <div className="glass-card-premium overflow-hidden rounded-2xl border-2 border-white/60">
            <div className="overflow-x-auto">
              <table className="min-w-full divide-y-2 divide-white/50">
                <thead className="bg-white/30">
                  <tr>
                    <th scope="col" className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">
                      Product Name
                    </th>
                    <th scope="col" className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">
                      Category
                    </th>
                    <th scope="col" className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">
                      Price
                    </th>
                    <th scope="col" className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">
                      Stock
                    </th>
                    <th scope="col" className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">
                      Status
                    </th>
                    {activeTab === 'products' && (
                      <th scope="col" className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">
                        Actions
                      </th>
                    )}
                  </tr>
                </thead>
                <tbody className="divide-y-2 divide-white/50">
                  {filteredProducts.map((product) => {
                    const qty = product.quantity || product.stock_quantity || 0
                    const isLowStock = qty <= 5
                    return (
                      <tr key={product.id} className={`hover:bg-white/20 transition-colors ${isLowStock ? "bg-yellow-50/30" : ""}`}>
                        <td className="px-4 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-black text-gray-900">
                          {product.name}
                        </td>
                        <td className="px-4 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-semibold text-gray-900">
                          {product.category || "N/A"}
                        </td>
                        <td className="px-4 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-semibold text-gray-900">
                          ₹{parseFloat(product.price || 0).toLocaleString()}
                        </td>
                        <td className="px-4 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-semibold text-gray-900">
                          {qty}
                        </td>
                        <td className="px-4 sm:px-6 py-3 sm:py-4 whitespace-nowrap">
                          <span className={`px-2 sm:px-3 py-1 sm:py-1.5 rounded-xl text-xs font-bold border-2 ${
                            isLowStock 
                              ? "bg-red-100/50 text-red-800 border-red-300/50" 
                              : "bg-green-100/50 text-green-800 border-green-300/50"
                          }`}>
                            {isLowStock ? "Low Stock" : "In Stock"}
                          </span>
                        </td>
                        {activeTab === 'products' && (
                          <td className="px-4 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-semibold text-gray-900">
                            <div className="flex space-x-1.5 sm:space-x-2">
                              <button
                                onClick={() => handleEdit(product)}
                                className="btn-glass-premium p-1.5 sm:p-2 text-brand-light-blue"
                              >
                                <Edit size={14} className="sm:w-4 sm:h-4" />
                              </button>
                              <button
                                onClick={() => handleDelete(product.id)}
                                className="btn-glass-premium p-1.5 sm:p-2 text-red-600"
                              >
                                <Trash2 size={14} className="sm:w-4 sm:h-4" />
                              </button>
                            </div>
                          </td>
                        )}
                      </tr>
                    )
                  })}
                </tbody>
              </table>
            </div>
          </div>
        )
      ) : (
        sales.length === 0 ? (
          <div className="text-center py-12">
            <TrendingUp className="mx-auto h-12 w-12 text-gray-400" />
            <h3 className="mt-2 text-sm font-black text-gray-900">No sales found</h3>
            <p className="mt-1 text-sm text-gray-600 font-semibold">
              Sales records will appear here.
            </p>
          </div>
        ) : (
          <div className="glass-card-premium overflow-hidden">
            <div className="overflow-x-auto">
              <table className="min-w-full divide-y-2 divide-white/50">
                <thead className="bg-white/30">
                  <tr>
                    <th scope="col" className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">
                      Date
                    </th>
                    <th scope="col" className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">
                      Member ID
                    </th>
                    <th scope="col" className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">
                      Product
                    </th>
                    <th scope="col" className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">
                      Quantity
                    </th>
                    <th scope="col" className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">
                      Amount
                    </th>
                  </tr>
                </thead>
                <tbody className="divide-y-2 divide-white/50">
                  {sales.map((sale) => (
                    <tr key={sale.id} className="hover:bg-white/20 transition-colors">
                      <td className="px-4 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-semibold text-gray-900">
                        {sale.sold_at || sale.created_at 
                          ? format(new Date(sale.sold_at || sale.created_at), "MMM dd, yyyy")
                          : "N/A"}
                      </td>
                      <td className="px-4 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-semibold text-gray-900">
                        {sale.member_id || "N/A"}
                      </td>
                      <td className="px-4 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-semibold text-gray-900">
                        {sale.merchandise_id || sale.product_id || "N/A"}
                      </td>
                      <td className="px-4 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-semibold text-gray-900">
                        {sale.quantity || 0}
                      </td>
                      <td className="px-4 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-semibold text-gray-900">
                        ₹{parseFloat(sale.amount || 0).toLocaleString()}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        )
      )}
    </div>
  )
}
