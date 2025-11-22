"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { accountantApi } from "@/lib/services/api.service"
import { DollarSign, Calendar, TrendingUp } from "lucide-react"
import { format } from 'date-fns'

export default function MonthlySalesPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [sales, setSales] = useState({
    membership: 0,
    pt: 0,
    nutrition: 0,
    massage: 0,
    miscellaneous: 0,
    total: 0
  })
  const [selectedMonth, setSelectedMonth] = useState(new Date().getMonth() + 1)
  const [selectedYear, setSelectedYear] = useState(new Date().getFullYear())
  const [loading, setLoading] = useState(true)

  const fetchSales = async () => {
    try {
      setLoading(true)
      const response = await accountantApi.getMonthlySales({ month: selectedMonth.toString(), year: selectedYear.toString() })
      const salesData = response?.data || response
      if (salesData) {
        setSales({
          membership: salesData.membership || salesData.membership_sales || 0,
          pt: salesData.pt || salesData.pt_sales || 0,
          nutrition: salesData.nutrition || salesData.nutrition_sales || 0,
          massage: salesData.massage || salesData.massage_sales || 0,
          miscellaneous: salesData.miscellaneous || salesData.misc_sales || 0,
          total: salesData.total || 0,
        })
      }
    } catch (error: any) {
      console.error("Error fetching sales:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch monthly sales")
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "accountant") {
      router.push("/login")
      return
    }
    fetchSales()
  }, [session, status, router, selectedMonth, selectedYear])

  const salesCategories = [
    { name: "Front Desk - Membership", value: sales.membership, color: "blue" },
    { name: "P.T. Sales", value: sales.pt, color: "green" },
    { name: "Nutrition Sales", value: sales.nutrition, color: "orange" },
    { name: "Massage Sales", value: sales.massage, color: "purple" },
    { name: "Miscellaneous", value: sales.miscellaneous, color: "gray" }
  ]

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="mb-8">
          <h1 className="text-3xl font-bold">Monthly Sales Sheet</h1>
          <p className="text-gray-600 dark:text-gray-400 mt-2">
            View sales breakdown by category for the selected month
          </p>
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6 mb-6">
          <div className="flex items-center space-x-4 mb-4">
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

        <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6 mb-6">
          <div className="flex items-center space-x-4 mb-6">
            <DollarSign className="h-8 w-8 text-green-600" />
            <div>
              <p className="text-sm text-gray-600 dark:text-gray-400">Total Sales</p>
              <p className="text-3xl font-bold">₹{sales.total.toLocaleString()}</p>
            </div>
          </div>

          {loading ? (
            <div className="text-center py-12">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-blue-500 mx-auto"></div>
            </div>
          ) : (
            <div className="space-y-4">
              {salesCategories.map((category) => (
                <div key={category.name} className="flex items-center justify-between p-4 bg-gray-50 dark:bg-gray-700 rounded-lg">
                  <div className="flex items-center space-x-3">
                    <div className={`w-4 h-4 rounded bg-${category.color}-500`}></div>
                    <span className="font-medium">{category.name}</span>
                  </div>
                  <span className="text-lg font-semibold">₹{category.value.toLocaleString()}</span>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

