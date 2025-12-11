"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { frontDeskApi, attendanceApi, membersApi, backOfficeApi } from "@/lib/services/api.service"
import { Users, Phone, Calendar, CheckCircle, UserPlus, ClipboardList, ArrowRight, Target, TrendingUp, DollarSign, Gift } from "lucide-react"
import { format, differenceInDays, isToday } from "date-fns"

export default function FrontDeskDashboard() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [stats, setStats] = useState({
    todayEnquiries: 0,
    pendingFollowups: 0,
    todayRegistrations: 0,
    todayAttendance: 0
  })
  const [performance, setPerformance] = useState<any>(null)
  const [upcomingEvents, setUpcomingEvents] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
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
    
    // Allow front_desk, admin, superadmin, super_admin roles
    const allowedRoles = ['front_desk', 'admin', 'superadmin', 'super_admin']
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
      // Wait a moment for session to be fully ready before making API calls
      // This prevents 401 errors right after login
      setTimeout(() => {
        fetchStats()
      }, 1000) // 1 second delay to ensure session is ready
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status]) // Only depend on status

  const fetchStats = async () => {
    try {
      setLoading(true)
      const [enquiriesResponse, attendanceStatsResponse, performanceResponse, membersResponse, eventsResponse] = await Promise.all([
        frontDeskApi.getEnquiries(),
        frontDeskApi.getAttendanceStats(),
        frontDeskApi.getPerformanceDashboard().catch(() => null), // Optional, may not be available
        membersApi.getAll().catch(() => []),
        backOfficeApi.getBirthdaysAnniversaries(7).catch(() => []) // Get upcoming birthdays/anniversaries
      ])
      const enquiries = Array.isArray(enquiriesResponse?.data) ? enquiriesResponse.data : (Array.isArray(enquiriesResponse) ? enquiriesResponse : [])
      const attendanceStats = attendanceStatsResponse?.data || attendanceStatsResponse || {}
      const members = Array.isArray(membersResponse?.data) ? membersResponse.data : (Array.isArray(membersResponse) ? membersResponse : [])
      
      const today = new Date().toISOString().split('T')[0]
      const todayEnquiries = enquiries.filter((e: any) => (e.created_at || e.createdAt)?.startsWith(today)).length
      const todayRegistrations = members.filter((m: any) => (m.created_at || m.createdAt)?.startsWith(today)).length
      
      setStats({
        todayEnquiries,
        pendingFollowups: enquiries.filter((e: any) => e.status === "followup" || e.status === "follow_up").length,
        todayRegistrations,
        todayAttendance: attendanceStats.today_checkins || 0
      })
      
      if (performanceResponse?.data) {
        setPerformance(performanceResponse.data)
      }
      
      // Process upcoming events
      const eventsData = Array.isArray(eventsResponse?.data) ? eventsResponse.data : (Array.isArray(eventsResponse) ? eventsResponse : [])
      setUpcomingEvents(eventsData.slice(0, 10)) // Show top 10 upcoming events
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch dashboard stats")
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Front Desk Dashboard</h1>
        <p className="text-base text-gray-600 font-semibold">Enquiries, registrations, and attendance overview</p>
      </div>

      {/* Primary Action Buttons - New Member & New Enquiry */}
      <div className="grid grid-cols-1 md:grid-cols-2 gap-6 mb-8">
        <button
          onClick={() => router.push("/admin/members/new")}
          className="action-card-premium group relative p-6"
        >
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-40"></div>
          <div className="relative z-10 flex items-center justify-between">
            <div className="flex items-center gap-4">
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                <UserPlus className="h-7 w-7 text-[#10B981]" />
              </div>
              <div className="text-left">
                <h3 className="text-lg font-black text-gray-900">New Member</h3>
                <p className="text-sm text-gray-600 font-medium">Register a new gym member</p>
              </div>
            </div>
            <div className="h-10 w-10 rounded-xl bg-gradient-to-br from-[#10B981] to-[#059669] flex items-center justify-center shadow-lg group-hover:scale-110 transition-transform">
              <ArrowRight className="h-5 w-5 text-white" />
            </div>
          </div>
        </button>

        <button
          onClick={() => router.push("/admin/enquiries/new")}
          className="action-card-premium group relative p-6"
        >
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-40"></div>
          <div className="relative z-10 flex items-center justify-between">
            <div className="flex items-center gap-4">
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                <ClipboardList className="h-7 w-7 text-[#3B82F6]" />
              </div>
              <div className="text-left">
                <h3 className="text-lg font-black text-gray-900">New Enquiry</h3>
                <p className="text-sm text-gray-600 font-medium">Record a new gym enquiry</p>
              </div>
            </div>
            <div className="h-10 w-10 rounded-xl bg-gradient-to-br from-[#3B82F6] to-[#2563EB] flex items-center justify-center shadow-lg group-hover:scale-110 transition-transform">
              <ArrowRight className="h-5 w-5 text-white" />
            </div>
          </div>
        </button>
      </div>
      
      {/* Stats Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        <StatCard title="Today's Enquiries" value={stats.todayEnquiries} icon={Phone} color="blue" />
        <StatCard title="Pending Follow-ups" value={stats.pendingFollowups} icon={Calendar} color="orange" />
        <StatCard title="Today's Registrations" value={stats.todayRegistrations} icon={Users} color="green" />
        <StatCard title="Today's Attendance (eSSL)" value={stats.todayAttendance} icon={CheckCircle} color="purple" />
      </div>

      {/* Performance & Sales Targets Section */}
      {performance && (
        <div className="mb-8">
          <h2 className="text-2xl font-black text-gray-900 mb-4">My Performance This Month</h2>
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
            <PerformanceCard
              title="Enquiries Created"
              current={performance.stats?.enquiries_created || 0}
              target={performance.targets?.target_enquiries || 0}
              icon={Phone}
              color="blue"
            />
            <PerformanceCard
              title="Members Registered"
              current={performance.stats?.members_registered || 0}
              target={performance.targets?.target_registrations || 0}
              icon={UserPlus}
              color="green"
            />
            <PerformanceCard
              title="Conversions"
              current={performance.stats?.enquiries_converted || 0}
              target={performance.targets?.target_conversions || 0}
              icon={Target}
              color="purple"
            />
            <PerformanceCard
              title="Revenue"
              current={performance.stats?.total_revenue || 0}
              target={performance.targets?.target_revenue || 0}
              icon={DollarSign}
              color="orange"
              isCurrency
            />
          </div>
          {performance.stats && (
            <div className="mt-4 glass-card-premium p-4">
              <p className="text-sm font-bold text-gray-600">
                Conversion Rate: <span className="text-gray-900">{performance.stats.conversion_rate || 0}%</span>
              </p>
            </div>
          )}
        </div>
      )}

      {/* Upcoming Birthdays & Anniversaries */}
      {upcomingEvents.length > 0 && (
        <div className="mb-8">
          <h2 className="text-2xl font-black text-gray-900 mb-4">Upcoming Birthdays & Anniversaries</h2>
          <div className="glass-card-premium p-6">
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
              {upcomingEvents.map((event: any, index: number) => {
                const eventDate = event.event_type === 'birthday' 
                  ? new Date(event.date_of_birth || event.dob || event.birthday)
                  : new Date(event.join_date || event.anniversary_date || event.anniversary)
                eventDate.setFullYear(new Date().getFullYear())
                const daysUntil = event.days_until !== undefined ? event.days_until : differenceInDays(eventDate, new Date())
                const isTodayEvent = daysUntil === 0 || isToday(eventDate)
                
                return (
                  <div key={index} className={`glass-card-premium p-4 hover:bg-white/30 transition-all ${isTodayEvent ? 'border-2 border-yellow-400/50' : ''}`}>
                    <div className="flex items-center gap-3">
                      <div className={`stat-icon ${isTodayEvent ? 'animate-pulse' : ''}`} style={{ 
                        background: event.event_type === 'birthday' 
                          ? 'linear-gradient(135deg, #EC489930 0%, #EC489920 100%)' 
                          : 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)',
                        border: `1px solid ${event.event_type === 'birthday' ? '#EC489930' : '#3B82F630'}`
                      }}>
                        {event.event_type === 'birthday' ? (
                          <Gift size={20} className="text-[#EC4899]" />
                        ) : (
                          <Calendar size={20} className="text-[#3B82F6]" />
                        )}
                      </div>
                      <div className="flex-1 min-w-0">
                        <h3 className="font-bold text-gray-900 text-sm truncate">
                          {event.first_name || event.firstName} {event.last_name || event.lastName}
                        </h3>
                        <p className="text-xs text-gray-600 font-semibold">
                          {event.event_type === 'birthday' ? '🎂 Birthday' : '🎊 Anniversary'}
                        </p>
                        <p className={`text-xs font-bold mt-1 ${
                          isTodayEvent ? 'text-yellow-600' : daysUntil <= 3 ? 'text-orange-600' : 'text-gray-600'
                        }`}>
                          {isTodayEvent ? 'Today!' : daysUntil === 1 ? 'Tomorrow' : `${daysUntil} days`}
                        </p>
                        <p className="text-xs text-gray-500 font-semibold">
                          {format(eventDate, 'MMM dd')}
                        </p>
                      </div>
                    </div>
                  </div>
                )
              })}
            </div>
            {upcomingEvents.length >= 10 && (
              <div className="mt-4 text-center">
                <button
                  onClick={() => router.push('/front-desk/birthday-wishes')}
                  className="btn-glass-primary text-sm font-bold px-4 py-2"
                >
                  View All Birthdays & Anniversaries
                </button>
              </div>
            )}
          </div>
        </div>
      )}

      {/* Quick Actions & Recent Activity */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <QuickActions router={router} />
        <RecentActivity />
      </div>
    </div>
  )
}

