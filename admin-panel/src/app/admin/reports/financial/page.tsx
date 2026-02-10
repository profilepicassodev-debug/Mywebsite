"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { reportsApi } from "@/lib/services/api.service"
import { DollarSign, TrendingUp, TrendingDown, Download } from "lucide-react"
import { format } from 'date-fns'

export default function FinancialReportsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [reports, setReports] = useState<any>({
    totalRevenue: 0,
    totalExpenses: 0,
    netProfit: 0,
    monthlyData: []
  })
  const [loading, setLoading] = useState(true)
  const [dateRange, setDateRange] = useState({
    from: new Date(new Date().getFullYear(), new Date().getMonth(), 1).toISOString().split('T')[0],
    to: new Date().toISOString().split('T')[0]
  })

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'accountant']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchReports()
  }, [session, status, router, dateRange])

  const fetchReports = async () => {
    try {
      setLoading(true)
      const response = await reportsApi.getFinancial({ dateFrom: dateRange.from, dateTo: dateRange.to })
      const reportData = response?.data || response
      if (reportData) {
        setReports({
          totalRevenue: reportData.totalRevenue || reportData.total_revenue || 0,
          totalExpenses: reportData.totalExpenses || reportData.total_expenses || 0,
          netProfit: (reportData.totalRevenue || reportData.total_revenue || 0) - (reportData.totalExpenses || reportData.total_expenses || 0),
          monthlyData: reportData.monthlyData || reportData.monthly_data || []
        })
      }
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch financial reports")
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-4 sm:mb-8">
        <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">Financial Reports</h1>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
          View financial reports and analytics
        </p>
      </div>

      {/* Date Range Filter */}
      <div className="glass-card-premium p-6 mb-6">
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">From Date</label>
            <input
              type="date"
              value={dateRange.from}
              onChange={(e) => setDateRange({...dateRange, from: e.target.value})}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
            />
          </div>
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">To Date</label>
            <input
              type="date"
              value={dateRange.to}
              onChange={(e) => setDateRange({...dateRange, to: e.target.value})}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
            />
          </div>
        </div>
      </div>

      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : (
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-6">
          <div className="stat-card-premium group">
            <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
            <div className="relative z-10">
              <div className="flex items-center justify-between mb-4">
                <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Revenue</p>
                <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                  <DollarSign className="h-6 w-6 text-[#10B981]" />
                </div>
              </div>
              <div className="stat-number mb-3 text-green-600">₹{reports.totalRevenue.toLocaleString()}</div>
            </div>
          </div>

          <div className="stat-card-premium group">
            <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-red opacity-50"></div>
            <div className="relative z-10">
              <div className="flex items-center justify-between mb-4">
                <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Expenses</p>
                <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #EF444430 0%, #EF444420 100%)', border: '1px solid #EF444430' }}>
                  <TrendingDown className="h-6 w-6 text-[#EF4444]" />
                </div>
              </div>
              <div className="stat-number mb-3 text-red-600">₹{reports.totalExpenses.toLocaleString()}</div>
            </div>
          </div>

          <div className="stat-card-premium group">
            <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50"></div>
            <div className="relative z-10">
              <div className="flex items-center justify-between mb-4">
                <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Net Profit</p>
                <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                  <TrendingUp className="h-6 w-6 text-[#3B82F6]" />
                </div>
              </div>
              <div className={`stat-number mb-3 ${reports.netProfit >= 0 ? 'text-green-600' : 'text-red-600'}`}>
                ₹{reports.netProfit.toLocaleString()}
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}

