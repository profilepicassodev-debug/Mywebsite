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
    if (status === "unauthenticated" || (session?.user?.role !== "admin" && session?.user?.role !== "super_admin")) {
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
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="mb-8">
          <h1 className="text-3xl font-bold">Financial Reports</h1>
          <p className="text-gray-600 dark:text-gray-400 mt-2">
            View financial reports and analytics
          </p>
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6 mb-6">
          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="block text-sm font-medium mb-2">From Date</label>
              <input
                type="date"
                value={dateRange.from}
                onChange={(e) => setDateRange({...dateRange, from: e.target.value})}
                className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
              />
            </div>
            <div>
              <label className="block text-sm font-medium mb-2">To Date</label>
              <input
                type="date"
                value={dateRange.to}
                onChange={(e) => setDateRange({...dateRange, to: e.target.value})}
                className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
              />
            </div>
          </div>
        </div>

        {loading ? (
          <div className="text-center py-12">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-blue-500 mx-auto"></div>
          </div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
            <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
              <div className="flex items-center justify-between mb-4">
                <h3 className="text-lg font-semibold">Total Revenue</h3>
                <DollarSign className="h-8 w-8 text-green-500" />
              </div>
              <p className="text-3xl font-bold text-green-600">${reports.totalRevenue.toLocaleString()}</p>
            </div>

            <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
              <div className="flex items-center justify-between mb-4">
                <h3 className="text-lg font-semibold">Total Expenses</h3>
                <TrendingDown className="h-8 w-8 text-red-500" />
              </div>
              <p className="text-3xl font-bold text-red-600">${reports.totalExpenses.toLocaleString()}</p>
            </div>

            <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
              <div className="flex items-center justify-between mb-4">
                <h3 className="text-lg font-semibold">Net Profit</h3>
                <TrendingUp className="h-8 w-8 text-blue-500" />
              </div>
              <p className={`text-3xl font-bold ${reports.netProfit >= 0 ? 'text-green-600' : 'text-red-600'}`}>
                ${reports.netProfit.toLocaleString()}
              </p>
            </div>
          </div>
        )}
      </div>
    </div>
  )
}

