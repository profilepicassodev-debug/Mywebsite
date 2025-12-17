"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { classesApi, frontDeskApi, operationsApi, membersApi, attendanceApi } from "@/lib/services/api.service"
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import { Button } from '@/components/ui/button'
import { Users, Calendar, Clock, AlertCircle, BarChart2, Settings, CheckCircle, ArrowRight, Phone, UserPlus, Target, DollarSign, TrendingUp, Waves } from 'lucide-react'
import Link from 'next/link'
import { format } from 'date-fns'

export function OperationsDashboard() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [classes, setClasses] = useState<any[]>([])
  const [salesStats, setSalesStats] = useState<any>(null)
  const [topPerformers, setTopPerformers] = useState<any[]>([])
  const [locationSalesStats, setLocationSalesStats] = useState<any[]>([])
  const [maintenanceIssues, setMaintenanceIssues] = useState<any[]>([])
  const [quickStats, setQuickStats] = useState({
    activeMembers: 0,
    openIssues: 0,
    avgCheckins: 0
  })
  const [loading, setLoading] = useState(true)
  const hasCheckedRef = useRef(false)
  const hasFetchedRef = useRef(false)

  useEffect(() => {
    if (status === "loading" || hasCheckedRef.current) return
    
    const allowedRoles = ['admin', 'super_admin', 'superadmin'] // Operations manager removed
    if (status === "unauthenticated" || !session || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }

    hasCheckedRef.current = true
    
    setTimeout(() => {
      if (!hasFetchedRef.current) {
        hasFetchedRef.current = true
        fetchClasses()
        fetchMaintenanceIssues()
        fetchQuickStats()
        const userLocationId = session?.user?.location_id || null
        if (userLocationId) {
          fetchSalesStats(userLocationId)
        }
      }
    }, 100)
  }, [session, status, router])

  const fetchClasses = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (operations managers are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const today = new Date().toISOString().split('T')[0]
      const classesResponse = await classesApi.getAll({ date: today, ...locationParams }).catch(() => ({ data: [] }))
      
      let classesData = Array.isArray(classesResponse?.data) ? classesResponse.data : (Array.isArray(classesResponse) ? classesResponse : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        classesData = classesData.filter((c: any) => c.location_id === userLocationId)
      }
      
      setClasses(classesData.slice(0, 5).map((c: any) => ({
        id: c.id,
        name: c.class_name || c.title || c.name || 'Untitled Class',
        time: c.start_time || c.time || '09:00',
        instructor: c.instructor_name || c.trainer_name || 'TBA',
        capacity: `${c.current_enrollment || 0}/${c.max_capacity || c.capacity || 20}`,
        type: c.class_type || c.type || 'other',
        status: c.status || 'scheduled',
      })))
    } catch (error: any) {
      if (error?.response?.status !== 401) {
        console.error('Error fetching classes:', error)
      }
      setClasses([])
    } finally {
      setLoading(false)
    }
  }

  const fetchSalesStats = async (locationId: string) => {
    try {
      const today = new Date()
      const [overallResponse, topPerformersResponse, locationStatsResponse] = await Promise.all([
        frontDeskApi.getOverallSalesStats({
          period_type: "monthly",
          month: today.getMonth() + 1,
          year: today.getFullYear(),
          location_id: locationId
        }).catch(() => null),
        frontDeskApi.getTopPerformers({
          period_type: "monthly",
          month: today.getMonth() + 1,
          year: today.getFullYear(),
          limit: 10,
          sort_by: "revenue",
          location_id: locationId
        }).catch(() => null),
        frontDeskApi.getLocationSalesStats({
          period_type: "monthly",
          month: today.getMonth() + 1,
          year: today.getFullYear()
        }).catch(() => null),
      ])
      
      if (overallResponse?.data || overallResponse) {
        setSalesStats(overallResponse?.data || overallResponse)
      }
      if (topPerformersResponse?.data || topPerformersResponse) {
        setTopPerformers((topPerformersResponse?.data || topPerformersResponse)?.top_performers || [])
      }
      if (locationStatsResponse?.data || locationStatsResponse) {
        const allLocationStats = (locationStatsResponse?.data || locationStatsResponse)?.location_stats || []
        const currentLocationStats = allLocationStats.filter((loc: any) => loc.location_id === locationId)
        setLocationSalesStats(currentLocationStats)
      }
    } catch (error: any) {
      console.error("Error fetching sales stats:", error)
    }
  }

  const fetchMaintenanceIssues = async () => {
    try {
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      // TODO: Create backend endpoint /operations/maintenance-issues
      // For now, return empty array - maintenance issues should be fetched from backend
      // When endpoint is created, uncomment:
      // const response = await operationsApi.getMaintenanceIssues(locationParams)
      const response = { data: [] } // Placeholder until endpoint is created
      let issues: any[] = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      if (userLocationId) {
        issues = issues.filter((i: any) => i.location_id === userLocationId)
      }
      setMaintenanceIssues(issues)
    } catch (error: any) {
      console.error("Error fetching maintenance issues:", error)
      setMaintenanceIssues([])
    }
  }

  const fetchQuickStats = async () => {
    try {
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      // Calculate date range for last 7 days
      const today = new Date()
      const sevenDaysAgo = new Date()
      sevenDaysAgo.setDate(sevenDaysAgo.getDate() - 7)
      const dateFrom = sevenDaysAgo.toISOString().split('T')[0]
      const dateTo = today.toISOString().split('T')[0]
      
      // Fetch members and attendance dynamically
      const [membersResponse, weeklyAttendanceResponse] = await Promise.all([
        membersApi.getAll(locationParams).catch(() => ({ data: [] })),
        attendanceApi.getAll({ dateFrom, dateTo, ...locationParams }).catch(() => ({ data: [] }))
      ])
      
      const members = Array.isArray(membersResponse?.data) ? membersResponse.data : (Array.isArray(membersResponse) ? membersResponse : [])
      const weeklyAttendance = Array.isArray(weeklyAttendanceResponse?.data) ? weeklyAttendanceResponse.data : (Array.isArray(weeklyAttendanceResponse) ? weeklyAttendanceResponse : [])
      
      // Filter by location on client side as fallback
      const filteredMembers = userLocationId 
        ? members.filter((m: any) => m.location_id === userLocationId && (m.status === 'active' || m.membership_status === 'active'))
        : members.filter((m: any) => m.status === 'active' || m.membership_status === 'active')
      
      const filteredWeeklyAttendance = userLocationId
        ? weeklyAttendance.filter((a: any) => a.location_id === userLocationId)
        : weeklyAttendance
      
      // Calculate average check-ins per day (last 7 days)
      const avgCheckins = Math.round(filteredWeeklyAttendance.length / 7)
      
      setQuickStats({
        activeMembers: filteredMembers.length,
        openIssues: maintenanceIssues.length,
        avgCheckins: avgCheckins || 0
      })
    } catch (error: any) {
      console.error("Error fetching quick stats:", error)
      // Set defaults on error
      setQuickStats({
        activeMembers: 0,
        openIssues: maintenanceIssues.length,
        avgCheckins: 0
      })
    }
  }

  const quickActions = [
    { title: 'Class Schedule', icon: Calendar, href: '/admin/classes' },
    { title: 'Equipment', icon: Settings, href: '/operations/equipment' },
    { title: 'Staff Roster', icon: Users, href: '/operations/staff' },
    { title: 'Swimming Tasks', icon: Waves, href: '/operations/swimming-tasks' },
    { title: 'Front Office Performance', icon: TrendingUp, href: '/operations/front-office-performance' },
    { title: 'Front Office Targets', icon: Target, href: '/operations/front-office-targets' },
    { title: 'Back Office Performance', icon: TrendingUp, href: '/operations/back-office-performance' },
    { title: 'Back Office Targets', icon: Target, href: '/operations/back-office-targets' },
    { title: 'Reports', icon: BarChart2, href: '/operations/reports' },
  ]

  const userLocationName = (session?.user as any)?.location_name

  return (
    <div className="space-y-6 animate-fade-in-up">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <h1 className="text-3xl font-black text-gray-900 tracking-tight">Operations Dashboard</h1>
          {userLocationName && (
            <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
              {userLocationName}
            </span>
          )}
        </div>
        <p className="text-base text-gray-600 font-semibold">
          Manage gym operations and staff
        </p>
      </div>

      <div className="grid gap-4 md:grid-cols-4">
        {quickActions.map((action, i) => (
          <Link key={i} href={action.href}>
            <Card className="h-full hover:bg-accent/50 transition-colors cursor-pointer glass-card-premium">
              <CardHeader className="flex flex-col items-center justify-center space-y-2 h-full">
                <action.icon className="h-8 w-8 text-brand-light-blue" />
                <CardTitle className="text-lg text-center text-gray-900 font-bold">{action.title}</CardTitle>
              </CardHeader>
            </Card>
          </Link>
        ))}
      </div>

      <div className="grid gap-4 md:grid-cols-2">
        <Card className="glass-card-premium">
          <CardHeader>
            <div className="flex items-center justify-between">
              <CardTitle className="text-xl font-black text-gray-900">Upcoming Classes</CardTitle>
              <Link href="/admin/classes">
                <Button variant="ghost" size="sm" className="text-brand-light-blue hover:text-brand-light-blue">
                  View All <ArrowRight className="ml-1 h-4 w-4" />
                </Button>
              </Link>
            </div>
          </CardHeader>
          <CardContent>
            {loading ? (
              <div className="flex justify-center items-center py-8">
                <div className="animate-spin rounded-full h-8 w-8 border-t-2 border-b-2 border-brand-light-blue"></div>
              </div>
            ) : classes.length === 0 ? (
              <div className="text-center py-8">
                <p className="text-gray-600 font-semibold">No classes scheduled for today</p>
                <Link href="/admin/classes">
                  <Button variant="outline" className="mt-4" size="sm">
                    Schedule a Class
                  </Button>
                </Link>
              </div>
            ) : (
              <div className="space-y-4">
                {classes.map((cls) => (
                  <div key={cls.id} className="flex items-start space-x-4 p-3 rounded-lg hover:bg-white/20 transition-colors cursor-pointer" onClick={() => router.push(`/admin/classes`)}>
                    <div className="flex-1">
                      <p className="font-bold text-gray-900">{cls.name}</p>
                      <div className="flex items-center text-sm text-gray-600 mt-1">
                        <Clock className="mr-1 h-3 w-3" />
                        {cls.time} • {cls.instructor}
                      </div>
                    </div>
                    <div className="text-sm font-semibold text-gray-700">
                      {cls.capacity}
                    </div>
                  </div>
                ))}
                <div className="pt-2">
                  <Button variant="outline" className="w-full" asChild>
                    <Link href="/admin/classes">
                      View Full Schedule
                    </Link>
                  </Button>
                </div>
              </div>
            )}
          </CardContent>
        </Card>

        <Card className="glass-card-premium">
          <CardHeader>
            <div className="flex items-center justify-between">
              <CardTitle className="text-xl font-black text-gray-900">Maintenance Issues</CardTitle>
              <AlertCircle className="h-5 w-5 text-yellow-500" />
            </div>
          </CardHeader>
          <CardContent>
            <div className="space-y-4">
              {maintenanceIssues.length > 0 ? (
                maintenanceIssues.map((issue) => (
                  <div key={issue.id} className="flex items-start space-x-3">
                    <div className={`h-3 w-3 mt-1.5 rounded-full flex-shrink-0 ${
                      issue.priority === 'high' ? 'bg-red-500' : 
                      issue.priority === 'medium' ? 'bg-yellow-500' : 'bg-blue-500'
                    }`} />
                    <div className="flex-1">
                      <p className="font-bold text-gray-900">{issue.title}</p>
                      <p className="text-sm text-gray-600">Reported {issue.reported || issue.reported_at || 'Recently'}</p>
                    </div>
                    <button className="text-green-600 hover:text-green-700">
                      <CheckCircle className="h-5 w-5" />
                    </button>
                  </div>
                ))
              ) : (
                <p className="text-gray-500 text-sm text-center py-4">No maintenance issues</p>
              )}
              <div className="pt-2">
                <Button variant="outline" className="w-full" asChild>
                  <Link href="/operations/maintenance">
                    View All Issues
                  </Link>
                </Button>
              </div>
            </div>
          </CardContent>
        </Card>
      </div>

      <Card className="glass-card-premium">
        <CardHeader>
          <CardTitle className="text-xl font-black text-gray-900">Quick Stats</CardTitle>
        </CardHeader>
        <CardContent>
          <div className="grid gap-4 md:grid-cols-4">
            <div className="flex items-center space-x-4 p-4 rounded-lg bg-white/30 backdrop-blur-sm">
              <div className="h-12 w-12 rounded-full bg-brand-light-blue/20 flex items-center justify-center">
                <Users className="h-6 w-6 text-brand-light-blue" />
              </div>
              <div>
                <p className="text-sm text-gray-600 font-semibold">Active Members</p>
                <p className="text-xl font-black text-gray-900">{quickStats.activeMembers}</p>
              </div>
            </div>
            <div className="flex items-center space-x-4 p-4 rounded-lg bg-white/30 backdrop-blur-sm">
              <div className="h-12 w-12 rounded-full bg-green-100 flex items-center justify-center">
                <CheckCircle className="h-6 w-6 text-green-600" />
              </div>
              <div>
                <p className="text-sm text-gray-600 font-semibold">Classes Today</p>
                <p className="text-xl font-black text-gray-900">{classes.length}</p>
              </div>
            </div>
            <div className="flex items-center space-x-4 p-4 rounded-lg bg-white/30 backdrop-blur-sm">
              <div className="h-12 w-12 rounded-full bg-yellow-100 flex items-center justify-center">
                <AlertCircle className="h-6 w-6 text-yellow-600" />
              </div>
              <div>
                <p className="text-sm text-gray-600 font-semibold">Open Issues</p>
                <p className="text-xl font-black text-gray-900">{quickStats.openIssues}</p>
              </div>
            </div>
            <div className="flex items-center space-x-4 p-4 rounded-lg bg-white/30 backdrop-blur-sm">
              <div className="h-12 w-12 rounded-full bg-blue-100 flex items-center justify-center">
                <Clock className="h-6 w-6 text-blue-600" />
              </div>
              <div>
                <p className="text-sm text-gray-600 font-semibold">Avg. Check-ins</p>
                <p className="text-xl font-black text-gray-900">{quickStats.avgCheckins}/day</p>
              </div>
            </div>
          </div>
        </CardContent>
      </Card>

      {/* Overall Sales Performance Section */}
      <div className="mb-6">
        <h2 className="text-2xl font-black text-gray-900 mb-6">Overall Sales Performance</h2>
        
        {/* Overall Stats Cards */}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
          <PerformanceCard
            title="Enquiries Created"
            current={salesStats?.enquiries_created || 0}
            target={0}
            icon={Phone}
            color="blue"
          />
          <PerformanceCard
            title="Members Registered"
            current={salesStats?.members_registered || 0}
            target={0}
            icon={UserPlus}
            color="green"
          />
          <PerformanceCard
            title="Conversions"
            current={salesStats?.enquiries_converted || 0}
            target={0}
            icon={Target}
            color="purple"
          />
          <PerformanceCard
            title="Revenue"
            current={salesStats?.total_revenue || 0}
            target={0}
            icon={DollarSign}
            color="orange"
            isCurrency
          />
        </div>
        
        {salesStats?.conversion_rate !== undefined && (
          <div className="mb-6 glass-card-premium p-4 rounded-xl">
            <p className="text-sm font-bold text-gray-600">
              Overall Conversion Rate: <span className="text-gray-900 font-black text-lg">{salesStats.conversion_rate}%</span>
            </p>
          </div>
        )}
        
        {/* Top Performers */}
        {topPerformers.length > 0 && (
          <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
            <h3 className="text-xl font-black text-gray-900 mb-4 flex items-center gap-3">
              <div className="h-10 w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
                <TrendingUp className="h-5 w-5 text-[#87CEEB]" />
              </div>
              Top Performers
            </h3>
            <div className="space-y-3">
              {topPerformers.slice(0, 5).map((performer: any, index: number) => (
                <div key={performer.user_id} className="glass-card-subtle p-4 rounded-xl border-2 border-white/50 hover:border-[#87CEEB]/50 transition-all">
                  <div className="flex items-center justify-between">
                    <div className="flex items-center gap-3">
                      <div className="h-8 w-8 rounded-lg flex items-center justify-center font-black text-white text-sm"
                        style={{
                          background: index === 0 ? 'linear-gradient(135deg, #F59E0B 0%, #D97706 100%)' :
                                     index === 1 ? 'linear-gradient(135deg, #6B7280 0%, #4B5563 100%)' :
                                     index === 2 ? 'linear-gradient(135deg, #CD7F32 0%, #A0522D 100%)' :
                                     'linear-gradient(135deg, #87CEEB 0%, #5FB8E8 100%)'
                        }}>
                        {index + 1}
                      </div>
                      <div>
                        <p className="font-bold text-gray-900">{performer.name}</p>
                        <p className="text-xs text-gray-500">{performer.location_name}</p>
                      </div>
                    </div>
                    <div className="text-right">
                      <p className="font-black text-gray-900">₹{performer.revenue.toLocaleString()}</p>
                      <p className="text-xs text-gray-500">{performer.members_registered} members</p>
                    </div>
                  </div>
                </div>
              ))}
            </div>
          </div>
        )}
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
