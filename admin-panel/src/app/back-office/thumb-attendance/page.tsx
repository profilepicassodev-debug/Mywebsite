"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { backOfficeApi, membersApi } from "@/lib/services/api.service"
import { Fingerprint, Calendar, Users } from "lucide-react"
import { format } from 'date-fns'

export default function ThumbAttendancePage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [attendance, setAttendance] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [selectedDate, setSelectedDate] = useState(new Date().toISOString().split('T')[0])

  const fetchData = async () => {
    try {
      setLoading(true)
      const [attendanceResponse, membersResponse] = await Promise.all([
        backOfficeApi.getThumbAttendance({ date: selectedDate }),
        membersApi.getAll()
      ])
      const attendanceData = Array.isArray(attendanceResponse?.data) ? attendanceResponse.data : (Array.isArray(attendanceResponse) ? attendanceResponse : [])
      const membersData = Array.isArray(membersResponse?.data) ? membersResponse.data : (Array.isArray(membersResponse) ? membersResponse : [])
      
      // Filter by selected date - attendance now uses check_in from eSSL
      const filtered = attendanceData.filter((record: any) => {
        const checkIn = record.check_in || record.checkIn || record.ts || record.timestamp
        if (!checkIn) return false
        const recordDate = format(new Date(checkIn), "yyyy-MM-dd")
        return recordDate === selectedDate
      })
      
      setAttendance(filtered)
      setMembers(membersData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch attendance")
      setAttendance([])
      setMembers([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "back_office") {
      router.push("/login")
      return
    }
    fetchData()
  }, [session, status, router, selectedDate])

  const getMemberName = (memberId: string) => {
    const member = members.find(m => (m.id || m._id) === memberId || m.member_id === memberId)
    return member ? `${member.first_name || member.firstName} ${member.last_name || member.lastName}` : memberId
  }

  // Count check-ins and check-outs from eSSL attendance
  const totalCheckIns = attendance.filter((r: any) => r.check_in && !r.check_out).length + attendance.filter((r: any) => r.type === 'checkin' || r.type === 'in').length
  const totalCheckOuts = attendance.filter((r: any) => r.check_out).length + attendance.filter((r: any) => r.type === 'checkout' || r.type === 'out').length

  return (
    <div className="glass-container-premium p-8">
      <div className="mb-8">
        <h1 className="text-3xl font-bold text-white">Thumb Machine Attendance</h1>
        <p className="text-base text-white/70 mt-2">
          View attendance records from biometric thumb machine with member details
        </p>
      </div>

      {/* Date Filter */}
      <div className="glass-card-premium p-6 mb-6">
        <div className="flex items-center gap-4">
          <Calendar className="h-5 w-5 text-white/70" />
          <div>
            <label className="block text-sm font-bold text-white mb-2">Select Date</label>
            <input
              type="date"
              value={selectedDate}
              onChange={(e) => setSelectedDate(e.target.value)}
              className="glass-input px-4 py-2.5 rounded-xl font-medium"
            />
          </div>
        </div>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mb-6">
        <div className="stat-card-premium">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-white/70 uppercase tracking-wider">Total Records</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
              <Fingerprint className="h-6 w-6 text-[#3B82F6]" />
            </div>
          </div>
          <div className="text-3xl font-bold text-white">{attendance.length}</div>
        </div>
        <div className="stat-card-premium">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-white/70 uppercase tracking-wider">Check-ins</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
              <Users className="h-6 w-6 text-[#10B981]" />
            </div>
          </div>
          <div className="text-3xl font-bold text-white">{totalCheckIns}</div>
        </div>
        <div className="stat-card-premium">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-white/70 uppercase tracking-wider">Check-outs</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
              <Users className="h-6 w-6 text-[#F59E0B]" />
            </div>
          </div>
          <div className="text-3xl font-bold text-white">{totalCheckOuts}</div>
        </div>
      </div>

      {/* Attendance Table */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : attendance.length === 0 ? (
            <div className="text-center py-12">
              <Fingerprint className="mx-auto h-12 w-12 text-white/40" />
              <h3 className="mt-2 text-sm font-bold text-white">No attendance records</h3>
              <p className="mt-1 text-sm font-semibold text-white/70">
                No attendance records found for {format(new Date(selectedDate), 'MMM dd, yyyy')}
              </p>
            </div>
          ) : (
            <div className="overflow-x-auto">
              <table className="w-full">
                <thead>
                  <tr className="glass-table-header">
                    <th className="px-6 py-3 text-left text-sm font-bold text-white">Member</th>
                    <th className="px-6 py-3 text-left text-sm font-bold text-white">Member ID</th>
                    <th className="px-6 py-3 text-left text-sm font-bold text-white">Type</th>
                    <th className="px-6 py-3 text-left text-sm font-bold text-white">Timestamp</th>
                  </tr>
                </thead>
                <tbody>
                  {attendance.map((record: any) => (
                    <tr key={record.id || record._id} className="glass-table-row">
                      <td className="px-6 py-4 whitespace-nowrap text-white font-semibold">
                        {getMemberName(record.member_id)}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-white/70 font-semibold">
                        {record.member_id}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <div className="flex items-center gap-2">
                          <span className={`glass-badge ${
                            (record.check_in && !record.check_out) || record.type === "checkin" || record.type === "in"
                              ? 'bg-green-500/20 text-green-400 border-green-500/30' 
                              : 'bg-blue-500/20 text-blue-400 border-blue-500/30'
                          }`}>
                            {(record.check_in && !record.check_out) || record.type === "checkin" || record.type === "in" ? "Check-in" : "Check-out"}
                          </span>
                          {record.essl_transactions && record.essl_transactions.length > 0 && (
                            <span className="text-xs px-2 py-1 bg-blue-500/20 text-blue-400 border border-blue-500/30 rounded-lg font-bold">
                              eSSL
                            </span>
                          )}
                        </div>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-white/70 font-semibold">
                        {record.check_in && format(new Date(record.check_in), "MMM dd, yyyy HH:mm")}
                        {!record.check_in && record.ts && format(new Date(record.ts), "MMM dd, yyyy HH:mm")}
                        {!record.check_in && !record.ts && record.timestamp && format(new Date(record.timestamp), "MMM dd, yyyy HH:mm")}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

