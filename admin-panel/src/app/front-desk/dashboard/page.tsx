"use client"

import { useEffect, useState, useRef, useMemo } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { useQuery, useQueryClient } from "@tanstack/react-query"
import { useRealtimeQuery } from "@/hooks/useRealtimeQuery"
import { frontDeskApi, attendanceApi, membersApi, backOfficeApi, classesApi, paymentsApi, notificationsApi, dashboardApi } from "@/lib/services/api.service"
import { Users, Phone, Calendar, CheckCircle, UserPlus, ClipboardList, ArrowRight, Target, TrendingUp, DollarSign, Gift, Dumbbell, Bell, MessageSquare, AlertTriangle, Clock3, User, Search, Check, X, Waves, HandHeart, FileText, Activity } from "lucide-react"
import { format, differenceInDays, isToday, parseISO, isAfter, formatDistanceToNow } from "date-fns"
import { PieChart, Pie, Cell, ResponsiveContainer, Legend, Tooltip, LabelList } from "recharts"
import { ResponsiveTable } from "@/components/responsive/ResponsiveTable"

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
  const [salesStats, setSalesStats] = useState<any>(null)
  const [topPerformers, setTopPerformers] = useState<any[]>([])
  const [locationSalesStats, setLocationSalesStats] = useState<any[]>([])
  const [upcomingEvents, setUpcomingEvents] = useState<any[]>([])
  const [attendanceStats, setAttendanceStats] = useState<any>({})
  const [enquiries, setEnquiries] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [classes, setClasses] = useState<any[]>([])
  const [notifications, setNotifications] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [membersCount, setMembersCount] = useState(0) // For accurate stats
  const [searchTerm, setSearchTerm] = useState("")
  const [recentActivity, setRecentActivity] = useState<Array<{ text: string; time: string; type?: string; read?: boolean; id?: string }>>([])
  const hasCheckedRef = useRef(false)
  const hasFetchedRef = useRef(false)
  const refreshIntervalRef = useRef<NodeJS.Timeout | null>(null)
  const queryClient = useQueryClient()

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
      fetchStats()
      
      // Set up automatic refresh every 2 seconds (silent refresh)
      refreshIntervalRef.current = setInterval(() => {
        fetchStats(false, true) // Silent refresh - no loading spinner
      }, 2000) // Refresh every 2 seconds
    }
    
    // Cleanup interval on unmount
    return () => {
      if (refreshIntervalRef.current) {
        clearInterval(refreshIntervalRef.current)
      }
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status]) // Only depend on status

  const fetchStats = async (showLoading = true, silent = false) => {
    try {
      if (showLoading && !silent) {
      setLoading(true)
      }
      // Get user's location_id for filtering (front desk users are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      // Try frontdesk overview endpoint first
      let overviewResponse
      try {
        overviewResponse = await dashboardApi.getFrontdeskOverview()
      } catch (error: any) {
        console.warn("Front desk overview endpoint not available, using fallback:", error?.response?.status)
        overviewResponse = null
      }

      if (overviewResponse?.data || overviewResponse) {
        const overviewData = overviewResponse?.data || overviewResponse || {}
        
        // Set stats from overview endpoint
        setStats({
          todayEnquiries: overviewData.todayEnquiries || 0,
          pendingFollowups: overviewData.pendingFollowups || 0,
          todayRegistrations: overviewData.todayRegistrations || 0,
          todayAttendance: overviewData.todayCheckins || 0
        })
        
        // Still fetch additional data for other sections
        const [enquiriesResponse, attendanceStatsResponse, performanceResponseData, membersResponse, eventsResponse, classesResponse, notificationsResponse, overallSalesResponse, topPerformersResponse, locationStatsResponse] = await Promise.all([
          frontDeskApi.getEnquiries(locationParams).catch(() => ({ data: [] })),
          frontDeskApi.getAttendanceStats().catch(() => ({ data: {} })),
          frontDeskApi.getPerformanceDashboard().catch(() => null),
          membersApi.getAll({ limit: 10000, page: 1 }).catch(() => ({ data: [] })),
          backOfficeApi.getBirthdaysAnniversaries(7).catch(() => ({ data: [] })),
          classesApi.getAll({ date: new Date().toISOString().split('T')[0], ...locationParams }).catch(() => ({ data: [] })),
          notificationsApi.getAll({ read: false }).catch(() => ({ data: [] })),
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
        
        // Process additional data
        setPerformanceResponse(performanceResponseData)
        let enquiries = Array.isArray(enquiriesResponse?.data) ? enquiriesResponse.data : (Array.isArray(enquiriesResponse) ? enquiriesResponse : [])
        const attendanceStatsData = attendanceStatsResponse?.data || attendanceStatsResponse || {}
        setAttendanceStats(attendanceStatsData)
        setEnquiries(enquiries)
        
        let membersData = []
        if (membersResponse?.data?.data) {
          membersData = Array.isArray(membersResponse.data.data) ? membersResponse.data.data : []
        } else if (membersResponse?.data) {
          membersData = Array.isArray(membersResponse.data) ? membersResponse.data : []
        } else if (Array.isArray(membersResponse)) {
          membersData = membersResponse
        }
        
        // Use pagination total count if available, otherwise use array length
        const totalMembersCount = (membersResponse?.data as any)?.pagination?.total || (membersResponse as any)?.pagination?.total || membersData.length
        setMembersCount(totalMembersCount)
        setMembers(membersData)
        
        if (overallSalesResponse?.data || overallSalesResponse) {
          setSalesStats(overallSalesResponse?.data || overallSalesResponse)
        }
        if (topPerformersResponse?.data || topPerformersResponse) {
          setTopPerformers((topPerformersResponse?.data || topPerformersResponse)?.top_performers || [])
        }
        if (locationStatsResponse?.data || locationStatsResponse) {
          const allLocationStats = (locationStatsResponse?.data || locationStatsResponse)?.location_stats || []
          if (userLocationId) {
            const currentLocationStats = allLocationStats.filter((loc: any) => loc.location_id === userLocationId)
            setLocationSalesStats(currentLocationStats)
          } else {
            setLocationSalesStats(allLocationStats)
          }
        }
        
        // Process performance, events, classes, notifications, and recent activity
        await processAdditionalData(performanceResponseData, eventsResponse, classesResponse, notificationsResponse, enquiries, membersData, attendanceStatsData)
        
        if (showLoading && !silent) {
        setLoading(false)
        }
        return
      }
      
      // Fallback to legacy method
      await fetchWithFallback(locationParams, userLocationId)
    } catch (error: any) {
      console.error("Error:", error)
      if (!silent) {
      toast.error(error?.response?.data?.message || "Failed to fetch dashboard stats")
      }
      setStats({
        todayEnquiries: 0,
        pendingFollowups: 0,
        todayRegistrations: 0,
        todayAttendance: 0
      })
    } finally {
      if (showLoading && !silent) {
      setLoading(false)
      }
    }
  }

  const processAdditionalData = async (
    performanceResponseData: any,
    eventsResponse: any,
    classesResponse: any,
    notificationsResponse: any,
    enquiries: any[],
    membersData: any[],
    attendanceStatsData: any
  ) => {
    // Handle performance response
    console.log("Performance Response Data:", performanceResponseData)
    console.log("Current User ID:", session?.user?.id)
    
    if (performanceResponseData?.data) {
      console.log("Setting performance from data:", performanceResponseData.data)
      setPerformance(performanceResponseData.data)
    } else if (performanceResponseData) {
      console.log("Setting performance directly:", performanceResponseData)
      setPerformance(performanceResponseData)
    } else {
      console.log("No performance dashboard response, fetching separately...")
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
        
        console.log("Stats Response:", statsResponse)
        console.log("Targets Response:", targetsResponse)
        
        const stats = statsResponse?.data || statsResponse || {}
        const targets = targetsResponse?.data || targetsResponse || null
        
        console.log("Parsed Stats:", stats)
        console.log("Parsed Targets:", targets)
        
        if (stats && (Object.keys(stats).length > 0 || stats.enquiries_created !== undefined || stats.members_registered !== undefined)) {
          console.log("Setting performance with stats and targets")
          setPerformance({
            stats: stats,
            targets: targets
          })
        } else {
          console.log("No stats found, performance section will not show")
        }
      } catch (err) {
        console.error("Error fetching individual performance:", err)
      }
    }
    
    // Process upcoming events
    const eventsData = Array.isArray(eventsResponse?.data) ? eventsResponse.data : (Array.isArray(eventsResponse) ? eventsResponse : [])
    setUpcomingEvents(eventsData.slice(0, 50))

    // Transform classes
    const classesData = Array.isArray(classesResponse?.data) ? classesResponse.data : (Array.isArray(classesResponse) ? classesResponse : [])
    setClasses(classesData.map((c: any) => {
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
      message: n.message || n.title || n.body,
      type: n.type || 'info',
      time: n.created_at || n.time,
      read: n.read_at ? true : false,
      read_at: n.read_at,
    })))

    // Fetch recent activity
    await fetchRecentActivity(enquiries, membersData, attendanceStatsData, notificationsData)
  }

  const fetchWithFallback = async (locationParams: any, userLocationId: string | null) => {
    // Fetch all data - remove limits for accurate stats calculations
    const [enquiriesResponse, attendanceStatsResponse, performanceResponseData, membersResponse, eventsResponse, classesResponse, notificationsResponse, overallSalesResponse, topPerformersResponse, locationStatsResponse] = await Promise.all([
      frontDeskApi.getEnquiries(locationParams).catch(() => ({ data: [] })),
      frontDeskApi.getAttendanceStats().catch(() => ({ data: {} })),
      frontDeskApi.getPerformanceDashboard().catch(() => null),
      membersApi.getAll({ limit: 5000, page: 1 }).catch(() => ({ data: [] })),
      backOfficeApi.getBirthdaysAnniversaries(7).catch(() => ({ data: [] })),
      classesApi.getAll({ date: new Date().toISOString().split('T')[0], ...locationParams }).catch(() => ({ data: [] })),
      notificationsApi.getAll({ read: false }).catch(() => ({ data: [] })),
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
    
    // Store performance response for later use
    setPerformanceResponse(performanceResponseData)
    let enquiries = Array.isArray(enquiriesResponse?.data) ? enquiriesResponse.data : (Array.isArray(enquiriesResponse) ? enquiriesResponse : [])
    const attendanceStatsData = attendanceStatsResponse?.data || attendanceStatsResponse || {}
    setAttendanceStats(attendanceStatsData)
    setEnquiries(enquiries)
    
    // Get members data - handle both paginated and non-paginated responses
    let membersData = []
    if (membersResponse?.data?.data) {
      membersData = Array.isArray(membersResponse.data.data) ? membersResponse.data.data : []
    } else if (membersResponse?.data) {
      membersData = Array.isArray(membersResponse.data) ? membersResponse.data : []
    } else if (Array.isArray(membersResponse)) {
      membersData = membersResponse
    }
    
    // Store member count for accurate stats - use pagination total if available
    const totalMembersCount = (membersResponse?.data as any)?.pagination?.total || (membersResponse as any)?.pagination?.total || membersData.length
    setMembersCount(totalMembersCount)
    
    // Set sales stats
    if (overallSalesResponse?.data || overallSalesResponse) {
      setSalesStats(overallSalesResponse?.data || overallSalesResponse)
    }
    if (topPerformersResponse?.data || topPerformersResponse) {
      setTopPerformers((topPerformersResponse?.data || topPerformersResponse)?.top_performers || [])
    }
    if (locationStatsResponse?.data || locationStatsResponse) {
      const allLocationStats = (locationStatsResponse?.data || locationStatsResponse)?.location_stats || []
      if (userLocationId) {
        const currentLocationStats = allLocationStats.filter((loc: any) => loc.location_id === userLocationId)
        setLocationSalesStats(currentLocationStats)
      } else {
        setLocationSalesStats(allLocationStats)
      }
    }
    
    // Filter by location on client side as fallback (backend should already filter)
    if (userLocationId) {
      enquiries = enquiries.filter((e: any) => !e.location_id || e.location_id === userLocationId)
      membersData = membersData.filter((m: any) => !m.location_id || m.location_id === userLocationId)
    }
    
    setMembers(membersData)
    
    const today = new Date().toISOString().split('T')[0]
    const todayEnquiries = enquiries.filter((e: any) => (e.created_at || e.createdAt)?.startsWith(today)).length
    const todayRegistrations = membersData.filter((m: any) => (m.created_at || m.createdAt)?.startsWith(today)).length
    
    setStats({
      todayEnquiries,
      pendingFollowups: enquiries.filter((e: any) => e.status === "followup" || e.status === "follow_up").length,
      todayRegistrations,
      todayAttendance: attendanceStatsData.today_checkins || 0
    })
    
    // Process performance, events, classes, notifications, and recent activity
    await processAdditionalData(performanceResponseData, eventsResponse, classesResponse, notificationsResponse, enquiries, membersData, attendanceStatsData)
    
    // Process performance, events, classes, notifications, and recent activity
    await processAdditionalData(performanceResponseData, eventsResponse, classesResponse, notificationsResponse, enquiries, membersData, attendanceStatsData)
  }

  const fetchRecentActivity = async (
    enquiries: any[],
    members: any[],
    attendanceData: any,
    notificationsData: any[] = []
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
      
      const activities: Array<{ text: string; time: string; timestamp: number; type?: string; read?: boolean; id?: string }> = []
      
      // Add notifications as activities (show more, not limited to 3)
      notificationsData.slice(0, 20).forEach((notification: any) => {
        activities.push({
          text: notification.message || notification.title || notification.body || 'Notification',
          time: formatDistanceToNow(new Date(notification.created_at || notification.time || Date.now()), { addSuffix: true }),
          timestamp: new Date(notification.created_at || notification.time || Date.now()).getTime(),
          type: 'notification',
          read: notification.read_at ? true : false,
          id: notification.id || notification._id
        })
      })
      
      // Recent members (show more, not limited)
      const recentMembers = [...members]
        .sort((a: any, b: any) => {
          const dateA = new Date(a.created_at || a.createdAt || 0).getTime()
          const dateB = new Date(b.created_at || b.createdAt || 0).getTime()
          return dateB - dateA
        })
        .slice(0, 20) // Increased from 3 to show more recent members
      
      recentMembers.forEach((member: any) => {
        const memberName = `${member.first_name || member.firstName || ''} ${member.last_name || member.lastName || ''}`.trim() || 'New Member'
        const timeAgo = formatDistanceToNow(new Date(member.created_at || member.createdAt || Date.now()), { addSuffix: true })
        activities.push({
          text: `New member registered: ${memberName}`,
          time: timeAgo,
          timestamp: new Date(member.created_at || member.createdAt || Date.now()).getTime(),
          type: 'member'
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
        .slice(0, 20) // Increased from 2 to show more
      
      recentPayments.forEach((payment: any) => {
        const amount = payment.amount || payment.total_amount || 0
        const timeAgo = formatDistanceToNow(new Date(payment.payment_date || payment.created_at || payment.createdAt || Date.now()), { addSuffix: true })
        activities.push({
          text: `Payment received: ₹${parseFloat(amount.toString()).toLocaleString()}`,
          time: timeAgo,
          timestamp: new Date(payment.payment_date || payment.created_at || payment.createdAt || Date.now()).getTime(),
          type: 'payment'
        })
      })
      
      // Recent enquiries (show more, not limited)
      const recentEnquiries = [...enquiries]
        .sort((a: any, b: any) => {
          const dateA = new Date(a.created_at || a.createdAt || 0).getTime()
          const dateB = new Date(b.created_at || b.createdAt || 0).getTime()
          return dateB - dateA
        })
        .slice(0, 20) // Increased from 2 to show more
      
      recentEnquiries.forEach((enquiry: any) => {
        const enquiryName = enquiry.name || 'New Enquiry'
        const timeAgo = formatDistanceToNow(new Date(enquiry.created_at || enquiry.createdAt || Date.now()), { addSuffix: true })
        activities.push({
          text: `New enquiry: ${enquiryName}`,
          time: timeAgo,
          timestamp: new Date(enquiry.created_at || enquiry.createdAt || Date.now()).getTime(),
          type: 'enquiry'
        })
      })
      
      // Sort by timestamp and take top 8
      const sortedActivities = activities
        .sort((a, b) => b.timestamp - a.timestamp)
        .slice(0, 30) // Increased from 8 to show more activities
        .map(({ text, time, type, read }) => ({ text, time, type, read }))
      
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
        .slice(0, 20) // Increased from 3 to show more
      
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
        .slice(0, 20) // Increased from 3 to show more
      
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
        .slice(0, 50) // Increased from 6 to show more activities
        .map(({ text, time }) => ({ text, time }))
      
      setRecentActivity(sortedActivities)
    }
  }

  // Handle notification click - mark as read
  const handleNotificationClick = async (notificationId: string) => {
    try {
      await notificationsApi.markAsRead(notificationId)
      // Update notification in state
      setNotifications(prev => prev.map(n => n.id === notificationId ? { ...n, read: true, read_at: new Date().toISOString() } : n))
      // Refresh recent activities (silent refresh)
      fetchStats(false, true)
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
      setNotifications(prev => prev.map(n => ({ ...n, read: true, read_at: new Date().toISOString() })))
      // Refresh recent activities (silent refresh)
      fetchStats(false, true)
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
      // Refresh recent activities (silent refresh)
      fetchStats(false, true)
      toast.success('All notifications cleared')
    } catch (error: any) {
      console.error('Failed to clear all notifications:', error)
      toast.error('Failed to clear all notifications')
    }
  }

  return (
      <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6">
      {/* Header with Action Buttons and Pie Chart */}
      <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Front Desk Dashboard</h1>
            {(session?.user as any)?.location_name && (
              <span className="inline-block px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
                {(session?.user as any)?.location_name}
              </span>
            )}
          </div>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">Enquiries, registrations, and attendance overview</p>
        </div>
        
        {/* Pie Chart and Action Buttons */}
        <div className="flex flex-col sm:flex-row items-center gap-4 w-full sm:w-auto">
          {/* Targets Pie Chart */}
          {(() => {
            const enquiriesCurrent = salesStats?.enquiries_created || performance?.stats?.enquiries_created || performance?.enquiries_created || 0
            const enquiriesTarget = performance?.targets?.target_enquiries || performance?.target_enquiries || 0
            const membersCurrent = salesStats?.members_registered || performance?.stats?.members_registered || performance?.members_registered || 0
            const membersTarget = performance?.targets?.target_registrations || performance?.target_registrations || 0
            const conversionsCurrent = salesStats?.enquiries_converted || performance?.stats?.enquiries_converted || performance?.enquiries_converted || 0
            const conversionsTarget = performance?.targets?.target_conversions || performance?.target_conversions || 0
            const revenueCurrent = salesStats?.total_revenue || performance?.stats?.total_revenue || performance?.total_revenue || 0
            const revenueTarget = performance?.targets?.target_revenue || performance?.target_revenue || 0
            
            // Calculate expiring and expired memberships for pie chart
            const today = new Date()
            const next7Days = new Date(today.getTime() + 7 * 24 * 60 * 60 * 1000)
            
            const expiringSoon = members.filter((m: any) => {
              const expiryDate = m.membership_expiry || m.membership_expiry_date || m.end_date || m.membershipExpiry
              if (!expiryDate) return false
              const expiry = new Date(expiryDate)
              const todayDate = new Date(today.toDateString())
              const next7DaysDate = new Date(next7Days.toDateString())
              return expiry >= todayDate && expiry <= next7DaysDate
            }).length
            
            const expired = members.filter((m: any) => {
              const expiryDate = m.membership_expiry || m.membership_expiry_date || m.end_date || m.membershipExpiry
              if (!expiryDate) return false
              const expiry = new Date(expiryDate)
              const todayDate = new Date(today.toDateString())
              return expiry < todayDate
            }).length
            
            const enquiriesPercentage = enquiriesTarget > 0 ? Math.min((enquiriesCurrent / enquiriesTarget) * 100, 100) : 0
            const membersPercentage = membersTarget > 0 ? Math.min((membersCurrent / membersTarget) * 100, 100) : 0
            
            // For expiring/expired, show counts instead of percentages (use a max value for normalization)
            const maxExpiry = Math.max(expiringSoon, expired, 1)
            const expiringPercentage = expiringSoon > 0 ? Math.min((expiringSoon / maxExpiry) * 100, 100) : 0
            const expiredPercentage = expired > 0 ? Math.min((expired / maxExpiry) * 100, 100) : 0
            
            const chartData = [
              { name: 'Enquiries', value: enquiriesPercentage, color: '#2563EB', current: enquiriesCurrent, target: enquiriesTarget }, // Bright Blue
              { name: 'Members', value: membersPercentage, color: '#059669', current: membersCurrent, target: membersTarget }, // Bright Green
              { name: 'About to Expire', value: expiringPercentage, color: '#F59E0B', current: expiringSoon, target: 0 }, // Bright Orange/Yellow
              { name: 'Expired Memberships', value: expiredPercentage, color: '#EF4444', current: expired, target: 0 } // Bright Red
            ]
            
            // Calculate average percentage (only for enquiries and members as they have targets)
            // For expiring/expired, we show counts in the tooltip but don't include in the center percentage
            const totalPercentage = (enquiriesPercentage + membersPercentage) / 2
            
            return (
              <div className="glass-card-premium rounded-full p-3 sm:p-4 border-4 border-white/90 shadow-2xl w-32 h-32 sm:w-40 sm:h-40 flex flex-col items-center justify-center relative bg-gradient-to-br from-white/60 via-white/40 to-white/20 backdrop-blur-xl overflow-visible">
                <ResponsiveContainer width="100%" height="100%">
                  <PieChart>
                    <Pie
                      data={chartData}
                      cx="50%"
                      cy="50%"
                      innerRadius={30}
                      outerRadius={55}
                      paddingAngle={4}
                      dataKey="value"
                      startAngle={90}
                      endAngle={450}
                      label={({ value, name }) => `${value.toFixed(0)}%`}
                      labelLine={false}
                    >
                      {chartData.map((entry, index) => (
                        <Cell 
                          key={`cell-${index}`} 
                          fill={entry.color}
                          stroke="#ffffff"
                          strokeWidth={3}
                          style={{ 
                            filter: 'drop-shadow(0 4px 8px rgba(0,0,0,0.3))',
                            opacity: 1
                          }}
                        />
                      ))}
                    </Pie>
                    <Tooltip 
                      formatter={(value: number, name: string, props: any) => {
                        if (name === 'About to Expire' || name === 'Expired Memberships') {
                          return [`${props.payload.current} members`, name]
                        }
                        return [`${value.toFixed(1)}% (${props.payload.current}/${props.payload.target})`, name]
                      }}
                      contentStyle={{
                        backgroundColor: 'rgba(255, 255, 255, 0.98)',
                        border: '3px solid rgba(135, 206, 235, 0.9)',
                        borderRadius: '12px',
                        padding: '12px',
                        boxShadow: '0 8px 24px rgba(0,0,0,0.2)',
                        fontSize: '13px',
                        fontWeight: 'bold'
                      }}
                    />
                  </PieChart>
                </ResponsiveContainer>
                {/* Center Label */}
                <div className="absolute inset-0 flex items-center justify-center pointer-events-none z-10">
                  <div className="text-center">
                    <div className="text-lg sm:text-xl font-black text-gray-900 drop-shadow-lg">{totalPercentage.toFixed(0)}%</div>
                    <div className="text-[10px] sm:text-xs font-bold text-gray-700 mt-0.5">Targets</div>
                  </div>
                </div>
              </div>
            )
          })()}
          
          {/* Action Buttons */}
          <div className="flex flex-col sm:flex-row gap-2 sm:gap-3 w-full sm:w-auto">
            <button
              onClick={() => router.push('/admin/enquiries/new?return=/front-desk/dashboard')}
              className="btn-glass-primary inline-flex items-center justify-center gap-2 px-4 py-2 sm:py-3 h-auto sm:h-12 rounded-lg sm:rounded-xl text-xs sm:text-sm font-bold transition-all w-full sm:w-auto"
            >
              <ClipboardList className="h-4 w-4 sm:h-5 sm:w-5" />
              <span>Create Enquiry</span>
            </button>
            <button
              onClick={() => router.push('/admin/members/new')}
              className="btn-glass-primary inline-flex items-center justify-center gap-2 px-4 py-2 sm:py-3 h-auto sm:h-12 rounded-lg sm:rounded-xl text-xs sm:text-sm font-bold transition-all w-full sm:w-auto"
            >
              <UserPlus className="h-4 w-4 sm:h-5 sm:w-5" />
              <span>Register New Member</span>
            </button>
          </div>
        </div>
      </div>

      {/* My Sales Targets & Performance */}
      <div className="mb-6">
        <h2 className="text-2xl font-black text-gray-900 mb-6">My Sales Targets & Performance</h2>
          
        {/* Individual Performance Cards */}
        {(() => {
          // Calculate expiring and expired memberships
          const today = new Date()
          const next7Days = new Date(today.getTime() + 7 * 24 * 60 * 60 * 1000)
          
          const expiringSoon = members.filter((m: any) => {
            const expiryDate = m.membership_expiry || m.membership_expiry_date || m.end_date || m.membershipExpiry
            if (!expiryDate) return false
            const expiry = new Date(expiryDate)
            const todayDate = new Date(today.toDateString())
            const next7DaysDate = new Date(next7Days.toDateString())
            return expiry >= todayDate && expiry <= next7DaysDate
          }).length
          
          const expired = members.filter((m: any) => {
            const expiryDate = m.membership_expiry || m.membership_expiry_date || m.end_date || m.membershipExpiry
            if (!expiryDate) return false
            const expiry = new Date(expiryDate)
            const todayDate = new Date(today.toDateString())
            return expiry < todayDate
          }).length
          
          const enquiriesCurrent = salesStats?.enquiries_created || performance?.stats?.enquiries_created || performance?.enquiries_created || 0
          const membersCurrent = salesStats?.members_registered || performance?.stats?.members_registered || performance?.members_registered || 0
          
          return (
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4 mb-4 sm:mb-6">
              <PerformanceCard
                title="Enquiries Created"
                current={enquiriesCurrent}
                target={performance?.targets?.target_enquiries || performance?.target_enquiries || 0}
                icon={Phone}
                color="blue"
                onClick={() => router.push('/front-desk/enquiries')}
              />
              <PerformanceCard
                title="Members Registered"
                current={membersCurrent}
                target={performance?.targets?.target_registrations || performance?.target_registrations || 0}
                icon={UserPlus}
                color="green"
                onClick={() => router.push('/front-desk/registrations')}
              />
              <PerformanceCard
                title="About to Expire"
                current={expiringSoon}
                target={0}
                icon={AlertTriangle}
                color="purple"
                onClick={() => router.push('/front-desk/membership-expiry?tab=expiring')}
              />
              <PerformanceCard
                title="Expired Memberships"
                current={expired}
                target={0}
                icon={X}
                color="orange"
                onClick={() => router.push('/front-desk/membership-expiry?tab=expired')}
              />
            </div>
          )
        })()}
        
      </div>

      {/* Main Content Grid - Three Columns: Attendance, Payments, Birthdays & Anniversaries */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-4 sm:gap-6">
        {/* Members Attendance Count - CLICKABLE */}
        <div 
          onClick={() => router.push('/front-desk/attendance')}
          className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden cursor-pointer hover:scale-[1.02] hover:shadow-2xl transition-all duration-300 hover:border-[#87CEEB]/50"
        >
          <div className="px-6 py-5 border-b border-white/20 flex items-center gap-3">
            <CheckCircle className="h-5 w-5 text-[#87CEEB]" />
            <h3 className="text-lg font-black text-gray-900">Attendance</h3>
            <ArrowRight className="ml-auto h-4 w-4 text-[#87CEEB] opacity-0 group-hover:opacity-100 transition-opacity" />
          </div>
          <div className="px-6 py-6">
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-2 sm:gap-3">
              <div className="glass-card-subtle p-3 rounded-xl border-2 border-white/50 hover:border-[#87CEEB]/50 transition-colors">
                <label className="text-xs font-bold text-gray-600 mb-1.5 block">Today Present</label>
                <div className="text-2xl font-black text-gray-900">{attendanceStats.today_present || 0}</div>
              </div>
              <div className="glass-card-subtle p-3 rounded-xl border-2 border-white/50 hover:border-[#87CEEB]/50 transition-colors">
                <label className="text-xs font-bold text-gray-600 mb-1.5 block">Yesterday</label>
                <div className="text-2xl font-black text-gray-900">{attendanceStats.yesterday_present || 0}</div>
              </div>
              <div className="glass-card-subtle p-3 rounded-xl border-2 border-white/50 hover:border-[#87CEEB]/50 transition-colors">
                <label className="text-xs font-bold text-gray-600 mb-1.5 block">Today Absent</label>
                <div className="text-2xl font-black text-gray-900">{attendanceStats.today_absent || 0}</div>
              </div>
              <div className="glass-card-subtle p-3 rounded-xl border-2 border-white/50 hover:border-[#87CEEB]/50 transition-colors">
                <label className="text-xs font-bold text-gray-600 mb-1.5 block">Yesterday</label>
                <div className="text-2xl font-black text-gray-900">{attendanceStats.yesterday_absent || 0}</div>
              </div>
            </div>
          </div>
        </div>

        {/* Today's Payments - CLICKABLE */}
        <div 
          onClick={() => router.push('/front-desk/payments')}
          className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden cursor-pointer hover:scale-[1.02] hover:shadow-2xl transition-all duration-300 hover:border-[#10B981]/50"
        >
          <div className="px-6 py-5 border-b border-white/20 flex items-center gap-3">
            <DollarSign className="h-5 w-5 text-[#10B981]" />
            <h3 className="text-lg font-black text-gray-900">Today's Payments</h3>
            <ArrowRight className="ml-auto h-4 w-4 text-[#10B981] opacity-0 group-hover:opacity-100 transition-opacity" />
          </div>
          <div className="px-6 py-6">
            <div className="space-y-3">
              <div className="glass-card-subtle p-3 rounded-xl border-2 border-white/50 hover:border-[#10B981]/50 transition-colors">
                <label className="text-xs font-bold text-gray-600 mb-1.5 block">Total Revenue</label>
                <div className="text-2xl font-black text-green-600">
                  ₹{(salesStats?.total_revenue || 0).toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}
                </div>
              </div>
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-2 sm:gap-3">
                <div className="glass-card-subtle p-3 rounded-xl border-2 border-white/50 hover:border-[#10B981]/50 transition-colors">
                  <label className="text-xs font-bold text-gray-600 mb-1.5 block">Completed</label>
                  <div className="text-xl font-black text-gray-900">{salesStats?.completed_payments || 0}</div>
                </div>
                <div className="glass-card-subtle p-3 rounded-xl border-2 border-white/50 hover:border-yellow-600/50 transition-colors">
                  <label className="text-xs font-bold text-gray-600 mb-1.5 block">Pending</label>
                  <div className="text-xl font-black text-yellow-600">{salesStats?.pending_payments || 0}</div>
                </div>
              </div>
            </div>
          </div>
        </div>

        {/* Birthdays & Anniversaries - Show Member Details */}
        <div 
          onClick={() => router.push('/front-desk/birthday-wishes')}
          className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden cursor-pointer hover:scale-[1.02] hover:shadow-2xl transition-all duration-300 hover:border-[#EC4899]/50"
        >
          <div className="px-6 py-5 border-b border-white/20 flex items-center gap-3">
            <Gift className="h-5 w-5 text-[#EC4899]" />
            <h3 className="text-lg font-black text-gray-900">Celebrations Today</h3>
            <ArrowRight className="ml-auto h-4 w-4 text-[#EC4899] opacity-0 group-hover:opacity-100 transition-opacity" />
          </div>
          <div className="px-6 py-6">
            {/* Today's Birthdays */}
            {(() => {
              const todayBirthdays = upcomingEvents.filter((e: any) => {
                if (e.event_type !== 'birthday') return false
                const eventDate = new Date(e.date_of_birth || e.dob || e.birthday)
                const today = new Date()
                return eventDate.getDate() === today.getDate() && eventDate.getMonth() === today.getMonth()
              })
              
              const todayAnniversaries = upcomingEvents.filter((e: any) => {
                if (e.event_type !== 'anniversary') return false
                const eventDate = new Date(e.join_date || e.anniversary_date || e.anniversary)
                const today = new Date()
                return eventDate.getDate() === today.getDate() && eventDate.getMonth() === today.getMonth()
              })

              return (
                <div className="space-y-4">
                  {/* Birthdays */}
                  {todayBirthdays.length > 0 ? (
                    <div>
                      <div className="flex items-center gap-2 mb-3">
                        <Gift className="h-4 w-4 text-[#EC4899]" />
                        <h4 className="font-black text-sm text-gray-900">Birthdays ({todayBirthdays.length})</h4>
                      </div>
                      <div className="space-y-2 max-h-40 overflow-y-auto">
                        {todayBirthdays.slice(0, 5).map((event: any, index: number) => (
                          <div key={index} className="glass-card-subtle p-3 rounded-xl border-2 border-[#EC4899]/30 hover:border-[#EC4899]/60 transition-colors">
                            <p className="text-sm font-bold text-gray-900">
                              🎂 {event.first_name || event.firstName} {event.last_name || event.lastName}
                            </p>
                            <p className="text-xs text-gray-600 font-semibold mt-1">
                              📱 {event.phone || event.phone_number || 'N/A'}
                            </p>
                          </div>
                        ))}
                      </div>
                      {todayBirthdays.length > 5 && (
                        <p className="text-xs text-gray-500 mt-2 text-center font-semibold">
                          +{todayBirthdays.length - 5} more birthdays
                        </p>
                      )}
                    </div>
                  ) : null}

                  {/* Anniversaries */}
                  {todayAnniversaries.length > 0 ? (
                    <div>
                      <div className="flex items-center gap-2 mb-3">
                        <Calendar className="h-4 w-4 text-[#3B82F6]" />
                        <h4 className="font-black text-sm text-gray-900">Anniversaries ({todayAnniversaries.length})</h4>
                      </div>
                      <div className="space-y-2 max-h-40 overflow-y-auto">
                        {todayAnniversaries.slice(0, 5).map((event: any, index: number) => (
                          <div key={index} className="glass-card-subtle p-3 rounded-xl border-2 border-[#3B82F6]/30 hover:border-[#3B82F6]/60 transition-colors">
                            <p className="text-sm font-bold text-gray-900">
                              🎊 {event.first_name || event.firstName} {event.last_name || event.lastName}
                            </p>
                            <p className="text-xs text-gray-600 font-semibold mt-1">
                              📱 {event.phone || event.phone_number || 'N/A'}
                            </p>
                          </div>
                        ))}
                      </div>
                      {todayAnniversaries.length > 5 && (
                        <p className="text-xs text-gray-500 mt-2 text-center font-semibold">
                          +{todayAnniversaries.length - 5} more anniversaries
                        </p>
                      )}
                    </div>
                  ) : null}

                  {/* No celebrations today */}
                  {todayBirthdays.length === 0 && todayAnniversaries.length === 0 && (
                    <div className="text-center py-6">
                      <Gift className="h-12 w-12 text-gray-400 mx-auto mb-3" />
                      <p className="text-sm text-gray-600 font-medium">No celebrations today</p>
                      <p className="text-xs text-gray-500 mt-1">Check upcoming birthdays & anniversaries</p>
                    </div>
                  )}
                </div>
              )
            })()}
          </div>
        </div>
      </div>

      {/* Enquiry Actions - Full Width */}
      <div className="mt-6">
        <div className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden">
          <div className="px-6 py-5 border-b border-white/20 flex items-center justify-between">
            <div className="flex items-center gap-3">
              <Phone className="h-5 w-5 text-[#87CEEB]" />
              <h3 className="text-xl font-black text-gray-900">Recent Enquiries</h3>
            </div>
            <button
              onClick={() => router.push('/front-desk/enquiries')}
              className="btn-glass-primary text-sm font-bold px-4 py-2 flex items-center gap-2 hover:scale-105 transition-transform"
            >
              View All <ArrowRight className="h-4 w-4" />
            </button>
          </div>
          <div className="px-6 py-6">
            <div className="overflow-hidden rounded-xl border-2 border-white/60">
              <table className="min-w-full divide-y divide-white/20">
                <thead className="bg-white/30 backdrop-blur-sm">
                  <tr>
                    <th scope="col" className="px-6 py-4 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">
                      Enquiry
                    </th>
                    <th scope="col" className="px-6 py-4 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">
                      First Contact
                    </th>
                    <th scope="col" className="px-6 py-4 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">
                      Status
                    </th>
                    <th scope="col" className="px-6 py-4 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">
                      Priority
                    </th>
                    <th scope="col" className="px-6 py-4 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">
                      Date
                    </th>
                    <th scope="col" className="px-6 py-4 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">
                      Actions
                    </th>
                  </tr>
                </thead>
                <tbody className="bg-white/20 divide-y divide-white/20">
                  {enquiries
                    .sort((a: any, b: any) => {
                      const dateA = new Date(a.created_at || a.createdAt || 0).getTime()
                      const dateB = new Date(b.created_at || b.createdAt || 0).getTime()
                      return dateB - dateA // Most recent first
                    })
                    .slice(0, 8)
                    .map((enquiry: any, index: number) => {
                      const enquiryName = enquiry.name || `${enquiry.first_name || ''} ${enquiry.surname || ''}`.trim() || 'N/A'
                      const enquiryType = enquiry.enquiry_type || 'walkin'
                      const membershipType = enquiry.membership_type_interested
                      const firstContactTime = enquiry.first_contact_made_at 
                        ? format(parseISO(enquiry.first_contact_made_at), 'HH:mm:ss')
                        : null
                      const createdDate = enquiry.created_at || enquiry.createdAt
                      const dateFormatted = createdDate ? format(parseISO(createdDate), 'MMM dd, yyyy') : 'N/A'
                      const timeAgo = createdDate ? formatDistanceToNow(parseISO(createdDate), { addSuffix: true }) : ''
                      const priority = enquiry.priority || 'medium'
                      
                      return (
                        <tr 
                          key={enquiry.id || enquiry._id || index} 
                          className="hover:bg-white/30 transition-colors"
                    >
                          <td className="px-6 py-4">
                            <div className="flex items-center gap-3">
                              <MessageSquare className="h-5 w-5 text-[#87CEEB] flex-shrink-0" />
                              <div>
                                <div className="text-sm font-bold text-gray-900">{enquiryName}</div>
                                <div className="text-xs text-gray-600 font-medium">{enquiryType}</div>
                                {membershipType && (
                                  <div className="text-xs text-gray-700 font-semibold mt-1">
                                    {membershipType === 'gold' && 'Gold - Basic/Standard'}
                                    {membershipType === 'platinum' && 'Platinum - Premium'}
                                    {membershipType === 'diamond' && 'Diamond - Five Year Fitness Journey (FYFJ)'}
                                  </div>
                                )}
                              </div>
                            </div>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                            {firstContactTime ? (
                              <div className="flex items-center gap-2">
                                <Clock3 className="h-4 w-4 text-[#87CEEB]" />
                                <span className="inline-flex px-3 py-1 text-xs font-bold rounded-full bg-blue-100 text-blue-800">
                                  {firstContactTime}
                                </span>
                        </div>
                            ) : (
                              <span className="text-xs text-gray-500">Not contacted</span>
                            )}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <span className={`inline-flex px-3 py-1 text-xs font-bold rounded-full ${
                          enquiry.status === 'converted' ? 'bg-green-100 text-green-800' :
                          enquiry.status === 'followup' || enquiry.status === 'follow_up' ? 'bg-yellow-100 text-yellow-800' :
                          enquiry.status === 'new' ? 'bg-blue-100 text-blue-800' :
                              enquiry.status === 'in_progress' ? 'bg-purple-100 text-purple-800' :
                          'bg-gray-100 text-gray-800'
                        }`}>
                              {enquiry.status || 'New'}
                        </span>
                      </td>
                          <td className="px-6 py-4 whitespace-nowrap">
                            <span className={`inline-flex px-3 py-1 text-xs font-bold rounded-full ${
                              priority === 'high' ? 'bg-red-100 text-red-800' :
                              priority === 'medium' ? 'bg-yellow-100 text-yellow-800' :
                              'bg-gray-100 text-gray-800'
                            }`}>
                              {priority.charAt(0).toUpperCase() + priority.slice(1)}
                            </span>
                          </td>
                          <td className="px-6 py-4">
                            <div className="text-sm font-semibold text-gray-900">{dateFormatted}</div>
                            <div className="text-xs text-gray-600">{timeAgo}</div>
                          </td>
                          <td className="px-6 py-4 whitespace-nowrap">
                        <button
                          onClick={(e) => {
                            e.stopPropagation()
                                const enquiryId = enquiry.id || enquiry._id
                                if (enquiryId) {
                                  router.push(`/front-desk/enquiries?enquiry=${enquiryId}`)
                                }
                          }}
                              className="px-4 py-2 text-sm font-semibold text-gray-700 bg-gray-100 hover:bg-gray-200 rounded-lg transition-colors"
                        >
                              View
                        </button>
                      </td>
                    </tr>
                      )
                    })}
                  {enquiries.length === 0 && (
                    <tr>
                      <td colSpan={6} className="px-6 py-8 text-center text-sm text-gray-600 font-medium">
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

function ClickableStatCard({ title, value, icon: Icon, color, onClick }: any) {
  const colorMap: Record<string, { iconColor: string; orb: string }> = {
    blue: { iconColor: '#3B82F6', orb: 'gradient-orb-blue' },
    orange: { iconColor: '#F59E0B', orb: 'gradient-orb-yellow' },
    green: { iconColor: '#10B981', orb: 'gradient-orb-green' },
    purple: { iconColor: '#8B5CF6', orb: 'gradient-orb-purple' }
  }
  const colors = colorMap[color] || colorMap.blue

  return (
    <div 
      onClick={onClick}
      className="stat-card-premium group cursor-pointer hover:scale-[1.03] transition-all duration-300 hover:shadow-2xl"
    >
      <div className={`absolute top-0 right-0 w-32 h-32 ${colors.orb} opacity-50 group-hover:opacity-70 transition-opacity`}></div>
      <div className="relative z-10">
        <div className="flex items-center justify-between mb-4">
          <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">{title}</p>
          <div className="stat-icon group-hover:scale-110 transition-transform" style={{ background: `linear-gradient(135deg, ${colors.iconColor}30 0%, ${colors.iconColor}20 100%)`, border: `1px solid ${colors.iconColor}30` }}>
            <Icon className={`h-6 w-6`} style={{ color: colors.iconColor }} />
          </div>
        </div>
        <div className="stat-number mb-3 flex items-center gap-2">
          {value}
          <ArrowRight className="h-5 w-5 opacity-0 group-hover:opacity-100 transition-opacity" style={{ color: colors.iconColor }} />
        </div>
      </div>
    </div>
  )
}

function QuickActions({ router }: any) {
  const actions = [
    { label: "Attendance (eSSL)", href: "/front-desk/attendance", icon: CheckCircle },
    { label: "Manage Enquiries", href: "/front-desk/enquiries", icon: ClipboardList },
    { label: "Slot Bookings", href: "/front-desk/bookings", icon: Calendar },
    { label: "PT Booking", href: "/front-desk/bookings?service=pt", icon: Dumbbell },
    { label: "Massage Booking", href: "/front-desk/bookings?service=massage", icon: Waves },
    { label: "View All Members", href: "/admin/members", icon: Users },
    { label: "Membership Expiry", href: "/front-desk/membership-expiry", icon: Calendar },
    { label: "Buddy Referrals", href: "/front-desk/buddy-referrals", icon: UserPlus },
    { label: "Birthday / Anniversary", href: "/front-desk/birthday-wishes", icon: Gift },
    { label: "Call Assignment", href: "/front-desk/call-assignment", icon: Phone },
    { label: "Monthly Service Call", href: "/front-desk/monthly-service-call", icon: MessageSquare },
    { label: "Receipts", href: "/front-desk/receipts", icon: FileText },
    { label: "Workout Card", href: "/front-desk/workout-card", icon: Dumbbell },
    { label: "PT Record Card", href: "/front-desk/pt-record-card", icon: FileText },
  ]

  return (
    <div className="glass-card-premium p-3">
      <h2 className="text-base font-black text-gray-900 mb-3">Quick Actions</h2>
      <div className="grid grid-cols-1 sm:grid-cols-2 gap-2">
        {actions.map((action) => (
          <button 
            key={action.href}
            onClick={() => router.push(action.href)} 
            className="action-card-premium text-left p-2 flex items-center gap-2 hover:scale-[1.02] transition-transform"
          >
            <action.icon className="h-4 w-4 text-[#87CEEB] flex-shrink-0" />
            <span className="font-bold text-[10px] text-gray-900 leading-tight">{action.label}</span>
          </button>
        ))}
      </div>
    </div>
  )
}

function RecentActivity({ activities, onMarkAllAsRead, onClearAll, onNotificationClick }: { 
  activities: Array<{ text: string; time: string; type?: string; read?: boolean; id?: string }>; 
  onMarkAllAsRead?: () => void;
  onClearAll?: () => void;
  onNotificationClick?: (id: string) => void;
}) {
  const unreadCount = activities.filter(a => a.type === 'notification' && !a.read).length
  const notificationCount = activities.filter(a => a.type === 'notification').length
  
  return (
    <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
      <div className="flex items-center justify-between mb-6">
        <h2 className="text-xl font-black text-gray-900 flex items-center gap-3">
          <div className="h-10 w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
            <Bell className="h-5 w-5 text-[#87CEEB]" />
          </div>
          Recent Activity & Notifications
        </h2>
        <div className="flex items-center gap-3">
          {notificationCount > 0 && onClearAll && (
            <button
              type="button"
              onClick={onClearAll}
              className="text-sm font-bold text-red-500 hover:text-red-600 transition-colors"
            >
              Clear all
            </button>
          )}
          {unreadCount > 0 && onMarkAllAsRead && (
            <button
              type="button"
              onClick={onMarkAllAsRead}
              className="text-sm font-bold text-gray-900 hover:text-[#87CEEB] transition-colors"
            >
              Mark all as read
            </button>
          )}
        </div>
      </div>
      <div className="space-y-3">
        {activities.length > 0 ? (
          activities.map((activity, index) => (
            <ActivityItem 
              key={activity.id || index} 
              text={activity.text} 
              time={activity.time} 
              type={activity.type}
              read={activity.read}
              id={activity.id}
              onNotificationClick={onNotificationClick}
            />
          ))
        ) : (
          <div className="text-center py-8">
            <Bell className="h-12 w-12 text-gray-400 mx-auto mb-3" />
            <p className="text-sm text-gray-600 font-medium">No recent activity</p>
          </div>
        )}
      </div>
    </div>
  )
}

function ActivityItem({ text, time, type, read, id, onNotificationClick }: { text: string; time: string; type?: string; read?: boolean; id?: string; onNotificationClick?: (id: string) => void }) {
  const isNotification = type === 'notification'
  const isUnread = isNotification && !read
  
  const handleClick = () => {
    if (isNotification && id && onNotificationClick && !read) {
      onNotificationClick(id)
    }
  }
  
  return (
    <div 
      onClick={handleClick}
      className={`glass-card-subtle flex items-start space-x-3 p-4 rounded-2xl border transition-all group cursor-pointer hover:shadow-lg ${
      isUnread ? 'border-[#87CEEB]/50 bg-[#87CEEB]/10' : 'border-white/50'
      }`}
    >
      <div className={`w-3 h-3 rounded-full mt-1.5 flex-shrink-0 shadow-lg group-hover:scale-125 transition-transform ${
        isUnread ? 'bg-[#87CEEB]' : 'bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8]'
      }`}></div>
      <div className="flex-1 min-w-0">
        <p className={`text-sm font-bold group-hover:text-[#87CEEB] transition-colors ${
          isUnread ? 'text-gray-900' : 'text-gray-700'
        }`}>{text}</p>
        <p className="text-xs text-gray-500 font-medium mt-0.5">{time}</p>
      </div>
      {isUnread && (
        <div className="flex-shrink-0">
          <span className="inline-block h-2 w-2 rounded-full bg-[#87CEEB] shadow-sm"></span>
        </div>
      )}
    </div>
  )
}

function PerformanceCard({ title, current, target, icon: Icon, color, isCurrency = false, onClick }: any) {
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
        <div className="stat-number mb-2">{displayValue}</div>
      </div>
    </div>
  )
}
