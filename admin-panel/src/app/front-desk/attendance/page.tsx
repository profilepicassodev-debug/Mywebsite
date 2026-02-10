"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { frontDeskApi } from "@/lib/services/api.service"
import { CheckCircle, Clock, User, Calendar, Fingerprint } from "lucide-react"

export default function FrontDeskAttendancePage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [attendance, setAttendance] = useState<any[]>([])
  const [stats, setStats] = useState({
    todayCheckins: 0,
    currentlyInGym: 0,
    weekTotal: 0
  })
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['front_desk', 'admin', 'superadmin', 'super_admin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchAttendance()
    fetchStats()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const fetchAttendance = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (front desk users are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await frontDeskApi.getAttendance(locationParams)
      let data = response?.data || response || []
      data = Array.isArray(data) ? data : []
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        data = data.filter((a: any) => a.location_id === userLocationId)
      }
      
      setAttendance(data)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch attendance")
    } finally {
      setLoading(false)
    }
  }

  const fetchStats = async () => {
    try {
      const response = await frontDeskApi.getAttendanceStats()
      const data = response?.data || response || {}
      setStats({
        todayCheckins: data.today_checkins || 0,
        currentlyInGym: data.currently_in_gym || 0,
        weekTotal: data.week_total || 0
      })
    } catch (error: any) {
      console.error("Error fetching stats:", error)
    }
  }

  const formatTime = (timestamp: string) => {
    if (!timestamp) return "N/A"
    return new Date(timestamp).toLocaleTimeString('en-IN', { hour: '2-digit', minute: '2-digit' })
  }

  return (
    <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Attendance (eSSL Biometric)</h1>
          {(session?.user as any)?.location_name && (
            <span className="inline-block px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
              {(session?.user as any)?.location_name}
            </span>
          )}
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">Real-time attendance from biometric devices</p>
      </div>

      {/* Stats Grid */}
      <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 gap-4 sm:gap-6 mb-6 sm:mb-8">
        <div className="stat-card-premium">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Today's Check-ins</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                <CheckCircle className="h-6 w-6" style={{ color: '#3B82F6' }} />
              </div>
            </div>
            <div className="stat-number mb-3">{stats.todayCheckins}</div>
          </div>
        </div>

        <div className="stat-card-premium">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Currently in Gym</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                <User className="h-6 w-6" style={{ color: '#10B981' }} />
              </div>
            </div>
            <div className="stat-number mb-3">{stats.currentlyInGym}</div>
          </div>
        </div>

        <div className="stat-card-premium">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-purple opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">This Week Total</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                <Calendar className="h-6 w-6" style={{ color: '#8B5CF6' }} />
              </div>
            </div>
            <div className="stat-number mb-3">{stats.weekTotal}</div>
          </div>
        </div>
      </div>

      {/* Attendance List */}
      <div className="glass-card-premium p-4 sm:p-6">
        <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3 sm:gap-0 mb-4 sm:mb-6">
          <h2 className="text-lg sm:text-xl font-black text-gray-900">Today's Attendance</h2>
          <button
            onClick={fetchAttendance}
            className="px-3 sm:px-4 py-1.5 sm:py-2 bg-gradient-to-r from-[#87CEEB] to-[#5FB8E8] text-white rounded-xl font-bold text-xs sm:text-sm hover:shadow-lg transition-all w-full sm:w-auto"
          >
            Refresh
          </button>
        </div>

        {loading ? (
          <div className="text-center py-12">
            <div className="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-[#87CEEB]"></div>
            <p className="mt-4 text-gray-600 font-semibold">Loading attendance...</p>
          </div>
        ) : attendance.length === 0 ? (
          <div className="text-center py-12">
            <Fingerprint className="h-12 w-12 text-gray-400 mx-auto mb-4" />
            <p className="text-gray-600 font-semibold">No attendance records for today</p>
          </div>
        ) : (
          <div className="space-y-3">
            {attendance.map((record: any) => (
              <div key={record.id} className="glass-card-subtle p-3 sm:p-4 flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3 sm:gap-0">
                <div className="flex items-center gap-3 sm:gap-4 flex-1 min-w-0">
                  <div className="w-10 h-10 sm:w-12 sm:h-12 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-lg flex-shrink-0">
                    <User className="h-5 w-5 sm:h-6 sm:w-6 text-white" />
                  </div>
                  <div className="flex-1 min-w-0">
                    <h3 className="text-sm sm:text-base font-black text-gray-900 truncate">
                      {record.members?.first_name} {record.members?.last_name}
                    </h3>
                    <p className="text-xs sm:text-sm text-gray-600 font-semibold truncate">
                      {record.members?.email || record.members?.phone || 'N/A'}
                    </p>
                  </div>
                </div>
                <div className="flex flex-col sm:flex-row sm:items-center gap-3 sm:gap-6">
                  <div className="text-left sm:text-right">
                    <div className="flex items-center gap-2 text-xs sm:text-sm font-bold text-gray-900">
                      <Clock className="h-3.5 w-3.5 sm:h-4 sm:w-4 text-[#87CEEB]" />
                      Check-in: {formatTime(record.check_in)}
                    </div>
                    {record.check_out && (
                      <div className="flex items-center gap-2 text-xs sm:text-sm font-bold text-gray-600 mt-1">
                        <Clock className="h-3.5 w-3.5 sm:h-4 sm:w-4 text-gray-400" />
                        Check-out: {formatTime(record.check_out)}
                      </div>
                    )}
                  </div>
                  {record.essl_transactions && (
                    <div className="flex items-center gap-2 px-2 sm:px-3 py-1 bg-gradient-to-r from-[#87CEEB]20 to-[#5FB8E8]20 rounded-lg border border-[#87CEEB]30 w-fit">
                      <Fingerprint className="h-3.5 w-3.5 sm:h-4 sm:w-4 text-[#87CEEB]" />
                      <span className="text-xs font-bold text-gray-700">eSSL</span>
                    </div>
                  )}
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  )
}
