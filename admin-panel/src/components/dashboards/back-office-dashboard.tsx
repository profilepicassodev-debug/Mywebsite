"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { useLocation } from "@/contexts/LocationContext"
import { useRealtimeQuery } from "@/hooks/useRealtimeQuery"
import { backOfficeApi, membersApi, operationsApi, frontDeskApi } from "@/lib/services/api.service"
import { Gift, Target, DollarSign, ArrowRight, ClipboardList, Phone } from "lucide-react"
import Link from "next/link"
import { format } from "date-fns"
import { notificationsApi } from "@/lib/services/api.service"
import { useQuery } from "@tanstack/react-query"

export function BackOfficeDashboard() {
  const router = useRouter()
  const { data: session } = useSession()
  const { userLocationName } = useLocation()
  const [performance, setPerformance] = useState<any>(null)

  // Fetch notifications
  const { data: notificationsData } = useQuery({
    queryKey: ['notifications', 'back-office', session?.user?.id],
    queryFn: async () => {
      try {
        const data = await notificationsApi.getAll({ read: false })
        return Array.isArray(data) ? data.slice(0, 5) : []
      } catch {
        return []
      }
    },
    enabled: !!session,
    staleTime: 30 * 1000,
  })

      // Get user's location_id for filtering
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
  // Real-time data fetching with React Query
  const { data: dashboardData, isLoading: dashboardLoading } = useRealtimeQuery<{
    stats: {
      upcomingBirthdays: number;
      newEnquiries: number;
    };
    recentEnquiries: any[];
  }>(
    ['back-office-dashboard', userLocationId],
    async () => {
      const [birthdaysResponse, enquiriesResponse] = await Promise.all([
        backOfficeApi.getBirthdayWishes().catch(() => ({ data: [] })),
        frontDeskApi.getEnquiries(locationParams).catch(() => ({ data: [] }))
      ])
      
      let birthdaysData = Array.isArray(birthdaysResponse?.data) ? birthdaysResponse.data : (Array.isArray(birthdaysResponse) ? birthdaysResponse : [])
      let enquiriesData = Array.isArray(enquiriesResponse?.data) ? enquiriesResponse.data : (Array.isArray(enquiriesResponse) ? enquiriesResponse : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        birthdaysData = birthdaysData.filter((b: any) => {
          // Filter birthdays by location if member data is available
          return true // Will filter by member location if needed
        })
        enquiriesData = enquiriesData.filter((e: any) => e.location_id === userLocationId)
      }
      
      const recentEnquiries = [...enquiriesData]
        .filter((e: any) => e.status === 'new' || e.status === 'followup' || e.status === 'follow_up')
        .sort((a: any, b: any) => {
          const dateA = new Date(a.created_at || a.createdAt || 0).getTime()
          const dateB = new Date(b.created_at || b.createdAt || 0).getTime()
          return dateB - dateA
        })
        .slice(0, 5)

      return {
        stats: {
          upcomingBirthdays: birthdaysData.length,
          newEnquiries: enquiriesData.filter((e: any) => e.status === 'new').length,
        },
        recentEnquiries
      }
    },
    {
      enabled: !!session,
    }
  )

  // Fetch performance data
  useEffect(() => {
    const fetchPerformance = async () => {
      if (session?.user?.id) {
        try {
        const today = new Date()
        const performanceResponse = await operationsApi.getBackOfficePerformance({
          user_id: session.user.id,
          period_type: "monthly",
          month: today.getMonth() + 1,
          year: today.getFullYear()
        }).catch(() => null)
        
        if (performanceResponse?.data || performanceResponse) {
          const perfData = performanceResponse?.data || performanceResponse
          if (perfData.actual) {
            setPerformance({
              ...perfData.actual,
              target: perfData.target,
              progress: perfData.progress,
              conversion_rate: perfData.actual.conversion_rate
            })
          } else {
            setPerformance(perfData)
          }
      }
        } catch (error) {
          console.error("Error fetching performance:", error)
        }
    }
  }
    fetchPerformance()
  }, [session])

  const quickActions = [
    { title: 'Birthday Wishes', icon: Gift, href: '/back-office/birthday-wishes', color: 'orange' },
    { title: 'Enquiries', icon: ClipboardList, href: '/back-office/enquiries', color: 'purple' },
    { title: 'Absent Follow-up', icon: Phone, href: '/back-office/absent-followup', color: 'blue' },
  ]

  const stats = dashboardData?.stats || {
    upcomingBirthdays: 0,
    newEnquiries: 0
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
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

      {/* Stats - CLICKABLE */}
      <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 sm:gap-6">
        <div 
          onClick={() => router.push('/back-office/birthday-wishes')}
          className="stat-card-premium group cursor-pointer hover:scale-[1.03] transition-all duration-300 hover:shadow-2xl"
        >
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-orange opacity-50 group-hover:opacity-70 transition-opacity"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Upcoming Birthdays</p>
              <div className="stat-icon group-hover:scale-110 transition-transform" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                <Gift className="h-6 w-6 text-[#F59E0B]" />
              </div>
            </div>
            <div className="stat-number mb-3 flex items-center gap-2">
              {dashboardLoading ? '...' : stats.upcomingBirthdays}
              <ArrowRight className="h-5 w-5 opacity-0 group-hover:opacity-100 transition-opacity text-[#F59E0B]" />
            </div>
          </div>
        </div>
        <div 
          onClick={() => router.push('/back-office/enquiries')}
          className="stat-card-premium group cursor-pointer hover:scale-[1.03] transition-all duration-300 hover:shadow-2xl"
        >
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-purple opacity-50 group-hover:opacity-70 transition-opacity"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">New Enquiries</p>
              <div className="stat-icon group-hover:scale-110 transition-transform" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                <ClipboardList className="h-6 w-6 text-[#8B5CF6]" />
              </div>
            </div>
            <div className="stat-number mb-3 flex items-center gap-2">
              {dashboardLoading ? '...' : stats.newEnquiries}
              <ArrowRight className="h-5 w-5 opacity-0 group-hover:opacity-100 transition-opacity text-[#8B5CF6]" />
            </div>
          </div>
        </div>
      </div>

      {/* My Performance This Month Section */}
      {performance && (
        <div className="mb-6">
          <h2 className="text-2xl font-black text-gray-900 mb-4">My Performance This Month</h2>
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-6">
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
            <div className="mt-4 glass-card-premium p-4 rounded-xl">
              <p className="text-sm font-bold text-gray-600">
                Conversion Rate: <span className="text-gray-900 font-black text-lg">{performance.conversion_rate || performance.actual?.conversion_rate || 0}%</span>
              </p>
            </div>
          )}
        </div>
      )}

      {/* Recent Activity Grid */}
      <div className="grid grid-cols-1 lg:grid-cols-1 gap-6">
        {/* Recent Enquiries */}
        {dashboardData?.recentEnquiries && dashboardData.recentEnquiries.length > 0 && (
          <div className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden">
            <div className="px-6 py-5 border-b border-white/20 flex items-center justify-between">
              <div className="flex items-center gap-3">
                <ClipboardList className="h-5 w-5 text-[#8B5CF6]" />
                <h3 className="text-xl font-black text-gray-900">Recent Enquiries</h3>
              </div>
              <button
                onClick={() => router.push('/back-office/enquiries')}
                className="btn-glass-primary text-sm font-bold px-4 py-2 flex items-center gap-2 hover:scale-105 transition-transform"
              >
                View All <ArrowRight className="h-4 w-4" />
              </button>
            </div>
            <div className="px-6 py-6">
              <div className="space-y-3">
                {dashboardData.recentEnquiries.map((enquiry: any, index: number) => (
                  <div
                    key={enquiry.id || index}
                    onClick={() => router.push(`/back-office/enquiries/${enquiry.id || enquiry._id}`)}
                    className="glass-card-subtle p-4 rounded-xl border-2 border-white/50 hover:border-[#8B5CF6]/50 transition-all cursor-pointer hover:scale-[1.02]"
                  >
                    <div className="flex items-center justify-between">
                      <div className="flex-1">
                        <p className="font-bold text-gray-900">
                          {enquiry.name || `${enquiry.first_name || ''} ${enquiry.surname || ''}`.trim() || 'Unknown'}
                        </p>
                        <p className="text-xs text-gray-600 font-semibold mt-1">
                          {enquiry.phone || enquiry.phone_number || 'N/A'}
                        </p>
                      </div>
                      <span className={`inline-flex px-2 py-1 text-xs font-bold rounded-full ${
                        enquiry.status === 'new' ? 'bg-blue-100 text-blue-800' :
                        enquiry.status === 'followup' || enquiry.status === 'follow_up' ? 'bg-yellow-100 text-yellow-800' :
                        'bg-gray-100 text-gray-800'
                      }`}>
                        {enquiry.status || 'N/A'}
                      </span>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          </div>
        )}
      </div>

      {/* Quick Actions - Smaller */}
      <div className="glass-card-premium p-3 rounded-2xl border-2 border-white/60">
        <h2 className="text-base font-black text-gray-900 mb-2">Quick Actions</h2>
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-2">
          {quickActions.map((action, i) => (
            <Link key={i} href={action.href}>
              <div className="action-card-premium group cursor-pointer hover:scale-105 transition-all p-2">
                <div className="stat-icon mb-1" style={{ background: `linear-gradient(135deg, ${action.color === 'blue' ? '#3B82F6' : action.color === 'purple' ? '#8B5CF6' : action.color === 'green' ? '#10B981' : action.color === 'orange' ? '#F59E0B' : action.color === 'cyan' ? '#06B6D4' : '#6366F1'}30 0%, ${action.color === 'blue' ? '#3B82F6' : action.color === 'purple' ? '#8B5CF6' : action.color === 'green' ? '#10B981' : action.color === 'orange' ? '#F59E0B' : action.color === 'cyan' ? '#06B6D4' : '#6366F1'}20 100%)`, border: `1px solid ${action.color === 'blue' ? '#3B82F6' : action.color === 'purple' ? '#8B5CF6' : action.color === 'green' ? '#10B981' : action.color === 'orange' ? '#F59E0B' : action.color === 'cyan' ? '#06B6D4' : '#6366F1'}30` }}>
                  <action.icon className={`h-4 w-4 ${action.color === 'blue' ? 'text-[#3B82F6]' : action.color === 'purple' ? 'text-[#8B5CF6]' : action.color === 'green' ? 'text-[#10B981]' : action.color === 'orange' ? 'text-[#F59E0B]' : action.color === 'cyan' ? 'text-[#06B6D4]' : 'text-[#6366F1]'}`} />
                </div>
                <p className="text-[10px] font-black text-gray-900 text-center leading-tight">{action.title}</p>
              </div>
            </Link>
          ))}
        </div>
      </div>

      {/* Recent Notifications */}
      {notificationsData && notificationsData.length > 0 && (
          <div className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden">
            <div className="px-6 py-5 border-b border-white/20 flex items-center justify-between">
              <div className="flex items-center gap-3">
                <Phone className="h-5 w-5 text-[#8B5CF6]" />
                <h3 className="text-xl font-black text-gray-900">Recent Notifications</h3>
              </div>
              <button
                onClick={() => router.push('/back-office/enquiries')}
                className="btn-glass-primary text-sm font-bold px-4 py-2 flex items-center gap-2 hover:scale-105 transition-transform"
              >
                View All <ArrowRight className="h-4 w-4" />
              </button>
            </div>
            <div className="px-6 py-6">
              <div className="space-y-3">
                {notificationsData.map((notification: any, index: number) => (
                  <button
                    key={notification.id || index}
                    onClick={() => {
                      if (notification.action_url) {
                        router.push(notification.action_url)
                      }
                    }}
                    className="w-full text-left glass-card-subtle p-4 rounded-xl border-2 border-white/50 hover:border-[#8B5CF6]/50 transition-all cursor-pointer hover:scale-[1.02]"
                  >
                    <div className="flex items-start justify-between">
                      <div className="flex-1">
                        <p className="font-bold text-gray-900 text-sm">{notification.title}</p>
                        <p className="text-xs text-gray-600 font-semibold mt-1 line-clamp-2">{notification.body}</p>
                        <p className="text-xs text-gray-500 mt-2">
                          {format(new Date(notification.created_at), 'MMM dd, yyyy HH:mm')}
                        </p>
                      </div>
                      {!notification.read && (
                        <span className="ml-2 px-2 py-0.5 bg-blue-500 text-white text-xs font-bold rounded-full">
                          New
                        </span>
                      )}
                    </div>
                  </button>
                ))}
              </div>
            </div>
          </div>
      )}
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
