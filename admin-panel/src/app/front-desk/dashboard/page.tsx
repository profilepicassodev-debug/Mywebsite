"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { frontDeskApi, attendanceApi, membersApi, backOfficeApi, classesApi, paymentsApi, notificationsApi } from "@/lib/services/api.service"
import { Users, Phone, Calendar, CheckCircle, UserPlus, ClipboardList, ArrowRight, Target, TrendingUp, DollarSign, Gift, Dumbbell, Bell, MessageSquare, AlertTriangle, Clock3, User, Search, Check, X } from "lucide-react"
import { format, differenceInDays, isToday, parseISO, isAfter, formatDistanceToNow } from "date-fns"
import { DashboardLoader } from "@/components/dashboard-loader"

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
  const [performanceResponse, setPerformanceResponse] = useState<any>(null)
  const [upcomingEvents, setUpcomingEvents] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [classes, setClasses] = useState<any[]>([])
  const [notifications, setNotifications] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [searchTerm, setSearchTerm] = useState("")
  const [activeTab, setActiveTab] = useState('check-in')
  const [showCheckInModal, setShowCheckInModal] = useState(false)
  const [showCheckOutModal, setShowCheckOutModal] = useState(false)
  const [selectedMember, setSelectedMember] = useState<any>(null)
  const [recentActivity, setRecentActivity] = useState<Array<{ text: string; time: string }>>([])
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
      // Get user's location_id for filtering (front desk users are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [enquiriesResponse, attendanceStatsResponse, performanceResponseData, membersResponse, eventsResponse, classesResponse, notificationsResponse] = await Promise.all([
        frontDeskApi.getEnquiries(locationParams).catch(() => ({ data: [] })),
        frontDeskApi.getAttendanceStats().catch(() => ({ data: {} })),
        frontDeskApi.getPerformanceDashboard().catch(() => null), // Optional, may not be available
        membersApi.getAll(locationParams).catch(() => ({ data: [] })),
        backOfficeApi.getBirthdaysAnniversaries(7).catch(() => ({ data: [] })), // Get upcoming birthdays/anniversaries
        classesApi.getAll({ date: new Date().toISOString().split('T')[0], ...locationParams }).catch(() => ({ data: [] })),
        notificationsApi.getAll({ read: false }).catch(() => ({ data: [] })),
      ])
      
      // Store performance response for later use
      setPerformanceResponse(performanceResponseData)
      let enquiries = Array.isArray(enquiriesResponse?.data) ? enquiriesResponse.data : (Array.isArray(enquiriesResponse) ? enquiriesResponse : [])
      const attendanceStats = attendanceStatsResponse?.data || attendanceStatsResponse || {}
      let membersData = Array.isArray(membersResponse?.data) ? membersResponse.data : (Array.isArray(membersResponse) ? membersResponse : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        enquiries = enquiries.filter((e: any) => e.location_id === userLocationId)
        membersData = membersData.filter((m: any) => m.location_id === userLocationId)
      }
      
      setMembers(membersData)
      
      const today = new Date().toISOString().split('T')[0]
      const todayEnquiries = enquiries.filter((e: any) => (e.created_at || e.createdAt)?.startsWith(today)).length
      const todayRegistrations = membersData.filter((m: any) => (m.created_at || m.createdAt)?.startsWith(today)).length
      
      setStats({
        todayEnquiries,
        pendingFollowups: enquiries.filter((e: any) => e.status === "followup" || e.status === "follow_up").length,
        todayRegistrations,
        todayAttendance: attendanceStats.today_checkins || 0
      })
      
      // Handle performance response - show stats even if no targets
      console.log("Performance Response Data:", performanceResponseData) // Debug
      console.log("Current User ID:", session?.user?.id) // Debug
      
      if (performanceResponseData?.data) {
        console.log("Setting performance from data:", performanceResponseData.data) // Debug
        setPerformance(performanceResponseData.data)
      } else if (performanceResponseData) {
        // Handle case where response is not wrapped in data
        console.log("Setting performance directly:", performanceResponseData) // Debug
        setPerformance(performanceResponseData)
      } else {
        // If no performance data, still try to fetch stats and targets separately
        // This ensures the section shows even if dashboard endpoint fails
        console.log("No performance dashboard response, fetching separately...") // Debug
        try {
          const [statsResponse, targetsResponse] = await Promise.all([
            frontDeskApi.getMyPerformanceStats({
              period_type: "monthly",
              month: new Date().getMonth() + 1,
              year: new Date().getFullYear()
            }).catch((err) => {
              console.error("Error fetching stats:", err)
              return null
            }),
            frontDeskApi.getMyTargets({
              period_type: "monthly",
              month: new Date().getMonth() + 1,
              year: new Date().getFullYear()
            }).catch((err) => {
              console.error("Error fetching targets:", err)
              return null
            })
          ])
          
          console.log("Stats Response:", statsResponse) // Debug
          console.log("Targets Response:", targetsResponse) // Debug
          
          const stats = statsResponse?.data || statsResponse || {}
          const targets = targetsResponse?.data || targetsResponse || null
          
          console.log("Parsed Stats:", stats) // Debug
          console.log("Parsed Targets:", targets) // Debug
          
          // Always set performance if we have stats, even if targets are null
          // This ensures the performance section shows with actual stats
          if (stats && (Object.keys(stats).length > 0 || stats.enquiries_created !== undefined || stats.members_registered !== undefined)) {
            console.log("Setting performance with stats and targets") // Debug
            setPerformance({
              stats: stats,
              targets: targets
            })
          } else {
            console.log("No stats found, performance section will not show") // Debug
          }
        } catch (err) {
          console.error("Error fetching individual performance:", err)
        }
      }
      
      // Process upcoming events
      const eventsData = Array.isArray(eventsResponse?.data) ? eventsResponse.data : (Array.isArray(eventsResponse) ? eventsResponse : [])
      setUpcomingEvents(eventsData.slice(0, 10)) // Show top 10 upcoming events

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

      // Transform notifications
      const notificationsData = Array.isArray(notificationsResponse?.data) ? notificationsResponse.data : (Array.isArray(notificationsResponse) ? notificationsResponse : [])
      setNotifications(notificationsData.map((n: any) => ({
        id: n.id || n._id,
        message: n.message || n.title,
        type: n.type || 'info',
        time: n.created_at || n.time,
        read: n.read || false,
      })))

      // Fetch recent activity dynamically (async now)
      await fetchRecentActivity(enquiries, membersData, attendanceStatsResponse?.data || {})
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch dashboard stats")
    } finally {
      setLoading(false)
    }
  }

  const fetchRecentActivity = async (
    enquiries: any[],
    members: any[],
    attendanceData: any
  ) => {
    try {
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      // Fetch payments for recent activity (like superadmin)
      const paymentsResponse = await paymentsApi.getAll({
        dateFrom: new Date(Date.now() - 7 * 24 * 60 * 60 * 1000).toISOString().split('T')[0],
        ...locationParams
      }).catch(() => ({ data: [] }))
      
      const payments = Array.isArray(paymentsResponse?.data) ? paymentsResponse.data : (Array.isArray(paymentsResponse) ? paymentsResponse : [])
      let paymentsData = payments
      if (userLocationId) {
        paymentsData = paymentsData.filter((p: any) => p.location_id === userLocationId)
      }
      
      const activities: Array<{ text: string; time: string; timestamp: number }> = []
      
      // Recent members
      const recentMembers = [...members]
        .sort((a: any, b: any) => {
          const dateA = new Date(a.created_at || a.createdAt || 0).getTime()
          const dateB = new Date(b.created_at || b.createdAt || 0).getTime()
          return dateB - dateA
        })
        .slice(0, 3)
      
      recentMembers.forEach((member: any) => {
        const memberName = `${member.first_name || member.firstName || ''} ${member.last_name || member.lastName || ''}`.trim() || 'New Member'
        const timeAgo = formatDistanceToNow(new Date(member.created_at || member.createdAt || Date.now()), { addSuffix: true })
        activities.push({
          text: `New member registered: ${memberName}`,
          time: timeAgo,
          timestamp: new Date(member.created_at || member.createdAt || Date.now()).getTime()
        })
      })
      
      // Recent payments (like superadmin)
      const recentPayments = [...paymentsData]
        .filter((p: any) => p.status === 'completed')
        .sort((a: any, b: any) => {
          const dateA = new Date(a.payment_date || a.created_at || a.createdAt || 0).getTime()
          const dateB = new Date(b.payment_date || b.created_at || b.createdAt || 0).getTime()
          return dateB - dateA
        })
        .slice(0, 2)
      
      recentPayments.forEach((payment: any) => {
        const amount = payment.amount || payment.total_amount || 0
        const timeAgo = formatDistanceToNow(new Date(payment.payment_date || payment.created_at || payment.createdAt || Date.now()), { addSuffix: true })
        activities.push({
          text: `Payment received: ₹${parseFloat(amount.toString()).toLocaleString()}`,
          time: timeAgo,
          timestamp: new Date(payment.payment_date || payment.created_at || payment.createdAt || Date.now()).getTime()
        })
      })
      
      // Recent enquiries
      const recentEnquiries = [...enquiries]
        .sort((a: any, b: any) => {
          const dateA = new Date(a.created_at || a.createdAt || 0).getTime()
          const dateB = new Date(b.created_at || b.createdAt || 0).getTime()
          return dateB - dateA
        })
        .slice(0, 2)
      
      recentEnquiries.forEach((enquiry: any) => {
        const enquiryName = enquiry.name || 'New Enquiry'
        const timeAgo = formatDistanceToNow(new Date(enquiry.created_at || enquiry.createdAt || Date.now()), { addSuffix: true })
        activities.push({
          text: `New enquiry: ${enquiryName}`,
          time: timeAgo,
          timestamp: new Date(enquiry.created_at || enquiry.createdAt || Date.now()).getTime()
        })
      })
      
      // Sort by timestamp and take top 6
      const sortedActivities = activities
        .sort((a, b) => b.timestamp - a.timestamp)
        .slice(0, 6)
        .map(({ text, time }) => ({ text, time }))
      
      setRecentActivity(sortedActivities)
    } catch (error: any) {
      console.error("Error fetching recent activity:", error)
      // Fallback to basic activity if payments fetch fails
      const activities: Array<{ text: string; time: string; timestamp: number }> = []
      
      const recentMembers = [...members]
        .sort((a: any, b: any) => {
          const dateA = new Date(a.created_at || a.createdAt || 0).getTime()
          const dateB = new Date(b.created_at || b.createdAt || 0).getTime()
          return dateB - dateA
        })
        .slice(0, 3)
      
      recentMembers.forEach((member: any) => {
        const memberName = `${member.first_name || member.firstName || ''} ${member.last_name || member.lastName || ''}`.trim() || 'New Member'
        const timeAgo = formatDistanceToNow(new Date(member.created_at || member.createdAt || Date.now()), { addSuffix: true })
        activities.push({
          text: `New member registered: ${memberName}`,
          time: timeAgo,
          timestamp: new Date(member.created_at || member.createdAt || Date.now()).getTime()
        })
      })
      
      const recentEnquiries = [...enquiries]
        .sort((a: any, b: any) => {
          const dateA = new Date(a.created_at || a.createdAt || 0).getTime()
          const dateB = new Date(b.created_at || b.createdAt || 0).getTime()
          return dateB - dateA
        })
        .slice(0, 3)
      
      recentEnquiries.forEach((enquiry: any) => {
        const enquiryName = enquiry.name || 'New Enquiry'
        const timeAgo = formatDistanceToNow(new Date(enquiry.created_at || enquiry.createdAt || Date.now()), { addSuffix: true })
        activities.push({
          text: `New enquiry: ${enquiryName}`,
          time: timeAgo,
          timestamp: new Date(enquiry.created_at || enquiry.createdAt || Date.now()).getTime()
        })
      })
      
      const sortedActivities = activities
        .sort((a, b) => b.timestamp - a.timestamp)
        .slice(0, 6)
        .map(({ text, time }) => ({ text, time }))
      
      setRecentActivity(sortedActivities)
    }
  }

  return (
    <DashboardLoader isLoading={loading}>
      <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <div className="flex items-center gap-3 mb-2">
          <h1 className="text-3xl font-black text-gray-900 tracking-tight">Front Desk Dashboard</h1>
          {(session?.user as any)?.location_name && (
            <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
              {(session?.user as any)?.location_name}
            </span>
          )}
        </div>
        <p className="text-base text-gray-600 font-semibold">Enquiries, registrations, and attendance overview</p>
      </div>

      {/* Primary Action Buttons - New Member & New Enquiry */}
      <div className="grid grid-cols-1 md:grid-cols-2 gap-6 mb-8">
        <button
          onClick={() => router.push("/front-desk/registrations/new")}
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
          onClick={() => router.push("/front-desk/enquiries")}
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

      {/* Performance & Sales Targets Section - Always show if we have any data */}
      {(() => {
        // Show performance section if we have any performance data
        const hasStats = performance?.stats && (
          performance.stats.enquiries_created !== undefined ||
          performance.stats.members_registered !== undefined ||
          performance.stats.total_revenue !== undefined ||
          Object.keys(performance.stats).length > 0
        )
        const hasDirectStats = performance && (
          performance.enquiries_created !== undefined ||
          performance.members_registered !== undefined ||
          performance.total_revenue !== undefined
        )
        return hasStats || hasDirectStats || (performance && Object.keys(performance).length > 0)
      })() && (
        <div className="mb-8">
          <h2 className="text-2xl font-black text-gray-900 mb-4">My Performance This Month</h2>
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
            <PerformanceCard
              title="Enquiries Created"
              current={performance?.stats?.enquiries_created || performance?.enquiries_created || 0}
              target={performance?.targets?.target_enquiries || performance?.target_enquiries || 0}
              icon={Phone}
              color="blue"
            />
            <PerformanceCard
              title="Members Registered"
              current={performance?.stats?.members_registered || performance?.members_registered || 0}
              target={performance?.targets?.target_registrations || performance?.target_registrations || 0}
              icon={UserPlus}
              color="green"
            />
            <PerformanceCard
              title="Conversions"
              current={performance?.stats?.enquiries_converted || performance?.enquiries_converted || 0}
              target={performance?.targets?.target_conversions || performance?.target_conversions || 0}
              icon={Target}
              color="purple"
            />
            <PerformanceCard
              title="Revenue"
              current={performance?.stats?.total_revenue || performance?.total_revenue || 0}
              target={performance?.targets?.target_revenue || performance?.target_revenue || 0}
              icon={DollarSign}
              color="orange"
              isCurrency
            />
          </div>
          {(performance?.stats || performance) && (
            <div className="mt-4 glass-card-premium p-4">
              <p className="text-sm font-bold text-gray-600">
                Conversion Rate: <span className="text-gray-900">{performance?.stats?.conversion_rate || performance?.conversion_rate || 0}%</span>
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

      {/* Upcoming Classes */}
      <div className="mb-8">
        <h2 className="text-2xl font-black text-gray-900 mb-4">Upcoming Classes</h2>
        <div className="glass-card-premium rounded-2xl overflow-hidden">
          <div className="px-6 py-5 border-b border-white/20">
            <h3 className="text-xl font-black text-gray-900">Today's Classes</h3>
          </div>
          <div className="px-6 py-6">
            {classes.length > 0 ? (
              <div className="space-y-4">
                {classes.filter((c: any) => isAfter(parseISO(c.time), new Date())).slice(0, 5).map((gymClass: any) => (
                  <div key={gymClass.id} className="glass-card-premium p-4 rounded-xl flex items-center justify-between">
                    <div className="flex items-center gap-4">
                      <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                        <Dumbbell className="h-6 w-6 text-[#8B5CF6]" />
                      </div>
                      <div>
                        <h4 className="font-bold text-gray-900">{gymClass.name}</h4>
                        <p className="text-sm text-gray-600 font-medium">{gymClass.instructor}</p>
                        <p className="text-xs text-gray-500 font-semibold">{format(parseISO(gymClass.time), 'MMM d, h:mm a')}</p>
                      </div>
                    </div>
                    <div className="text-right">
                      <p className="text-sm font-bold text-gray-900">{gymClass.booked} / {gymClass.capacity}</p>
                      <p className="text-xs text-gray-600 font-medium">spots filled</p>
                    </div>
                  </div>
                ))}
              </div>
            ) : (
              <div className="text-center py-8">
                <Dumbbell className="h-12 w-12 text-gray-400 mx-auto mb-3" />
                <p className="text-sm text-gray-600 font-medium">No upcoming classes today</p>
              </div>
            )}
          </div>
        </div>
      </div>

      {/* Member Check-in/out */}
      <div className="mb-8">
        <h2 className="text-2xl font-black text-gray-900 mb-4">Member Check-in/out</h2>
        <div className="glass-card-premium rounded-2xl overflow-hidden">
          <div className="px-6 py-5 border-b border-white/20">
            <div className="flex items-center justify-between mb-4">
              <h3 className="text-xl font-black text-gray-900">Quick Check-in</h3>
              <div className="relative w-64">
                <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none z-10" style={{ top: '50%', transform: 'translateY(-50%)' }}>
                  <Search className="h-5 w-5 text-gray-700" />
                </div>
                <input
                  type="text"
                  id="member-search-dashboard"
                  name="member-search-dashboard"
                  placeholder="Search members..."
                  className="block w-full pl-10 pr-4 py-2.5 h-11 border-2 border-gray-800 rounded-xl leading-5 bg-white/50 backdrop-blur-sm placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-[#87CEEB] focus:border-gray-900 text-sm font-medium transition-all"
                  value={searchTerm}
                  onChange={(e) => setSearchTerm(e.target.value)}
                />
              </div>
            </div>
            <div className="flex gap-3 mb-4">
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
            <div className="px-6 pb-6">
              {activeTab === 'check-in' ? (
                <div className="space-y-3">
                  {members.filter((m: any) => {
                    const name = `${m.first_name || m.firstName} ${m.last_name || m.lastName}`
                    return name.toLowerCase().includes(searchTerm.toLowerCase()) && !m.check_in_time
                  }).slice(0, 5).map((member: any) => (
                    <div key={member.id || member._id} className="glass-card-premium p-4 rounded-xl flex items-center justify-between">
                      <div className="flex items-center gap-3">
                        <div className="h-10 w-10 rounded-full bg-gradient-to-br from-[#87CEEB] to-[#5BA8D3] flex items-center justify-center shadow-md">
                          <User className="h-5 w-5 text-white" />
                        </div>
                        <div>
                          <h4 className="font-bold text-gray-900 text-sm">{member.first_name || member.firstName} {member.last_name || member.lastName}</h4>
                          <p className="text-xs text-gray-600 font-medium">{member.membership_type || member.membershipType}</p>
                        </div>
                      </div>
                      <button
                        onClick={() => {
                          setSelectedMember(member)
                          setShowCheckInModal(true)
                        }}
                        className="px-4 py-2 bg-gradient-to-br from-[#87CEEB] to-[#5BA8D3] text-white font-bold rounded-xl hover:scale-105 transition-transform shadow-md text-sm"
                      >
                        Check In
                      </button>
                    </div>
                  ))}
                </div>
              ) : (
                <div className="space-y-3">
                  {members.filter((m: any) => m.check_in_time && !m.check_out_time).slice(0, 5).map((member: any) => (
                    <div key={member.id || member._id} className="glass-card-premium p-4 rounded-xl flex items-center justify-between">
                      <div className="flex items-center gap-3">
                        <div className="h-10 w-10 rounded-full bg-gradient-to-br from-green-500 to-green-600 flex items-center justify-center shadow-md">
                          <CheckCircle className="h-5 w-5 text-white" />
                        </div>
                        <div>
                          <h4 className="font-bold text-gray-900 text-sm">{member.first_name || member.firstName} {member.last_name || member.lastName}</h4>
                          <p className="text-xs text-gray-600 font-medium">Checked in: {format(new Date(member.check_in_time), 'h:mm a')}</p>
                        </div>
                      </div>
                      <button
                        onClick={() => {
                          setSelectedMember(member)
                          setShowCheckOutModal(true)
                        }}
                        className="px-4 py-2 bg-gradient-to-br from-green-500 to-green-600 text-white font-bold rounded-xl hover:scale-105 transition-transform shadow-md text-sm"
                      >
                        Check Out
                      </button>
                    </div>
                  ))}
                </div>
              )}
            </div>
          </div>
        </div>
      </div>

      {/* Notifications */}
      <div className="mb-8">
        <h2 className="text-2xl font-black text-gray-900 mb-4">Notifications</h2>
        <div className="glass-card-premium rounded-2xl overflow-hidden">
          <div className="px-6 py-5 border-b border-white/20 flex justify-between items-center">
            <h3 className="text-xl font-black text-gray-900">Recent Notifications</h3>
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
                notifications.slice(0, 5).map((notification) => (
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
                          {format(new Date(notification.time), 'MMM d, h:mm a')}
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
          </div>
        </div>
      </div>

      {/* Quick Actions & Recent Activity */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <QuickActions router={router} />
        <RecentActivity activities={recentActivity} />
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
                        Are you sure you want to check in <span className="font-bold text-gray-900">{selectedMember.first_name || selectedMember.firstName} {selectedMember.last_name || selectedMember.lastName}</span>?
                      </p>
                    </div>
                  </div>
                </div>
              </div>
              <div className="px-6 py-4 bg-white/10 backdrop-blur-sm border-t border-white/20 sm:flex sm:flex-row-reverse">
                <button
                  type="button"
                  className="w-full inline-flex justify-center rounded-xl border-2 border-transparent shadow-lg px-4 py-2.5 bg-gradient-to-br from-[#87CEEB] to-[#5BA8D3] text-base font-bold text-white hover:scale-105 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-[#87CEEB] transition-transform sm:ml-3 sm:w-auto sm:text-sm"
                  onClick={async () => {
                    try {
                      const today = new Date().toISOString().split('T')[0]
                      const now = new Date().toTimeString().split(' ')[0].slice(0, 5)
                      await attendanceApi.mark({
                        memberId: selectedMember.id || selectedMember._id,
                        date: today,
                        checkIn: now,
                        status: 'present'
                      })
                      toast.success("Member checked in successfully")
                      setShowCheckInModal(false)
                      setSelectedMember(null)
                      await fetchStats() // Refresh dashboard
                    } catch (error: any) {
                      console.error("Error checking in:", error)
                      toast.error(error?.response?.data?.message || "Failed to check in member")
                    }
                  }}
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
                        Are you sure you want to check out <span className="font-bold text-gray-900">{selectedMember.first_name || selectedMember.firstName} {selectedMember.last_name || selectedMember.lastName}</span>?
                      </p>
                    </div>
                  </div>
                </div>
              </div>
              <div className="px-6 py-4 bg-white/10 backdrop-blur-sm border-t border-white/20 sm:flex sm:flex-row-reverse">
                <button
                  type="button"
                  className="w-full inline-flex justify-center rounded-xl border-2 border-transparent shadow-lg px-4 py-2.5 bg-gradient-to-br from-green-500 to-green-600 text-base font-bold text-white hover:scale-105 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-green-500 transition-transform sm:ml-3 sm:w-auto sm:text-sm"
                  onClick={async () => {
                    try {
                      // Find today's attendance record for this member
                      const today = new Date().toISOString().split('T')[0]
                      const attendanceResponse = await attendanceApi.getAll({ 
                        date: today, 
                        memberId: selectedMember.id || selectedMember._id 
                      })
                      const todayAttendance = Array.isArray(attendanceResponse) ? attendanceResponse : (attendanceResponse?.data || [])
                      
                      if (todayAttendance.length > 0) {
                        // Update existing attendance record
                        const attendanceRecord = todayAttendance[0]
                        const now = new Date().toTimeString().split(' ')[0].slice(0, 5)
                        await attendanceApi.update(attendanceRecord.id, {
                          check_out: new Date(`${today}T${now}`).toISOString()
                        })
                      } else {
                        // Create new attendance record with check-out
                        const now = new Date().toTimeString().split(' ')[0].slice(0, 5)
                        await attendanceApi.mark({
                          memberId: selectedMember.id || selectedMember._id,
                          date: today,
                          checkOut: now,
                          status: 'present'
                        })
                      }
                      toast.success("Member checked out successfully")
                      setShowCheckOutModal(false)
                      setSelectedMember(null)
                      await fetchStats() // Refresh dashboard
                    } catch (error: any) {
                      console.error("Error checking out:", error)
                      toast.error(error?.response?.data?.message || "Failed to check out member")
                    }
                  }}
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
    </DashboardLoader>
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

function RecentActivity({ activities }: { activities: Array<{ text: string; time: string }> }) {
  return (
    <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
      <h2 className="text-xl font-black text-gray-900 mb-6 flex items-center gap-3">
        <div className="h-10 w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
          <Clock3 className="h-5 w-5 text-[#87CEEB]" />
        </div>
        Recent Activity
      </h2>
      <div className="space-y-3">
        {activities.length > 0 ? (
          activities.map((activity, index) => (
            <ActivityItem key={index} text={activity.text} time={activity.time} />
          ))
        ) : (
          <div className="text-center py-8">
            <Clock3 className="h-12 w-12 text-gray-400 mx-auto mb-3" />
            <p className="text-sm text-gray-600 font-medium">No recent activity</p>
          </div>
        )}
      </div>
    </div>
  )
}

function ActivityItem({ text, time }: { text: string; time: string }) {
  return (
    <div className="glass-card-subtle flex items-start space-x-3 p-4 rounded-2xl border border-white/50 hover:border-[#87CEEB]/50 transition-all group cursor-pointer hover:shadow-lg">
      <div className="w-3 h-3 bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] rounded-full mt-1.5 flex-shrink-0 shadow-lg group-hover:scale-125 transition-transform"></div>
      <div className="flex-1 min-w-0">
        <p className="text-sm text-gray-900 font-bold group-hover:text-[#87CEEB] transition-colors">{text}</p>
        <p className="text-xs text-gray-500 font-medium mt-0.5">{time}</p>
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
