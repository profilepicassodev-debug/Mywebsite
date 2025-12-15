"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { hrmApi } from "@/lib/services/api.service"
import { FileText, Users, DollarSign, AlertCircle, Briefcase, UserCheck, Bell, ArrowRight, Calendar, TrendingUp, Clock, CheckCircle } from "lucide-react"
import { format } from "date-fns"

export default function HRMDashboard() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [loading, setLoading] = useState(true)
  const [stats, setStats] = useState({
    offerLetters: 0,
    appointmentLetters: 0,
    salaryRecords: 0,
    warningLetters: 0,
    terminationLetters: 0,
    notices: 0,
    onboarding: 0,
    pendingActions: 0,
    totalApprovedLeaves: 0,
    pendingLeaves: 0,
    currentMonthLeaves: 0,
    upcomingLeaves: 0
  })
  const [leaveStats, setLeaveStats] = useState<any>(null)
  const [recentLeaves, setRecentLeaves] = useState<any[]>([])
  const [recentActivities, setRecentActivities] = useState<any[]>([])
  const hasCheckedRef = useRef(false)
  const hasFetchedRef = useRef(false)

  useEffect(() => {
    if (status === "loading") {
      hasCheckedRef.current = false
      return
    }
    
    if (hasCheckedRef.current && status === "authenticated") {
      return
    }
    
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'hrm']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      if (!hasCheckedRef.current) {
        hasCheckedRef.current = true
      router.push("/login")
      }
      return
    }
    
    if (status === "authenticated" && !hasFetchedRef.current) {
      hasCheckedRef.current = true
      hasFetchedRef.current = true
    fetchStats()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status]) // Only depend on status

  const fetchStats = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [offersResponse, appointmentsResponse, salariesResponse, warningsResponse, terminationsResponse, noticesResponse, onboardingResponse, leaveStatsResponse, leavesResponse] = await Promise.all([
        hrmApi.getOfferLetters(locationParams).catch(() => ({ data: [] })),
        hrmApi.getAppointmentLetters(locationParams).catch(() => ({ data: [] })),
        hrmApi.getSalary(locationParams).catch(() => ({ data: [] })),
        hrmApi.getWarningLetters(locationParams).catch(() => ({ data: [] })),
        hrmApi.getTerminationLetters(locationParams).catch(() => ({ data: [] })),
        hrmApi.getNotices(locationParams).catch(() => ({ data: [] })),
        hrmApi.getStaffOnboardings(locationParams).catch(() => ({ data: [] })),
        hrmApi.getLeaveStats(locationParams).catch(() => ({ data: null })),
        hrmApi.getLeaves({ status: 'approved', ...locationParams }).catch(() => ({ data: [] })),
      ])
      
      let offers = Array.isArray(offersResponse?.data) ? offersResponse.data : (Array.isArray(offersResponse) ? offersResponse : [])
      let appointments = Array.isArray(appointmentsResponse?.data) ? appointmentsResponse.data : (Array.isArray(appointmentsResponse) ? appointmentsResponse : [])
      let salaries = Array.isArray(salariesResponse?.data) ? salariesResponse.data : (Array.isArray(salariesResponse) ? salariesResponse : [])
      let warnings = Array.isArray(warningsResponse?.data) ? warningsResponse.data : (Array.isArray(warningsResponse) ? warningsResponse : [])
      let terminations = Array.isArray(terminationsResponse?.data) ? terminationsResponse.data : (Array.isArray(terminationsResponse) ? terminationsResponse : [])
      let notices = Array.isArray(noticesResponse?.data) ? noticesResponse.data : (Array.isArray(noticesResponse) ? noticesResponse : [])
      let onboarding = Array.isArray(onboardingResponse?.data) ? onboardingResponse.data : (Array.isArray(onboardingResponse) ? onboardingResponse : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        offers = offers.filter((item: any) => item.location_id === userLocationId)
        appointments = appointments.filter((item: any) => item.location_id === userLocationId)
        salaries = salaries.filter((item: any) => item.location_id === userLocationId)
        warnings = warnings.filter((item: any) => item.location_id === userLocationId)
        terminations = terminations.filter((item: any) => item.location_id === userLocationId)
        notices = notices.filter((item: any) => item.location_id === userLocationId)
        onboarding = onboarding.filter((item: any) => item.location_id === userLocationId)
      }
      const leaveStatsData = leaveStatsResponse?.data || leaveStatsResponse || {}
      const leaves = Array.isArray(leavesResponse?.data) ? leavesResponse.data : (Array.isArray(leavesResponse) ? leavesResponse : [])
      
      // Calculate pending actions (onboarding with status pending)
      const pendingOnboarding = onboarding.filter((item: any) => item.status === 'pending' || !item.status)
      
      // Get recent leaves (upcoming 30 days)
      const upcomingLeaves = leaves
        .filter((leave: any) => {
          if (!leave.start_date) return false
          const startDate = new Date(leave.start_date)
          const today = new Date()
          const thirtyDaysFromNow = new Date()
          thirtyDaysFromNow.setDate(today.getDate() + 30)
          return startDate >= today && startDate <= thirtyDaysFromNow
        })
        .slice(0, 5)
      
      // Build recent activities
      const activities: any[] = []
      
      // Add recent onboarding
      onboarding.slice(0, 2).forEach((item: any) => {
        activities.push({
          id: `onboarding-${item.id}`,
          type: 'onboarding',
          title: `New onboarding: ${item.staff_name || item.name || 'Staff'}`,
          time: item.created_at,
          status: item.status || 'pending'
        })
      })
      
      // Add recent leaves
      upcomingLeaves.slice(0, 2).forEach((leave: any) => {
        activities.push({
          id: `leave-${leave.id}`,
          type: 'leave',
          title: `Upcoming leave: ${leave.trainer?.name || 'Staff'}`,
          time: leave.start_date,
          status: 'approved'
        })
      })
      
      // Add recent notices
      notices.slice(0, 1).forEach((notice: any) => {
        activities.push({
          id: `notice-${notice.id}`,
          type: 'notice',
          title: `New notice: ${notice.title || 'Staff Notice'}`,
          time: notice.created_at,
          status: 'active'
        })
      })
      
      // Sort activities by time
      activities.sort((a, b) => new Date(b.time).getTime() - new Date(a.time).getTime())
      
      setStats({
        offerLetters: offers.length,
        appointmentLetters: appointments.length,
        salaryRecords: salaries.length,
        warningLetters: warnings.length,
        terminationLetters: terminations.length,
        notices: notices.length,
        onboarding: onboarding.length,
        pendingActions: pendingOnboarding.length,
        totalApprovedLeaves: leaveStatsData.total_approved || 0,
        pendingLeaves: leaveStatsData.pending_approval || 0,
        currentMonthLeaves: leaveStatsData.current_month || 0,
        upcomingLeaves: leaveStatsData.upcoming_30_days || 0
      })
      
      setLeaveStats(leaveStatsData)
      setRecentLeaves(upcomingLeaves)
      setRecentActivities(activities.slice(0, 5))
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch dashboard stats")
    } finally {
      setLoading(false)
    }
  }

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-[400px]">
        <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
      </div>
    )
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">HRM Dashboard</h1>
        <p className="text-base text-gray-600 font-semibold">
          Welcome back, {session?.user?.name || 'User'} • Human Resources Management
          {session?.user?.role === 'admin' && (session?.user as any)?.location_name && (
            <span className="ml-2 text-sm text-[#87CEEB] font-bold">
              • {(session?.user as any)?.location_name}
            </span>
          )}
        </p>
      </div>
      
      {/* Stats Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
        <StatCard 
          title="Offer Letters" 
          value={stats.offerLetters} 
          icon={FileText} 
          color="blue"
          onClick={() => router.push("/hrm/offer-letters")}
        />
        <StatCard 
          title="Appointment Letters" 
          value={stats.appointmentLetters} 
          icon={Briefcase} 
          color="green"
          onClick={() => router.push("/hrm/appointment-letters")}
        />
        <StatCard 
          title="Salary Records" 
          value={stats.salaryRecords} 
          icon={DollarSign} 
          color="purple"
          onClick={() => router.push("/hrm/salary")}
        />
        <StatCard 
          title="Pending Actions" 
          value={stats.pendingActions} 
          icon={AlertCircle} 
          color="orange"
          onClick={() => router.push("/hrm/staff-onboarding")}
        />
      </div>

      {/* Additional Stats Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
        <StatCard 
          title="Warning Letters" 
          value={stats.warningLetters} 
          icon={AlertCircle} 
          color="red"
          onClick={() => router.push("/hrm/warning-letters")}
        />
        <StatCard 
          title="Termination Letters" 
          value={stats.terminationLetters} 
          icon={FileText} 
          color="red"
          onClick={() => router.push("/hrm/termination-letters")}
        />
        <StatCard 
          title="Staff Notices" 
          value={stats.notices} 
          icon={Bell} 
          color="blue"
          onClick={() => router.push("/hrm/notice-to-staff")}
        />
        <StatCard 
          title="Onboarding" 
          value={stats.onboarding} 
          icon={UserCheck} 
          color="green"
          onClick={() => router.push("/hrm/staff-onboarding")}
        />
      </div>

      {/* Leave Statistics */}
      {leaveStats && (
        <div className="mb-6">
          <h2 className="text-2xl font-black text-gray-900 mb-4">Leave Management</h2>
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4 mb-4">
            <StatCard 
              title="Total Approved" 
              value={stats.totalApprovedLeaves} 
              icon={CheckCircle} 
              color="green"
            />
            <StatCard 
              title="Pending Approval" 
              value={stats.pendingLeaves} 
              icon={Clock} 
              color="orange"
            />
            <StatCard 
              title="This Month" 
              value={stats.currentMonthLeaves} 
              icon={Calendar} 
              color="blue"
            />
            <StatCard 
              title="Upcoming (30 days)" 
              value={stats.upcomingLeaves} 
              icon={TrendingUp} 
              color="purple"
            />
          </div>
        </div>
      )}

      {/* Recent Leaves & Activities */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6 mb-6">
        {/* Upcoming Leaves */}
        {recentLeaves.length > 0 && (
          <div className="glass-card-premium p-6 rounded-2xl">
            <div className="flex items-center justify-between mb-6">
              <h2 className="text-xl font-black text-gray-900">Upcoming Leaves</h2>
              <button
                onClick={() => router.push("/hrm/leaves")}
                className="text-sm font-bold text-[#87CEEB] hover:text-[#5BA8D3] transition-colors"
              >
                View All
              </button>
            </div>
            <div className="space-y-3">
              {recentLeaves.map((leave: any) => (
                <div key={leave.id} className="glass-card-premium p-4 rounded-xl flex items-center justify-between hover:bg-white/30 transition-colors">
                  <div className="flex items-center gap-3">
                    <div className="h-10 w-10 rounded-xl bg-gradient-to-br from-green-500/20 to-green-600/20 flex items-center justify-center border border-green-500/30">
                      <Calendar className="h-5 w-5 text-green-600" />
                    </div>
                    <div>
                      <h4 className="font-bold text-gray-900 text-sm">{leave.trainer?.name || 'Staff Member'}</h4>
                      <p className="text-xs text-gray-600 font-medium">
                        {leave.start_date && format(new Date(leave.start_date), 'MMM d')} - {leave.end_date && format(new Date(leave.end_date), 'MMM d, yyyy')}
                      </p>
                    </div>
                  </div>
                  <span className="px-3 py-1 text-xs font-bold rounded-full bg-green-100 text-green-800 border border-green-200">
                    Approved
                  </span>
                </div>
              ))}
            </div>
          </div>
        )}
        
        {/* Empty state for leaves */}
        {recentLeaves.length === 0 && leaveStats && (
          <div className="glass-card-premium p-6 rounded-2xl">
            <div className="flex items-center justify-between mb-6">
              <h2 className="text-xl font-black text-gray-900">Upcoming Leaves</h2>
              <button
                onClick={() => router.push("/hrm/leaves")}
                className="text-sm font-bold text-[#87CEEB] hover:text-[#5BA8D3] transition-colors"
              >
                View All
              </button>
            </div>
            <div className="text-center py-8">
              <Calendar className="h-12 w-12 text-gray-400 mx-auto mb-3" />
              <p className="text-sm text-gray-600 font-medium">No upcoming leaves in the next 30 days</p>
            </div>
          </div>
        )}

        {/* Recent Activities */}
        <div className="glass-card-premium p-6 rounded-2xl">
          <h2 className="text-xl font-black text-gray-900 mb-6">Recent Activities</h2>
          {recentActivities.length > 0 ? (
            <div className="space-y-3">
              {recentActivities.map((activity) => {
                const getIcon = () => {
                  switch (activity.type) {
                    case 'onboarding':
                      return UserCheck
                    case 'leave':
                      return Calendar
                    case 'notice':
                      return Bell
                    default:
                      return FileText
                  }
                }
                const getColor = () => {
                  switch (activity.status) {
                    case 'pending':
                      return 'orange'
                    case 'approved':
                      return 'green'
                    case 'active':
                      return 'blue'
                    default:
                      return 'gray'
                  }
                }
                const IconComponent = getIcon()
                const color = getColor()
                const colorMap: Record<string, string> = {
                  green: '#10B981',
                  orange: '#F59E0B',
                  blue: '#3B82F6',
                  gray: '#6B7280'
                }
                const iconColor = colorMap[color] || colorMap.gray
                
                return (
                  <div key={activity.id} className="glass-card-premium p-4 rounded-xl flex items-center gap-3 hover:bg-white/30 transition-colors">
                    <div className="h-10 w-10 rounded-xl flex items-center justify-center" style={{ background: `linear-gradient(135deg, ${iconColor}30 0%, ${iconColor}20 100%)`, border: `1px solid ${iconColor}30` }}>
                      <IconComponent className="h-5 w-5" style={{ color: iconColor }} />
                    </div>
                    <div className="flex-1">
                      <h4 className="font-bold text-gray-900 text-sm">{activity.title}</h4>
                      <p className="text-xs text-gray-600 font-medium">
                        {activity.time && format(new Date(activity.time), 'MMM d, h:mm a')}
                      </p>
                    </div>
                  </div>
                )
              })}
            </div>
          ) : (
            <div className="text-center py-8">
              <Bell className="h-12 w-12 text-gray-400 mx-auto mb-3" />
              <p className="text-sm text-gray-600 font-medium">No recent activities</p>
            </div>
          )}
        </div>
      </div>

      {/* Quick Actions */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <QuickActions router={router} />
      </div>
    </div>
  )
}

