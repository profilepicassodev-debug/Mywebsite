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
    if (status === "unauthenticated" || (session?.user?.role !== "admin" && session?.user?.role !== "super_admin")) {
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
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="mb-8">
          <h1 className="text-3xl font-bold">Attendance Reports</h1>
          <p className="text-gray-600 dark:text-gray-400 mt-2">
            View attendance reports and analytics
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
          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
              <div className="flex items-center justify-between mb-4">
                <h3 className="text-lg font-semibold">Total Check-ins</h3>
                <CheckCircle className="h-8 w-8 text-green-500" />
              </div>
              <p className="text-3xl font-bold">{reports.totalCheckIns}</p>
            </div>

            <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
              <div className="flex items-center justify-between mb-4">
                <h3 className="text-lg font-semibold">Average Daily Attendance</h3>
                <Users className="h-8 w-8 text-blue-500" />
              </div>
              <p className="text-3xl font-bold">{reports.averageDailyAttendance.toFixed(1)}</p>
            </div>
          </div>
        )}
      </div>
    </div>
  )
}

