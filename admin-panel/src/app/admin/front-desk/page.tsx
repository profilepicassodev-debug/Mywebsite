"use client"

import { useState, useEffect, useMemo } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { useQuery, useQueryClient } from "@tanstack/react-query"
import { useRealtimeQuery } from "@/hooks/useRealtimeQuery"
import { membersApi, classesApi, paymentsApi, notificationsApi, frontDeskApi, backOfficeApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { 
  Search, 
  Clock, 
  User, 
  Calendar, 
  Check, 
  X, 
  Plus, 
  Users, 
  CreditCard, 
  AlertCircle, 
  BarChart2, 
  CalendarDays,
  Clock3,
  Dumbbell,
  ClipboardList,
  Bell,
  MessageSquare,
  CheckCircle2,
  AlertTriangle,
  Phone,
  UserPlus,
  Target,
  DollarSign,
  Gift,
  ArrowRight
} from "lucide-react"
import { format, isToday, isThisWeek, isThisMonth, parseISO, isAfter, isBefore, subDays, differenceInDays } from 'date-fns'


type TimeRange = 'today' | 'week' | 'month' | 'all'

export default function FrontDeskDashboard() {
  const router = useRouter()
  // User info from session (already defined above)
  const [isLoading, setIsLoading] = useState(true)
  const [searchTerm, setSearchTerm] = useState("")
  const [timeRange, setTimeRange] = useState<TimeRange>('today')
  const [members, setMembers] = useState<any[]>([])
  const [classes, setClasses] = useState<any[]>([])
  const [payments, setPayments] = useState<any[]>([])
  const [notifications, setNotifications] = useState<any[]>([])
  const [recentActivities, setRecentActivities] = useState<any[]>([])
  const [enquiries, setEnquiries] = useState<any[]>([])
  const [performance, setPerformance] = useState<any>(null)
  const [salesStats, setSalesStats] = useState<any>(null)
  const [topPerformers, setTopPerformers] = useState<any[]>([])
  const [locationSalesStats, setLocationSalesStats] = useState<any[]>([])
  const [upcomingEvents, setUpcomingEvents] = useState<any[]>([])
  const [attendanceStats, setAttendanceStats] = useState<any>({})

  const { data: session, status } = useSession()
  const locationCtx = useLocation()
  const selectedLocation = locationCtx.selectedLocation
  const isSuperAdmin = locationCtx.isSuperAdmin
  const queryClient = useQueryClient()

  // Get location_id for queries
  const userLocationId = session?.user?.location_id || null
  const locationId = isSuperAdmin ? selectedLocation : userLocationId

  // Real-time data fetching with React Query
  const { data: dashboardData, isLoading: dashboardLoading, error: dashboardError } = useRealtimeQuery<{
    members: any[];
    classes: any[];
    payments: any[];
    notifications: any[];
    enquiries: any[];
    attendanceStats: any;
    performance: any;
    salesStats: any;
    topPerformers: any[];
    locationSalesStats: any[];
    upcomingEvents: any[];
    recentActivities: any[];
  }>(
    ['front-desk-dashboard', timeRange, locationId],
    async () => {
      const dateFrom = timeRange === 'today' ? new Date().toISOString().split('T')[0] : 
                      timeRange === 'week' ? new Date(Date.now() - 7 * 24 * 60 * 60 * 1000).toISOString().split('T')[0] :
                      timeRange === 'month' ? new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString().split('T')[0] : undefined

      const userLocationId = session?.user?.location_id || null
      const locationId = isSuperAdmin ? selectedLocation : userLocationId
      const locationParams: { location_id?: string } = locationId ? { location_id: locationId } : {}
      
      const [membersResponse, classesResponse, paymentsResponse, notificationsResponse, enquiriesResponse, attendanceStatsResponse, performanceResponse, eventsResponse, overallSalesResponse, topPerformersResponse, locationStatsResponse] = await Promise.all([
        membersApi.getAll({ limit: 5000, page: 1 }).catch(() => ({ data: [] })),
        classesApi.getAll({ date: new Date().toISOString().split('T')[0], ...locationParams }).catch(() => ({ data: [] })),
        paymentsApi.getAll({ dateFrom, ...locationParams }).catch(() => ({ data: [] })),
        notificationsApi.getAll({ read: false }).catch(() => ({ data: [] })),
        frontDeskApi.getEnquiries(locationParams).catch(() => ({ data: [] })),
        frontDeskApi.getAttendanceStats().catch(() => ({ data: {} })),
        isSuperAdmin ? Promise.resolve(null) : frontDeskApi.getPerformanceDashboard().catch(() => null),
        backOfficeApi.getBirthdaysAnniversaries(7).catch(() => ({ data: [] })),
        frontDeskApi.getOverallSalesStats({
          period_type: "monthly",
          month: new Date().getMonth() + 1,
          year: new Date().getFullYear(),
          ...locationParams
        }).catch(() => null),
        frontDeskApi.getTopPerformers({
          period_type: "monthly",
          month: new Date().getMonth() + 1,
          year: new Date().getFullYear(),
          limit: 10,
          sort_by: "revenue",
          ...locationParams
        }).catch(() => null),
        frontDeskApi.getLocationSalesStats({
          period_type: "monthly",
          month: new Date().getMonth() + 1,
          year: new Date().getFullYear()
        }).catch(() => null),
      ])

      // Transform all data (same logic as before)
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

      const classesData = Array.isArray(classesResponse?.data) ? classesResponse.data : (Array.isArray(classesResponse) ? classesResponse : [])
      const paymentsData = Array.isArray(paymentsResponse.data) ? paymentsResponse.data : (Array.isArray(paymentsResponse) ? paymentsResponse : [])
      const notificationsData = Array.isArray(notificationsResponse.data) ? notificationsResponse.data : notificationsResponse
      const enquiriesData = Array.isArray(enquiriesResponse?.data) ? enquiriesResponse.data : (Array.isArray(enquiriesResponse) ? enquiriesResponse : [])
      const attendanceData = attendanceStatsResponse?.data || attendanceStatsResponse || {}
      const eventsData = Array.isArray(eventsResponse?.data) ? eventsResponse.data : (Array.isArray(eventsResponse) ? eventsResponse : [])

      // Build recent activities
      const activities: any[] = []
      const mappedNotifications = notificationsData.map((n: any) => ({
        id: n.id || n._id,
        message: n.message || n.title || n.body,
        type: n.type || 'info',
        time: n.created_at || n.time,
        read: n.read_at ? true : false,
        read_at: n.read_at,
      }))

      const mappedPayments = paymentsData.map((p: any) => ({
        id: p.id || p._id,
        member: p.member_name || `${p.member?.first_name || ''} ${p.member?.last_name || ''}`.trim(),
        amount: p.amount,
        date: p.payment_date || p.date,
        status: p.status,
        type: p.payment_type || p.type,
      }))

      const mappedClasses = classesData.map((c: any) => {
        const sessionDate = c.session_date || c.date
        const startTime = c.start_time || c.time
        const combinedTime = sessionDate && startTime ? `${sessionDate}T${startTime}` : (c.time || c.start_time)
        
        return {
          id: c.id || c._id,
          name: c.class_name || c.title || c.name,
          instructor: c.instructor_name || c.trainer_name || c.instructor || 'TBD',
          time: combinedTime,
          duration: c.duration || (c.end_time && c.start_time ? 
            Math.round((new Date(`2000-01-01T${c.end_time}`).getTime() - new Date(`2000-01-01T${c.start_time}`).getTime()) / (1000 * 60)) : 60),
          capacity: c.max_capacity || c.capacity || 20,
          booked: c.current_enrollment || c.attendees?.length || c.booked || 0,
          status: c.status || 'scheduled',
        }
      })

      mappedNotifications.slice(0, 3).forEach((notification: any) => {
        activities.push({
          id: `notification-${notification.id}`,
          notificationId: notification.id,
          type: 'notification',
          member: notification.message,
          time: formatDate(notification.time),
          status: notification.read ? 'info' : 'success',
          read: notification.read
        })
      })
      
      mappedPayments.slice(0, 2).forEach((payment: any) => {
        activities.push({
          id: `payment-${payment.id}`,
          type: 'payment',
          member: payment.member,
          time: formatDate(payment.date),
          status: payment.status === 'completed' ? 'success' : 'pending'
        })
      })
      
      mappedClasses
        .filter((c: any) => isAfter(parseISO(c.time), new Date()))
        .slice(0, 2)
        .forEach((gymClass: any) => {
          activities.push({
            id: `class-${gymClass.id}`,
            type: 'class',
            member: gymClass.name,
            time: formatDate(gymClass.time),
            status: 'success'
          })
        })

      let locationSalesStatsData: any[] = []
      if (locationStatsResponse?.data || locationStatsResponse) {
        const allLocationStats = (locationStatsResponse?.data || locationStatsResponse)?.location_stats || []
        if (!isSuperAdmin && userLocationId) {
          locationSalesStatsData = allLocationStats.filter((loc: any) => loc.location_id === userLocationId)
        } else {
          locationSalesStatsData = allLocationStats
        }
      }

      return {
        members: membersData.map((m: any) => ({
          id: m.id || m._id,
          name: `${m.first_name || m.firstName} ${m.last_name || m.lastName}`,
          email: m.email,
          membership: m.membership_type || m.membershipType || m.membership_plan?.name,
          membershipExpiry: m.membership_expiry || m.membershipExpiry,
          photo: m.photo || m.profile_image,
        })),
        classes: mappedClasses,
        payments: mappedPayments,
        notifications: mappedNotifications,
        enquiries: enquiriesData,
        attendanceStats: attendanceData,
        performance: (!isSuperAdmin && performanceResponse?.data) ? performanceResponse.data : null,
        salesStats: overallSalesResponse?.data || overallSalesResponse || null,
        topPerformers: (topPerformersResponse?.data || topPerformersResponse)?.top_performers || [],
        locationSalesStats: locationSalesStatsData,
        upcomingEvents: eventsData.slice(0, 10),
        recentActivities: activities.slice(0, 8),
      };
    },
    {}
  )

  // Update local state when query data changes
  useEffect(() => {
    if (dashboardData) {
      setMembers(dashboardData.members)
      setClasses(dashboardData.classes)
      setPayments(dashboardData.payments)
      setNotifications(dashboardData.notifications)
      setEnquiries(dashboardData.enquiries)
      setAttendanceStats(dashboardData.attendanceStats)
      setPerformance(dashboardData.performance)
      setSalesStats(dashboardData.salesStats)
      setTopPerformers(dashboardData.topPerformers)
      setLocationSalesStats(dashboardData.locationSalesStats)
      setUpcomingEvents(dashboardData.upcomingEvents)
      setRecentActivities(dashboardData.recentActivities)
    }
  }, [dashboardData])

  // Set loading state
  useEffect(() => {
    setIsLoading(dashboardLoading)
  }, [dashboardLoading])

  // Handle errors
  useEffect(() => {
    if (dashboardError) {
      const error: any = dashboardError
      console.error('Error fetching data:', error);
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view this data.');
      } else if (error?.response?.status === 404) {
        toast.error('Resource not found. Please check your permissions.');
      } else {
        toast.error(error?.response?.data?.message || 'Failed to fetch data');
      }
    }
  }, [dashboardError])

  // Auth check
  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'front_desk']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
  }, [status, session, router])


  // Handle notification click - mark as read
  const handleNotificationClick = async (notificationId: string) => {
    try {
      await notificationsApi.markAsRead(notificationId)
      // Update notification in state
      setNotifications(prev => prev.map(n => n.id === notificationId ? { ...n, read: true } : n))
      // Refresh recent activities
      queryClient.invalidateQueries({ queryKey: ['front-desk-dashboard'] })
    } catch (error: any) {
      console.error('Failed to mark notification as read:', error)
      toast.error('Failed to mark notification as read')
    }
  }

  // Handle mark all notifications as read
  const handleMarkAllAsRead = async () => {
    try {
      await notificationsApi.markAllAsRead()
      // Update all notifications in state to read
      setNotifications(prev => prev.map(n => ({ ...n, read: true })))
      // Refresh recent activities
      queryClient.invalidateQueries({ queryKey: ['front-desk-dashboard'] })
      toast.success('All notifications marked as read')
    } catch (error: any) {
      console.error('Failed to mark all notifications as read:', error)
      toast.error('Failed to mark all notifications as read')
    }
  }

  // Handle clear all notifications
  const handleClearAllNotifications = async () => {
    if (!confirm('Are you sure you want to clear all notifications? This action cannot be undone.')) {
      return
    }
    try {
      await notificationsApi.clearAll()
      setNotifications([])
      // Refresh recent activities
      queryClient.invalidateQueries({ queryKey: ['front-desk-dashboard'] })
      toast.success('All notifications cleared')
    } catch (error: any) {
      console.error('Failed to clear all notifications:', error)
      toast.error('Failed to clear all notifications')
    }
  }

  // Filter members based on search term
  const filteredMembers = members.filter(member => 
    member.name.toLowerCase().includes(searchTerm.toLowerCase()) ||
    member.email.toLowerCase().includes(searchTerm.toLowerCase()) ||
    member.id.toLowerCase().includes(searchTerm.toLowerCase())
  )

  // Filter classes based on time range
  const filteredClasses = classes.filter(gymClass => {
    const classDate = parseISO(gymClass.time)
    const now = new Date()
    
    switch (timeRange) {
      case 'today':
        return isToday(classDate)
      case 'week':
        return isThisWeek(classDate, { weekStartsOn: 1 })
      case 'month':
        return isThisMonth(classDate)
      default:
        return true
    }
  })

  // Handle quick action
  // Format date
  const formatDate = (dateString: string, includeTime = true) => {
    if (!dateString) return '--/--/----'
    const date = new Date(dateString)
    return includeTime 
      ? format(date, 'MMM d, yyyy h:mm a')
      : format(date, 'MMM d, yyyy')
  }

  // Calculate statistics - matching the image layout
  const today = new Date()
  const currentMonth = today.getMonth()
  const currentYear = today.getFullYear()
  const monthStart = new Date(currentYear, currentMonth, 1).toISOString().split('T')[0]
  const todayStr = today.toISOString().split('T')[0]
  
  // Total Active Members (all members)
  const totalActiveMembers = members.length
  
  // Total New Members In Month (members created this month)
  const newMembersThisMonth = members.filter((m: any) => {
    const createdDate = m.created_at || m.createdAt
    return createdDate && createdDate.startsWith(monthStart.substring(0, 7))
  }).length
  
  // Total Open Enquiries (enquiries that are not closed/converted)
  const openEnquiries = enquiries.filter((e: any) => {
    const status = e.status || ''
    return status !== 'converted' && status !== 'closed' && status !== 'completed'
  }).length
  
  // Total Renew Members In Month (members renewed this month - checking membership_expiry updates)
  const renewMembersThisMonth = members.filter((m: any) => {
    const updatedDate = m.updated_at || m.updatedAt
    const expiryDate = m.membership_expiry || m.membershipExpiry
    // If membership was updated this month and expiry is in the future, consider it a renewal
    return updatedDate && updatedDate.startsWith(monthStart.substring(0, 7)) && 
           expiryDate && new Date(expiryDate) > today
  }).length
  
  const stats = [
    { 
      name: "Total Active Members", 
      value: totalActiveMembers,
      icon: Users,
      bgColor: 'bg-purple-500'
    },
    { 
      name: "Total New Members In Month", 
      value: newMembersThisMonth,
      icon: UserPlus,
      bgColor: 'bg-brand-light-blue'
    },
    { 
      name: "Total Open Enquiries", 
      value: openEnquiries,
      icon: ClipboardList,
      bgColor: 'bg-purple-500'
    },
    { 
      name: "Total Renew Members In Month", 
      value: renewMembersThisMonth,
      icon: UserPlus,
      bgColor: 'bg-brand-light-blue'
    },
  ]

  // Recent activities are now dynamically generated from fetched data

  if (status === "loading") {
    return <div className="p-6">Loading...</div>
  }
  
  const allowedRoles = ['admin', 'super_admin', 'superadmin', 'front_desk']
  if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
    return null
  }

  const userLocationName = (session?.user as any)?.location_name

  return (
    <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header with Premium Glass Effect */}
      <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
            <div className="h-8 w-8 sm:h-10 sm:w-10 rounded-lg sm:rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-lg flex-shrink-0">
              <ClipboardList className="h-4 w-4 sm:h-5 sm:w-5 text-white" />
            </div>
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">
              Front Desk Dashboard
            </h1>
          </div>
          <p className="text-sm sm:text-base text-gray-600 font-semibold break-words">
            Welcome back, {session?.user?.name?.split(' ')[0] || 'User'}!
            {!isSuperAdmin && userLocationName && (
              <span className="ml-2 text-xs sm:text-sm text-[#87CEEB] font-bold">
                • {userLocationName}
              </span>
            )}
            {isSuperAdmin && (
              <span className="ml-2 text-xs sm:text-sm text-gray-500 font-medium">
                Here's your organization overview.
              </span>
            )}
            {!isSuperAdmin && !userLocationName && (
              <span className="ml-2 text-xs sm:text-sm text-gray-500 font-medium">
                Here's what's happening at your location today.
              </span>
            )}
          </p>
        </div>
        
        {/* Search Bar with Glass Effect */}
        <div className="relative w-full lg:w-80">
          <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none z-10">
            <Search className="h-5 w-5 text-gray-600" />
          </div>
          <input
            type="text"
            id="member-search-front-desk"
            name="member-search-front-desk"
            placeholder="Search members..."
            className="glass-input block w-full pl-12 pr-4 py-3 h-12 rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60 placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20 font-medium transition-all"
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
          />
        </div>
        
        {/* Action Buttons */}
        <div className="flex gap-3">
          <button
            onClick={() => router.push('/admin/enquiries/new?return=/admin/front-desk')}
            className="btn-glass-primary inline-flex items-center gap-2 px-4 py-3 h-12 rounded-xl text-sm font-bold transition-all"
          >
            <ClipboardList className="h-5 w-5" />
            Create Enquiry
          </button>
          <button
            onClick={() => router.push('/admin/members/new')}
            className="btn-glass-primary inline-flex items-center gap-2 px-4 py-3 h-12 rounded-xl text-sm font-bold transition-all"
          >
            <UserPlus className="h-5 w-5" />
            Register New Member
          </button>
        </div>
      </div>

      {/* Performance & Sales Targets Section - Show at TOP for all users */}
      <div className="mb-6">
        <h2 className="text-2xl font-black text-gray-900 mb-6">Sales Targets & Performance</h2>
          
          {/* Overall Stats Cards */}
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4 mb-4 sm:mb-6">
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
            <div className="mb-6 glass-card-premium p-6 rounded-2xl border-2 border-white/60">
              <p className="text-sm font-bold text-gray-600">
                Overall Conversion Rate: <span className="text-gray-900 font-black text-lg">{salesStats.conversion_rate}%</span>
              </p>
            </div>
          )}
          
          {/* Top Performers and Location Stats Grid */}
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-4 sm:gap-6">
            {/* Top Performers */}
            {topPerformers.length > 0 ? (
              <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
                <h3 className="text-xl font-black text-gray-900 mb-4 flex items-center gap-3">
                  <div className="h-10 w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
                    <BarChart2 className="h-5 w-5 text-[#87CEEB]" />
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
            ) : (
              <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
                <h3 className="text-xl font-black text-gray-900 mb-4 flex items-center gap-3">
                  <div className="h-10 w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
                    <BarChart2 className="h-5 w-5 text-[#87CEEB]" />
                  </div>
                  Top Performers
                </h3>
                <p className="text-gray-500 text-sm">No performance data available</p>
              </div>
            )}
            
            {/* Location Sales Stats */}
            {locationSalesStats.length > 0 ? (
              <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
                <h3 className="text-xl font-black text-gray-900 mb-4 flex items-center gap-3">
                  <div className="h-10 w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
                    <Users className="h-5 w-5 text-[#87CEEB]" />
                  </div>
                  Location Sales Stats
                </h3>
                <div className="space-y-3">
                  {locationSalesStats.map((location: any) => (
                    <div key={location.location_id} className="glass-card-subtle p-4 rounded-xl border-2 border-white/50 hover:border-[#87CEEB]/50 transition-all">
                      <div className="flex items-center justify-between mb-2">
                        <p className="font-black text-gray-900">{location.location_name}</p>
                        <p className="font-black text-[#87CEEB]">₹{location.revenue.toLocaleString()}</p>
                      </div>
                      <div className="grid grid-cols-1 sm:grid-cols-3 gap-2 text-xs">
                        <div>
                          <p className="text-gray-500">Enquiries</p>
                          <p className="font-bold text-gray-900">{location.enquiries_created}</p>
                        </div>
                        <div>
                          <p className="text-gray-500">Members</p>
                          <p className="font-bold text-gray-900">{location.members_registered}</p>
                        </div>
                        <div>
                          <p className="text-gray-500">Conversion</p>
                          <p className="font-bold text-gray-900">{location.conversion_rate}%</p>
                        </div>
                      </div>
                    </div>
                  ))}
                </div>
              </div>
            ) : (
              <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
                <h3 className="text-xl font-black text-gray-900 mb-4 flex items-center gap-3">
                  <div className="h-10 w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
                    <Users className="h-5 w-5 text-[#87CEEB]" />
                  </div>
                  Location Sales Stats
                </h3>
                <p className="text-gray-500 text-sm">No location data available</p>
              </div>
            )}
          </div>
        </div>

      {/* Stats Cards - Total Active Members, New Members, Open Enquiries, Renew Members */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4 mb-4 sm:mb-6">
        {stats.map((stat) => {
          const colorMap: Record<string, { iconColor: string; orb: string }> = {
            'bg-brand-light-blue': { iconColor: '#87CEEB', orb: 'gradient-orb-blue' },
            'bg-green-500': { iconColor: '#10B981', orb: 'gradient-orb-green' },
            'bg-purple-500': { iconColor: '#8B5CF6', orb: 'gradient-orb-purple' },
            'bg-yellow-500': { iconColor: '#F59E0B', orb: 'gradient-orb-yellow' }
          }
          const colors = colorMap[stat.bgColor] || colorMap['bg-brand-light-blue']
          const IconComponent = stat.icon
                
                return (
            <div key={stat.name} className="stat-card-premium group">
              <div className={`absolute top-0 right-0 w-32 h-32 ${colors.orb} opacity-50`}></div>
              <div className="relative z-10">
                <div className="flex items-center justify-between mb-4">
                  <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">{stat.name}</p>
                  <div className="stat-icon" style={{ background: `linear-gradient(135deg, ${colors.iconColor}30 0%, ${colors.iconColor}20 100%)`, border: `1px solid ${colors.iconColor}30` }}>
                    <IconComponent className="h-6 w-6" style={{ color: colors.iconColor }} />
                  </div>
                </div>
                <div className="stat-number">{stat.value}</div>
              </div>
            </div>
          )
        })}
      </div>

      {/* Main Content Grid - Left Column (Attendance + Enquiries), Right Column (Birthdays + Anniversaries) */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Left Column */}
        <div className="lg:col-span-2 space-y-6">
          {/* Members Attendance Count */}
          <div className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden">
            <div className="px-6 py-5 border-b border-white/20 flex items-center gap-3">
              <CheckCircle2 className="h-5 w-5 text-[#87CEEB]" />
              <h3 className="text-xl font-black text-gray-900">Members Attendance Count</h3>
            </div>
            <div className="px-6 py-6">
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
                <div className="glass-card-subtle p-4 rounded-xl border-2 border-white/50">
                  <label className="text-sm font-bold text-gray-600 mb-2 block">Today's Present Count</label>
                  <input
                    type="text"
                    readOnly
                    value={attendanceStats.today_present || 0}
                    className="glass-input w-full px-4 py-3 rounded-xl border-2 border-white/60 text-lg font-black text-gray-900 bg-white/30"
                  />
                </div>
                <div className="glass-card-subtle p-4 rounded-xl border-2 border-white/50">
                  <label className="text-sm font-bold text-gray-600 mb-2 block">Yesterday's Present Count</label>
                  <input
                    type="text"
                    readOnly
                    value={attendanceStats.yesterday_present || 0}
                    className="glass-input w-full px-4 py-3 rounded-xl border-2 border-white/60 text-lg font-black text-gray-900 bg-white/30"
                  />
                </div>
                <div className="glass-card-subtle p-4 rounded-xl border-2 border-white/50">
                  <label className="text-sm font-bold text-gray-600 mb-2 block">Today's Absent Count</label>
                  <input
                    type="text"
                    readOnly
                    value={attendanceStats.today_absent || 0}
                    className="glass-input w-full px-4 py-3 rounded-xl border-2 border-white/60 text-lg font-black text-gray-900 bg-white/30"
                  />
                </div>
                <div className="glass-card-subtle p-4 rounded-xl border-2 border-white/50">
                  <label className="text-sm font-bold text-gray-600 mb-2 block">Yesterday's Absent Count</label>
                  <input
                    type="text"
                    readOnly
                    value={attendanceStats.yesterday_absent || 0}
                    className="glass-input w-full px-4 py-3 rounded-xl border-2 border-white/60 text-lg font-black text-gray-900 bg-white/30"
                  />
                </div>
              </div>
            </div>
          </div>

          {/* Enquiry Actions */}
          <div className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden">
            <div className="px-6 py-5 border-b border-white/20 flex items-center gap-3">
              <Phone className="h-5 w-5 text-[#87CEEB]" />
              <h3 className="text-xl font-black text-gray-900">Enquiry Actions</h3>
            </div>
            <div className="px-6 py-6">
              <div className="overflow-hidden rounded-xl border-2 border-white/60">
                <table className="min-w-full divide-y divide-white/20">
                  <thead className="bg-white/30 backdrop-blur-sm">
                    <tr>
                      <th scope="col" className="px-6 py-4 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">
                        #
                      </th>
                      <th scope="col" className="px-6 py-4 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">
                        Name
                      </th>
                      <th scope="col" className="px-6 py-4 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">
                        Phone Number
                      </th>
                      <th scope="col" className="relative px-6 py-4">
                        <span className="sr-only">Action</span>
                      </th>
                    </tr>
                  </thead>
                  <tbody className="bg-white/20 divide-y divide-white/20">
                    {enquiries.slice(0, 10).map((enquiry: any, index: number) => (
                      <tr key={enquiry.id || index} className="hover:bg-white/30 transition-colors">
                        <td className="px-6 py-4 whitespace-nowrap text-sm font-bold text-gray-900">
                          {index + 1}
                        </td>
                        <td className="px-6 py-4 whitespace-nowrap">
                          <div className="text-sm font-bold text-gray-900">
                            {enquiry.name || `${enquiry.first_name || ''} ${enquiry.last_name || ''}`.trim() || 'N/A'}
                          </div>
                        </td>
                        <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">
                          {enquiry.phone || enquiry.phone_number || 'N/A'}
                        </td>
                        <td className="px-6 py-4 whitespace-nowrap text-right text-sm font-medium">
                          <button
                            onClick={() => router.push(`/admin/enquiries/${enquiry.id || enquiry._id}`)}
                            className="inline-flex items-center justify-center w-8 h-8 rounded-lg bg-gradient-to-br from-[#87CEEB] to-[#5BA8D3] text-white hover:scale-110 transition-transform shadow-md"
                            title="View/Edit Enquiry"
                          >
                            <ArrowRight className="h-4 w-4" />
                          </button>
                        </td>
                      </tr>
                    ))}
                    {enquiries.length === 0 && (
                      <tr>
                        <td colSpan={4} className="px-6 py-8 text-center text-sm text-gray-600 font-medium">
                          No enquiries found
                        </td>
                      </tr>
                    )}
                  </tbody>
                </table>
                      </div>
            </div>
          </div>
        </div>

        {/* Right Column - Birthdays & Anniversaries */}
        <div className="space-y-6">
          {/* Birth Days */}
          {upcomingEvents.filter((e: any) => e.event_type === 'birthday').length > 0 && (
            <div className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden">
              <div className="px-6 py-5 border-b border-white/20 flex items-center justify-between">
                <div className="flex items-center gap-3">
                  <Gift className="h-5 w-5 text-[#EC4899]" />
                  <h3 className="text-xl font-black text-gray-900">
                    Birth Days ({upcomingEvents.filter((e: any) => e.event_type === 'birthday').length})
                        </h3>
                </div>
              </div>
              <div className="px-6 py-4">
                <div className="grid grid-cols-2 gap-3 mb-4">
                  <div>
                    <label className="text-xs font-bold text-gray-600 mb-1 block">From Date</label>
                    <input
                      type="text"
                      readOnly
                      value={format(new Date(), 'dd-MM-yyyy')}
                      className="glass-input w-full px-3 py-2 rounded-xl border-2 border-white/60 text-sm font-semibold text-gray-900 bg-white/30"
                    />
                  </div>
                  <div>
                    <label className="text-xs font-bold text-gray-600 mb-1 block">To Date</label>
                    <input
                      type="text"
                      readOnly
                      value={format(new Date(), 'dd-MM-yyyy')}
                      className="glass-input w-full px-3 py-2 rounded-xl border-2 border-white/60 text-sm font-semibold text-gray-900 bg-white/30"
                    />
                  </div>
                </div>
                <div className="space-y-3">
                  {upcomingEvents
                    .filter((e: any) => e.event_type === 'birthday')
                    .slice(0, 4)
                    .map((event: any, index: number) => {
                      const eventDate = new Date(event.date_of_birth || event.dob || event.birthday)
                      return (
                        <div key={index} className="glass-card-subtle p-3 rounded-xl border-2 border-white/50">
                          <p className="text-sm font-bold text-gray-900">
                            {event.first_name || event.firstName} {event.last_name || event.lastName}
                          </p>
                          <p className="text-xs text-gray-600 font-semibold mt-1">
                            {format(eventDate, 'dd-MM-yyyy')}
                          </p>
                          <p className="text-xs text-gray-600 font-semibold">
                            {event.phone || event.phone_number || 'N/A'}
                        </p>
                      </div>
                      )
                    })}
                    </div>
                {upcomingEvents.filter((e: any) => e.event_type === 'birthday').length > 4 && (
                  <button
                    onClick={() => router.push('/front-desk/birthday-wishes')}
                    className="mt-4 w-full btn-glass-primary text-sm font-bold py-2"
                  >
                    Show More
                  </button>
                )}
              </div>
            </div>
          )}

          {/* Anniversaries */}
          {upcomingEvents.filter((e: any) => e.event_type === 'anniversary').length > 0 && (
            <div className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden">
              <div className="px-6 py-5 border-b border-white/20 flex items-center justify-between">
                <div className="flex items-center gap-3">
                  <Calendar className="h-5 w-5 text-[#3B82F6]" />
                  <h3 className="text-xl font-black text-gray-900">
                    Anniversaries ({upcomingEvents.filter((e: any) => e.event_type === 'anniversary').length})
                  </h3>
                </div>
              </div>
              <div className="px-6 py-4">
                <div className="grid grid-cols-2 gap-3 mb-4">
                  <div>
                    <label className="text-xs font-bold text-gray-600 mb-1 block">From Date</label>
                    <input
                      type="text"
                      readOnly
                      value={format(new Date(), 'dd-MM-yyyy')}
                      className="glass-input w-full px-3 py-2 rounded-xl border-2 border-white/60 text-sm font-semibold text-gray-900 bg-white/30"
                    />
                  </div>
                  <div>
                    <label className="text-xs font-bold text-gray-600 mb-1 block">To Date</label>
                    <input
                      type="text"
                      readOnly
                      value={format(new Date(), 'dd-MM-yyyy')}
                      className="glass-input w-full px-3 py-2 rounded-xl border-2 border-white/60 text-sm font-semibold text-gray-900 bg-white/30"
                    />
                  </div>
                </div>
                <div className="space-y-3">
                  {upcomingEvents
                    .filter((e: any) => e.event_type === 'anniversary')
                    .slice(0, 4)
                    .map((event: any, index: number) => {
                      const eventDate = new Date(event.join_date || event.anniversary_date || event.anniversary)
                      return (
                        <div key={index} className="glass-card-subtle p-3 rounded-xl border-2 border-white/50">
                          <p className="text-sm font-bold text-gray-900">
                            {event.first_name || event.firstName} {event.last_name || event.lastName}
                          </p>
                          <p className="text-xs text-gray-600 font-semibold mt-1">
                            {format(eventDate, 'dd-MM-yyyy')}
                          </p>
                          <p className="text-xs text-gray-600 font-semibold">
                            {event.phone || event.phone_number || 'N/A'}
                          </p>
                  </div>
                )
              })}
            </div>
                {upcomingEvents.filter((e: any) => e.event_type === 'anniversary').length > 4 && (
                <button
                  onClick={() => router.push('/front-desk/birthday-wishes')}
                    className="mt-4 w-full btn-glass-primary text-sm font-bold py-2"
                >
                    Show More
                </button>
            )}
          </div>
        </div>
      )}
        </div>
      </div>



      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Left Column */}
        <div className="lg:col-span-2 space-y-6">
          {/* Upcoming Classes */}
          <div className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden">
            <div className="px-6 py-5 border-b border-white/20 flex justify-between items-center">
              <h3 className="text-xl font-black text-gray-900">Upcoming Classes</h3>
              <div className="flex gap-2">
                <select
                  value={timeRange}
                  onChange={(e) => setTimeRange(e.target.value as TimeRange)}
                  className="glass-input block w-full pl-3 pr-10 py-2.5 h-11 text-sm rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60 focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20 font-semibold transition-all"
                >
                  <option value="today">Today</option>
                  <option value="week">This Week</option>
                  <option value="month">This Month</option>
                  <option value="all">All Upcoming</option>
                </select>
                <button
                  onClick={() => router.push('/admin/classes')}
                  className="btn-glass-primary inline-flex items-center px-4 py-2.5 h-11 rounded-xl text-sm font-bold transition-all"
                >
                  View All
                </button>
              </div>
            </div>
            <div className="px-6 py-6">
              <div className="overflow-hidden rounded-xl border-2 border-white/60">
                <table className="min-w-full divide-y divide-white/20">
                  <thead className="bg-white/30 backdrop-blur-sm">
                    <tr>
                      <th scope="col" className="px-6 py-4 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">
                        Class
                      </th>
                      <th scope="col" className="px-6 py-4 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">
                        Instructor
                      </th>
                      <th scope="col" className="px-6 py-4 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">
                        Time
                      </th>
                      <th scope="col" className="px-6 py-4 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">
                        Availability
                      </th>
                    </tr>
                  </thead>
                  <tbody className="bg-white/20 divide-y divide-white/20">
                    {filteredClasses.length > 0 ? (
                      filteredClasses.map((gymClass) => (
                        <tr key={gymClass.id} className="hover:bg-white/30 cursor-pointer transition-colors" onClick={() => router.push(`/admin/classes/${gymClass.id}`)}>
                          <td className="px-6 py-4 whitespace-nowrap">
                            <div className="text-sm font-bold text-gray-900">{gymClass.name}</div>
                            <div className="text-sm text-gray-600">{gymClass.duration} min</div>
                          </td>
                          <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">
                            {gymClass.instructor}
                          </td>
                          <td className="px-6 py-4 whitespace-nowrap">
                            <div className="text-sm font-bold text-gray-900">{formatDate(gymClass.time)}</div>
                            <div className="text-sm text-gray-600">
                              {gymClass.status === 'completed' ? 'Completed' : 'Upcoming'}
                            </div>
                          </td>
                          <td className="px-6 py-4 whitespace-nowrap">
                            <div className="w-full bg-gray-200 rounded-full h-2.5">
                              <div 
                                className={`h-2.5 rounded-full ${
                                  (gymClass.booked / gymClass.capacity) > 0.9 ? 'bg-red-500' : 
                                  (gymClass.booked / gymClass.capacity) > 0.7 ? 'bg-yellow-500' : 'bg-green-500'
                                }`}
                                style={{ width: `${(gymClass.booked / gymClass.capacity) * 100}%` }}
                              ></div>
                            </div>
                            <div className="text-sm text-gray-600 mt-1 font-medium">
                              {gymClass.booked} / {gymClass.capacity} spots filled
                            </div>
                          </td>
                        </tr>
                      ))
                    ) : (
                      <tr>
                        <td colSpan={4} className="px-6 py-8 text-center text-sm text-gray-600 font-medium">
                          No classes found for the selected time period.
                        </td>
                      </tr>
                    )}
                  </tbody>
                </table>
              </div>
            </div>
          </div>
        </div>

        {/* Right Column */}
        <div className="space-y-6 relative">
          {/* Recent Activities & Notifications */}
          <div className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden">
            <div className="px-6 py-5 border-b border-white/20 flex justify-between items-center">
              <h3 className="text-xl font-black text-gray-900">Recent Activities & Notifications</h3>
              <div className="flex items-center gap-3">
                {notifications.length > 0 && (
                  <button
                    type="button"
                    onClick={handleClearAllNotifications}
                    className="text-sm font-bold text-red-500 hover:text-red-600 transition-colors"
                  >
                    Clear all
                  </button>
                )}
                {notifications.filter((n: any) => !n.read).length > 0 && (
                  <button
                    type="button"
                    onClick={handleMarkAllAsRead}
                    className="text-sm font-bold text-gray-900 hover:text-[#87CEEB] transition-colors"
                  >
                    Mark all as read
                  </button>
                )}
              </div>
            </div>
            <div className="px-6 py-6">
              <div className="flow-root">
                <ul className="-mb-8">
                  {recentActivities.length > 0 ? (
                    recentActivities.map((activity, activityIdx) => (
                      <li key={activity.id}>
                        <div className="relative pb-8">
                          {activityIdx !== recentActivities.length - 1 ? (
                            <span className="absolute top-4 left-4 -ml-px h-full w-0.5 bg-white/30" aria-hidden="true" />
                          ) : null}
                          <div 
                            className={`relative flex space-x-3 ${activity.type === 'notification' && !activity.read ? 'cursor-pointer hover:opacity-80 transition-opacity' : ''}`}
                            onClick={() => {
                              if (activity.type === 'notification' && activity.notificationId && !activity.read) {
                                handleNotificationClick(activity.notificationId)
                              }
                            }}
                          >
                            <div>
                              <span className={`h-8 w-8 rounded-full flex items-center justify-center ring-4 ring-white/50 shadow-md ${
                                activity.status === 'success' ? 'bg-green-500' :
                                activity.status === 'pending' ? 'bg-yellow-500' :
                                activity.status === 'info' ? 'bg-gray-400' : 'bg-[#87CEEB]'
                              }`}>
                                {activity.type === 'notification' ? (
                                  <Bell className="h-4 w-4 text-white" />
                                ) : activity.type === 'payment' ? (
                                  <CreditCard className="h-4 w-4 text-white" />
                                ) : activity.type === 'class' ? (
                                  <Dumbbell className="h-4 w-4 text-white" />
                                ) : (
                                  <Bell className="h-4 w-4 text-white" />
                                )}
                              </span>
                            </div>
                            <div className="flex min-w-0 flex-1 justify-between space-x-4 pt-1.5">
                              <div>
                                <p className={`text-sm font-semibold ${activity.read ? 'text-gray-600' : 'text-gray-900'}`}>
                                  {activity.type === 'notification' ? activity.member :
                                   activity.type === 'payment' ? `Payment received from ${activity.member}` :
                                   activity.type === 'class' ? `${activity.member} completed` :
                                   activity.member}
                                </p>
                                <p className="text-sm text-gray-600">{activity.time}</p>
                              </div>
                              <div className="whitespace-nowrap text-right text-sm text-gray-500">
                                {activity.status === 'success' ? (
                                  <CheckCircle2 className="h-5 w-5 text-green-500" />
                                ) : activity.status === 'pending' ? (
                                  <Clock3 className="h-5 w-5 text-yellow-500" />
                                ) : activity.read ? (
                                  <MessageSquare className="h-5 w-5 text-gray-400" />
                                ) : (
                                  <Bell className="h-5 w-5 text-[#87CEEB]" />
                                )}
                              </div>
                            </div>
                          </div>
                        </div>
                      </li>
                    ))
                  ) : (
                    <div className="text-center py-8">
                      <Bell className="h-12 w-12 text-gray-400 mx-auto mb-3" />
                      <p className="text-sm text-gray-600 font-medium">No recent activities</p>
                    </div>
                  )}
                </ul>
              </div>
              {recentActivities.length > 0 && (
                <div className="mt-6">
                  <button
                    className="btn-glass-primary w-full flex justify-center items-center px-4 py-2.5 rounded-xl text-sm font-bold transition-all"
                  >
                    View all
                  </button>
                </div>
              )}
            </div>
          </div>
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