function StatCard({ title, value, icon: Icon, color, onClick }: any) {
  const colorMap: Record<string, { iconColor: string; orb: string }> = {
    blue: { iconColor: '#3B82F6', orb: 'gradient-orb-blue' },
    green: { iconColor: '#10B981', orb: 'gradient-orb-green' },
    purple: { iconColor: '#8B5CF6', orb: 'gradient-orb-purple' },
    orange: { iconColor: '#F59E0B', orb: 'gradient-orb-yellow' },
    red: { iconColor: '#EF4444', orb: 'gradient-orb-red' }
  }
  const colors = colorMap[color] || colorMap.blue

  return (
    <div 
      className={`stat-card-premium group ${onClick ? 'cursor-pointer hover:scale-[1.02] transition-transform' : ''}`}
      onClick={onClick}
    >
      <div className={`absolute top-0 right-0 w-32 h-32 ${colors.orb} opacity-50`}></div>
      <div className="relative z-10">
        <div className="flex items-center justify-between mb-4">
          <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">{title}</p>
          <div className="stat-icon" style={{ background: `linear-gradient(135deg, ${colors.iconColor}30 0%, ${colors.iconColor}20 100%)`, border: `1px solid ${colors.iconColor}30` }}>
            <Icon className={`h-6 w-6`} style={{ color: colors.iconColor }} />
          </div>
        </div>
        <div className="stat-number">{value}</div>
      </div>
    </div>
  )
}

