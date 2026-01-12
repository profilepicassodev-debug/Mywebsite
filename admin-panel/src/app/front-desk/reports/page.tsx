"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { frontDeskApi, attendanceApi, membersApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { FileText, Users, Calendar, TrendingUp, MapPin } from "lucide-react"
import { format } from 'date-fns'

export default function FrontDeskReportsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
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
    const allowedRoles = ['front_desk', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchReports()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router, selectedDate])

  const fetchReports = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [enquiriesResponse, attendanceResponse] = await Promise.all([
        frontDeskApi.getEnquiries({ ...locationParams, status: undefined, search: undefined, type: undefined }),
        attendanceApi.getAll({ date: selectedDate, ...locationParams })
      ])
      let enquiries = Array.isArray(enquiriesResponse?.data) ? enquiriesResponse.data : (Array.isArray(enquiriesResponse) ? enquiriesResponse : [])
      let attendance = Array.isArray(attendanceResponse?.data) ? attendanceResponse.data : (Array.isArray(attendanceResponse) ? attendanceResponse : [])
      
      // Client-side filtering as fallback
      if (userLocationId) {
        enquiries = enquiries.filter((e: any) => e.location_id === userLocationId)
        attendance = attendance.filter((a: any) => a.location_id === userLocationId)
      }
      
      // Fetch today's registrations from members
      const membersResponse = await membersApi.getAll({ ...locationParams, limit: 5000, page: 1 }).catch(() => ({ data: [] }))
      
      // Handle both paginated and array response formats
      let membersData: any[] = []
      if (membersResponse?.data) {
        if (Array.isArray(membersResponse.data)) {
          membersData = membersResponse.data
        } else if (membersResponse.data?.data && Array.isArray(membersResponse.data.data)) {
          membersData = membersResponse.data.data
        }
      } else if (Array.isArray(membersResponse)) {
        membersData = membersResponse
      }
      
      // Filter by location on client side as fallback (backend should already filter)
      if (userLocationId) {
        membersData = membersData.filter((m: any) => !m.location_id || m.location_id === userLocationId)
      }
      const todayRegistrations = membersData.filter((m: any) => (m.created_at || m.createdAt)?.startsWith(selectedDate)).length
      
      setReports({
        todayEnquiries: enquiries.filter((e: any) => (e.created_at || e.createdAt)?.startsWith(selectedDate)).length,
        todayRegistrations,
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
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Daily Reports</h1>
          {userLocationName && (
            <span className="glass-badge flex items-center gap-1.5 px-2 sm:px-3 py-1 rounded-lg sm:rounded-full text-xs sm:text-sm font-bold w-fit">
              <MapPin size={12} className="sm:w-3.5 sm:h-3.5 text-gray-600" />
              <span className="text-gray-900 truncate">{userLocationName}</span>
            </span>
          )}
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
          View today's summary and statistics
        </p>
      </div>

      {/* Date Filter */}
      <div className="glass-card-premium p-6 mb-6">
        <div className="flex items-center space-x-4">
          <Calendar className="h-5 w-5 text-gray-400" />
          <input
            type="date"
            value={selectedDate}
            onChange={(e) => setSelectedDate(e.target.value)}
            className="glass-input px-4 py-2.5 rounded-xl font-medium"
          />
        </div>
      </div>

      {/* Stats Grid */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
          <StatCard title="Today's Enquiries" value={reports.todayEnquiries} icon={FileText} color="blue" />
          <StatCard title="Today's Registrations" value={reports.todayRegistrations} icon={Users} color="green" />
          <StatCard title="Today's Attendance" value={reports.todayAttendance} icon={Calendar} color="purple" />
          <StatCard title="Pending Follow-ups" value={reports.pendingFollowups} icon={TrendingUp} color="orange" />
        </div>
      )}
    </div>
  )
}

function StatCard({ title, value, icon: Icon, color }: any) {
  const colorMap: Record<string, { iconColor: string; orb: string }> = {
    blue: { iconColor: '#3B82F6', orb: 'gradient-orb-blue' },
    green: { iconColor: '#10B981', orb: 'gradient-orb-green' },
    purple: { iconColor: '#8B5CF6', orb: 'gradient-orb-purple' },
    orange: { iconColor: '#F59E0B', orb: 'gradient-orb-yellow' },
    red: { iconColor: '#EF4444', orb: 'gradient-orb-red' }
  }
  const colors = colorMap[color] || colorMap.blue

  return (
    <div className="stat-card-premium group">
      <div className={`absolute top-0 right-0 w-32 h-32 ${colors.orb} opacity-50`}></div>
      <div className="relative z-10">
        <div className="flex items-center justify-between mb-4">
          <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">{title}</p>
          <div className="stat-icon" style={{ background: `linear-gradient(135deg, ${colors.iconColor}30 0%, ${colors.iconColor}20 100%)`, border: `1px solid ${colors.iconColor}30` }}>
            <Icon className={`h-6 w-6`} style={{ color: colors.iconColor }} />
          </div>
        </div>
        <div className="stat-number mb-3">{value}</div>
      </div>
    </div>
  )
}