function StatCard({ title, value, icon: Icon, color }: any) {
  const colorMap: Record<string, { iconColor: string; orb: string }> = {
    blue: { iconColor: '#3B82F6', orb: 'gradient-orb-blue' },
    orange: { iconColor: '#F59E0B', orb: 'gradient-orb-yellow' },
    green: { iconColor: '#10B981', orb: 'gradient-orb-green' },
    purple: { iconColor: '#8B5CF6', orb: 'gradient-orb-purple' }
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

function QuickActions({ router }: any) {
  const actions = [
    { label: "Attendance (eSSL)", href: "/front-desk/attendance", icon: CheckCircle },
    { label: "Manage Enquiries", href: "/front-desk/enquiries", icon: ClipboardList },
    { label: "View All Members", href: "/admin/members", icon: Users },
    { label: "Membership Expiry", href: "/front-desk/membership-expiry", icon: Calendar },
    { label: "Buddy Referrals", href: "/front-desk/buddy-referrals", icon: UserPlus },
    { label: "Birthday Wishes", href: "/front-desk/birthday-wishes", icon: Calendar },
    { label: "BC & Nutrition Appt", href: "/front-desk/bc-nutrition-appointment", icon: Calendar },
  ]

  return (
    <div className="glass-card-premium p-6">
      <h2 className="text-xl font-black text-gray-900 mb-6">Quick Actions</h2>
      <div className="grid grid-cols-2 gap-3">
        {actions.map((action) => (
          <button 
            key={action.href}
            onClick={() => router.push(action.href)} 
            className="action-card-premium text-left p-4 flex items-center gap-3 hover:scale-[1.02] transition-transform"
          >
            <action.icon className="h-5 w-5 text-[#87CEEB] flex-shrink-0" />
            <span className="font-bold text-sm text-gray-900">{action.label}</span>
          </button>
        ))}
      </div>
    </div>
  )
}

function RecentActivity() {
  return (
    <div className="glass-card-premium p-6">
      <h2 className="text-xl font-black text-gray-900 mb-6">Recent Activity</h2>
      <div className="space-y-4">
        <ActivityItem text="New enquiry: John Doe" time="5 min ago" />
        <ActivityItem text="Registration completed: Jane Smith" time="15 min ago" />
        <ActivityItem text="Follow-up call scheduled" time="1 hour ago" />
      </div>
    </div>
  )
}

function ActivityItem({ text, time }: any) {
  return (
    <div className="glass-card-premium p-4 flex items-start space-x-3">
      <div className="w-3 h-3 bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] rounded-full mt-1 flex-shrink-0 shadow-lg"></div>
      <div className="flex-1">
        <p className="text-sm font-black text-gray-900">{text}</p>
        <p className="text-xs text-gray-600 font-semibold mt-1">{time}</p>
      </div>
    </div>
  )
}

function PerformanceCard({ title, current, target, icon: Icon, color, isCurrency = false }: any) {
  const colorMap: Record<string, { iconColor: string; orb: string }> = {
    blue: { iconColor: '#3B82F6', orb: 'gradient-orb-blue' },
    orange: { iconColor: '#F59E0B', orb: 'gradient-orb-yellow' },
    green: { iconColor: '#10B981', orb: 'gradient-orb-green' },
    purple: { iconColor: '#8B5CF6', orb: 'gradient-orb-purple' }
  }
  const colors = colorMap[color] || colorMap.blue
  const percentage = target > 0 ? Math.min((current / target) * 100, 100) : 0
  const displayValue = isCurrency ? `₹${current.toLocaleString()}` : current
  const displayTarget = isCurrency ? `₹${target.toLocaleString()}` : target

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
        <div className="stat-number mb-2">{displayValue}</div>
        <div className="text-xs text-gray-600 font-semibold mb-2">Target: {displayTarget}</div>
        <div className="w-full bg-gray-200 rounded-full h-2">
          <div
            className={`h-2 rounded-full transition-all`}
            style={{
              width: `${percentage}%`,
              background: `linear-gradient(90deg, ${colors.iconColor} 0%, ${colors.iconColor}80 100%)`
            }}
          ></div>
        </div>
        <div className="text-xs text-gray-600 font-bold mt-1">{percentage.toFixed(1)}% of target</div>
      </div>
    </div>
  )
}
