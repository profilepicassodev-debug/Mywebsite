"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { operationsApi } from "@/lib/services/api.service"
import { BarChart3, TrendingUp, DollarSign, Download, Filter } from "lucide-react"
import { format, startOfMonth, endOfMonth, subMonths } from "date-fns"
import { BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, Legend, ResponsiveContainer } from "recharts"

export default function DepartmentSalesReportPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [reportData, setReportData] = useState<any>({})
  const [loading, setLoading] = useState(true)
  const [dateRange, setDateRange] = useState({
    start: format(startOfMonth(new Date()), 'yyyy-MM-dd'),
    end: format(endOfMonth(new Date()), 'yyyy-MM-dd')
  })
  const [selectedDepartment, setSelectedDepartment] = useState<string>('all')

  const fetchReport = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (operations managers are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const startDate = new Date(dateRange.start)
      const response = await operationsApi.getDepartmentSalesReport({
        month: startDate.getMonth() + 1, // getMonth() returns 0-11
        year: startDate.getFullYear(),
        department: selectedDepartment !== 'all' ? selectedDepartment : undefined,
        ...locationParams
      })
      const data = response?.data || response || {}
      setReportData(data)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch report")
      setReportData({})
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
    fetchReport()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router, dateRange, selectedDepartment])

  const handleExport = () => {
    const csvContent = [
      ['Department', 'New Sales', 'Renewals', 'Nutrition Sales', 'Merchandise', 'Miscellaneous', 'Total'].join(','),
      ...Object.entries(reportData.departments || {}).map(([dept, data]: [string, any]) => [
        dept,
        data.new_sales || 0,
        data.renewals || 0,
        data.nutrition_sales || 0,
        data.merchandise || 0,
        data.miscellaneous || 0,
        data.total || 0
      ].join(','))
    ].join('\n')

    const blob = new Blob([csvContent], { type: 'text/csv' })
    const url = window.URL.createObjectURL(blob)
    const a = document.createElement('a')
    a.href = url
    a.download = `department-sales-report-${format(new Date(), 'yyyy-MM-dd')}.csv`
    a.click()
    window.URL.revokeObjectURL(url)
  }

  const departments = [
    { id: 'all', label: 'All Departments' },
    { id: 'front_desk', label: 'Front Desk' },
    { id: 'fitness', label: 'Fitness' },
    { id: 'nutrition', label: 'Nutrition' },
    { id: 'massage', label: 'Massage/SPA' },
    { id: 'cafe', label: 'Cafe' },
    { id: 'merchandise', label: 'Merchandise' },
  ]

  const chartData = Object.entries(reportData.departments || {}).map(([dept, data]: [string, any]) => ({
    department: dept.replace('_', ' ').replace(/\b\w/g, (l: string) => l.toUpperCase()),
    'New Sales': data.new_sales || 0,
    'Renewals': data.renewals || 0,
    'Nutrition': data.nutrition_sales || 0,
    'Merchandise': data.merchandise || 0,
    'Miscellaneous': data.miscellaneous || 0,
  }))

  const totalRevenue = Object.values(reportData.departments || {}).reduce((sum: number, dept: any) => sum + (dept.total || 0), 0)

  const userLocationName = (session?.user as any)?.location_name

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Department-wise Sales Report</h1>
            {userLocationName && (
              <span className="px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
                {userLocationName}
              </span>
            )}
          </div>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            View sales breakdown by department
          </p>
        </div>
        <div className="flex gap-2 sm:gap-3 w-full sm:w-auto">
          <button
            onClick={handleExport}
            className="btn-glass-secondary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
          >
            <Download size={16} className="sm:w-4 sm:h-4 mr-2" />
            Export CSV
          </button>
        </div>
      </div>

      {/* Filters */}
      <div className="glass-card-premium p-6 mb-6">
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3 sm:gap-4">
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Start Date</label>
            <input
              type="date"
              value={dateRange.start}
              onChange={(e) => setDateRange({...dateRange, start: e.target.value})}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
            />
          </div>
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">End Date</label>
            <input
              type="date"
              value={dateRange.end}
              onChange={(e) => setDateRange({...dateRange, end: e.target.value})}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
            />
          </div>
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Department</label>
            <select
              value={selectedDepartment}
              onChange={(e) => setSelectedDepartment(e.target.value)}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
            >
              {departments.map((dept) => (
                <option key={dept.id} value={dept.id}>{dept.label}</option>
              ))}
            </select>
          </div>
        </div>
      </div>

      {/* Total Revenue */}
      <div className="stat-card-premium group mb-6">
        <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
        <div className="relative z-10">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Revenue</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
              <DollarSign className="h-6 w-6 text-[#10B981]" />
            </div>
          </div>
          <div className="stat-number mb-3">₹{totalRevenue.toLocaleString()}</div>
        </div>
      </div>

      {/* Chart */}
      {chartData.length > 0 && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">Sales by Department</h2>
          <ResponsiveContainer width="100%" height={400}>
            <BarChart data={chartData}>
              <CartesianGrid strokeDasharray="3 3" stroke="rgba(0,0,0,0.1)" />
              <XAxis dataKey="department" stroke="rgba(0,0,0,0.7)" />
              <YAxis stroke="rgba(0,0,0,0.7)" />
              <Tooltip
                contentStyle={{
                  backgroundColor: 'rgba(255, 255, 255, 0.95)',
                  border: '1px solid rgba(255, 255, 255, 0.3)',
                  borderRadius: '8px'
                }}
              />
              <Legend />
              <Bar dataKey="New Sales" fill="#3B82F6" />
              <Bar dataKey="Renewals" fill="#8B5CF6" />
              <Bar dataKey="Nutrition" fill="#10B981" />
              <Bar dataKey="Merchandise" fill="#F59E0B" />
              <Bar dataKey="Miscellaneous" fill="#EF4444" />
            </BarChart>
          </ResponsiveContainer>
        </div>
      )}

      {/* Department Breakdown */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : Object.keys(reportData.departments || {}).length === 0 ? (
            <div className="text-center py-12">
              <BarChart3 className="mx-auto h-12 w-12 text-gray-400" />
              <h3 className="mt-2 text-sm font-black text-gray-900">No sales data</h3>
              <p className="mt-1 text-sm font-semibold text-gray-600">
                No sales data found for the selected period
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {Object.entries(reportData.departments || {}).map(([dept, data]: [string, any]) => (
                <div key={dept} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                  <div className="flex items-center justify-between mb-4">
                    <h3 className="font-black text-xl text-gray-900">
                      {dept.replace('_', ' ').replace(/\b\w/g, (l: string) => l.toUpperCase())}
                    </h3>
                    <div className="text-right">
                      <div className="text-2xl font-black text-gray-900">₹{(data.total || 0).toLocaleString()}</div>
                      <div className="text-sm text-gray-600 font-semibold">Total</div>
                    </div>
                  </div>
                  <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-5 gap-3 sm:gap-4">
                    <div>
                      <p className="text-sm text-gray-600 font-semibold mb-1">New Sales</p>
                      <p className="text-lg font-black text-gray-900">₹{(data.new_sales || 0).toLocaleString()}</p>
                    </div>
                    <div>
                      <p className="text-sm text-gray-600 font-semibold mb-1">Renewals</p>
                      <p className="text-lg font-black text-gray-900">₹{(data.renewals || 0).toLocaleString()}</p>
                    </div>
                    <div>
                      <p className="text-sm text-gray-600 font-semibold mb-1">Nutrition</p>
                      <p className="text-lg font-black text-gray-900">₹{(data.nutrition_sales || 0).toLocaleString()}</p>
                    </div>
                    <div>
                      <p className="text-sm text-gray-600 font-semibold mb-1">Merchandise</p>
                      <p className="text-lg font-black text-gray-900">₹{(data.merchandise || 0).toLocaleString()}</p>
                    </div>
                    <div>
                      <p className="text-sm text-gray-600 font-semibold mb-1">Miscellaneous</p>
                      <p className="text-lg font-black text-gray-900">₹{(data.miscellaneous || 0).toLocaleString()}</p>
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

