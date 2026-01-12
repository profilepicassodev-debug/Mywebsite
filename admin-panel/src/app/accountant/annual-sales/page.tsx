"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { accountantApi } from "@/lib/services/api.service"
import { DollarSign, Calendar, Download, TrendingUp, BarChart3 } from "lucide-react"
import { format } from 'date-fns'
import { BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, Legend, ResponsiveContainer } from "recharts"

export default function AnnualSalesPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [salesData, setSalesData] = useState<any>({})
  const [loading, setLoading] = useState(true)
  const [selectedYear, setSelectedYear] = useState(new Date().getFullYear())

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['accountant', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchAnnualSales()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router, selectedYear])

  const fetchAnnualSales = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await accountantApi.getAnnualSalesSheet({
        year: selectedYear,
        ...locationParams
      })
      const data = response?.data || response || {}
      setSalesData(data)
    } catch (error: any) {
      console.error("Error fetching annual sales:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch annual sales")
      setSalesData({})
    } finally {
      setLoading(false)
    }
  }

  const handleExport = () => {
    const csvContent = [
      ['Month', 'Total Revenue', 'Transactions'].join(','),
      ...(salesData.monthly_sales || []).map((month: any) => [
        format(new Date(month.year, month.month - 1, 1), 'MMMM'),
        month.total || 0,
        month.transactions?.length || 0
      ].join(','))
    ].join('\n')

    const blob = new Blob([csvContent], { type: 'text/csv' })
    const url = window.URL.createObjectURL(blob)
    const a = document.createElement('a')
    a.href = url
    a.download = `annual-sales-${selectedYear}.csv`
    a.click()
    window.URL.revokeObjectURL(url)
  }

  const userLocationName = (session?.user as any)?.location_name
  const monthlySales = salesData.monthly_sales || []
  
  const chartData = monthlySales.map((month: any) => ({
    month: format(new Date(month.year, month.month - 1, 1), 'MMM'),
    revenue: month.total || 0
  }))

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6">
      {/* Header */}
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Annual Sales Report</h1>
            {userLocationName && (
              <span className="inline-block px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
                {userLocationName}
              </span>
            )}
          </div>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            View monthly sales breakdown for the selected year
          </p>
        </div>
        <button
          onClick={handleExport}
          className="btn-glass-secondary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 w-full sm:w-auto"
        >
          <Download className="h-3.5 w-3.5 sm:h-4 sm:w-4 mr-1.5 sm:mr-2" />
          <span>Export CSV</span>
        </button>
      </div>

      {/* Summary Stats */}
      <div className="grid grid-cols-1 sm:grid-cols-3 gap-4 sm:gap-6 mb-4 sm:mb-6">
        <div className="stat-card-premium group min-h-[140px] sm:min-h-[160px]">
          <div className="absolute top-0 right-0 w-24 h-24 sm:w-32 sm:h-32 gradient-orb-green opacity-50"></div>
          <div className="relative z-10 h-full flex flex-col">
            <div className="flex items-start justify-between mb-3 sm:mb-4">
              <p className="text-xs sm:text-sm font-bold text-gray-600 uppercase tracking-wider leading-tight flex-1 pr-2 break-words">Total Revenue</p>
              <div className="stat-icon flex-shrink-0" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                <DollarSign className="h-5 w-5 sm:h-6 sm:w-6 text-[#10B981]" />
              </div>
            </div>
            <div className="stat-number text-2xl sm:text-3xl lg:text-4xl mb-2 sm:mb-3 break-words overflow-hidden text-ellipsis">₹{(salesData.total_revenue || 0).toLocaleString()}</div>
          </div>
        </div>
        <div className="stat-card-premium group min-h-[140px] sm:min-h-[160px]">
          <div className="absolute top-0 right-0 w-24 h-24 sm:w-32 sm:h-32 gradient-orb-blue opacity-50"></div>
          <div className="relative z-10 h-full flex flex-col">
            <div className="flex items-start justify-between mb-3 sm:mb-4">
              <p className="text-xs sm:text-sm font-bold text-gray-600 uppercase tracking-wider leading-tight flex-1 pr-2 break-words">Avg Monthly</p>
              <div className="stat-icon flex-shrink-0" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                <TrendingUp className="h-5 w-5 sm:h-6 sm:w-6 text-[#3B82F6]" />
              </div>
            </div>
            <div className="stat-number text-2xl sm:text-3xl lg:text-4xl mb-2 sm:mb-3 break-words overflow-hidden text-ellipsis">₹{(salesData.average_monthly || 0).toLocaleString()}</div>
          </div>
        </div>
        <div className="stat-card-premium group min-h-[140px] sm:min-h-[160px]">
          <div className="absolute top-0 right-0 w-24 h-24 sm:w-32 sm:h-32 gradient-orb-purple opacity-50"></div>
          <div className="relative z-10 h-full flex flex-col">
            <div className="flex items-start justify-between mb-3 sm:mb-4">
              <p className="text-xs sm:text-sm font-bold text-gray-600 uppercase tracking-wider leading-tight flex-1 pr-2 break-words">Year</p>
              <div className="stat-icon flex-shrink-0" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                <Calendar className="h-5 w-5 sm:h-6 sm:w-6 text-[#8B5CF6]" />
              </div>
            </div>
            <div className="stat-number text-base sm:text-lg lg:text-xl mb-2 sm:mb-3 break-words overflow-hidden text-ellipsis">{selectedYear}</div>
          </div>
        </div>
      </div>

      {/* Year Filter */}
      <div className="glass-card-premium p-4 sm:p-6 mb-4 sm:mb-6">
        <div className="flex flex-col sm:flex-row items-start sm:items-center gap-3 sm:gap-4">
          <div className="stat-icon flex-shrink-0" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
            <Calendar className="h-4 w-4 sm:h-5 sm:w-5 text-[#3B82F6]" />
          </div>
          <div className="flex-1 w-full sm:w-auto">
            <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Year</label>
            <input
              type="number"
              value={selectedYear}
              onChange={(e) => setSelectedYear(parseInt(e.target.value) || new Date().getFullYear())}
              min="2020"
              max={new Date().getFullYear()}
              className="glass-input w-full sm:w-32 px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl font-medium text-gray-900 text-sm sm:text-base"
            />
          </div>
        </div>
      </div>

      {/* Chart */}
      {chartData.length > 0 && (
        <div className="glass-card-premium p-4 sm:p-6 mb-4 sm:mb-6">
          <div className="flex items-center gap-2 sm:gap-3 mb-4 sm:mb-6">
            <BarChart3 className="h-4 w-4 sm:h-5 sm:w-5 text-[#3B82F6]" />
            <h2 className="text-lg sm:text-xl font-black text-gray-900">Monthly Revenue Trend</h2>
          </div>
          <ResponsiveContainer width="100%" height={250} className="sm:h-[300px]">
            <BarChart data={chartData}>
              <CartesianGrid strokeDasharray="3 3" stroke="#E5E7EB" />
              <XAxis dataKey="month" stroke="#6B7280" fontSize={12} />
              <YAxis stroke="#6B7280" fontSize={12} />
              <Tooltip 
                formatter={(value: number) => `₹${value.toLocaleString()}`}
                contentStyle={{ backgroundColor: '#1F2937', border: '1px solid #374151', borderRadius: '8px', fontSize: '12px' }}
              />
              <Legend wrapperStyle={{ fontSize: '12px' }} />
              <Bar dataKey="revenue" fill="#10B981" name="Revenue (₹)" />
            </BarChart>
          </ResponsiveContainer>
        </div>
      )}

      {/* Monthly Sales Table */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[300px] sm:min-h-[400px]">
          <div className="animate-spin rounded-full h-10 w-10 sm:h-12 sm:w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : (
        <div className="glass-card-premium overflow-hidden">
          <div className="p-4 sm:p-6">
            {monthlySales.length === 0 ? (
              <div className="text-center py-8 sm:py-12">
                <TrendingUp className="mx-auto h-10 w-10 sm:h-12 sm:w-12 text-gray-400 mb-3" />
                <h3 className="text-xs sm:text-sm font-bold text-gray-900">No sales data</h3>
                <p className="mt-1 text-xs sm:text-sm font-semibold text-gray-600">No sales transactions found for the selected year</p>
              </div>
            ) : (
              <div className="overflow-x-auto -mx-4 sm:-mx-6 px-4 sm:px-6">
                <table className="w-full min-w-[400px]">
                  <thead>
                    <tr className="glass-table-header">
                      <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-[10px] sm:text-xs font-black text-gray-900 uppercase tracking-wider whitespace-nowrap">Month</th>
                      <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-[10px] sm:text-xs font-bold text-white uppercase tracking-wider whitespace-nowrap">Transactions</th>
                      <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-[10px] sm:text-xs font-black text-gray-900 uppercase tracking-wider whitespace-nowrap">Total Revenue</th>
                    </tr>
                  </thead>
                  <tbody>
                    {monthlySales.map((month: any, index: number) => (
                      <tr key={`${month.year}-${month.month}` || index} className="glass-table-row">
                        <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-black text-gray-900">
                          {format(new Date(month.year, month.month - 1, 1), 'MMMM yyyy')}
                        </td>
                        <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-semibold text-gray-900">
                          {month.transactions?.length || 0}
                        </td>
                        <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-black text-gray-900">
                          ₹{parseFloat(month.total || 0).toLocaleString()}
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
          </div>
        </div>
      )}
    </div>
  )
}