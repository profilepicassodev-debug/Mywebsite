"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { cafeApi } from "@/lib/services/api.service"
import { Users, Calendar, CheckCircle } from "lucide-react"
import { format } from 'date-fns'

export default function CafeStaffAttendancePage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [attendance, setAttendance] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [selectedDate, setSelectedDate] = useState(new Date().toISOString().split('T')[0])
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    staff_id: "",
    date: selectedDate,
    shift_start: "",
    shift_end: "",
    status: "present"
  })
  const hasCheckedRef = useRef(false)
  const hasFetchedRef = useRef("")

  useEffect(() => {
    if (status === "loading") {
      hasCheckedRef.current = false
      return
    }
    
    if (hasCheckedRef.current && status === "authenticated") {
      // Re-fetch when date changes
      if (hasFetchedRef.current !== selectedDate) {
        hasFetchedRef.current = selectedDate
        fetchAttendance()
      }
      return
    }
    
    const allowedRoles = ['cafe', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      if (!hasCheckedRef.current) {
        hasCheckedRef.current = true
        router.push("/login")
      }
      return
    }
    
    if (status === "authenticated") {
      hasCheckedRef.current = true
      hasFetchedRef.current = selectedDate
      fetchAttendance()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status, selectedDate]) // Depend on status and selectedDate

  const fetchAttendance = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (cafe users are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await cafeApi.getStaffAttendance({ date: selectedDate, ...locationParams })
      let attendanceData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        attendanceData = attendanceData.filter((a: any) => a.location_id === userLocationId)
      }
      
      setAttendance(attendanceData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch attendance")
      setAttendance([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Get user's location_id to include in the payload
      const userLocationId = session?.user?.location_id || null
      const payload = userLocationId ? { ...formData, location_id: userLocationId } : formData
      
      await cafeApi.markStaffAttendance(payload)
      setShowForm(false)
      setFormData({ staff_id: "", date: selectedDate, shift_start: "", shift_end: "", status: "present" })
      fetchAttendance()
      toast.success("Attendance marked successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to mark attendance")
    }
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex justify-between items-center mb-8">
        <div>
          <div className="flex items-center gap-3 mb-2">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">Cafe Staff Attendance</h1>
            {(session?.user as any)?.location_name && (
              <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
                {(session?.user as any)?.location_name}
              </span>
            )}
          </div>
          <p className="text-base text-gray-600 font-semibold">
            Manage cafe staff attendance and shift timings
          </p>
        </div>
        <button
          onClick={() => setShowForm(true)}
          className="btn-glass-primary font-bold flex items-center"
        >
          <CheckCircle className="h-4 w-4 mr-2" />
          <span>Mark Attendance</span>
        </button>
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
              onChange={(e) => {
                setSelectedDate(e.target.value)
                setFormData({...formData, date: e.target.value})
              }}
              className="glass-input px-4 py-2.5 rounded-xl font-medium"
            />
          </div>
        </div>
      </div>

      {/* Mark Attendance Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">Mark Attendance</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Staff ID</label>
                <input
                  type="text"
                  required
                  value={formData.staff_id}
                  onChange={(e) => setFormData({...formData, staff_id: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Status</label>
                <select
                  value={formData.status}
                  onChange={(e) => setFormData({...formData, status: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="present">Present</option>
                  <option value="absent">Absent</option>
                  <option value="late">Late</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Shift Start</label>
                <input
                  type="time"
                  required
                  value={formData.shift_start}
                  onChange={(e) => setFormData({...formData, shift_start: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Shift End</label>
                <input
                  type="time"
                  required
                  value={formData.shift_end}
                  onChange={(e) => setFormData({...formData, shift_end: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
            </div>
            <div className="flex space-x-2 pt-4">
              <button
                type="submit"
                className="btn-glass-primary font-bold"
              >
                Mark Attendance
              </button>
              <button
                type="button"
                onClick={() => setShowForm(false)}
                className="btn-glass-premium text-gray-700 font-bold px-6"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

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