function QuickActions({ router }: any) {
  const actions = [
    { 
      label: "Create Offer Letter", 
      href: "/hrm/offer-letters", 
      icon: FileText,
      color: "blue"
    },
    { 
      label: "Create Appointment Letter", 
      href: "/hrm/appointment-letters", 
      icon: Briefcase,
      color: "green"
    },
    { 
      label: "Add Salary Record", 
      href: "/hrm/salary", 
      icon: DollarSign,
      color: "purple"
    },
    { 
      label: "Manage Promotions", 
      href: "/hrm/promotions", 
      icon: Users,
      color: "blue"
    },
    { 
      label: "Staff Onboarding", 
      href: "/hrm/staff-onboarding", 
      icon: UserCheck,
      color: "green"
    },
    { 
      label: "Notice to Staff", 
      href: "/hrm/notice-to-staff", 
      icon: Bell,
      color: "orange"
    },
    { 
      label: "Warning Letters", 
      href: "/hrm/warning-letters", 
      icon: AlertCircle,
      color: "orange"
    },
    { 
      label: "Termination Letters", 
      href: "/hrm/termination-letters", 
      icon: FileText,
      color: "red"
    },
  ]

  return (
    <div className="glass-card-premium p-6 rounded-2xl">
      <h2 className="text-xl font-black text-gray-900 mb-6">Quick Actions</h2>
      <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
        {actions.map((action) => {
          const IconComponent = action.icon
          const colorMap: Record<string, string> = {
            blue: '#3B82F6',
            green: '#10B981',
            purple: '#8B5CF6',
            orange: '#F59E0B',
            red: '#EF4444'
          }
          const iconColor = colorMap[action.color] || colorMap.blue
          
          return (
            <button 
              key={action.href}
              onClick={() => router.push(action.href)} 
              className="action-card-premium p-4 rounded-xl flex items-center justify-between hover:scale-[1.02] transition-transform group relative overflow-hidden"
            >
              <div className="absolute top-0 right-0 w-24 h-24 gradient-orb-blue opacity-30 group-hover:opacity-50 transition-opacity"></div>
              <div className="relative z-10 flex items-center gap-3 flex-1">
                <div className="h-10 w-10 rounded-xl flex items-center justify-center" style={{ background: `linear-gradient(135deg, ${iconColor}30 0%, ${iconColor}20 100%)`, border: `1px solid ${iconColor}30` }}>
                  <IconComponent className="h-5 w-5" style={{ color: iconColor }} />
                </div>
                <span className="font-bold text-sm text-gray-900">{action.label}</span>
              </div>
              <ArrowRight className="h-5 w-5 text-gray-400 group-hover:text-gray-600 transition-colors" />
            </button>
          )
        })}
      </div>
    </div>
  )
}

