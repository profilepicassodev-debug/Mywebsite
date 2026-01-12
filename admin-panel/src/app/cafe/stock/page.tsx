"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { cafeApi } from "@/lib/services/api.service"
import { Package, Plus, AlertTriangle, Edit, Trash2, FileText, Download, Calendar } from "lucide-react"

export default function CafeStockPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [stock, setStock] = useState<any[]>([])
  const [filteredStock, setFilteredStock] = useState<any[]>([])
  const [categoryFilter, setCategoryFilter] = useState<string>("all")
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [editingItem, setEditingItem] = useState<any>(null)
  const [showReports, setShowReports] = useState(false)
  const [reportData, setReportData] = useState<any>(null)
  const [reportPeriod, setReportPeriod] = useState<"monthly" | "yearly">("monthly")
  const [reportYear, setReportYear] = useState(new Date().getFullYear())
  const [reportMonth, setReportMonth] = useState(new Date().getMonth() + 1)
  const [formData, setFormData] = useState({
    item_name: "",
    category: "",
    quantity: "",
    unit: "",
    reorder_level: ""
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
    
    const allowedRoles = ['cafe', 'admin', 'super_admin', 'superadmin']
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
      fetchStock()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status])

  const fetchStock = async () => {
    try {
      setLoading(true)
      const response = await cafeApi.getStock()
      const stockData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setStock(stockData)
      applyFilters(stockData, categoryFilter)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch stock")
      setStock([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      const payload: any = {
        item_name: formData.item_name,
        category: formData.category || null,
        quantity: parseInt(formData.quantity),
        unit: formData.unit,
        reorder_level: parseInt(formData.reorder_level)
      }
      
      if (editingItem) {
        await cafeApi.updateStock(editingItem.id, payload)
        toast.success("Stock item updated successfully")
      } else {
        await cafeApi.createStock(payload)
        toast.success("Stock item added successfully")
      }
      
      setShowForm(false)
      setEditingItem(null)
      setFormData({ item_name: "", category: "", quantity: "", unit: "", reorder_level: "" })
      fetchStock()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || `Failed to ${editingItem ? 'update' : 'add'} stock item`)
    }
  }

  const handleEdit = (item: any) => {
    setEditingItem(item)
    setFormData({
      item_name: item.item_name || "",
      category: item.category || "",
      quantity: item.quantity?.toString() || "",
      unit: item.unit || "",
      reorder_level: item.reorder_level?.toString() || item.min_quantity?.toString() || "10"
    })
    setShowForm(true)
  }

  const handleDelete = async (id: string) => {
    if (!confirm("Are you sure you want to delete this stock item?")) {
      return
    }
    
    try {
      await cafeApi.deleteStock(id)
      toast.success("Stock item deleted successfully")
      fetchStock()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to delete stock item")
    }
  }

  const handleGenerateReport = async () => {
    try {
      const params: any = {
        period: reportPeriod,
        year: reportYear
      }
      if (reportPeriod === "monthly") {
        params.month = reportMonth
      }
      
      const response = await cafeApi.getStockReports(params)
      setReportData(response.data || response)
      setShowReports(true)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to generate report")
    }
  }

  const handleDownloadReport = () => {
    if (!reportData) return
    
    const reportText = `
Stock Inventory Report - ${reportData.date_label}
Generated on: ${new Date().toLocaleString()}

SUMMARY
-------
Total Items: ${reportData.summary?.total_items || 0}
Low Stock Items: ${reportData.summary?.low_stock_items || 0}
Total Checkouts: ${reportData.summary?.total_checkouts || 0}
Total Quantity Checked Out: ${reportData.summary?.total_quantity_checked_out || 0}

ITEMS DETAIL
-----------
${reportData.items?.map((item: any) => `
${item.item_name} (${item.category || 'N/A'})
  Current Quantity: ${item.current_quantity} ${item.unit}
  Min Quantity: ${item.min_quantity} ${item.unit}
  Quantity Checked Out: ${item.quantity_checked_out} ${item.unit}
  Status: ${item.is_low_stock ? 'LOW STOCK' : 'IN STOCK'}
`).join('')}
    `.trim()
    
    const blob = new Blob([reportText], { type: 'text/plain' })
    const url = URL.createObjectURL(blob)
    const a = document.createElement('a')
    a.href = url
    a.download = `stock-report-${reportData.date_label.replace(/\s+/g, '-')}.txt`
    document.body.appendChild(a)
    a.click()
    document.body.removeChild(a)
    URL.revokeObjectURL(url)
    
    toast.success("Report downloaded successfully")
  }

  const applyFilters = (stockList: any[], category: string) => {
    let filtered = [...stockList]
    if (category !== "all") {
      filtered = filtered.filter(item => 
        (item.category || "").toLowerCase() === category.toLowerCase()
      )
    }
    setFilteredStock(filtered)
  }

  useEffect(() => {
    applyFilters(stock, categoryFilter)
  }, [categoryFilter])

  const uniqueCategories = Array.from(new Set(
    stock.map(item => item.category).filter(Boolean)
  )).sort()

  const lowStockItems = filteredStock.filter(item => {
    const quantity = item.quantity || 0
    const reorderLevel = item.reorder_level || item.min_quantity || 10
    return quantity <= reorderLevel
  })

  const userLocationName = (session?.user as any)?.location_name

  // Generate year options (current year ± 5 years)
  const currentYear = new Date().getFullYear()
  const years = Array.from({ length: 11 }, (_, i) => currentYear - 5 + i)
  const months = [
    { value: 1, label: "January" },
    { value: 2, label: "February" },
    { value: 3, label: "March" },
    { value: 4, label: "April" },
    { value: 5, label: "May" },
    { value: 6, label: "June" },
    { value: 7, label: "July" },
    { value: 8, label: "August" },
    { value: 9, label: "September" },
    { value: 10, label: "October" },
    { value: 11, label: "November" },
    { value: 12, label: "December" }
  ]

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex items-center gap-2 sm:gap-3 mb-2">
            <div className="h-10 w-10 sm:h-12 sm:w-12 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-lg flex-shrink-0">
              <Package className="h-5 w-5 sm:h-6 sm:w-6 text-white" />
            </div>
            <div className="flex-1 min-w-0">
              <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Cafe Stock Management</h1>
              {userLocationName && (
                <span className="inline-block mt-2 px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB]">
                  {userLocationName}
                </span>
              )}
            </div>
          </div>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Manage cafe inventory and food stock
          </p>
        </div>
        <div className="flex flex-wrap gap-2 sm:gap-3 w-full sm:w-auto">
          <button
            onClick={() => setShowReports(!showReports)}
            className="btn-glass-secondary font-bold flex items-center justify-center text-xs sm:text-sm px-3 sm:px-4 py-2 flex-1 sm:flex-none"
          >
            <FileText className="h-3.5 w-3.5 sm:h-4 sm:w-4 mr-1 sm:mr-2" />
            <span>Reports</span>
          </button>
          <button
            onClick={() => {
              setEditingItem(null)
              setFormData({ item_name: "", category: "", quantity: "", unit: "", reorder_level: "" })
              setShowForm(true)
            }}
            className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-3 sm:px-4 py-2 flex-1 sm:flex-none"
          >
            <Plus className="h-3.5 w-3.5 sm:h-4 sm:w-4 mr-1 sm:mr-2" />
            <span className="hidden sm:inline">Add Stock Item</span>
            <span className="sm:hidden">Add Item</span>
          </button>
        </div>
      </div>

      {/* Reports Section */}
      {showReports && (
        <div className="glass-card-premium p-4 sm:p-6 mb-4 sm:mb-6 border-2 border-white/60">
          <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-3 sm:gap-4 mb-4 sm:mb-6 pb-3 sm:pb-4 border-b-2 border-white/50">
            <h2 className="text-lg sm:text-xl font-black text-gray-900">Generate Stock Reports</h2>
            {reportData && (
              <button
                onClick={handleDownloadReport}
                className="btn-glass-secondary font-bold flex items-center justify-center text-xs sm:text-sm px-3 sm:px-4 py-2 w-full sm:w-auto"
              >
                <Download className="h-3.5 w-3.5 sm:h-4 sm:w-4 mr-1 sm:mr-2" />
                <span>Download Report</span>
              </button>
            )}
          </div>
          
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4 mb-4">
            <div>
              <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Period</label>
              <select
                value={reportPeriod}
                onChange={(e) => setReportPeriod(e.target.value as "monthly" | "yearly")}
                className="glass-input w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl font-medium text-sm sm:text-base"
              >
                <option value="monthly">Monthly</option>
                <option value="yearly">Yearly</option>
              </select>
            </div>
            {reportPeriod === "monthly" && (
              <div>
                <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Month</label>
                <select
                  value={reportMonth}
                  onChange={(e) => setReportMonth(parseInt(e.target.value))}
                  className="glass-input w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl font-medium text-sm sm:text-base"
                >
                  {months.map(m => (
                    <option key={m.value} value={m.value}>{m.label}</option>
                  ))}
                </select>
              </div>
            )}
            <div>
              <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Year</label>
              <select
                value={reportYear}
                onChange={(e) => setReportYear(parseInt(e.target.value))}
                className="glass-input w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl font-medium text-sm sm:text-base"
              >
                {years.map(year => (
                  <option key={year} value={year}>{year}</option>
                ))}
              </select>
            </div>
            <div className="flex items-end">
              <button
                onClick={handleGenerateReport}
                className="btn-glass-primary font-bold w-full flex items-center justify-center text-xs sm:text-sm px-3 sm:px-4 py-2 sm:py-2.5"
              >
                <Calendar className="h-3.5 w-3.5 sm:h-4 sm:w-4 mr-1 sm:mr-2" />
                <span>Generate Report</span>
              </button>
            </div>
          </div>

          {reportData && (
            <div className="mt-4 sm:mt-6 space-y-3 sm:space-y-4">
              <div className="glass-card-premium p-4 sm:p-5 bg-white/20 border-2 border-white/50">
                <h3 className="text-base sm:text-lg font-black text-gray-900 mb-3 sm:mb-4 pb-2 sm:pb-3 border-b border-white/40 truncate">Report: {reportData.date_label}</h3>
                <div className="grid grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4">
                  <div className="p-3 sm:p-4 bg-white/30 rounded-lg sm:rounded-xl border border-white/40">
                    <p className="text-xs sm:text-sm text-gray-600 font-semibold mb-1">Total Items</p>
                    <p className="text-xl sm:text-2xl font-black text-gray-900">{reportData.summary?.total_items || 0}</p>
                  </div>
                  <div className="p-3 sm:p-4 bg-white/30 rounded-lg sm:rounded-xl border border-white/40">
                    <p className="text-xs sm:text-sm text-gray-600 font-semibold mb-1">Low Stock</p>
                    <p className="text-xl sm:text-2xl font-black text-red-600">{reportData.summary?.low_stock_items || 0}</p>
                  </div>
                  <div className="p-3 sm:p-4 bg-white/30 rounded-lg sm:rounded-xl border border-white/40">
                    <p className="text-xs sm:text-sm text-gray-600 font-semibold mb-1">Total Checkouts</p>
                    <p className="text-xl sm:text-2xl font-black text-gray-900">{reportData.summary?.total_checkouts || 0}</p>
                  </div>
                  <div className="p-3 sm:p-4 bg-white/30 rounded-lg sm:rounded-xl border border-white/40">
                    <p className="text-xs sm:text-sm text-gray-600 font-semibold mb-1">Qty Checked Out</p>
                    <p className="text-xl sm:text-2xl font-black text-gray-900">{reportData.summary?.total_quantity_checked_out || 0}</p>
                  </div>
                </div>
              </div>

              {reportData.items && reportData.items.length > 0 && (
                <div className="glass-card-premium overflow-hidden border-2 border-white/60">
                  <div className="p-3 sm:p-4 border-b-2 border-white/50 bg-white/20">
                    <h3 className="text-base sm:text-lg font-black text-gray-900">Report Items</h3>
                  </div>
                  <div className="overflow-x-auto -mx-3 sm:-mx-4 px-3 sm:px-4">
                    <table className="w-full min-w-[600px]">
                      <thead className="bg-white/30 border-b-2 border-white/50">
                        <tr>
                          <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-[10px] sm:text-xs font-black text-gray-900 uppercase border-r border-white/30 whitespace-nowrap">Item</th>
                          <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-[10px] sm:text-xs font-black text-gray-900 uppercase border-r border-white/30 whitespace-nowrap">Category</th>
                          <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-[10px] sm:text-xs font-black text-gray-900 uppercase border-r border-white/30 whitespace-nowrap">Current Qty</th>
                          <th className="hidden md:table-cell px-6 py-4 text-left text-xs font-black text-gray-900 uppercase border-r border-white/30 whitespace-nowrap">Min Qty</th>
                          <th className="hidden lg:table-cell px-6 py-4 text-left text-xs font-black text-gray-900 uppercase border-r border-white/30 whitespace-nowrap">Checked Out</th>
                          <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-[10px] sm:text-xs font-black text-gray-900 uppercase whitespace-nowrap">Status</th>
                        </tr>
                      </thead>
                      <tbody className="divide-y divide-white/40">
                        {reportData.items.map((item: any) => (
                          <tr key={item.item_id} className="hover:bg-white/25 transition-colors border-b border-white/30">
                            <td className="px-3 sm:px-6 py-3 sm:py-4 text-xs sm:text-sm font-black text-gray-900 border-r border-white/30 truncate max-w-[150px] sm:max-w-none">{item.item_name}</td>
                            <td className="px-3 sm:px-6 py-3 sm:py-4 text-xs sm:text-sm font-semibold text-gray-700 border-r border-white/30 truncate">{item.category || 'N/A'}</td>
                            <td className="px-3 sm:px-6 py-3 sm:py-4 text-xs sm:text-sm font-semibold text-gray-900 border-r border-white/30 whitespace-nowrap">{item.current_quantity} {item.unit}</td>
                            <td className="hidden md:table-cell px-6 py-4 text-sm font-semibold text-gray-900 border-r border-white/30 whitespace-nowrap">{item.min_quantity} {item.unit}</td>
                            <td className="hidden lg:table-cell px-6 py-4 text-sm font-semibold text-gray-900 border-r border-white/30 whitespace-nowrap">{item.quantity_checked_out} {item.unit}</td>
                            <td className="px-3 sm:px-6 py-3 sm:py-4">
                              <span className={`px-2 sm:px-3 py-1 sm:py-1.5 rounded-lg sm:rounded-xl text-[10px] sm:text-xs font-bold border-2 whitespace-nowrap ${
                                item.is_low_stock 
                                  ? "bg-red-100 text-red-800 border-red-200" 
                                  : "bg-green-100 text-green-800 border-green-200"
                              }`}>
                                {item.is_low_stock ? "Low Stock" : "In Stock"}
                              </span>
                            </td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
                </div>
              )}
            </div>
          )}
        </div>
      )}

      {/* Low Stock Alert */}
      {lowStockItems.length > 0 && (
        <div className="glass-card-premium p-4 sm:p-5 mb-4 sm:mb-6 border-2 border-yellow-300 bg-yellow-50/60 shadow-lg">
          <div className="flex items-center gap-2 sm:gap-3">
            <div className="p-1.5 sm:p-2 bg-yellow-100 rounded-lg border border-yellow-200 flex-shrink-0">
              <AlertTriangle className="h-4 w-4 sm:h-5 sm:w-5 text-yellow-700" />
            </div>
            <span className="font-bold text-yellow-900 text-sm sm:text-lg">
              {lowStockItems.length} item(s) need reordering
            </span>
          </div>
        </div>
      )}

      {/* Add/Edit Stock Item Form */}
      {showForm && (
        <div className="glass-card-premium p-4 sm:p-6 mb-4 sm:mb-6 border-2 border-white/60">
          <div className="mb-4 sm:mb-6 pb-3 sm:pb-4 border-b-2 border-white/50">
            <h2 className="text-lg sm:text-xl font-black text-gray-900">
              {editingItem ? "Edit Stock Item" : "Add Stock Item"}
            </h2>
          </div>
          <form onSubmit={handleSubmit} className="space-y-3 sm:space-y-4">
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              <div className="space-y-1.5 sm:space-y-2">
                <label className="block text-xs sm:text-sm font-bold text-gray-900">Item Name *</label>
                <input
                  type="text"
                  required
                  value={formData.item_name}
                  onChange={(e) => setFormData({...formData, item_name: e.target.value})}
                  className="glass-input w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl font-medium border-2 border-white/60 text-sm sm:text-base"
                  placeholder="e.g., Chicken Breast"
                />
              </div>
              <div className="space-y-1.5 sm:space-y-2">
                <label className="block text-xs sm:text-sm font-bold text-gray-900">Category</label>
                <input
                  type="text"
                  value={formData.category}
                  onChange={(e) => setFormData({...formData, category: e.target.value})}
                  className="glass-input w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl font-medium border-2 border-white/60 text-sm sm:text-base"
                  placeholder="e.g., protein, vegetables"
                />
              </div>
              <div className="space-y-1.5 sm:space-y-2">
                <label className="block text-xs sm:text-sm font-bold text-gray-900">Quantity *</label>
                <input
                  type="number"
                  required
                  min="0"
                  value={formData.quantity}
                  onChange={(e) => setFormData({...formData, quantity: e.target.value})}
                  className="glass-input w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl font-medium border-2 border-white/60 text-sm sm:text-base"
                />
              </div>
              <div className="space-y-1.5 sm:space-y-2">
                <label className="block text-xs sm:text-sm font-bold text-gray-900">Unit *</label>
                <input
                  type="text"
                  required
                  value={formData.unit}
                  onChange={(e) => setFormData({...formData, unit: e.target.value})}
                  className="glass-input w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl font-medium border-2 border-white/60 text-sm sm:text-base"
                  placeholder="kg, liters, pieces, etc."
                />
              </div>
              <div className="space-y-1.5 sm:space-y-2 sm:col-span-2">
                <label className="block text-xs sm:text-sm font-bold text-gray-900">Reorder Level *</label>
                <input
                  type="number"
                  required
                  min="0"
                  value={formData.reorder_level}
                  onChange={(e) => setFormData({...formData, reorder_level: e.target.value})}
                  className="glass-input w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl font-medium border-2 border-white/60 text-sm sm:text-base"
                  placeholder="Minimum quantity before reorder"
                />
              </div>
            </div>
            <div className="flex flex-col sm:flex-row gap-2 sm:gap-3 pt-3 sm:pt-4">
              <button
                type="submit"
                className="btn-glass-primary font-bold text-xs sm:text-sm px-4 sm:px-6 py-2 w-full sm:w-auto order-2 sm:order-1"
              >
                {editingItem ? "Update Item" : "Add Item"}
              </button>
              <button
                type="button"
                onClick={() => {
                  setShowForm(false)
                  setEditingItem(null)
                  setFormData({ item_name: "", category: "", quantity: "", unit: "", reorder_level: "" })
                }}
                className="btn-glass-premium text-gray-700 font-bold px-4 sm:px-6 py-2 text-xs sm:text-sm w-full sm:w-auto order-1 sm:order-2"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Stock Inventory Grid */}
      {loading ? (
        <div className="glass-card-premium p-8 sm:p-12 flex justify-center items-center min-h-[300px] sm:min-h-[400px] border-2 border-white/60">
          <div className="animate-spin rounded-full h-10 w-10 sm:h-12 sm:w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : (
        <div className="glass-card-premium p-4 sm:p-6 border-2 border-white/60">
          <div className="mb-4 sm:mb-6 pb-3 sm:pb-4 border-b-2 border-white/50">
            <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-3 sm:gap-4">
              <div className="flex-1 min-w-0">
                <h2 className="text-lg sm:text-xl font-black text-gray-900">Stock Inventory</h2>
                <p className="text-xs sm:text-sm text-gray-600 font-semibold mt-1">
                  Total Items: {filteredStock.length} {categoryFilter !== "all" && `(${stock.length} total)`}
                </p>
              </div>
              {uniqueCategories.length > 0 && (
                <div className="flex flex-col sm:flex-row items-start sm:items-center gap-2 sm:gap-3 w-full sm:w-auto">
                  <label className="text-xs sm:text-sm font-bold text-gray-900 whitespace-nowrap">Category:</label>
                  <select
                    value={categoryFilter}
                    onChange={(e) => setCategoryFilter(e.target.value)}
                    className="glass-input px-3 sm:px-4 py-2 rounded-lg sm:rounded-xl font-medium border-2 border-white/60 text-sm sm:text-base w-full sm:w-auto"
                  >
                    <option value="all">All Categories</option>
                    {uniqueCategories.map(cat => (
                      <option key={cat} value={cat}>{cat}</option>
                    ))}
                  </select>
                </div>
              )}
            </div>
          </div>
          {filteredStock.length === 0 ? (
            <div className="text-center py-8 sm:py-12">
              <Package className="mx-auto h-10 w-10 sm:h-12 sm:w-12 text-gray-400 mb-3" />
              <p className="text-sm sm:text-base text-gray-600 font-semibold">
                {stock.length === 0 ? "No stock items found" : "No items found for selected category"}
              </p>
            </div>
          ) : (
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-3 sm:gap-4">
              {filteredStock.map((item) => {
                const quantity = item.quantity || 0
                const reorderLevel = item.reorder_level || item.min_quantity || 10
                const isLowStock = quantity <= reorderLevel
                return (
                  <div
                    key={item.id}
                    className={`glass-card-premium p-4 sm:p-5 border-2 transition-all hover:scale-[1.02] sm:hover:scale-105 hover:shadow-lg ${
                      isLowStock 
                        ? "border-yellow-300 bg-yellow-50/30" 
                        : "border-white/60 bg-white/5"
                    }`}
                  >
                    <div className="flex justify-between items-start mb-3 sm:mb-4 pb-2 sm:pb-3 border-b border-white/40 gap-2">
                      <div className="flex-1 min-w-0">
                        <h3 className="text-base sm:text-lg font-black text-gray-900 mb-1 truncate">{item.item_name}</h3>
                        <p className="text-xs font-semibold text-gray-600 truncate">{item.category || 'No Category'}</p>
                      </div>
                      <span className={`px-2 sm:px-2.5 py-0.5 sm:py-1 rounded-lg text-[10px] sm:text-xs font-bold border whitespace-nowrap flex-shrink-0 ${
                        isLowStock 
                          ? "bg-red-100 text-red-800 border-red-300" 
                          : "bg-green-100 text-green-800 border-green-300"
                      }`}>
                        {isLowStock ? "Low" : "OK"}
                      </span>
                    </div>
                    
                    <div className="space-y-2 sm:space-y-3 mb-3 sm:mb-4">
                      <div className="flex justify-between items-center py-1.5 sm:py-2 px-2 sm:px-3 bg-white/20 rounded-lg border border-white/30">
                        <span className="text-xs font-semibold text-gray-600">Quantity</span>
                        <span className="text-xs sm:text-sm font-black text-gray-900 whitespace-nowrap">{quantity} {item.unit}</span>
                      </div>
                      <div className="flex justify-between items-center py-1.5 sm:py-2 px-2 sm:px-3 bg-white/20 rounded-lg border border-white/30">
                        <span className="text-xs font-semibold text-gray-600">Reorder Level</span>
                        <span className="text-xs sm:text-sm font-bold text-gray-700 whitespace-nowrap">{reorderLevel} {item.unit}</span>
                      </div>
                      {isLowStock && (
                        <div className="py-1.5 sm:py-2 px-2 sm:px-3 bg-yellow-100/50 rounded-lg border border-yellow-200">
                          <p className="text-[10px] sm:text-xs font-bold text-yellow-800 text-center">
                            ⚠️ Reorder needed
                          </p>
                        </div>
                      )}
                    </div>

                    <div className="flex items-center gap-2 pt-2 sm:pt-3 border-t border-white/40">
                      <button
                        onClick={() => handleEdit(item)}
                        className="flex-1 px-2 sm:px-3 py-1.5 sm:py-2 text-blue-600 hover:bg-blue-50 rounded-lg transition-colors border border-blue-200 hover:border-blue-300 font-semibold text-xs sm:text-sm flex items-center justify-center gap-1 sm:gap-2"
                        title="Edit item"
                      >
                        <Edit size={12} className="sm:hidden" />
                        <Edit size={14} className="hidden sm:block" />
                        <span>Edit</span>
                      </button>
                      <button
                        onClick={() => handleDelete(item.id)}
                        className="flex-1 px-2 sm:px-3 py-1.5 sm:py-2 text-red-600 hover:bg-red-50 rounded-lg transition-colors border border-red-200 hover:border-red-300 font-semibold text-xs sm:text-sm flex items-center justify-center gap-1 sm:gap-2"
                        title="Delete item"
                      >
                        <Trash2 size={12} className="sm:hidden" />
                        <Trash2 size={14} className="hidden sm:block" />
                        <span>Delete</span>
                      </button>
                    </div>
                  </div>
                )
              })}
            </div>
          )}
        </div>
      )}
    </div>
  )
}
