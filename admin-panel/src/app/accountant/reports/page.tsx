"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { accountantApi } from "@/lib/services/api.service"
import { FileText, Download, DollarSign, TrendingUp } from "lucide-react"

export default function AccountantReportsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [reports, setReports] = useState({
    revenue: 0,
    expenses: 0
  })
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "accountant") {
      router.push("/login")
      return
    }
    fetchReports()
  }, [session, status, router])

  const fetchReports = async () => {
    try {
      setLoading(true)
      const [revenueResponse, expensesResponse] = await Promise.all([
        accountantApi.getReports({ report_type: 'revenue' }),
        accountantApi.getReports({ report_type: 'expenses' })
      ])
      const revenueData = revenueResponse?.data || revenueResponse
      const expensesData = expensesResponse?.data || expensesResponse
      setReports({
        revenue: revenueData?.total || revenueData?.revenue || 0,
        expenses: expensesData?.total || expensesData?.expenses || 0
      })
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch reports")
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="mb-8">
          <h1 className="text-3xl font-bold">Accountant Reports</h1>
          <p className="text-gray-600 dark:text-gray-400 mt-2">
            Generate and view financial reports
          </p>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 gap-6 mb-8">
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
            <div className="flex items-center space-x-4">
              <DollarSign className="h-8 w-8 text-green-600" />
              <div>
                <p className="text-sm text-gray-600 dark:text-gray-400">Total Revenue</p>
                <p className="text-2xl font-bold">₹{reports.revenue.toLocaleString()}</p>
              </div>
            </div>
          </div>
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
            <div className="flex items-center space-x-4">
              <TrendingUp className="h-8 w-8 text-red-600" />
              <div>
                <p className="text-sm text-gray-600 dark:text-gray-400">Total Expenses</p>
                <p className="text-2xl font-bold">₹{reports.expenses.toLocaleString()}</p>
              </div>
            </div>
          </div>
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
          <h2 className="text-xl font-semibold mb-4">Available Reports</h2>
          <div className="space-y-3">
            <button className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg flex items-center justify-between">
              <span>Revenue Report</span>
              <Download className="h-4 w-4" />
            </button>
            <button className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg flex items-center justify-between">
              <span>Expenses Report</span>
              <Download className="h-4 w-4" />
            </button>
            <button className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg flex items-center justify-between">
              <span>Monthly Sales Sheet</span>
              <Download className="h-4 w-4" />
            </button>
            <button className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg flex items-center justify-between">
              <span>Cash Book Report</span>
              <Download className="h-4 w-4" />
            </button>
          </div>
        </div>
      </div>
    </div>
  )
}

