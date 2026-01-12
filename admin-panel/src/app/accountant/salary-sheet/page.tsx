"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { accountantApi } from "@/lib/services/api.service"
import { DollarSign, Calendar, Download, Users } from "lucide-react"
import { format } from 'date-fns'

export default function SalarySheetPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [salaryData, setSalaryData] = useState<any>({})
  const [loading, setLoading] = useState(true)
  const [selectedMonth, setSelectedMonth] = useState(new Date().getMonth() + 1)
  const [selectedYear, setSelectedYear] = useState(new Date().getFullYear())

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['accountant', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchSalarySheet()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router, selectedMonth, selectedYear])

  const fetchSalarySheet = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await accountantApi.getSalarySheet({
        month: selectedMonth,
        year: selectedYear,
        ...locationParams
      })
      const data = response?.data || response || {}
      setSalaryData(data)
    } catch (error: any) {
      console.error("Error fetching salary sheet:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch salary sheet")
      setSalaryData({})
    } finally {
      setLoading(false)
    }
  }

  const handleExport = () => {
    const csvContent = [
      ['Name', 'Department', 'Role', 'Base Salary', 'Present Days', 'Late Days', 'Absent Days', 'Bonuses', 'Deductions', 'Net Salary'].join(','),
      ...(salaryData.salary_sheet || []).map((staff: any) => [
        staff.name || 'N/A',
        staff.department || 'N/A',
        staff.role || 'N/A',
        staff.base_salary || 0,
        staff.present_days || 0,
        staff.late_days || 0,
        staff.absent_days || 0,
        staff.bonuses || 0,
        staff.deductions || 0,
        staff.net_salary || 0
      ].join(','))
    ].join('\n')

    const blob = new Blob([csvContent], { type: 'text/csv' })
    const url = window.URL.createObjectURL(blob)
    const a = document.createElement('a')
    a.href = url
    a.download = `salary-sheet-${selectedMonth}-${selectedYear}.csv`
    a.click()
    window.URL.revokeObjectURL(url)
  }

  const userLocationName = (session?.user as any)?.location_name
  const salarySheet = salaryData.salary_sheet || []

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6">
      {/* Header */}
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Salary Sheet</h1>
            {userLocationName && (
              <span className="inline-block px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
                {userLocationName}
              </span>
            )}
          </div>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            View staff salary breakdown for the selected period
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
          <div className="absolute top-0 right-0 w-24 h-24 sm:w-32 sm:h-32 gradient-orb-blue opacity-50"></div>
          <div className="relative z-10 h-full flex flex-col">
            <div className="flex items-start justify-between mb-3 sm:mb-4">
              <p className="text-xs sm:text-sm font-bold text-gray-600 uppercase tracking-wider leading-tight flex-1 pr-2 break-words">Total Staff</p>
              <div className="stat-icon flex-shrink-0" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                <Users className="h-5 w-5 sm:h-6 sm:w-6 text-[#3B82F6]" />
              </div>
            </div>
            <div className="stat-number text-2xl sm:text-3xl lg:text-4xl mb-2 sm:mb-3 break-words overflow-hidden text-ellipsis">{salaryData.staff_count || 0}</div>
          </div>
        </div>
        <div className="stat-card-premium group min-h-[140px] sm:min-h-[160px]">
          <div className="absolute top-0 right-0 w-24 h-24 sm:w-32 sm:h-32 gradient-orb-green opacity-50"></div>
          <div className="relative z-10 h-full flex flex-col">
            <div className="flex items-start justify-between mb-3 sm:mb-4">
              <p className="text-xs sm:text-sm font-bold text-gray-600 uppercase tracking-wider leading-tight flex-1 pr-2 break-words">Total Payroll</p>
              <div className="stat-icon flex-shrink-0" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                <DollarSign className="h-5 w-5 sm:h-6 sm:w-6 text-[#10B981]" />
              </div>
            </div>
            <div className="stat-number text-2xl sm:text-3xl lg:text-4xl mb-2 sm:mb-3 break-words overflow-hidden text-ellipsis">₹{(salaryData.total_payroll || 0).toLocaleString()}</div>
          </div>
        </div>
        <div className="stat-card-premium group min-h-[140px] sm:min-h-[160px]">
          <div className="absolute top-0 right-0 w-24 h-24 sm:w-32 sm:h-32 gradient-orb-purple opacity-50"></div>
          <div className="relative z-10 h-full flex flex-col">
            <div className="flex items-start justify-between mb-3 sm:mb-4">
              <p className="text-xs sm:text-sm font-bold text-gray-600 uppercase tracking-wider leading-tight flex-1 pr-2 break-words">Period</p>
              <div className="stat-icon flex-shrink-0" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                <Calendar className="h-5 w-5 sm:h-6 sm:w-6 text-[#8B5CF6]" />
              </div>
            </div>
            <div className="stat-number text-base sm:text-lg lg:text-xl mb-2 sm:mb-3 break-words overflow-hidden text-ellipsis">{format(new Date(selectedYear, selectedMonth - 1, 1), 'MMM yyyy')}</div>
          </div>
        </div>
      </div>

      {/* Month/Year Filter */}
      <div className="glass-card-premium p-4 sm:p-6 mb-4 sm:mb-6">
        <div className="flex flex-col sm:flex-row items-start sm:items-center gap-3 sm:gap-4">
          <div className="stat-icon flex-shrink-0" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
            <Calendar className="h-4 w-4 sm:h-5 sm:w-5 text-[#3B82F6]" />
          </div>
          <div className="flex flex-col sm:flex-row gap-3 sm:gap-4 flex-1 w-full sm:w-auto">
            <div className="flex-1 sm:flex-none">
              <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Month</label>
              <select
                value={selectedMonth}
                onChange={(e) => setSelectedMonth(parseInt(e.target.value))}
                className="glass-input w-full sm:w-auto px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl font-medium text-gray-900 text-sm sm:text-base"
              >
                {Array.from({ length: 12 }, (_, i) => i + 1).map((month) => (
                  <option key={month} value={month}>
                    {format(new Date(2000, month - 1, 1), 'MMMM')}
                  </option>
                ))}
              </select>
            </div>
            <div className="flex-1 sm:flex-none">
              <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Year</label>
              <input
                type="number"
                value={selectedYear}
                onChange={(e) => setSelectedYear(parseInt(e.target.value) || new Date().getFullYear())}
                min="2020"
                max={new Date().getFullYear()}
                className="glass-input w-full sm:w-auto px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl font-medium text-gray-900 text-sm sm:text-base"
              />
            </div>
          </div>
        </div>
      </div>

      {/* Salary Sheet Table */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[300px] sm:min-h-[400px]">
          <div className="animate-spin rounded-full h-10 w-10 sm:h-12 sm:w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : (
        <div className="glass-card-premium overflow-hidden">
          <div className="p-4 sm:p-6">
            {salarySheet.length === 0 ? (
              <div className="text-center py-8 sm:py-12">
                <Users className="mx-auto h-10 w-10 sm:h-12 sm:w-12 text-gray-400 mb-3" />
                <h3 className="text-xs sm:text-sm font-bold text-gray-900">No salary records</h3>
                <p className="mt-1 text-xs sm:text-sm font-semibold text-gray-600">No salary records found for the selected period</p>
              </div>
            ) : (
              <div className="overflow-x-auto -mx-4 sm:-mx-6 px-4 sm:px-6">
                <table className="w-full min-w-[800px]">
                  <thead>
                    <tr className="glass-table-header">
                      <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-[10px] sm:text-xs font-black text-gray-900 uppercase tracking-wider whitespace-nowrap">Name</th>
                      <th className="hidden md:table-cell px-6 py-4 text-left text-xs font-bold text-white uppercase tracking-wider whitespace-nowrap">Department</th>
                      <th className="hidden lg:table-cell px-6 py-4 text-left text-xs font-bold text-white uppercase tracking-wider whitespace-nowrap">Role</th>
                      <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-[10px] sm:text-xs font-bold text-white uppercase tracking-wider whitespace-nowrap">Base Salary</th>
                      <th className="hidden sm:table-cell px-6 py-4 text-left text-xs font-bold text-white uppercase tracking-wider whitespace-nowrap">Present</th>
                      <th className="hidden md:table-cell px-6 py-4 text-left text-xs font-bold text-white uppercase tracking-wider whitespace-nowrap">Late</th>
                      <th className="hidden md:table-cell px-6 py-4 text-left text-xs font-bold text-white uppercase tracking-wider whitespace-nowrap">Absent</th>
                      <th className="hidden lg:table-cell px-6 py-4 text-left text-xs font-bold text-white uppercase tracking-wider whitespace-nowrap">Bonuses</th>
                      <th className="hidden lg:table-cell px-6 py-4 text-left text-xs font-bold text-white uppercase tracking-wider whitespace-nowrap">Deductions</th>
                      <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-[10px] sm:text-xs font-black text-gray-900 uppercase tracking-wider whitespace-nowrap">Net Salary</th>
                    </tr>
                  </thead>
                  <tbody>
                    {salarySheet.map((staff: any, index: number) => (
                      <tr key={staff.staff_id || index} className="glass-table-row">
                        <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-black text-gray-900 truncate max-w-[120px] sm:max-w-none">{staff.name || 'N/A'}</td>
                        <td className="hidden md:table-cell px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">{staff.department || 'N/A'}</td>
                        <td className="hidden lg:table-cell px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">{staff.role || 'N/A'}</td>
                        <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-semibold text-gray-900">₹{parseFloat(staff.base_salary || 0).toLocaleString()}</td>
                        <td className="hidden sm:table-cell px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">{staff.present_days || 0}</td>
                        <td className="hidden md:table-cell px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">{staff.late_days || 0}</td>
                        <td className="hidden md:table-cell px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">{staff.absent_days || 0}</td>
                        <td className="hidden lg:table-cell px-6 py-4 whitespace-nowrap text-sm font-semibold text-green-600">₹{parseFloat(staff.bonuses || 0).toLocaleString()}</td>
                        <td className="hidden lg:table-cell px-6 py-4 whitespace-nowrap text-sm font-semibold text-red-600">₹{parseFloat(staff.deductions || 0).toLocaleString()}</td>
                        <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-black text-gray-900">₹{parseFloat(staff.net_salary || 0).toLocaleString()}</td>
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