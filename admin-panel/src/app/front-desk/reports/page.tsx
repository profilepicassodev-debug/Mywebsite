"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { frontDeskApi, attendanceApi } from "@/lib/services/api.service"
import { FileText, Users, Calendar, TrendingUp } from "lucide-react"
import { format } from 'date-fns'

export default function FrontDeskReportsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [reports, setReports] = useState({
    todayEnquiries: 0,
    todayRegistrations: 0,
    todayAttendance: 0,
    pendingFollowups: 0
  })
  const [loading, setLoading] = useState(true)
  const [selectedDate, setSelectedDate] = useState(new Date().toISOString().split('T')[0])

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "front_desk") {
      router.push("/login")
      return
    }
    fetchReports()
  }, [session, status, router, selectedDate])

  const fetchReports = async () => {
    try {
      setLoading(true)
      const [enquiriesResponse, attendanceResponse] = await Promise.all([
        frontDeskApi.getEnquiries(),
        attendanceApi.getAll({ date: selectedDate })
      ])
      const enquiries = Array.isArray(enquiriesResponse?.data) ? enquiriesResponse.data : (Array.isArray(enquiriesResponse) ? enquiriesResponse : [])
      const attendance = Array.isArray(attendanceResponse?.data) ? attendanceResponse.data : (Array.isArray(attendanceResponse) ? attendanceResponse : [])
      
      setReports({
        todayEnquiries: enquiries.filter((e: any) => (e.created_at || e.createdAt)?.startsWith(selectedDate)).length,
        todayRegistrations: 0, // TODO: Get from registrations API
        todayAttendance: attendance.length,
        pendingFollowups: enquiries.filter((e: any) => e.status === "followup" || e.status === "follow_up").length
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
          <h1 className="text-3xl font-bold">Daily Reports</h1>
          <p className="text-gray-600 dark:text-gray-400 mt-2">
            View today's summary and statistics
          </p>
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6 mb-6">
          <div className="flex items-center space-x-4">
            <Calendar className="h-5 w-5 text-gray-400" />
            <input
              type="date"
              value={selectedDate}
              onChange={(e) => setSelectedDate(e.target.value)}
              className="px-4 py-2 border rounded-lg dark:bg-gray-700"
            />
          </div>
        </div>

        {loading ? (
          <div className="text-center py-12">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-blue-500 mx-auto"></div>
          </div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
            <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
              <div className="flex items-center justify-between mb-4">
                <h3 className="text-lg font-semibold">Today's Enquiries</h3>
                <FileText className="h-8 w-8 text-blue-500" />
              </div>
              <p className="text-3xl font-bold">{reports.todayEnquiries}</p>
            </div>

            <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
              <div className="flex items-center justify-between mb-4">
                <h3 className="text-lg font-semibold">Today's Registrations</h3>
                <Users className="h-8 w-8 text-green-500" />
              </div>
              <p className="text-3xl font-bold">{reports.todayRegistrations}</p>
            </div>

            <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
              <div className="flex items-center justify-between mb-4">
                <h3 className="text-lg font-semibold">Today's Attendance</h3>
                <Calendar className="h-8 w-8 text-purple-500" />
              </div>
              <p className="text-3xl font-bold">{reports.todayAttendance}</p>
            </div>

            <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
              <div className="flex items-center justify-between mb-4">
                <h3 className="text-lg font-semibold">Pending Follow-ups</h3>
                <TrendingUp className="h-8 w-8 text-yellow-500" />
              </div>
              <p className="text-3xl font-bold">{reports.pendingFollowups}</p>
            </div>
          </div>
        )}
      </div>
    </div>
  )
}

