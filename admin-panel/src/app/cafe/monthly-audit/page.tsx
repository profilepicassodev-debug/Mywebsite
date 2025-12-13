"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { cafeApi } from "@/lib/services/api.service"
import { FileText, Calendar, Download } from "lucide-react"
import { format } from 'date-fns'

export default function MonthlyAuditPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [audits, setAudits] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [selectedMonth, setSelectedMonth] = useState(new Date().getMonth() + 1)
  const [selectedYear, setSelectedYear] = useState(new Date().getFullYear())
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    audit_month: selectedMonth,
    audit_year: selectedYear,
    stock_value: "",
    sales_revenue: "",
    expenses: "",
    notes: "",
    audited_by: ""
  })
  const hasCheckedRef = useRef(false)
  const hasFetchedRef = useRef<string>("")

  useEffect(() => {
    if (status === "loading") {
      hasCheckedRef.current = false
      return
    }
    
    if (hasCheckedRef.current && status === "authenticated") {
      // Re-fetch when month/year changes
      const key = `${selectedMonth}-${selectedYear}`
      if (hasFetchedRef.current !== key) {
        hasFetchedRef.current = key
        fetchAudits()
      }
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
    
    if (status === "authenticated") {
      hasCheckedRef.current = true
      const key = `${selectedMonth}-${selectedYear}`
      hasFetchedRef.current = key
      fetchAudits()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status, selectedMonth, selectedYear]) // Depend on status and filters

  const fetchAudits = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (cafe users are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await cafeApi.getMonthlyAudit({ month: selectedMonth.toString(), year: selectedYear.toString(), ...locationParams })
      let auditsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        auditsData = auditsData.filter((a: any) => a.location_id === userLocationId)
      }
      
      const filtered = auditsData.filter((audit: any) => {
        const auditDate = new Date(audit.audit_month || audit.created_at || audit.createdAt)
        return auditDate.getMonth() + 1 === selectedMonth && auditDate.getFullYear() === selectedYear
      })
      setAudits(filtered)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch audits")
      setAudits([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Get user's location_id to include in the payload
      const userLocationId = session?.user?.location_id || null
      const payload = userLocationId ? { ...formData, location_id: userLocationId } : formData
      
      await cafeApi.createMonthlyAudit(payload)
      setShowForm(false)
      setFormData({ audit_month: selectedMonth, audit_year: selectedYear, stock_value: "", sales_revenue: "", expenses: "", notes: "", audited_by: "" })
      fetchAudits()
      toast.success("Monthly audit created successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create monthly audit")
    }
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex justify-between items-center mb-8">
        <div>
          <div className="flex items-center gap-3 mb-2">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">Monthly Audit</h1>
            {(session?.user as any)?.location_name && (
              <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
                {(session?.user as any)?.location_name}
              </span>
            )}
          </div>
          <p className="text-base text-gray-600 font-semibold">
            Conduct and view monthly cafe audits
          </p>
        </div>
        <button
          onClick={() => setShowForm(true)}
          className="btn-glass-primary font-bold flex items-center"
        >
          <FileText className="h-4 w-4 mr-2" />
          <span>New Audit</span>
        </button>
      </div>

      {/* Month/Year Filter */}
      <div className="glass-card-premium p-6 mb-6">
        <div className="flex items-center space-x-4">
          <Calendar className="h-5 w-5 text-gray-400" />
          <div className="flex space-x-4">
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Month</label>
              <select
                value={selectedMonth}
                onChange={(e) => setSelectedMonth(parseInt(e.target.value))}
                className="glass-input px-4 py-2.5 rounded-xl font-medium"
              >
                {Array.from({ length: 12 }, (_, i) => i + 1).map((month) => (
                  <option key={month} value={month}>
                    {format(new Date(2000, month - 1, 1), "MMMM")}
                  </option>
                ))}
              </select>
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Year</label>
              <select
                value={selectedYear}
                onChange={(e) => setSelectedYear(parseInt(e.target.value))}
                className="glass-input px-4 py-2.5 rounded-xl font-medium"
              >
                {Array.from({ length: 5 }, (_, i) => new Date().getFullYear() - 2 + i).map((year) => (
                  <option key={year} value={year}>
                    {year}
                  </option>
                ))}
              </select>
            </div>
          </div>
        </div>
      </div>

      {/* Create Monthly Audit Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">Create Monthly Audit</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Stock Value (₹)</label>
                <input
                  type="number"
                  required
                  value={formData.stock_value}
                  onChange={(e) => setFormData({...formData, stock_value: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Sales Revenue (₹)</label>
                <input
                  type="number"
                  required
                  value={formData.sales_revenue}
                  onChange={(e) => setFormData({...formData, sales_revenue: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Expenses (₹)</label>
                <input
                  type="number"
                  required
                  value={formData.expenses}
                  onChange={(e) => setFormData({...formData, expenses: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Audited By</label>
                <input
                  type="text"
                  required
                  value={formData.audited_by}
                  onChange={(e) => setFormData({...formData, audited_by: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Notes</label>
              <textarea
                value={formData.notes}
                onChange={(e) => setFormData({...formData, notes: e.target.value})}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                rows={4}
              />
            </div>
            <div className="flex space-x-2 pt-4">
              <button
                type="submit"
                className="btn-glass-primary font-bold"
              >
                Create Audit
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

      {/* Audits List */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : audits.length === 0 ? (
        <div className="text-center py-12 glass-card-premium">
          <FileText className="h-12 w-12 text-gray-400 mx-auto mb-4" />
          <p className="text-gray-600 font-semibold">No audits found for selected month</p>
        </div>
      ) : (
        <div className="space-y-4">
          {audits.map((audit) => {
            const profit = parseFloat(audit.sales_revenue || 0) - parseFloat(audit.expenses || 0)
            return (
              <div key={audit.id} className="glass-card-premium p-6">
                <div className="flex justify-between items-start mb-4">
                  <div>
                    <h3 className="text-lg font-black text-gray-900">
                      {format(new Date(audit.audit_year || selectedYear, (audit.audit_month || selectedMonth) - 1, 1), "MMMM yyyy")}
                    </h3>
                    <p className="text-sm text-gray-600 font-semibold mt-1">Audited by: {audit.audited_by}</p>
                  </div>
                  <button className="btn-glass-premium p-2 text-gray-700">
                    <Download className="h-4 w-4" />
                  </button>
                </div>
                <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mb-4">
                  <div>
                    <p className="text-sm font-bold text-gray-600 mb-1">Stock Value</p>
                    <p className="text-lg font-black text-gray-900">₹{parseFloat(audit.stock_value || 0).toLocaleString()}</p>
                  </div>
                  <div>
                    <p className="text-sm font-bold text-gray-600 mb-1">Sales Revenue</p>
                    <p className="text-lg font-black text-[#10B981]">₹{parseFloat(audit.sales_revenue || 0).toLocaleString()}</p>
                  </div>
                  <div>
                    <p className="text-sm font-bold text-gray-600 mb-1">Expenses</p>
                    <p className="text-lg font-black text-[#EF4444]">₹{parseFloat(audit.expenses || 0).toLocaleString()}</p>
                  </div>
                  <div>
                    <p className="text-sm font-bold text-gray-600 mb-1">Profit</p>
                    <p className={`text-lg font-black ${profit >= 0 ? 'text-[#10B981]' : 'text-[#EF4444]'}`}>
                      ₹{profit.toLocaleString()}
                    </p>
                  </div>
                </div>
                {audit.notes && (
                  <div className="mt-4 p-3 glass-card-premium rounded-xl">
                    <p className="text-sm text-gray-600 font-semibold">{audit.notes}</p>
                  </div>
                )}
              </div>
            )
          })}
        </div>
      )}
    </div>
  )
}

