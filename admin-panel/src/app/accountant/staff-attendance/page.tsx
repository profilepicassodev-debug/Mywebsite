"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { accountantApi } from "@/lib/services/api.service"
import { Users, Calendar, CheckCircle } from "lucide-react"
import { format } from 'date-fns'

export default function StaffAttendancePage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [attendance, setAttendance] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [selectedDate, setSelectedDate] = useState(new Date().toISOString().split('T')[0])

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['accountant', 'admin', 'super_admin', 'superadmin', 'hrm']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchAttendance()
  }, [session, status, router, selectedDate])

  const fetchAttendance = async () => {
    try {
      setLoading(true)
      const response = await accountantApi.getStaffAttendance({ date: selectedDate })
      const attendanceData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setAttendance(attendanceData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch attendance")
      setAttendance([])
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="glass-container-premium p-8">
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Staff Attendance</h1>
        <p className="text-base text-gray-600 font-semibold">
          View and manage staff attendance records
        </p>
      </div>

      {/* Date Filter */}
      <div className="glass-card-premium p-6 mb-6">
        <div className="flex items-center space-x-4">
          <Calendar className="h-5 w-5 text-gray-400" />
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Select Date</label>
            <input
              type="date"
              value={selectedDate}
              onChange={(e) => setSelectedDate(e.target.value)}
              className="glass-input px-4 py-2.5 rounded-xl font-medium"
            />
          </div>
        </div>
      </div>

      {/* Attendance Table */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : (
        <div className="glass-card-premium overflow-hidden">
          <table className="w-full">
            <thead className="bg-white/30 border-b-2 border-white/50">
              <tr>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Staff ID</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Date</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Shift Start</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Shift End</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Status</th>
                </tr>
            </thead>
            <tbody className="divide-y-2 divide-white/50">
              {attendance.length === 0 ? (
                <tr>
                  <td colSpan={5} className="px-6 py-12 text-center text-gray-600 font-semibold">No attendance records found</td>
                </tr>
              ) : (
                attendance.map((record) => (
                  <tr key={record.id} className="hover:bg-white/20 transition-colors">
                    <td className="px-6 py-4 whitespace-nowrap text-sm font-black text-gray-900">{record.staff_id}</td>
                    <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">
                      {record.date && format(new Date(record.date), "MMM dd, yyyy")}
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">{record.shift_start || "N/A"}</td>
                    <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">{record.shift_end || "N/A"}</td>
                    <td className="px-6 py-4 whitespace-nowrap">
                      <span className={`px-3 py-1.5 rounded-xl text-xs font-bold border-2 ${
                        record.status === "present" ? "bg-green-100 text-green-800 border-green-200" :
                        record.status === "absent" ? "bg-red-100 text-red-800 border-red-200" :
                        "bg-yellow-100 text-yellow-800 border-yellow-200"
                      }`}>
                        {record.status || "N/A"}
                      </span>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      )}
    </div>
  )
}

