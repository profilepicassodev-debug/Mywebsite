"use client"

import { useState, useEffect } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi, classesApi, paymentsApi, notificationsApi, frontDeskApi, backOfficeApi } from "@/lib/services/api.service"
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
  Gift
} from "lucide-react"
import { format, isToday, isThisWeek, isThisMonth, parseISO, isAfter, isBefore, subDays, differenceInDays } from 'date-fns'


type TimeRange = 'today' | 'week' | 'month' | 'all'

export default function FrontDeskDashboard() {
  const router = useRouter()
  // User info from session (already defined above)
  const [isLoading, setIsLoading] = useState(true)
  const [searchTerm, setSearchTerm] = useState("")
  const [activeTab, setActiveTab] = useState('check-in')
  const [timeRange, setTimeRange] = useState<TimeRange>('today')
  const [members, setMembers] = useState<any[]>([])
  const [classes, setClasses] = useState<any[]>([])
  const [payments, setPayments] = useState<any[]>([])
  const [notifications, setNotifications] = useState<any[]>([])
  const [recentActivities, setRecentActivities] = useState<any[]>([])
  const [showCheckInModal, setShowCheckInModal] = useState(false)
  const [showCheckOutModal, setShowCheckOutModal] = useState(false)
  const [selectedMember, setSelectedMember] = useState<any>(null)
  const [enquiries, setEnquiries] = useState<any[]>([])
  const [performance, setPerformance] = useState<any>(null)
  const [salesStats, setSalesStats] = useState<any>(null)
  const [topPerformers, setTopPerformers] = useState<any[]>([])
  const [locationSalesStats, setLocationSalesStats] = useState<any[]>([])
  const [upcomingEvents, setUpcomingEvents] = useState<any[]>([])
  const [attendanceStats, setAttendanceStats] = useState<any>({})
  const [quickActions] = useState([
    { id: 1, name: 'New Member', icon: Users, action: 'new-member' },
    { id: 2, name: 'New Enquiry', icon: ClipboardList, action: 'new-enquiry' },
    { id: 3, name: 'Check In Member', icon: CheckCircle2, action: 'check-in' },
    { id: 4, name: 'Process Payment', icon: CreditCard, action: 'payment' },
  ])

  const { data: session, status } = useSession()

  // Load data from API
  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'front_desk']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    
    fetchData()
  }, [session, status, router, timeRange])

  const fetchData = async () => {
    setIsLoading(true)
    try {
      const dateFrom = timeRange === 'today' ? new Date().toISOString().split('T')[0] : 
                      timeRange === 'week' ? new Date(Date.now() - 7 * 24 * 60 * 60 * 1000).toISOString().split('T')[0] :
                      timeRange === 'month' ? new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString().split('T')[0] : undefined

      const isSuperAdmin = session?.user?.role === 'super_admin' || session?.user?.role === 'superadmin'
      const userLocationId = session?.user?.location_id
      
      // For location admins, pass location_id to filter data
      const locationParams: { location_id?: string } = isSuperAdmin ? {} : (userLocationId ? { location_id: userLocationId } : {})
      
      const [membersResponse, classesResponse, paymentsResponse, notificationsResponse, enquiriesResponse, attendanceStatsResponse, performanceResponse, eventsResponse, overallSalesResponse, topPerformersResponse, locationStatsResponse] = await Promise.all([
        membersApi.getAll(locationParams).catch(() => ({ data: [] })),
        classesApi.getAll({ date: new Date().toISOString().split('T')[0], ...locationParams }).catch(() => ({ data: [] })),
        paymentsApi.getAll({ dateFrom, ...locationParams }).catch(() => ({ data: [] })),
        notificationsApi.getAll({ read: false }).catch(() => ({ data: [] })),
        frontDeskApi.getEnquiries(locationParams).catch(() => ({ data: [] })),
        frontDeskApi.getAttendanceStats().catch(() => ({ data: {} })),
        isSuperAdmin ? Promise.resolve(null) : frontDeskApi.getPerformanceDashboard().catch(() => null),
        backOfficeApi.getBirthdaysAnniversaries(7).catch(() => ({ data: [] })),
        isSuperAdmin ? frontDeskApi.getOverallSalesStats({
          period_type: "monthly",
          month: new Date().getMonth() + 1,
          year: new Date().getFullYear(),
          ...locationParams
        }).catch(() => null) : Promise.resolve(null),
        isSuperAdmin ? frontDeskApi.getTopPerformers({
          period_type: "monthly",
          month: new Date().getMonth() + 1,
          year: new Date().getFullYear(),
          limit: 10,
          sort_by: "revenue",
          ...locationParams
        }).catch(() => null) : Promise.resolve(null),
        isSuperAdmin ? frontDeskApi.getLocationSalesStats({
          period_type: "monthly",
          month: new Date().getMonth() + 1,
          year: new Date().getFullYear(),
          ...locationParams
        }).catch(() => null) : Promise.resolve(null),
      ])

      // Transform members
      const membersData = Array.isArray(membersResponse.data) ? membersResponse.data : (Array.isArray(membersResponse) ? membersResponse : [])
      setMembers(membersData.map((m: any) => ({
        id: m.id || m._id,
        name: `${m.first_name || m.firstName} ${m.last_name || m.lastName}`,
        email: m.email,
        membership: m.membership_type || m.membershipType || m.membership_plan?.name,
        checkInTime: m.check_in_time || m.checkInTime,
        checkOutTime: m.check_out_time || m.checkOutTime,
        membershipExpiry: m.membership_expiry || m.membershipExpiry,
        status: m.check_in_time ? (m.check_out_time ? "checked-out" : "checked-in") : "not-checked-in",
        photo: m.photo || m.profile_image,
      })))

      // Transform classes - handle backend response format
      const classesData = Array.isArray(classesResponse?.data) ? classesResponse.data : (Array.isArray(classesResponse) ? classesResponse : [])
      setClasses(classesData.map((c: any) => {
        // Backend uses session_date + start_time, combine them for time field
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
      }))

      // Transform payments
      const paymentsData = Array.isArray(paymentsResponse.data) ? paymentsResponse.data : (Array.isArray(paymentsResponse) ? paymentsResponse : [])
      setPayments(paymentsData.map((p: any) => ({
        id: p.id || p._id,
        member: p.member_name || `${p.member?.first_name || ''} ${p.member?.last_name || ''}`.trim(),
        amount: p.amount,
        date: p.payment_date || p.date,
        status: p.status,
        type: p.payment_type || p.type,
      })))

      // Transform notifications
      const notificationsData = Array.isArray(notificationsResponse.data) ? notificationsResponse.data : notificationsResponse
      setNotifications(notificationsData.map((n: any) => ({
        id: n.id || n._id,
        message: n.message || n.title,
        type: n.type || 'info',
        time: n.created_at || n.time,
        read: n.read || false,
      })))

      // Transform enquiries
      const enquiriesData = Array.isArray(enquiriesResponse?.data) ? enquiriesResponse.data : (Array.isArray(enquiriesResponse) ? enquiriesResponse : [])
      setEnquiries(enquiriesData)

      // Set attendance stats
      const attendanceData = attendanceStatsResponse?.data || attendanceStatsResponse || {}
      setAttendanceStats(attendanceData)

      // Set performance data (only for non-superadmin users)
      if (!isSuperAdmin && performanceResponse?.data) {
        setPerformance(performanceResponse.data)
      }
      
      // Set overall sales stats (only for superadmin)
      if (isSuperAdmin) {
        if (overallSalesResponse?.data || overallSalesResponse) {
          setSalesStats(overallSalesResponse?.data || overallSalesResponse)
        }
        if (topPerformersResponse?.data || topPerformersResponse) {
          setTopPerformers((topPerformersResponse?.data || topPerformersResponse)?.top_performers || [])
        }
        if (locationStatsResponse?.data || locationStatsResponse) {
          setLocationSalesStats((locationStatsResponse?.data || locationStatsResponse)?.location_stats || [])
        }
      }

      // Process upcoming events (birthdays & anniversaries)
      const eventsData = Array.isArray(eventsResponse?.data) ? eventsResponse.data : (Array.isArray(eventsResponse) ? eventsResponse : [])
      setUpcomingEvents(eventsData.slice(0, 10))

      // Build recent activities from fetched data
      const activities: any[] = []
      
      // Add recent check-ins (from members with checkInTime)
      members
        .filter(m => m.checkInTime && isToday(parseISO(m.checkInTime)))
        .slice(0, 3)
        .forEach(member => {
          activities.push({
            id: `checkin-${member.id}`,
            type: 'check-in',
            member: member.name,
            time: formatDate(member.checkInTime),
            status: 'success'
          })
        })
      
      // Add recent payments
      payments.slice(0, 2).forEach(payment => {
        activities.push({
          id: `payment-${payment.id}`,
          type: 'payment',
          member: payment.member,
          time: formatDate(payment.date),
          status: payment.status === 'completed' ? 'success' : 'pending'
        })
      })
      
      // Add upcoming classes
      classes
        .filter(c => isAfter(parseISO(c.time), new Date()))
        .slice(0, 2)
        .forEach(gymClass => {
          activities.push({
            id: `class-${gymClass.id}`,
            type: 'class',
            member: gymClass.name,
            time: formatDate(gymClass.time),
            status: 'success'
          })
        })
      
      // Sort by time (most recent first) and limit to 5
      setRecentActivities(activities.slice(0, 5))
    } catch (error: any) {
      console.error('Error fetching data:', error)
      // Handle 403 errors gracefully
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view this data.');
      } else if (error?.response?.status === 404) {
        toast.error('Resource not found. Please check your permissions.');
      } else {
      toast.error(error?.response?.data?.message || 'Failed to fetch data')
      }
      // Set empty arrays on error to prevent UI crashes
      setMembers([])
      setClasses([])
      setPayments([])
      setNotifications([])
      setRecentActivities([])
    } finally {
      setIsLoading(false)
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

  // Handle member check-in
  const handleCheckIn = (memberId: string) => {
    setMembers(members.map(member => 
      member.id === memberId 
        ? { 
            ...member, 
            checkInTime: new Date().toISOString(),
            status: 'checked-in'
          } 
        : member
    ))
    toast.success("Member checked in successfully")
    setShowCheckInModal(false)
  }

  // Handle member check-out
  const handleCheckOut = (memberId: string) => {
    setMembers(members.map(member => 
      member.id === memberId 
        ? { 
            ...member, 
            checkOutTime: new Date().toISOString(),
            status: 'checked-out'
          } 
        : member
    ))
    toast.success("Member checked out successfully")
    setShowCheckOutModal(false)
  }

  // Handle quick action
  const handleQuickAction = (action: string) => {
    switch (action) {
      case 'check-in':
        setShowCheckInModal(true)
        break
      case 'payment':
        router.push('/admin/payments')
        break
      case 'new-member':
        router.push('/admin/members/new?return=/admin/front-desk')
        break
      case 'new-enquiry':
        router.push('/admin/enquiries/new?return=/admin/front-desk')
        break
      case 'book-class':
        router.push('/admin/classes')
        break
      default:
        break
    }
  }

  // Format date
  const formatDate = (dateString: string, includeTime = true) => {
    if (!dateString) return '--/--/----'
    const date = new Date(dateString)
    return includeTime 
      ? format(date, 'MMM d, yyyy h:mm a')
      : format(date, 'MMM d, yyyy')
  }

  // Calculate statistics - icons are component references
  const today = new Date().toISOString().split('T')[0]
  const todayEnquiries = enquiries.filter((e: any) => (e.created_at || e.createdAt)?.startsWith(today)).length
  const pendingFollowups = enquiries.filter((e: any) => e.status === "followup" || e.status === "follow_up").length
  const todayRegistrations = members.filter((m: any) => (m.created_at || m.createdAt)?.startsWith(today)).length
  
  const stats = [
    { 
      name: "Today's Enquiries", 
      value: todayEnquiries,
      icon: Phone,
      change: '+12%',
      changeType: 'increase',
      bgColor: 'bg-brand-light-blue'
    },
    { 
      name: 'Pending Follow-ups', 
      value: pendingFollowups,
      icon: Calendar,
      change: '+5%',
      changeType: 'increase',
      bgColor: 'bg-yellow-500'
    },
    { 
      name: "Today's Registrations", 
      value: todayRegistrations,
      icon: UserPlus,
      change: '0%',
      changeType: 'neutral',
      bgColor: 'bg-green-500'
    },
    { 
      name: "Today's Attendance (eSSL)", 
      value: attendanceStats.today_checkins || 0,
      icon: CheckCircle2,
      change: '-2%',
      changeType: 'decrease',
      bgColor: 'bg-purple-500'
    },
    { 
      name: 'Total Check-ins Today', 
      value: members.filter(m => m.checkInTime && isToday(parseISO(m.checkInTime))).length,
      icon: Users,
      change: '+12%',
      changeType: 'increase',
      bgColor: 'bg-brand-light-blue'
    },
    { 
      name: 'Active Members', 
      value: members.length,
      icon: User,
      change: '+5%',
      changeType: 'increase',
      bgColor: 'bg-green-500'
    },
    { 
      name: 'Upcoming Classes', 
      value: classes.filter(c => isAfter(parseISO(c.time), new Date())).length,
      icon: Dumbbell,
      change: '0%',
      changeType: 'neutral',
      bgColor: 'bg-purple-500'
    },
    { 
      name: 'Pending Payments', 
      value: payments.filter(p => p.status === 'pending').length,
      icon: CreditCard,
      change: '-2%',
      changeType: 'decrease',
      bgColor: 'bg-yellow-500'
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

  const isSuperAdmin = session?.user?.role === 'super_admin' || session?.user?.role === 'superadmin'
  const userLocationName = (session?.user as any)?.location_name

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header with Premium Glass Effect */}
      <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-4 mb-8">
        <div>
          <div className="flex items-center gap-3 mb-2">
            <div className="h-10 w-10 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-lg">
              <ClipboardList className="h-5 w-5 text-white" />
            </div>
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">
              Front Desk Dashboard
            </h1>
          </div>
          <p className="text-base text-gray-600 font-semibold">
            Welcome back, {session?.user?.name?.split(' ')[0] || 'User'}!
            {!isSuperAdmin && userLocationName && (
              <span className="ml-2 text-sm text-[#87CEEB] font-bold">
                • {userLocationName}
              </span>
            )}
            {isSuperAdmin && (
              <span className="ml-2 text-sm text-gray-500 font-medium">
                Here's your organization overview.
              </span>
            )}
            {!isSuperAdmin && !userLocationName && (
              <span className="ml-2 text-sm text-gray-500 font-medium">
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
            placeholder="Search members..."
            className="glass-input block w-full pl-12 pr-4 py-3 h-12 rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60 placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20 font-medium transition-all"
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
          />
        </div>
      </div>

      {/* Quick Stats */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
        {stats.map((stat, index) => {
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
                <div className="stat-number mb-1">{stat.value}</div>
                <div className={`text-xs font-semibold ${
                  stat.changeType === 'increase' ? 'text-green-600' : 
                  stat.changeType === 'decrease' ? 'text-red-600' : 'text-gray-500'
                }`}>
                  {stat.change}
                </div>
              </div>
            </div>
          )
        })}
      </div>

      {/* Performance & Sales Targets Section */}
      {(session?.user?.role === 'super_admin' || session?.user?.role === 'superadmin') ? (
        /* Overall Sales Performance for Super Admin */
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
            <div className="mb-6 glass-card-premium p-6 rounded-2xl border-2 border-white/60">
              <p className="text-sm font-bold text-gray-600">
                Overall Conversion Rate: <span className="text-gray-900 font-black text-lg">{salesStats.conversion_rate}%</span>
              </p>
            </div>
          )}
          
          {/* Top Performers and Location Stats Grid */}
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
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
                      <div className="grid grid-cols-3 gap-2 text-xs">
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
      ) : (
        /* Personal Performance for Front Desk Users */
        performance && (
          <div className="mb-6">
            <h2 className="text-2xl font-black text-gray-900 mb-4">My Performance This Month</h2>
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4 mb-4">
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
              <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
                <p className="text-sm font-bold text-gray-600">
                  Conversion Rate: <span className="text-gray-900 font-black text-lg">{performance.stats.conversion_rate || 0}%</span>
                </p>
              </div>
            )}
          </div>
        )
      )}

      {/* Upcoming Birthdays & Anniversaries */}
      {upcomingEvents.length > 0 && (
        <div className="mb-6">
          <h2 className="text-2xl font-black text-gray-900 mb-4">Upcoming Birthdays & Anniversaries</h2>
          <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
              {upcomingEvents.map((event: any, index: number) => {
                const eventDate = event.event_type === 'birthday' 
                  ? new Date(event.date_of_birth || event.dob || event.birthday)
                  : new Date(event.join_date || event.anniversary_date || event.anniversary)
                eventDate.setFullYear(new Date().getFullYear())
                const daysUntil = event.days_until !== undefined ? event.days_until : differenceInDays(eventDate, new Date())
                const isTodayEvent = daysUntil === 0 || isToday(eventDate)
                
                return (
                  <div key={index} className={`glass-card-subtle p-4 rounded-xl border-2 border-white/50 hover:border-[#87CEEB]/50 hover:bg-white/30 transition-all ${isTodayEvent ? 'border-yellow-400/50' : ''}`}>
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

      {/* Quick Actions */}
      <div className="glass-card-premium p-6 rounded-2xl mb-6 border-2 border-white/60 relative overflow-hidden">
        {/* Gradient orb background */}
        <div className="absolute top-0 right-0 w-40 h-40 gradient-orb-blue opacity-30"></div>
        
        <div className="relative z-10">
          <h2 className="text-xl font-black text-gray-900 mb-6">Quick Actions</h2>
          
          {/* Primary Actions - New Member & New Enquiry */}
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mb-6">
            {/* New Member Card */}
            <button
              onClick={() => handleQuickAction('new-member')}
              className="group relative flex items-center gap-4 p-6 rounded-2xl border-2 border-white/60 hover:border-blue-400/60 transition-all hover:scale-[1.02] hover:shadow-xl overflow-hidden"
              style={{
                background: 'linear-gradient(135deg, rgba(59, 130, 246, 0.15) 0%, rgba(37, 99, 235, 0.1) 100%)',
                backdropFilter: 'blur(10px)'
              }}
            >
              {/* Shimmer effect */}
              <div className="absolute inset-0 bg-gradient-to-r from-transparent via-white/20 to-transparent -translate-x-full group-hover:translate-x-full transition-transform duration-1000"></div>
              
              {/* Icon */}
              <div className="relative z-10 flex-shrink-0 h-16 w-16 rounded-xl flex items-center justify-center"
                style={{
                  background: 'linear-gradient(135deg, rgba(59, 130, 246, 0.3) 0%, rgba(37, 99, 235, 0.2) 100%)',
                  border: '2px solid rgba(59, 130, 246, 0.4)'
                }}
              >
                <Users className="h-8 w-8 text-blue-600" />
              </div>
              
              {/* Content */}
              <div className="relative z-10 flex-1 min-w-0">
                <h3 className="font-black text-lg text-gray-900 mb-1 group-hover:text-blue-600 transition-colors">New Member</h3>
                <p className="text-sm text-gray-600 font-semibold">Register a new gym member</p>
              </div>
              
              {/* Arrow Button */}
              <div className="relative z-10 flex-shrink-0">
                <div className="h-10 w-10 rounded-lg flex items-center justify-center transition-all group-hover:scale-110 group-hover:rotate-[-5deg]"
                  style={{
                    background: 'linear-gradient(135deg, #10B981 0%, #059669 100%)',
                    boxShadow: '0 4px 12px rgba(16, 185, 129, 0.3)'
                  }}
                >
                  <span className="text-white font-black text-lg">→</span>
                </div>
              </div>
            </button>
            
            {/* New Enquiry Card */}
            <button
              onClick={() => handleQuickAction('new-enquiry')}
              className="group relative flex items-center gap-4 p-6 rounded-2xl border-2 border-white/60 hover:border-red-400/60 transition-all hover:scale-[1.02] hover:shadow-xl overflow-hidden"
              style={{
                background: 'linear-gradient(135deg, rgba(239, 68, 68, 0.15) 0%, rgba(220, 38, 38, 0.1) 100%)',
                backdropFilter: 'blur(10px)'
              }}
            >
              {/* Shimmer effect */}
              <div className="absolute inset-0 bg-gradient-to-r from-transparent via-white/20 to-transparent -translate-x-full group-hover:translate-x-full transition-transform duration-1000"></div>
              
              {/* Icon */}
              <div className="relative z-10 flex-shrink-0 h-16 w-16 rounded-xl flex items-center justify-center"
                style={{
                  background: 'linear-gradient(135deg, rgba(239, 68, 68, 0.3) 0%, rgba(220, 38, 38, 0.2) 100%)',
                  border: '2px solid rgba(239, 68, 68, 0.4)'
                }}
              >
                <ClipboardList className="h-8 w-8 text-red-600" />
              </div>
              
              {/* Content */}
              <div className="relative z-10 flex-1 min-w-0">
                <h3 className="font-black text-lg text-gray-900 mb-1 group-hover:text-red-600 transition-colors">New Enquiry</h3>
                <p className="text-sm text-gray-600 font-semibold">Record a new gym enquiry</p>
              </div>
              
              {/* Arrow Button */}
              <div className="relative z-10 flex-shrink-0">
                <div className="h-10 w-10 rounded-lg flex items-center justify-center transition-all group-hover:scale-110 group-hover:rotate-[-5deg]"
                  style={{
                    background: 'linear-gradient(135deg, #3B82F6 0%, #2563EB 100%)',
                    boxShadow: '0 4px 12px rgba(59, 130, 246, 0.3)'
                  }}
                >
                  <span className="text-white font-black text-lg">→</span>
                </div>
              </div>
            </button>
          </div>
          
          {/* Other Quick Actions */}
          <div className="grid grid-cols-2 md:grid-cols-2 gap-4">
            {quickActions.filter(a => a.id !== 1 && a.id !== 2).map((action) => {
              const IconComponent = action.icon
              const colorMap: Record<string, { bg: string; iconColor: string; border: string }> = {
                'Check In Member': { bg: 'rgba(139, 92, 246, 0.15)', iconColor: '#8B5CF6', border: 'rgba(139, 92, 246, 0.4)' },
                'Process Payment': { bg: 'rgba(16, 185, 129, 0.15)', iconColor: '#10B981', border: 'rgba(16, 185, 129, 0.4)' }
              }
              const colors = colorMap[action.name] || { bg: 'rgba(135, 206, 235, 0.15)', iconColor: '#87CEEB', border: 'rgba(135, 206, 235, 0.4)' }
              
              return (
                <button
                  key={action.id}
                  onClick={() => handleQuickAction(action.action)}
                  className="group relative flex items-center gap-3 p-4 rounded-xl border-2 border-white/60 hover:border-[#87CEEB]/60 transition-all hover:scale-105 hover:shadow-lg overflow-hidden"
                  style={{
                    background: `linear-gradient(135deg, ${colors.bg} 0%, rgba(255, 255, 255, 0.2) 100%)`,
                    backdropFilter: 'blur(10px)'
                  }}
                >
                  {/* Shimmer effect */}
                  <div className="absolute inset-0 bg-gradient-to-r from-transparent via-white/20 to-transparent -translate-x-full group-hover:translate-x-full transition-transform duration-1000"></div>
                  
                  {/* Icon */}
                  <div className="relative z-10 h-12 w-12 rounded-xl flex items-center justify-center transition-transform group-hover:scale-110 group-hover:rotate-6"
                    style={{
                      background: `linear-gradient(135deg, ${colors.iconColor}30 0%, ${colors.iconColor}20 100%)`,
                      border: `2px solid ${colors.border}`
                    }}
                  >
                    <IconComponent className="h-6 w-6" style={{ color: colors.iconColor }} />
                  </div>
                  
                  {/* Label */}
                  <span className="relative z-10 font-bold text-sm text-gray-900 group-hover:text-[#87CEEB] transition-colors flex-1 text-left">
                    {action.name}
                  </span>
                </button>
              )
            })}
          </div>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Left Column */}
        <div className="lg:col-span-2 space-y-6">
          {/* Member Check-in/out */}
          <div className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden">
            <div className="px-6 py-5 border-b border-white/20">
              <h3 className="text-xl font-black text-gray-900">Member Check-in/out</h3>
            </div>
            <div className="px-6 py-6">
              <div className="flex gap-3 mb-6">
                <button
                  onClick={() => setActiveTab('check-in')}
                  className={`px-4 py-2.5 text-sm font-bold rounded-xl transition-all ${
                    activeTab === 'check-in'
                      ? 'bg-gradient-to-br from-[#87CEEB] to-[#5BA8D3] text-white shadow-lg'
                      : 'bg-white/50 text-gray-700 hover:bg-white/70 border-2 border-white/60'
                  }`}
                >
                  Check-in
                </button>
                <button
                  onClick={() => setActiveTab('check-out')}
                  className={`px-4 py-2.5 text-sm font-bold rounded-xl transition-all ${
                    activeTab === 'check-out'
                      ? 'bg-gradient-to-br from-[#87CEEB] to-[#5BA8D3] text-white shadow-lg'
                      : 'bg-white/50 text-gray-700 hover:bg-white/70 border-2 border-white/60'
                  }`}
                >
                  Check-out
                </button>
              </div>
              
              {activeTab === 'check-in' ? (
                <div>
                  <div className="mb-4">
                    <input
                      type="text"
                      placeholder="Search members to check in..."
                      className="glass-input block w-full h-11 rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60 py-2.5 px-4 focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20 text-sm font-medium transition-all"
                      value={searchTerm}
                      onChange={(e) => setSearchTerm(e.target.value)}
                    />
                  </div>
                  
                  <div className="overflow-hidden rounded-xl border-2 border-white/60">
                    <table className="min-w-full divide-y divide-white/20">
                      <thead className="bg-white/30 backdrop-blur-sm">
                        <tr>
                          <th scope="col" className="px-6 py-4 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">
                            Member
                          </th>
                          <th scope="col" className="px-6 py-4 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">
                            Membership
                          </th>
                          <th scope="col" className="px-6 py-4 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">
                            Status
                          </th>
                          <th scope="col" className="relative px-6 py-4">
                            <span className="sr-only">Actions</span>
                          </th>
                        </tr>
                      </thead>
                      <tbody className="bg-white/20 divide-y divide-white/20">
                        {filteredMembers.map((member) => (
                          <tr key={member.id}>
                            <td className="px-6 py-4 whitespace-nowrap">
                              <div className="flex items-center">
                                <div className="flex-shrink-0 h-10 w-10 rounded-full bg-gradient-to-br from-[#87CEEB] to-[#5BA8D3] flex items-center justify-center shadow-md">
                                  <User className="h-5 w-5 text-white" />
                                </div>
                                <div className="ml-4">
                                  <div className="text-sm font-bold text-gray-900">{member.name}</div>
                                  <div className="text-sm text-gray-600">{member.email}</div>
                                </div>
                              </div>
                            </td>
                            <td className="px-6 py-4 whitespace-nowrap">
                              <div className="text-sm font-semibold text-gray-900">{member.membership}</div>
                              <div className="text-sm text-gray-600">Expires: {formatDate(member.membershipExpiry, false)}</div>
                            </td>
                            <td className="px-6 py-4 whitespace-nowrap">
                              {member.status === 'checked-in' ? (
                                <span className="px-3 py-1 inline-flex text-xs leading-5 font-bold rounded-full bg-green-100 text-green-800 border border-green-200">
                                  Checked In
                                </span>
                              ) : (
                                <span className="px-3 py-1 inline-flex text-xs leading-5 font-bold rounded-full bg-gray-100 text-gray-800 border border-gray-200">
                                  Not Checked In
                                </span>
                              )}
                            </td>
                            <td className="px-6 py-4 whitespace-nowrap text-right text-sm font-medium">
                              {member.status !== 'checked-in' ? (
                                <button
                                  onClick={() => {
                                    setSelectedMember(member)
                                    setShowCheckInModal(true)
                                  }}
                                  className="px-4 py-2 bg-gradient-to-br from-[#87CEEB] to-[#5BA8D3] text-white font-bold rounded-xl hover:scale-105 transition-transform shadow-md"
                                >
                                  Check In
                                </button>
                              ) : (
                                <span className="text-gray-500 font-medium">Already checked in</span>
                              )}
                            </td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
                </div>
              ) : (
                <div>
                  <div className="mb-4">
                    <input
                      type="text"
                      placeholder="Search members to check out..."
                      className="glass-input block w-full h-11 rounded-xl border-2 border-white/60 focus:border-[#87CEEB]/60 py-2.5 px-4 focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20 text-sm font-medium transition-all"
                      value={searchTerm}
                      onChange={(e) => setSearchTerm(e.target.value)}
                    />
                  </div>
                  
                  <div className="overflow-hidden rounded-xl border-2 border-white/60">
                    <table className="min-w-full divide-y divide-white/20">
                      <thead className="bg-white/30 backdrop-blur-sm">
                        <tr>
                          <th scope="col" className="px-6 py-4 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">
                            Member
                          </th>
                          <th scope="col" className="px-6 py-4 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">
                            Check-in Time
                          </th>
                          <th scope="col" className="px-6 py-4 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">
                            Duration
                          </th>
                          <th scope="col" className="relative px-6 py-4">
                            <span className="sr-only">Actions</span>
                          </th>
                        </tr>
                      </thead>
                      <tbody className="bg-white/20 divide-y divide-white/20">
                        {members
                          .filter(member => member.status === 'checked-in')
                          .map((member) => (
                            <tr key={member.id}>
                              <td className="px-6 py-4 whitespace-nowrap">
                                <div className="flex items-center">
                                  <div className="flex-shrink-0 h-10 w-10 rounded-full bg-gradient-to-br from-[#87CEEB] to-[#5BA8D3] flex items-center justify-center shadow-md">
                                    <User className="h-5 w-5 text-white" />
                                  </div>
                                  <div className="ml-4">
                                    <div className="text-sm font-bold text-gray-900">{member.name}</div>
                                    <div className="text-sm text-gray-600">{member.email}</div>
                                  </div>
                                </div>
                              </td>
                              <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">
                                {formatDate(member.checkInTime || '')}
                              </td>
                              <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">
                                {member.checkInTime 
                                  ? `${Math.floor((new Date().getTime() - new Date(member.checkInTime).getTime()) / (1000 * 60))} min` 
                                  : '--'}
                              </td>
                              <td className="px-6 py-4 whitespace-nowrap text-right text-sm font-medium">
                                <button
                                  onClick={() => {
                                    setSelectedMember(member)
                                    setShowCheckOutModal(true)
                                  }}
                                  className="px-4 py-2 bg-gradient-to-br from-green-500 to-green-600 text-white font-bold rounded-xl hover:scale-105 transition-transform shadow-md"
                                >
                                  Check Out
                                </button>
                              </td>
                            </tr>
                          ))}
                      </tbody>
                    </table>
                  </div>
                </div>
              )}
            </div>
          </div>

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
          {/* Recent Activities */}
          <div className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden">
            <div className="px-6 py-5 border-b border-white/20">
              <h3 className="text-xl font-black text-gray-900">Recent Activities</h3>
            </div>
            <div className="px-6 py-6">
              <div className="flow-root">
                <ul className="-mb-8">
                  {recentActivities.map((activity, activityIdx) => (
                    <li key={activity.id}>
                      <div className="relative pb-8">
                        {activityIdx !== recentActivities.length - 1 ? (
                          <span className="absolute top-4 left-4 -ml-px h-full w-0.5 bg-white/30" aria-hidden="true" />
                        ) : null}
                        <div className="relative flex space-x-3">
                          <div>
                            <span className={`h-8 w-8 rounded-full flex items-center justify-center ring-4 ring-white/50 shadow-md ${
                              activity.status === 'success' ? 'bg-green-500' :
                              activity.status === 'pending' ? 'bg-yellow-500' : 'bg-[#87CEEB]'
                            }`}>
                              {activity.type === 'check-in' || activity.type === 'check-out' ? (
                                <User className="h-4 w-4 text-white" />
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
                              <p className="text-sm font-semibold text-gray-900">
                                {activity.type === 'check-in' ? `${activity.member} checked in` :
                                 activity.type === 'check-out' ? `${activity.member} checked out` :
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
                              ) : (
                                <AlertTriangle className="h-5 w-5 text-[#87CEEB]" />
                              )}
                            </div>
                          </div>
                        </div>
                      </div>
                    </li>
                  ))}
                </ul>
              </div>
              <div className="mt-6">
                <button
                  className="btn-glass-primary w-full flex justify-center items-center px-4 py-2.5 rounded-xl text-sm font-bold transition-all"
                >
                  View all
                </button>
              </div>
            </div>
          </div>

          {/* Notifications */}
          <div className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden">
            <div className="px-6 py-5 border-b border-white/20 flex justify-between items-center">
              <h3 className="text-xl font-black text-gray-900">Notifications</h3>
              <button
                type="button"
                className="text-sm font-bold text-gray-900 hover:text-[#87CEEB] transition-colors"
              >
                Mark all as read
              </button>
            </div>
            <div className="px-6 py-6">
              <div className="space-y-3 relative">
                {notifications.length > 0 ? (
                  notifications.map((notification) => (
                    <div 
                      key={notification.id} 
                      className={`p-4 rounded-xl border-2 transition-all ${
                        notification.read 
                          ? 'bg-white/30 border-white/40' 
                          : 'bg-[#87CEEB]/20 border-[#87CEEB]/40'
                      }`}
                    >
                      <div className="flex">
                        <div className="flex-shrink-0">
                          {notification.type === 'info' ? (
                            <MessageSquare className="h-5 w-5 text-[#87CEEB]" />
                          ) : notification.type === 'warning' ? (
                            <AlertTriangle className="h-5 w-5 text-yellow-500" />
                          ) : (
                            <Bell className="h-5 w-5 text-green-500" />
                          )}
                        </div>
                        <div className="ml-3 flex-1">
                          <p className="text-sm font-bold text-gray-900">
                            {notification.message}
                          </p>
                          <p className="mt-1 text-xs text-gray-600 font-medium">
                            {formatDate(notification.time)}
                          </p>
                        </div>
                        {!notification.read && (
                          <div className="ml-4 flex-shrink-0">
                            <span className="inline-block h-2.5 w-2.5 rounded-full bg-[#87CEEB] shadow-sm"></span>
                          </div>
                        )}
                      </div>
                    </div>
                  ))
                ) : (
                  <div className="text-center py-8">
                    <Bell className="h-12 w-12 text-gray-400 mx-auto mb-3" />
                    <p className="text-sm text-gray-600 font-medium">No notifications</p>
                  </div>
                )}
              </div>
              {notifications.length > 0 && (
                <div className="mt-4">
                  <button
                    className="w-full text-center block text-sm font-bold text-gray-900 hover:text-[#87CEEB] transition-colors"
                  >
                    View all notifications
                  </button>
                </div>
              )}
            </div>
          </div>
        </div>
      </div>

      {/* Check-in Modal */}
      {showCheckInModal && selectedMember && (
        <div className="fixed z-50 inset-0 overflow-y-auto">
          <div className="flex items-center justify-center min-h-screen pt-4 px-4 pb-20 text-center sm:block sm:p-0">
            <div className="fixed inset-0 transition-opacity" aria-hidden="true" onClick={() => setShowCheckInModal(false)}>
              <div className="absolute inset-0 bg-gray-900/60 backdrop-blur-sm"></div>
            </div>
            <span className="hidden sm:inline-block sm:align-middle sm:h-screen" aria-hidden="true">&#8203;</span>
            <div className="inline-block align-bottom glass-card-premium rounded-2xl text-left overflow-hidden shadow-2xl transform transition-all sm:my-8 sm:align-middle sm:max-w-lg sm:w-full border-2 border-white/60">
              <div className="px-6 pt-6 pb-4 sm:p-6 sm:pb-4">
                <div className="sm:flex sm:items-start">
                  <div className="mx-auto flex-shrink-0 flex items-center justify-center h-12 w-12 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5BA8D3] shadow-lg sm:mx-0 sm:h-10 sm:w-10">
                    <User className="h-6 w-6 text-white" />
                  </div>
                  <div className="mt-3 text-center sm:mt-0 sm:ml-4 sm:text-left">
                    <h3 className="text-xl leading-6 font-black text-gray-900">
                      Check In Member
                    </h3>
                    <div className="mt-2">
                      <p className="text-sm text-gray-600 font-medium">
                        Are you sure you want to check in <span className="font-bold text-gray-900">{selectedMember.name}</span>?
                      </p>
                      <div className="mt-4 glass-card-subtle p-4 rounded-xl border-2 border-[#87CEEB]/40">
                        <div className="flex">
                          <div className="flex-shrink-0">
                            <div className="h-10 w-10 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5BA8D3] flex items-center justify-center shadow-md">
                              <User className="h-5 w-5 text-white" />
                            </div>
                          </div>
                          <div className="ml-3">
                            <h4 className="text-sm font-bold text-gray-900">{selectedMember.name}</h4>
                            <div className="mt-1 text-sm text-gray-700 font-medium">
                              <p>Membership: {selectedMember.membership}</p>
                              <p>Expires: {formatDate(selectedMember.membershipExpiry, false)}</p>
                            </div>
                          </div>
                        </div>
                      </div>
                    </div>
                  </div>
                </div>
              </div>
              <div className="px-6 py-4 bg-white/10 backdrop-blur-sm border-t border-white/20 sm:flex sm:flex-row-reverse">
                <button
                  type="button"
                  className="w-full inline-flex justify-center rounded-xl border-2 border-transparent shadow-lg px-4 py-2.5 bg-gradient-to-br from-[#87CEEB] to-[#5BA8D3] text-base font-bold text-white hover:scale-105 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-[#87CEEB] transition-transform sm:ml-3 sm:w-auto sm:text-sm"
                  onClick={() => handleCheckIn(selectedMember.id)}
                >
                  Check In
                </button>
                <button
                  type="button"
                  className="mt-3 w-full inline-flex justify-center rounded-xl border-2 border-gray-800 shadow-sm px-4 py-2.5 bg-white/50 backdrop-blur-sm text-base font-bold text-gray-900 hover:bg-white/70 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-gray-800 transition-all sm:mt-0 sm:ml-3 sm:w-auto sm:text-sm"
                  onClick={() => setShowCheckInModal(false)}
                >
                  Cancel
                </button>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Check-out Modal */}
      {showCheckOutModal && selectedMember && (
        <div className="fixed z-50 inset-0 overflow-y-auto">
          <div className="flex items-center justify-center min-h-screen pt-4 px-4 pb-20 text-center sm:block sm:p-0">
            <div className="fixed inset-0 transition-opacity" aria-hidden="true" onClick={() => setShowCheckOutModal(false)}>
              <div className="absolute inset-0 bg-gray-900/60 backdrop-blur-sm"></div>
            </div>
            <span className="hidden sm:inline-block sm:align-middle sm:h-screen" aria-hidden="true">&#8203;</span>
            <div className="inline-block align-bottom glass-card-premium rounded-2xl text-left overflow-hidden shadow-2xl transform transition-all sm:my-8 sm:align-middle sm:max-w-lg sm:w-full border-2 border-white/60">
              <div className="px-6 pt-6 pb-4 sm:p-6 sm:pb-4">
                <div className="sm:flex sm:items-start">
                  <div className="mx-auto flex-shrink-0 flex items-center justify-center h-12 w-12 rounded-xl bg-gradient-to-br from-green-500 to-green-600 shadow-lg sm:mx-0 sm:h-10 sm:w-10">
                    <Check className="h-6 w-6 text-white" />
                  </div>
                  <div className="mt-3 text-center sm:mt-0 sm:ml-4 sm:text-left">
                    <h3 className="text-xl leading-6 font-black text-gray-900">
                      Check Out Member
                    </h3>
                    <div className="mt-2">
                      <p className="text-sm text-gray-600 font-medium">
                        Are you sure you want to check out <span className="font-bold text-gray-900">{selectedMember.name}</span>?
                      </p>
                      <div className="mt-4 glass-card-subtle p-4 rounded-xl border-2 border-green-400/40">
                        <div className="flex">
                          <div className="flex-shrink-0">
                            <div className="h-10 w-10 rounded-xl bg-gradient-to-br from-green-500 to-green-600 flex items-center justify-center shadow-md">
                              <User className="h-5 w-5 text-white" />
                            </div>
                          </div>
                          <div className="ml-3">
                            <h4 className="text-sm font-bold text-gray-900">{selectedMember.name}</h4>
                            <div className="mt-1 text-sm text-gray-700 font-medium">
                              <p>Checked in: {selectedMember.checkInTime ? formatDate(selectedMember.checkInTime) : '--'}</p>
                              <p>Duration: {selectedMember.checkInTime 
                                ? `${Math.floor((new Date().getTime() - new Date(selectedMember.checkInTime).getTime()) / (1000 * 60))} minutes` 
                                : '--'}</p>
                            </div>
                          </div>
                        </div>
                      </div>
                    </div>
                  </div>
                </div>
              </div>
              <div className="px-6 py-4 bg-white/10 backdrop-blur-sm border-t border-white/20 sm:flex sm:flex-row-reverse">
                <button
                  type="button"
                  className="w-full inline-flex justify-center rounded-xl border-2 border-transparent shadow-lg px-4 py-2.5 bg-gradient-to-br from-green-500 to-green-600 text-base font-bold text-white hover:scale-105 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-green-500 transition-transform sm:ml-3 sm:w-auto sm:text-sm"
                  onClick={() => handleCheckOut(selectedMember.id)}
                >
                  Check Out
                </button>
                <button
                  type="button"
                  className="mt-3 w-full inline-flex justify-center rounded-xl border-2 border-gray-800 shadow-sm px-4 py-2.5 bg-white/50 backdrop-blur-sm text-base font-bold text-gray-900 hover:bg-white/70 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-gray-800 transition-all sm:mt-0 sm:ml-3 sm:w-auto sm:text-sm"
                  onClick={() => setShowCheckOutModal(false)}
                >
                  Cancel
                </button>
              </div>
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
