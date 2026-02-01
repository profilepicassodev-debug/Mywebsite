"use client"

import { useEffect, useState, useRef, useMemo } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { useQuery, useQueryClient } from "@tanstack/react-query"
import { useRealtimeQuery } from "@/hooks/useRealtimeQuery"
import { nutritionistApi, inbodyApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Users, Calendar, FileText, Package, Activity } from "lucide-react"
import { format } from 'date-fns'
import Link from "next/link"

export default function NutritionistDashboard() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [stats, setStats] = useState({
    pendingMembers: 0,
    todayAppointments: 0,
    pendingApprovals: 0,
    lowStock: 0,
    todayInBodyMeasurements: 0
  })
  const [loading, setLoading] = useState(true)
  const queryClient = useQueryClient()
  const userLocationId = session?.user?.location_id || null

  // Real-time data fetching with React Query
  const { data: dashboardData, isLoading: dashboardLoading, error: dashboardError } = useRealtimeQuery<{
    pendingMembers: number;
    todayAppointments: number;
    pendingApprovals: number;
    lowStock: number;
    todayInBodyMeasurements: number;
  }>(
    ['nutritionist-dashboard', userLocationId],
    async () => {
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [pendingResponse, appointmentsResponse, supplementsResponse, plansResponse, measurementsResponse] = await Promise.allSettled([
        nutritionistApi.getPendingMembers(locationParams).catch(() => ({ data: [] })),
        nutritionistApi.getAppointments(locationParams).catch(() => ({ data: [] })),
        nutritionistApi.getSupplementStock(locationParams).catch(() => ({ data: [] })),
        nutritionistApi.getNutritionPlans({ status: 'pending', ...locationParams }).catch(() => ({ data: [] })),
        inbodyApi.getMeasurements({ ...locationParams, limit: 1000, page: 1 }).catch(() => ({ data: [], pagination: { total: 0 } }))
      ])
      
      const pending = pendingResponse.status === 'fulfilled' 
        ? (Array.isArray(pendingResponse.value?.data) ? pendingResponse.value.data : (Array.isArray(pendingResponse.value) ? pendingResponse.value : []))
        : []
      const appointments = appointmentsResponse.status === 'fulfilled'
        ? (Array.isArray(appointmentsResponse.value?.data) ? appointmentsResponse.value.data : (Array.isArray(appointmentsResponse.value) ? appointmentsResponse.value : []))
        : []
      const supplements = supplementsResponse.status === 'fulfilled'
        ? (Array.isArray(supplementsResponse.value?.data) ? supplementsResponse.value.data : (Array.isArray(supplementsResponse.value) ? supplementsResponse.value : []))
        : []
      const plans = plansResponse.status === 'fulfilled'
        ? (Array.isArray(plansResponse.value?.data) ? plansResponse.value.data : (Array.isArray(plansResponse.value) ? plansResponse.value : []))
        : []
      // Filter by location on client side as fallback
      let filteredPending = pending
      let filteredAppointments = appointments
      let filteredSupplements = supplements
      let filteredPlans = plans
      
      if (userLocationId) {
        filteredPending = pending.filter((p: any) => p.location_id === userLocationId)
        filteredAppointments = appointments.filter((a: any) => a.location_id === userLocationId)
        filteredSupplements = supplements.filter((s: any) => s.location_id === userLocationId)
        filteredPlans = plans.filter((p: any) => p.location_id === userLocationId)
      }
      
      const today = new Date().toISOString().split('T')[0]
      
      // Process InBody measurements
      let measurementsData: any[] = []
      if (measurementsResponse.status === 'fulfilled') {
        const response = measurementsResponse.value
        if (response?.data) {
          if (Array.isArray(response.data)) {
            measurementsData = response.data
          } else if (response.data?.data && Array.isArray(response.data.data)) {
            measurementsData = response.data.data
          }
        } else if (Array.isArray(response)) {
          measurementsData = response
        }
      }
      
      // Filter measurements by location and today's date
      if (userLocationId) {
        measurementsData = measurementsData.filter((m: any) => 
          (!m.members?.location_id || m.members?.location_id === userLocationId)
        )
      }
      
      // Count today's measurements
      const todayMeasurements = measurementsData.filter((m: any) => {
        if (!m.measurement_date) return false
        const measurementDate = new Date(m.measurement_date).toISOString().split('T')[0]
        return measurementDate === today
      })
      
      return {
        pendingMembers: filteredPending.length,
        todayAppointments: filteredAppointments.filter((a: any) => (a.appointment_date || a.appointmentDate)?.startsWith(today)).length,
        pendingApprovals: filteredPlans.filter((p: any) => !p.approved || p.status === 'pending').length,
        lowStock: filteredSupplements.filter((s: any) => (s.quantity || 0) <= (s.reorder_level || s.reorderLevel || 0)).length,
        todayInBodyMeasurements: todayMeasurements.length
      };
    },
    {
      enabled: !!session,
      initialData: {
        pendingMembers: 0,
        todayAppointments: 0,
        pendingApprovals: 0,
        lowStock: 0,
        todayInBodyMeasurements: 0
      }
    }
  )

  // Update local state when query data changes
  useEffect(() => {
    if (dashboardData) {
      setStats({
        pendingMembers: dashboardData.pendingMembers,
        todayAppointments: dashboardData.todayAppointments,
        pendingApprovals: dashboardData.pendingApprovals,
        lowStock: dashboardData.lowStock,
        todayInBodyMeasurements: dashboardData.todayInBodyMeasurements
      })
    }
  }, [dashboardData])

  // Set loading state
  useEffect(() => {
    setLoading(dashboardLoading)
  }, [dashboardLoading])

  // Handle errors
  useEffect(() => {
    if (dashboardError) {
      const error: any = dashboardError
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch dashboard stats")
    }
  }, [dashboardError])

  // Auth check
  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['nutritionist', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
  }, [status, session, router])

  return (
      <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6">
      {/* Header */}
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Nutritionist Dashboard</h1>
          {userLocationName && (
            <span className="inline-block px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
              {userLocationName}
            </span>
          )}
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
          Members, appointments, and nutrition plans overview
        </p>
      </div>
      
      {/* Stats Grid */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-4 sm:gap-6 mb-4 sm:mb-8">
        <StatCard title="Pending Members" value={stats.pendingMembers} icon={Users} color="blue" />
        <StatCard title="Today's Appointments" value={stats.todayAppointments} icon={Calendar} color="green" />
        <StatCard title="Today's InBody BC" value={stats.todayInBodyMeasurements} icon={Activity} color="purple" />
        <StatCard title="Pending Approvals" value={stats.pendingApprovals} icon={FileText} color="orange" />
        <StatCard title="Low Stock Items" value={stats.lowStock} icon={Package} color="red" />
      </div>

      {/* Quick Actions & Recent Activity */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-4 sm:gap-6">
        <QuickActions />
        <RecentActivity />
      </div>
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
    <div className="stat-card-premium group min-h-[140px] sm:min-h-[160px]">
      <div className={`absolute top-0 right-0 w-24 h-24 sm:w-32 sm:h-32 ${colors.orb} opacity-50`}></div>
      <div className="relative z-10 h-full flex flex-col">
        <div className="flex items-start justify-between mb-3 sm:mb-4">
          <p className="text-xs sm:text-sm font-bold text-gray-600 uppercase tracking-wider leading-tight flex-1 pr-2 break-words">{title}</p>
          <div className="stat-icon flex-shrink-0" style={{ background: `linear-gradient(135deg, ${colors.iconColor}30 0%, ${colors.iconColor}20 100%)`, border: `1px solid ${colors.iconColor}30` }}>
            <Icon className={`h-5 w-5 sm:h-6 sm:w-6`} style={{ color: colors.iconColor }} />
          </div>
        </div>
        <div className="stat-number text-2xl sm:text-3xl lg:text-4xl mb-2 sm:mb-3 break-words overflow-hidden text-ellipsis">{value}</div>
      </div>
    </div>
  )
}

function QuickActions() {
  const actions = [
    { label: "BC Reports", href: "/nutritionist/bc-reports", icon: FileText },
    { label: "InBody BC Measurements", href: "/nutritionist/bc-reports", icon: Activity },
    { label: "Pending Members", href: "/nutritionist/pending-members", icon: Users },
    { label: "Appointments", href: "/nutritionist/appointments", icon: Calendar },
    { label: "BC Counselling", href: "/nutritionist/bc-checklist", icon: Activity },
    { label: "Supplements", href: "/nutritionist/supplements", icon: Package },
    { label: "PT Record Cards", href: "/front-desk/pt-record-card", icon: FileText },
  ]

  return (
    <div className="glass-card-premium p-4 sm:p-6 h-full">
      <h2 className="text-lg sm:text-xl font-black text-gray-900 mb-4 sm:mb-6">Quick Actions</h2>
      <div className="space-y-2 sm:space-y-3">
        {actions.map((action) => {
          const IconComponent = action.icon
          return (
            <Link
              key={action.href}
              href={action.href}
              className="action-card-premium w-full text-left p-3 sm:p-4 flex items-center gap-2 sm:gap-3 hover:scale-[1.02] transition-transform cursor-pointer block"
            >
              <IconComponent className="h-4 w-4 sm:h-5 sm:w-5 text-[#87CEEB] flex-shrink-0" />
              <span className="font-bold text-xs sm:text-sm text-gray-900 truncate">{action.label}</span>
            </Link>
          )
        })}
      </div>
    </div>
  )
}

function RecentActivity() {
  const { data: session } = useSession()
  const [activities, setActivities] = useState<Array<{ text: string; time: string }>>([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    fetchRecentActivity()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [])

  const fetchRecentActivity = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      // Fetch recent activities from various sources
      const [plansResponse, appointmentsResponse, supplementsResponse] = await Promise.all([
        nutritionistApi.getNutritionPlans({ ...locationParams }).catch(() => ({ data: [] })),
        nutritionistApi.getAppointments({ ...locationParams }).catch(() => ({ data: [] })),
        nutritionistApi.getSupplementStock({ ...locationParams }).catch(() => ({ data: [] }))
      ])
      
      const plans = Array.isArray(plansResponse?.data) ? plansResponse.data : []
      const appointments = Array.isArray(appointmentsResponse?.data) ? appointmentsResponse.data : []
      
      const activitiesList: Array<{ text: string; time: string; timestamp: number }> = []
      
      // Add recent plan approvals
      plans.filter((p: any) => p.approved || p.status === 'approved').slice(0, 2).forEach((plan: any) => {
        const memberName = plan.member_name || plan.member?.name || 'Member'
        activitiesList.push({
          text: `Plan approved for ${memberName}`,
          time: formatTimeAgo(plan.updated_at || plan.approved_at || plan.created_at),
          timestamp: new Date(plan.updated_at || plan.approved_at || plan.created_at || 0).getTime()
        })
      })
      
      // Add recent appointments
      appointments.slice(0, 2).forEach((apt: any) => {
        activitiesList.push({
          text: `New appointment scheduled`,
          time: formatTimeAgo(apt.created_at || apt.appointment_date),
          timestamp: new Date(apt.created_at || apt.appointment_date || 0).getTime()
        })
      })
      
      // Sort by timestamp and take most recent
      const sortedActivities = activitiesList
        .sort((a, b) => b.timestamp - a.timestamp)
        .slice(0, 4)
        .map(({ text, time }) => ({ text, time }))
      
      setActivities(sortedActivities)
    } catch (error: any) {
      console.error('Error fetching recent activity:', error)
      setActivities([])
    } finally {
      setLoading(false)
    }
  }

  const formatTimeAgo = (dateString: string | undefined): string => {
    if (!dateString) return 'Unknown time'
    try {
      const date = new Date(dateString)
      const now = new Date()
      const diffInSeconds = Math.floor((now.getTime() - date.getTime()) / 1000)
      if (diffInSeconds < 60) return 'Just now'
      if (diffInSeconds < 3600) return `${Math.floor(diffInSeconds / 60)}m ago`
      if (diffInSeconds < 86400) return `${Math.floor(diffInSeconds / 3600)}h ago`
      if (diffInSeconds < 604800) return `${Math.floor(diffInSeconds / 86400)}d ago`
      return date.toLocaleDateString()
    } catch {
      return 'Unknown time'
    }
  }

  return (
    <div className="glass-card-premium p-4 sm:p-6 h-full">
      <h2 className="text-lg sm:text-xl font-black text-gray-900 mb-4 sm:mb-6">Recent Activity</h2>
      {loading ? (
        <div className="flex justify-center items-center py-6 sm:py-8">
          <div className="animate-spin rounded-full h-8 w-8 sm:h-10 sm:w-10 border-t-2 border-b-2 border-brand-light-blue"></div>
        </div>
      ) : activities.length === 0 ? (
        <div className="text-center py-6 sm:py-8">
          <Activity className="h-10 w-10 sm:h-12 sm:w-12 text-gray-400 mx-auto mb-3" />
          <p className="text-xs sm:text-sm text-gray-600 font-semibold">No recent activity</p>
        </div>
      ) : (
        <div className="space-y-3 sm:space-y-4">
          {activities.map((activity, index) => (
            <ActivityItem key={index} text={activity.text} time={activity.time} />
          ))}
        </div>
      )}
    </div>
  )
}

function ActivityItem({ text, time }: any) {
  return (
    <div className="glass-card-subtle p-3 sm:p-4 flex items-start gap-2 sm:gap-3 hover:scale-[1.02] transition-transform">
      <div className="w-2.5 h-2.5 sm:w-3 sm:h-3 bg-gradient-to-br from-[#10B981] to-[#059669] rounded-full mt-1 flex-shrink-0 shadow-lg"></div>
      <div className="flex-1 min-w-0">
        <p className="text-xs sm:text-sm font-black text-gray-900 break-words">{text}</p>
        <p className="text-[10px] sm:text-xs text-gray-600 font-semibold mt-1">{time}</p>
      </div>
    </div>
  )
}
