"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { reportsApi } from "@/lib/services/api.service"
import { Calendar, Users, CheckCircle, XCircle } from "lucide-react"
import { format } from 'date-fns'

export default function AttendanceReportsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [reports, setReports] = useState<any>({
    totalCheckIns: 0,
    averageDailyAttendance: 0,
    peakHours: [],
    memberAttendance: []
  })
  const [loading, setLoading] = useState(true)
  const [dateRange, setDateRange] = useState({
    from: new Date(new Date().getFullYear(), new Date().getMonth(), 1).toISOString().split('T')[0],
    to: new Date().toISOString().split('T')[0]
  })

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchReports()
  }, [session, status, router, dateRange])

  const fetchReports = async () => {
    try {
      setLoading(true)
      const response = await reportsApi.getAttendance({ dateFrom: dateRange.from, dateTo: dateRange.to })
      const reportData = response?.data || response
      if (reportData) {
        setReports({
          totalCheckIns: reportData.totalCheckIns || reportData.total_check_ins || 0,
          averageDailyAttendance: reportData.averageDailyAttendance || reportData.average_daily_attendance || 0,
          peakHours: reportData.peakHours || reportData.peak_hours || [],
          memberAttendance: reportData.memberAttendance || reportData.member_attendance || []
        })
      }
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch attendance reports")
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-4 sm:mb-8">
        <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">Attendance Reports</h1>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
          View attendance reports and analytics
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
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 sm:gap-6">
          <div className="stat-card-premium group">
            <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
            <div className="relative z-10">
              <div className="flex items-center justify-between mb-4">
                <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Check-ins</p>
                <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                  <CheckCircle className="h-6 w-6 text-[#10B981]" />
                </div>
              </div>
              <div className="stat-number mb-3">{reports.totalCheckIns}</div>
            </div>
          </div>

          <div className="stat-card-premium group">
            <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50"></div>
            <div className="relative z-10">
              <div className="flex items-center justify-between mb-4">
                <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Average Daily Attendance</p>
                <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                  <Users className="h-6 w-6 text-[#3B82F6]" />
                </div>
              </div>
              <div className="stat-number mb-3">{reports.averageDailyAttendance.toFixed(1)}</div>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}

