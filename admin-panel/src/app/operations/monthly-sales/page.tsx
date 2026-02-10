"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { operationsApi } from "@/lib/services/api.service"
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
      // Get user's location_id for filtering (operations managers are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await operationsApi.getMonthlySales({ month: selectedMonth, year: selectedYear, ...locationParams })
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
    const allowedRoles = ['admin', 'super_admin', 'superadmin'] // Operations manager removed
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchSales()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router, selectedMonth, selectedYear])

  const salesCategories = [
    { name: "Front Desk - Membership", value: sales.membership, color: "brand-light-blue" },
    { name: "P.T. Sales", value: sales.pt, color: "green" },
    { name: "Nutrition Sales", value: sales.nutrition, color: "orange" },
    { name: "Massage Sales", value: sales.massage, color: "purple" },
    { name: "Miscellaneous", value: sales.miscellaneous, color: "gray" }
  ]

  const userLocationName = (session?.user as any)?.location_name

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      {/* Header */}
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Monthly Sales Sheet</h1>
          {userLocationName && (
            <span className="px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
              {userLocationName}
            </span>
          )}
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
          View sales breakdown by category for the selected month
        </p>
      </div>

      {/* Month/Year Filter */}
      <div className="glass-card-premium p-4 sm:p-6 mb-4 sm:mb-6">
        <div className="flex flex-col sm:flex-row items-start sm:items-center gap-3 sm:gap-4 mb-3 sm:mb-4">
          <div className="stat-icon flex-shrink-0" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
            <Calendar className="h-4 w-4 sm:h-5 sm:w-5 text-[#3B82F6]" />
          </div>
          <div className="flex flex-col sm:flex-row gap-3 sm:gap-4 w-full sm:w-auto">
            <div className="w-full sm:w-auto">
              <label className="block text-sm font-bold text-gray-900 mb-2">Month</label>
              <select
                value={selectedMonth}
                onChange={(e) => setSelectedMonth(parseInt(e.target.value))}
                className="glass-input w-full sm:w-auto px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl font-medium text-sm sm:text-base"
              >
                {Array.from({ length: 12 }, (_, i) => i + 1).map((month) => (
                  <option key={month} value={month}>
                    {format(new Date(2000, month - 1, 1), "MMMM")}
                  </option>
                ))}
              </select>
            </div>
            <div className="w-full sm:w-auto">
              <label className="block text-sm font-bold text-gray-900 mb-2">Year</label>
              <select
                value={selectedYear}
                onChange={(e) => setSelectedYear(parseInt(e.target.value))}
                className="glass-input w-full sm:w-auto px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl font-medium text-sm sm:text-base"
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

      {/* Total Sales Card */}
      <div className="stat-card-premium group mb-6">
        <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
        <div className="relative z-10">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Sales</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
              <DollarSign className="h-6 w-6 text-[#10B981]" />
            </div>
          </div>
          <div className="stat-number mb-3">₹{sales.total.toLocaleString()}</div>
        </div>
      </div>

      {/* Sales Categories */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : (
        <div className="space-y-4">
          {salesCategories.map((category) => (
            <div key={category.name} className="glass-card-premium p-4 flex items-center justify-between hover:bg-white/30 transition-all">
              <div className="flex items-center gap-3">
                <div className={`w-4 h-4 rounded ${
                  category.color === 'brand-light-blue' ? 'bg-[#3B82F6]' :
                  category.color === 'green' ? 'bg-[#10B981]' :
                  category.color === 'orange' ? 'bg-[#F59E0B]' :
                  category.color === 'purple' ? 'bg-[#8B5CF6]' :
                  'bg-gray-500'
                }`}></div>
                <span className="font-black text-gray-900">{category.name}</span>
              </div>
              <span className="text-lg font-black text-gray-900">₹{category.value.toLocaleString()}</span>
            </div>
          ))}
        </div>
      )}
    </div>
  )
}

