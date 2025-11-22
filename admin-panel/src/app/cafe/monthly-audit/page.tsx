"use client"

import { useEffect, useState } from "react"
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

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "cafe") {
      router.push("/login")
      return
    }
    fetchAudits()
  }, [session, status, router, selectedMonth, selectedYear])

  const fetchAudits = async () => {
    try {
      setLoading(true)
      const response = await cafeApi.getMonthlyAudit({ month: selectedMonth.toString(), year: selectedYear.toString() })
      const auditsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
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
      await cafeApi.createMonthlyAudit(formData)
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
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="flex justify-between items-center mb-8">
          <div>
            <h1 className="text-3xl font-bold">Monthly Audit</h1>
            <p className="text-gray-600 dark:text-gray-400 mt-2">
              Conduct and view monthly cafe audits
            </p>
          </div>
          <button
            onClick={() => setShowForm(true)}
            className="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 flex items-center space-x-2"
          >
            <FileText className="h-4 w-4" />
            <span>New Audit</span>
          </button>
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6 mb-6">
          <div className="flex items-center space-x-4">
            <Calendar className="h-5 w-5 text-gray-400" />
            <div className="flex space-x-4">
              <div>
                <label className="block text-sm font-medium mb-2">Month</label>
                <select
                  value={selectedMonth}
                  onChange={(e) => setSelectedMonth(parseInt(e.target.value))}
                  className="px-4 py-2 border rounded-lg dark:bg-gray-700"
                >
                  {Array.from({ length: 12 }, (_, i) => i + 1).map((month) => (
                    <option key={month} value={month}>
                      {format(new Date(2000, month - 1, 1), "MMMM")}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-sm font-medium mb-2">Year</label>
                <select
                  value={selectedYear}
                  onChange={(e) => setSelectedYear(parseInt(e.target.value))}
                  className="px-4 py-2 border rounded-lg dark:bg-gray-700"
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

        {showForm && (
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6 mb-6">
            <h2 className="text-xl font-semibold mb-4">Create Monthly Audit</h2>
            <form onSubmit={handleSubmit} className="space-y-4">
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm font-medium mb-2">Stock Value (₹)</label>
                  <input
                    type="number"
                    required
                    value={formData.stock_value}
                    onChange={(e) => setFormData({...formData, stock_value: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">Sales Revenue (₹)</label>
                  <input
                    type="number"
                    required
                    value={formData.sales_revenue}
                    onChange={(e) => setFormData({...formData, sales_revenue: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">Expenses (₹)</label>
                  <input
                    type="number"
                    required
                    value={formData.expenses}
                    onChange={(e) => setFormData({...formData, expenses: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">Audited By</label>
                  <input
                    type="text"
                    required
                    value={formData.audited_by}
                    onChange={(e) => setFormData({...formData, audited_by: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
              </div>
              <div>
                <label className="block text-sm font-medium mb-2">Notes</label>
                <textarea
                  value={formData.notes}
                  onChange={(e) => setFormData({...formData, notes: e.target.value})}
                  className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  rows={4}
                />
              </div>
              <div className="flex space-x-2">
                <button
                  type="submit"
                  className="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700"
                >
                  Create Audit
                </button>
                <button
                  type="button"
                  onClick={() => setShowForm(false)}
                  className="px-4 py-2 bg-gray-300 dark:bg-gray-600 rounded-lg"
                >
                  Cancel
                </button>
              </div>
            </form>
          </div>
        )}

        {loading ? (
          <div className="text-center py-12">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-blue-500 mx-auto"></div>
          </div>
        ) : audits.length === 0 ? (
          <div className="text-center py-12 bg-white dark:bg-gray-800 rounded-lg">
            <FileText className="h-12 w-12 text-gray-400 mx-auto mb-4" />
            <p className="text-gray-600 dark:text-gray-400">No audits found for selected month</p>
          </div>
        ) : (
          <div className="space-y-4">
            {audits.map((audit) => {
              const profit = parseFloat(audit.sales_revenue || 0) - parseFloat(audit.expenses || 0)
              return (
                <div key={audit.id} className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
                  <div className="flex justify-between items-start mb-4">
                    <div>
                      <h3 className="text-lg font-semibold">
                        {format(new Date(audit.audit_year || selectedYear, (audit.audit_month || selectedMonth) - 1, 1), "MMMM yyyy")}
                      </h3>
                      <p className="text-sm text-gray-500">Audited by: {audit.audited_by}</p>
                    </div>
                    <button className="p-2 text-green-600 hover:bg-green-50 rounded">
                      <Download className="h-4 w-4" />
                    </button>
                  </div>
                  <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mb-4">
                    <div>
                      <p className="text-sm text-gray-500">Stock Value</p>
                      <p className="text-lg font-semibold">₹{parseFloat(audit.stock_value || 0).toLocaleString()}</p>
                    </div>
                    <div>
                      <p className="text-sm text-gray-500">Sales Revenue</p>
                      <p className="text-lg font-semibold text-green-600">₹{parseFloat(audit.sales_revenue || 0).toLocaleString()}</p>
                    </div>
                    <div>
                      <p className="text-sm text-gray-500">Expenses</p>
                      <p className="text-lg font-semibold text-red-600">₹{parseFloat(audit.expenses || 0).toLocaleString()}</p>
                    </div>
                    <div>
                      <p className="text-sm text-gray-500">Profit</p>
                      <p className={`text-lg font-semibold ${profit >= 0 ? 'text-green-600' : 'text-red-600'}`}>
                        ₹{profit.toLocaleString()}
                      </p>
                    </div>
                  </div>
                  {audit.notes && (
                    <div className="mt-4 p-3 bg-gray-50 dark:bg-gray-700 rounded">
                      <p className="text-sm">{audit.notes}</p>
                    </div>
                  )}
                </div>
              )
            })}
          </div>
        )}
      </div>
    </div>
  )
}

