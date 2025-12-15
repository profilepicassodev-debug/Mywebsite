"use client"

import { useEffect, useState } from "react"
import { useSession } from "next-auth/react"
import { useLocation } from "@/contexts/LocationContext"
import { backOfficeApi, membersApi, operationsApi } from "@/lib/services/api.service"
import { FileText, Users, Phone, Calendar, Clock, CheckCircle, Fingerprint, Waves, Gift, TrendingUp, Target, DollarSign } from "lucide-react"
import Link from "next/link"
import { format } from "date-fns"

export function BackOfficeDashboard() {
  const { data: session } = useSession()
  const { userLocationName } = useLocation()
  const [stats, setStats] = useState({
    pendingFollowups: 0,
    todayFollowups: 0,
    todayAttendance: 0,
    upcomingBirthdays: 0
  })
  const [performance, setPerformance] = useState<any>(null)
  const [loading, setLoading] = useState(true)

  const fetchStats = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const today = format(new Date(), 'yyyy-MM-dd')
      
      const [followupsResponse, attendanceResponse, birthdaysResponse, membersResponse] = await Promise.all([
        backOfficeApi.getPendingFollowups().catch(() => ({ data: [] })),
        backOfficeApi.getThumbAttendance({ date: today }).catch(() => ({ data: [] })),
        backOfficeApi.getBirthdayWishes().catch(() => ({ data: [] })),
        membersApi.getAll(locationParams).catch(() => ({ data: [] }))
      ])
      
      let followupsData = Array.isArray(followupsResponse?.data) ? followupsResponse.data : (Array.isArray(followupsResponse) ? followupsResponse : [])
      let attendanceData = Array.isArray(attendanceResponse?.data) ? attendanceResponse.data : (Array.isArray(attendanceResponse) ? attendanceResponse : [])
      let birthdaysData = Array.isArray(birthdaysResponse?.data) ? birthdaysResponse.data : (Array.isArray(birthdaysResponse) ? birthdaysResponse : [])
      let membersData = Array.isArray(membersResponse?.data) ? membersResponse.data : (Array.isArray(membersResponse) ? membersResponse : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        followupsData = followupsData.filter((f: any) => {
          const member = membersData.find((m: any) => (m.id || m._id) === f.member_id)
          return member?.location_id === userLocationId
        })
        attendanceData = attendanceData.filter((a: any) => {
          const member = membersData.find((m: any) => (m.id || m._id) === a.member_id)
          return member?.location_id === userLocationId
        })
        birthdaysData = birthdaysData.filter((b: any) => {
          const member = membersData.find((m: any) => (m.id || m._id) === b.member_id)
          return member?.location_id === userLocationId
        })
      }
      
      // Get today's follow-ups
      const todayFollowupsResponse = await backOfficeApi.getDailyFollowUpReport({ date: today }).catch(() => ({ data: [] }))
      let todayFollowupsData = Array.isArray(todayFollowupsResponse?.data) ? todayFollowupsResponse.data : (Array.isArray(todayFollowupsResponse) ? todayFollowupsResponse : [])
      
      if (userLocationId) {
        todayFollowupsData = todayFollowupsData.filter((f: any) => {
          const member = membersData.find((m: any) => (m.id || m._id) === f.member_id)
          return member?.location_id === userLocationId
        })
      }
      
      setStats({
        pendingFollowups: followupsData.length,
        todayFollowups: todayFollowupsData.length,
        todayAttendance: attendanceData.length,
        upcomingBirthdays: birthdaysData.length
      })

      // Fetch individual performance for back office employee
      if (session?.user?.id) {
        const today = new Date()
        const performanceResponse = await operationsApi.getBackOfficePerformance({
          user_id: session.user.id,
          period_type: "monthly",
          month: today.getMonth() + 1,
          year: today.getFullYear()
        }).catch(() => null)
        
        if (performanceResponse?.data || performanceResponse) {
          const perfData = performanceResponse?.data || performanceResponse
          // Handle both old format (actual object) and new format (direct properties)
          if (perfData.actual) {
            // Old format with nested actual object
            setPerformance({
              ...perfData.actual,
              target: perfData.target,
              progress: perfData.progress,
              conversion_rate: perfData.actual.conversion_rate
            })
          } else {
            // New format with direct properties
            setPerformance(perfData)
          }
        }
      }
    } catch (error: any) {
      console.error("Error fetching stats:", error)
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (session) {
      fetchStats()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session])

  const quickActions = [
    { title: 'Absent Follow-up', icon: Phone, href: '/back-office/absent-followup', color: 'blue' },
    { title: 'Thumb Attendance', icon: Fingerprint, href: '/back-office/thumb-attendance', color: 'purple' },
    { title: 'Daily Follow-up Report', icon: FileText, href: '/back-office/daily-followup-report', color: 'green' },
    { title: 'Birthday Wishes', icon: Gift, href: '/back-office/birthday-wishes', color: 'orange' },
    { title: 'Reports', icon: TrendingUp, href: '/back-office/reports', color: 'indigo' },
  ]

  return (
    <div className="glass-container-premium p-8">
      <div className="mb-8">
        <div className="flex items-center gap-3 mb-2">
          <h1 className="text-3xl font-black text-gray-900 tracking-tight">Back Office Dashboard</h1>
          {userLocationName && (
            <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
              {userLocationName}
            </span>
          )}
        </div>
        <p className="text-base text-gray-600 font-semibold">
          Manage administrative tasks, follow-ups, and reports
        </p>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-1 md:grid-cols-4 gap-6 mb-6">
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-red opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Pending Follow-ups</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #EF444430 0%, #EF444420 100%)', border: '1px solid #EF444430' }}>
                <Phone className="h-6 w-6 text-[#EF4444]" />
              </div>
            </div>
            <div className="stat-number mb-3">{loading ? '...' : stats.pendingFollowups}</div>
          </div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Today's Follow-ups</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                <FileText className="h-6 w-6 text-[#3B82F6]" />
              </div>
            </div>
            <div className="stat-number mb-3">{loading ? '...' : stats.todayFollowups}</div>
          </div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-purple opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Today's Attendance</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                <Fingerprint className="h-6 w-6 text-[#8B5CF6]" />
              </div>
            </div>
            <div className="stat-number mb-3">{loading ? '...' : stats.todayAttendance}</div>
          </div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-orange opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Upcoming Birthdays</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                <Gift className="h-6 w-6 text-[#F59E0B]" />
              </div>
            </div>
            <div className="stat-number mb-3">{loading ? '...' : stats.upcomingBirthdays}</div>
          </div>
        </div>
      </div>

      {/* My Performance This Month Section */}
      {performance && (
        <div className="mb-8">
          <h2 className="text-2xl font-black text-gray-900 mb-4">My Performance This Month</h2>
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            <PerformanceCard
              title="Follow-ups Completed"
              current={performance.followups_completed || 0}
              target={performance.target?.target_followups || 0}
              icon={Phone}
              color="blue"
            />
            <PerformanceCard
              title="Expired Conversions"
              current={performance.expired_conversions || 0}
              target={performance.target?.target_expired_conversions || 0}
              icon={Target}
              color="purple"
            />
            <PerformanceCard
              title="Revenue"
              current={performance.total_revenue || 0}
              target={performance.target?.target_revenue || 0}
              icon={DollarSign}
              color="green"
              isCurrency
            />
          </div>
          {(performance.conversion_rate !== undefined || performance.actual?.conversion_rate !== undefined) && (
            <div className="mt-4 glass-card-premium p-4">
              <p className="text-sm font-bold text-gray-600">
                Conversion Rate: <span className="text-gray-900">{performance.conversion_rate || performance.actual?.conversion_rate || 0}%</span>
              </p>
            </div>
          )}
        </div>
      )}

      {/* Quick Actions */}
      <div className="glass-card-premium p-6 mb-6">
        <h2 className="text-xl font-black text-gray-900 mb-4">Quick Actions</h2>
        <div className="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-6 gap-4">
          {quickActions.map((action, i) => (
            <Link key={i} href={action.href}>
              <div className="action-card-premium group cursor-pointer">
                <div className="stat-icon mb-3" style={{ background: `linear-gradient(135deg, ${action.color === 'blue' ? '#3B82F6' : action.color === 'purple' ? '#8B5CF6' : action.color === 'green' ? '#10B981' : action.color === 'orange' ? '#F59E0B' : action.color === 'cyan' ? '#06B6D4' : '#6366F1'}30 0%, ${action.color === 'blue' ? '#3B82F6' : action.color === 'purple' ? '#8B5CF6' : action.color === 'green' ? '#10B981' : action.color === 'orange' ? '#F59E0B' : action.color === 'cyan' ? '#06B6D4' : '#6366F1'}20 100%)`, border: `1px solid ${action.color === 'blue' ? '#3B82F6' : action.color === 'purple' ? '#8B5CF6' : action.color === 'green' ? '#10B981' : action.color === 'orange' ? '#F59E0B' : action.color === 'cyan' ? '#06B6D4' : '#6366F1'}30` }}>
                  <action.icon className={`h-6 w-6 ${action.color === 'blue' ? 'text-[#3B82F6]' : action.color === 'purple' ? 'text-[#8B5CF6]' : action.color === 'green' ? 'text-[#10B981]' : action.color === 'orange' ? 'text-[#F59E0B]' : action.color === 'cyan' ? 'text-[#06B6D4]' : 'text-[#6366F1]'}`} />
                </div>
                <p className="text-sm font-black text-gray-900 text-center">{action.title}</p>
              </div>
            </Link>
          ))}
        </div>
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
        {target > 0 && (
          <>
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
          </>
        )}
      </div>
    </div>
  )
}
