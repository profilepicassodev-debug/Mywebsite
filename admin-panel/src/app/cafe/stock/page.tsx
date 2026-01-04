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

  const lowStockItems = stock.filter(item => {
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
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex justify-between items-center mb-8">
        <div>
          <div className="flex items-center gap-3 mb-2">
            <div className="h-10 w-10 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-lg">
              <Package className="h-5 w-5 text-white" />
            </div>
            <div>
              <h1 className="text-3xl font-black text-gray-900 tracking-tight">Cafe Stock Management</h1>
              {userLocationName && (
                <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
                  {userLocationName}
                </span>
              )}
            </div>
          </div>
          <p className="text-base text-gray-600 font-semibold">
            Manage cafe inventory and food stock
          </p>
        </div>
        <div className="flex gap-3">
          <button
            onClick={() => setShowReports(!showReports)}
            className="btn-glass-secondary font-bold flex items-center"
          >
            <FileText className="h-4 w-4 mr-2" />
            <span>Reports</span>
          </button>
          <button
            onClick={() => {
              setEditingItem(null)
              setFormData({ item_name: "", category: "", quantity: "", unit: "", reorder_level: "" })
              setShowForm(true)
            }}
            className="btn-glass-primary font-bold flex items-center"
          >
            <Plus className="h-4 w-4 mr-2" />
            <span>Add Stock Item</span>
          </button>
        </div>
      </div>

      {/* Reports Section */}
      {showReports && (
        <div className="glass-card-premium p-6 mb-6">
          <div className="flex justify-between items-center mb-4">
            <h2 className="text-xl font-black text-gray-900">Generate Stock Reports</h2>
            {reportData && (
              <button
                onClick={handleDownloadReport}
                className="btn-glass-secondary font-bold flex items-center text-sm"
              >
                <Download className="h-4 w-4 mr-2" />
                Download Report
              </button>
            )}
          </div>
          
          <div className="grid grid-cols-1 md:grid-cols-4 gap-4 mb-4">
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Period</label>
              <select
                value={reportPeriod}
                onChange={(e) => setReportPeriod(e.target.value as "monthly" | "yearly")}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              >
                <option value="monthly">Monthly</option>
                <option value="yearly">Yearly</option>
              </select>
            </div>
            {reportPeriod === "monthly" && (
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Month</label>
                <select
                  value={reportMonth}
                  onChange={(e) => setReportMonth(parseInt(e.target.value))}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  {months.map(m => (
                    <option key={m.value} value={m.value}>{m.label}</option>
                  ))}
                </select>
              </div>
            )}
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Year</label>
              <select
                value={reportYear}
                onChange={(e) => setReportYear(parseInt(e.target.value))}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              >
                {years.map(year => (
                  <option key={year} value={year}>{year}</option>
                ))}
              </select>
            </div>
            <div className="flex items-end">
              <button
                onClick={handleGenerateReport}
                className="btn-glass-primary font-bold w-full flex items-center justify-center"
              >
                <Calendar className="h-4 w-4 mr-2" />
                Generate Report
              </button>
            </div>
          </div>

          {reportData && (
            <div className="mt-6 space-y-4">
              <div className="glass-card-premium p-4 bg-white/20">
                <h3 className="font-black text-gray-900 mb-3">Report: {reportData.date_label}</h3>
                <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
                  <div>
                    <p className="text-sm text-gray-600 font-semibold">Total Items</p>
                    <p className="text-2xl font-black text-gray-900">{reportData.summary?.total_items || 0}</p>
                  </div>
                  <div>
                    <p className="text-sm text-gray-600 font-semibold">Low Stock</p>
                    <p className="text-2xl font-black text-red-600">{reportData.summary?.low_stock_items || 0}</p>
                  </div>
                  <div>
                    <p className="text-sm text-gray-600 font-semibold">Total Checkouts</p>
                    <p className="text-2xl font-black text-gray-900">{reportData.summary?.total_checkouts || 0}</p>
                  </div>
                  <div>
                    <p className="text-sm text-gray-600 font-semibold">Qty Checked Out</p>
                    <p className="text-2xl font-black text-gray-900">{reportData.summary?.total_quantity_checked_out || 0}</p>
                  </div>
                </div>
              </div>

              {reportData.items && reportData.items.length > 0 && (
                <div className="glass-card-premium overflow-hidden">
                  <table className="w-full">
                    <thead className="bg-white/30 border-b-2 border-white/50">
                      <tr>
                        <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase">Item</th>
                        <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase">Category</th>
                        <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase">Current Qty</th>
                        <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase">Min Qty</th>
                        <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase">Checked Out</th>
                        <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase">Status</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y-2 divide-white/50">
                      {reportData.items.map((item: any) => (
                        <tr key={item.item_id} className="hover:bg-white/20">
                          <td className="px-6 py-4 text-sm font-black text-gray-900">{item.item_name}</td>
                          <td className="px-6 py-4 text-sm font-semibold text-gray-700">{item.category || 'N/A'}</td>
                          <td className="px-6 py-4 text-sm font-semibold text-gray-900">{item.current_quantity} {item.unit}</td>
                          <td className="px-6 py-4 text-sm font-semibold text-gray-900">{item.min_quantity} {item.unit}</td>
                          <td className="px-6 py-4 text-sm font-semibold text-gray-900">{item.quantity_checked_out} {item.unit}</td>
                          <td className="px-6 py-4">
                            <span className={`px-3 py-1.5 rounded-xl text-xs font-bold border-2 ${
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
              )}
            </div>
          )}
        </div>
      )}

      {/* Low Stock Alert */}
      {lowStockItems.length > 0 && (
        <div className="glass-card-premium p-4 mb-6 border-2 border-yellow-200 bg-yellow-50/50">
          <div className="flex items-center space-x-2">
            <AlertTriangle className="h-5 w-5 text-yellow-600" />
            <span className="font-bold text-yellow-800">
              {lowStockItems.length} item(s) need reordering
            </span>
          </div>
        </div>
      )}

      {/* Add/Edit Stock Item Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">
            {editingItem ? "Edit Stock Item" : "Add Stock Item"}
          </h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Item Name *</label>
                <input
                  type="text"
                  required
                  value={formData.item_name}
                  onChange={(e) => setFormData({...formData, item_name: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="e.g., Chicken Breast"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Category</label>
                <input
                  type="text"
                  value={formData.category}
                  onChange={(e) => setFormData({...formData, category: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="e.g., protein, vegetables"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Quantity *</label>
                <input
                  type="number"
                  required
                  min="0"
                  value={formData.quantity}
                  onChange={(e) => setFormData({...formData, quantity: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Unit *</label>
                <input
                  type="text"
                  required
                  value={formData.unit}
                  onChange={(e) => setFormData({...formData, unit: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="kg, liters, pieces, etc."
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Reorder Level *</label>
                <input
                  type="number"
                  required
                  min="0"
                  value={formData.reorder_level}
                  onChange={(e) => setFormData({...formData, reorder_level: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Minimum quantity before reorder"
                />
              </div>
            </div>
            <div className="flex space-x-2 pt-4">
              <button
                type="submit"
                className="btn-glass-primary font-bold"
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
                className="btn-glass-premium text-gray-700 font-bold px-6"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Stock Table */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : (
        <div className="glass-card-premium overflow-hidden">
          <table className="w-full">
            <thead className="bg-white/30 border-b-2 border-white/50">
              <tr>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Item Name</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Category</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Quantity</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Unit</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Reorder Level</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Status</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y-2 divide-white/50">
              {stock.length === 0 ? (
                <tr>
                  <td colSpan={7} className="px-6 py-12 text-center text-gray-600 font-semibold">No stock items found</td>
                </tr>
              ) : (
                stock.map((item) => {
                  const quantity = item.quantity || 0
                  const reorderLevel = item.reorder_level || item.min_quantity || 10
                  const isLowStock = quantity <= reorderLevel
                  return (
                    <tr key={item.id} className={`hover:bg-white/20 transition-colors ${isLowStock ? "bg-yellow-50/50" : ""}`}>
                      <td className="px-6 py-4 whitespace-nowrap text-sm font-black text-gray-900">{item.item_name}</td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-700">{item.category || 'N/A'}</td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">{quantity}</td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">{item.unit}</td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">{reorderLevel}</td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <span className={`px-3 py-1.5 rounded-xl text-xs font-bold border-2 ${
                          isLowStock ? "bg-red-100 text-red-800 border-red-200" : "bg-green-100 text-green-800 border-green-200"
                        }`}>
                          {isLowStock ? "Low Stock" : "In Stock"}
                        </span>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <div className="flex items-center gap-2">
                          <button
                            onClick={() => handleEdit(item)}
                            className="p-2 text-blue-600 hover:bg-blue-50 rounded-full transition-colors"
                            title="Edit item"
                          >
                            <Edit size={16} />
                          </button>
                          <button
                            onClick={() => handleDelete(item.id)}
                            className="p-2 text-red-600 hover:bg-red-50 rounded-full transition-colors"
                            title="Delete item"
                          >
                            <Trash2 size={16} />
                          </button>
                        </div>
                      </td>
                    </tr>
                  )
                })
              )}
            </tbody>
          </table>
        </div>
      )}
    </div>
  )
}
