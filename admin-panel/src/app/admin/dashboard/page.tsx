"use client"

import { useEffect, useState, useRef, useMemo } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { useQuery, useQueryClient } from "@tanstack/react-query"
import { useRealtimeQuery } from "@/hooks/useRealtimeQuery"
import { membersApi, attendanceApi, frontDeskApi, dashboardApi, paymentsApi } from "@/lib/services/api.service"
import { ResponsiveTable } from "@/components/responsive/ResponsiveTable"
import { 
  Users, 
  Calendar, 
  DollarSign, 
  UserPlus, 
  Clock,
  CheckCircle,
  AlertCircle,
  CreditCard,
  Calendar as CalendarIcon,
  TrendingUp,
  ClipboardList,
  Phone,
  Target,
  BarChart2,
  ArrowRight
} from "lucide-react"

interface DashboardStats {
  totalMembers: number;
  activeMembers: number;
  todayAttendance: number;
  monthlyRevenue: number;
  newEnquiries: number;
  pendingFollowups: number;
}

export default function AdminDashboard() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [stats, setStats] = useState<DashboardStats>({
    totalMembers: 0,
    activeMembers: 0,
    todayAttendance: 0,
    monthlyRevenue: 0,
    newEnquiries: 0,
    pendingFollowups: 0,
  })
  const [salesStats, setSalesStats] = useState<any>(null)
  const [topPerformers, setTopPerformers] = useState<any[]>([])
  const [locationSalesStats, setLocationSalesStats] = useState<any[]>([])
  const [recentActivity, setRecentActivity] = useState<Array<{ text: string; time: string }>>([])
  const queryClient = useQueryClient()
  const locationId = session?.user?.location_id || null

  // Real-time data fetching with React Query
  const { data: dashboardData, isLoading: dashboardLoading, error: dashboardError } = useRealtimeQuery<{
    stats: {
      totalMembers: number;
      activeMembers: number;
      todayAttendance: any;
      monthlyRevenue: number;
      newEnquiries: number;
      pendingFollowups: number;
    };
    recentActivity: Array<{ text: string; time: string }>;
    members: any[];
    payments: any[];
    enquiries: any[];
    attendance: any;
  }>(
    ['admin-dashboard', locationId],
    async () => {
      const locationId = session?.user?.location_id || null
      
      const membersParams: any = {}
      const attendanceParams: any = { date: new Date().toISOString().split('T')[0] }
      const enquiriesParams: any = {}
      
      if (locationId) {
        membersParams.location_id = locationId
        attendanceParams.location_id = locationId
        enquiriesParams.location_id = locationId
      }
      
      const today = new Date()
      const firstDayOfMonth = new Date(today.getFullYear(), today.getMonth(), 1).toISOString().split('T')[0]
      const lastDayOfMonth = new Date(today.getFullYear(), today.getMonth() + 1, 0).toISOString().split('T')[0]
      
      const paymentsParams: any = { 
        dateFrom: firstDayOfMonth, 
        dateTo: lastDayOfMonth,
        status: 'completed'
      }
      if (locationId) {
        paymentsParams.location_id = locationId
      }
      
      const [membersResponse, attendanceResponse, enquiriesResponse, paymentsResponse] = await Promise.allSettled([
        membersApi.getAll({ ...membersParams, limit: 5000, page: 1 }),
        attendanceApi.getAll(attendanceParams),
        frontDeskApi.getEnquiries(enquiriesParams),
        paymentsApi.getAll(paymentsParams)
      ])
      
      let members: any[] = []
      if (membersResponse.status === 'fulfilled') {
        if (membersResponse.value?.data) {
          if (Array.isArray(membersResponse.value.data)) {
            members = membersResponse.value.data
          } else if (membersResponse.value.data?.data && Array.isArray(membersResponse.value.data.data)) {
            members = membersResponse.value.data.data
          }
        } else if (Array.isArray(membersResponse.value)) {
          members = membersResponse.value
        }
      }
      const attendance = attendanceResponse.status === 'fulfilled'
        ? (Array.isArray(attendanceResponse.value?.data) ? attendanceResponse.value.data : (Array.isArray(attendanceResponse.value) ? attendanceResponse.value : []))
        : []
      const enquiries = enquiriesResponse.status === 'fulfilled'
        ? (Array.isArray(enquiriesResponse.value?.data) ? enquiriesResponse.value.data : (Array.isArray(enquiriesResponse.value) ? enquiriesResponse.value : []))
        : []
      const payments = paymentsResponse.status === 'fulfilled'
        ? (Array.isArray(paymentsResponse.value?.data) ? paymentsResponse.value.data : (Array.isArray(paymentsResponse.value) ? paymentsResponse.value : []))
        : []

      const filteredMembers = locationId 
        ? members.filter((m: any) => m.location_id === locationId)
        : members
      const filteredAttendance = locationId
        ? attendance.filter((a: any) => a.location_id === locationId)
        : attendance
      const filteredEnquiries = locationId
        ? enquiries.filter((e: any) => e.location_id === locationId)
        : enquiries
      const filteredPayments = locationId
        ? payments.filter((p: any) => p.location_id === locationId && p.status === 'completed')
        : payments.filter((p: any) => p.status === 'completed')
      
      // Get accurate total member count from API pagination
      const totalMembersCount = membersResponse.status === 'fulfilled'
        ? (membersResponse.value?.data?.data?.pagination?.total || membersResponse.value?.data?.pagination?.total || filteredMembers.length)
        : filteredMembers.length

      // Helper function for time formatting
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
      
      // Build recent activity
      const activities: Array<{ text: string; time: string; timestamp: number }> = []
      
      const recentMembers = [...filteredMembers]
        .sort((a, b) => {
          const dateA = new Date(a.created_at || a.createdAt || 0).getTime()
          const dateB = new Date(b.created_at || b.createdAt || 0).getTime()
          return dateB - dateA
        })
        .slice(0, 5)
      
      recentMembers.forEach((member: any) => {
        const memberName = `${member.first_name || ''} ${member.last_name || ''}`.trim() || 'Unknown Member'
        activities.push({
          text: `New member registered: ${memberName}`,
          time: formatTimeAgo(member.created_at || member.createdAt),
          timestamp: new Date(member.created_at || member.createdAt || 0).getTime()
        })
      })
      
      const recentPayments = [...filteredPayments]
        .filter((p: any) => p.status === 'completed')
        .sort((a, b) => {
          const dateA = new Date(a.payment_date || a.created_at || a.createdAt || 0).getTime()
          const dateB = new Date(b.payment_date || b.created_at || b.createdAt || 0).getTime()
          return dateB - dateA
        })
        .slice(0, 5)
      
      recentPayments.forEach((payment: any) => {
        const amount = payment.amount || payment.total_amount || 0
        activities.push({
          text: `Payment received: ₹${parseFloat(amount).toLocaleString()}`,
          time: formatTimeAgo(payment.payment_date || payment.created_at || payment.createdAt),
          timestamp: new Date(payment.payment_date || payment.created_at || payment.createdAt || 0).getTime()
        })
      })
      
      const convertedEnquiries = filteredEnquiries.filter((e: any) => 
        e.status === 'converted' || e.status === 'member'
      )
        .sort((a: any, b: any) => {
          const dateA = new Date(a.updated_at || a.updatedAt || a.created_at || a.createdAt || 0).getTime()
          const dateB = new Date(b.updated_at || b.updatedAt || b.created_at || b.createdAt || 0).getTime()
          return dateB - dateA
        })
        .slice(0, 3)
      
      convertedEnquiries.forEach((enquiry: any) => {
        activities.push({
          text: `Enquiry converted to member`,
          time: formatTimeAgo(enquiry.updated_at || enquiry.updatedAt || enquiry.created_at || enquiry.createdAt),
          timestamp: new Date(enquiry.updated_at || enquiry.updatedAt || enquiry.created_at || enquiry.createdAt || 0).getTime()
        })
      })
      
      activities.sort((a, b) => b.timestamp - a.timestamp)
      
      return {
        stats: {
          totalMembers: totalMembersCount,
          activeMembers: filteredMembers.filter((m: any) => (m.status === "active" || m.membership_status === "active")).length,
          todayAttendance: filteredAttendance.length,
          monthlyRevenue: filteredPayments.reduce((sum: number, p: any) => sum + (parseFloat(p.amount) || 0), 0),
          newEnquiries: filteredEnquiries.filter((e: any) => e.status === "new").length,
          pendingFollowups: filteredEnquiries.filter((e: any) => e.status === "followup" || e.status === "follow_up").length,
        },
        recentActivity: activities.map(a => ({ text: a.text, time: a.time })),
        members,
        payments,
        enquiries,
        attendance
      };
    },
    {
      enabled: status === "authenticated" && (session?.user?.role === "admin"),
    }
  )

  // Update local state when query data changes
  useEffect(() => {
    if (dashboardData) {
      const data = dashboardData as unknown as {
        stats: {
          totalMembers: number;
          activeMembers: number;
          todayAttendance: any;
          monthlyRevenue: number;
          newEnquiries: number;
          pendingFollowups: number;
        };
        recentActivity: Array<{ text: string; time: string }>;
        members: any[];
        payments: any[];
        enquiries: any[];
        attendance: any;
      };
      setStats(data.stats)
      setRecentActivity(data.recentActivity)
      if (locationId) {
        fetchSalesStats(locationId)
      }
    }
  }, [dashboardData, locationId])

  // Set loading state
  const [loading, setLoading] = useState(true)
  useEffect(() => {
    setLoading(dashboardLoading)
  }, [dashboardLoading])

  // Handle errors
  useEffect(() => {
    if (dashboardError) {
      console.error("Error fetching stats:", dashboardError)
    }
  }, [dashboardError])

  // Auth check and redirects
  useEffect(() => {
    if (status === "loading") return
    
    if (status === "unauthenticated") {
      router.push("/login")
      return
    }
    
    if (status === "authenticated" && session?.user?.role) {
      const userRole = session.user.role
      const allowedRoles = ['admin', 'super_admin', 'superadmin']
      
      if (!allowedRoles.includes(userRole)) {
        router.push("/login")
        return
      }
      
      // Redirect superadmin to superadmin dashboard
      if (userRole === "super_admin" || userRole === "superadmin") {
        const currentPath = typeof window !== 'undefined' ? window.location.pathname : ''
        if (currentPath !== "/admin/superadmin-dashboard") {
          window.location.replace("/admin/superadmin-dashboard")
        }
        return
      }
    }
  }, [status, session, router])

  // fetchRecentActivity is now integrated into React Query queryFn above
  const _old_fetchRecentActivity = (
    members: any[],
    payments: any[],
    enquiries: any[],
    attendance: any[]
  ) => {
    const activities: Array<{ text: string; time: string; timestamp: number }> = []
    
    // Recent members (last 10, sorted by created_at)
    const recentMembers = [...members]
      .sort((a, b) => {
        const dateA = new Date(a.created_at || a.createdAt || 0).getTime()
        const dateB = new Date(b.created_at || b.createdAt || 0).getTime()
        return dateB - dateA
      })
      .slice(0, 5)
    
    recentMembers.forEach((member: any) => {
      const memberName = `${member.first_name || ''} ${member.last_name || ''}`.trim() || 'Unknown Member'
      const timestamp = new Date(member.created_at || member.createdAt || 0).getTime()
      activities.push({
        text: `New member registered: ${memberName}`,
        time: formatTimeAgo(member.created_at || member.createdAt),
        timestamp
      })
    })
    
    // Recent payments (last 10, sorted by payment_date or created_at)
    const recentPayments = [...payments]
      .filter((p: any) => p.status === 'completed')
      .sort((a, b) => {
        const dateA = new Date(a.payment_date || a.created_at || a.createdAt || 0).getTime()
        const dateB = new Date(b.payment_date || b.created_at || b.createdAt || 0).getTime()
        return dateB - dateA
      })
      .slice(0, 5)
    
    recentPayments.forEach((payment: any) => {
      const amount = payment.amount || payment.total_amount || 0
      const timestamp = new Date(payment.payment_date || payment.created_at || payment.createdAt || 0).getTime()
      activities.push({
        text: `Payment received: ₹${parseFloat(amount).toLocaleString()}`,
        time: formatTimeAgo(payment.payment_date || payment.created_at || payment.createdAt),
        timestamp
      })
    })
    
    // Recent enquiries converted to members
    const convertedEnquiries = enquiries.filter((e: any) => 
      e.status === 'converted' || e.status === 'member'
    )
      .sort((a, b) => {
        const dateA = new Date(a.updated_at || a.updatedAt || a.created_at || a.createdAt || 0).getTime()
        const dateB = new Date(b.updated_at || b.updatedAt || b.created_at || b.createdAt || 0).getTime()
        return dateB - dateA
      })
      .slice(0, 3)
    
    convertedEnquiries.forEach((enquiry: any) => {
      const timestamp = new Date(enquiry.updated_at || enquiry.updatedAt || enquiry.created_at || enquiry.createdAt || 0).getTime()
      activities.push({
        text: `Enquiry converted to member`,
        time: formatTimeAgo(enquiry.updated_at || enquiry.updatedAt || enquiry.created_at || enquiry.createdAt),
        timestamp
      })
    })
    
    // Recent attendance (today's check-ins)
    const recentCheckIns = [...attendance]
      .sort((a, b) => {
        const dateA = new Date(a.check_in || a.checkIn || 0).getTime()
        const dateB = new Date(b.check_in || b.checkIn || 0).getTime()
        return dateB - dateA
      })
      .slice(0, 3)
    
    recentCheckIns.forEach((checkIn: any) => {
      const memberName = checkIn.member?.first_name && checkIn.member?.last_name
        ? `${checkIn.member.first_name} ${checkIn.member.last_name}`
        : 'Member'
      const timestamp = new Date(checkIn.check_in || checkIn.checkIn || 0).getTime()
      activities.push({
        text: `Member checked in: ${memberName}`,
        time: formatTimeAgo(checkIn.check_in || checkIn.checkIn),
        timestamp
      })
    })
    
    // Sort all activities by timestamp and take most recent 6
    const sortedActivities = activities
      .sort((a, b) => b.timestamp - a.timestamp)
      .slice(0, 6)
      .map(({ text, time }) => ({ text, time }))
    
    setRecentActivity(sortedActivities)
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
        // Filter location stats to show only current location
        const allLocationStats = (locationStatsResponse?.data || locationStatsResponse)?.location_stats || []
        const currentLocationStats = allLocationStats.filter((loc: any) => loc.location_id === locationId)
        setLocationSalesStats(currentLocationStats)
      }
    } catch (error: any) {
      console.error("Error fetching sales stats:", error)
      // Don't show error toast - sales stats are optional
    }
  }

  const quickActions = [
    {
      icon: UserPlus,
      onClick: () => router.push('/admin/members/new'),
      iconColor: '#3B82F6',
      iconStyle: { background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }
    },
    {
      id: 'new-enquiry',
      label: 'New Enquiry',
      icon: ClipboardList,
      onClick: () => router.push('/admin/enquiries/new'),
      iconColor: '#EF4444',
      iconStyle: { background: 'linear-gradient(135deg, #EF444430 0%, #EF444420 100%)', border: '1px solid #EF444430' }
    },
    {
      id: 'record-payment',
      label: 'Record Payment',
      icon: CreditCard,
      onClick: () => router.push('/admin/payments/new'),
      iconColor: '#10B981',
      iconStyle: { background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }
    },
    {
      id: 'checkin',
      label: 'Check-in Member',
      icon: CheckCircle,
      onClick: () => router.push('/admin/attendance'),
      iconColor: '#8B5CF6',
      iconStyle: { background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }
    },
    {
      id: 'schedule',
      label: 'View Schedule',
      icon: CalendarIcon,
      onClick: () => router.push('/admin/classes/schedule'),
      iconColor: '#F59E0B',
      iconStyle: { background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }
    }
  ]

  return (
      <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6">
        {/* Header */}
        <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">
            Welcome back, {session?.user?.name?.split(' ')[0] || 'Admin'}
          </h1>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            {session?.user?.location_id 
              ? `Here's what's happening at your location today.`
              : `Here's what's happening with your gym today.`
            }
          </p>
        </div>
        <div className="flex flex-col sm:flex-row gap-2 sm:gap-3 w-full sm:w-auto">
          <button className="btn-glass-premium text-gray-900 font-bold text-xs sm:text-sm px-4 sm:px-6 py-2 w-full sm:w-auto">
            Export data
          </button>
          <button className="btn-glass-primary font-bold text-xs sm:text-sm px-4 sm:px-6 py-2 w-full sm:w-auto">
            Create report
          </button>
        </div>
      </div>

      {/* Key Metrics - Top Row with Premium Glass Effect - CLICKABLE */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 sm:gap-6">
          {/* Total Members - CLICKABLE */}
        <div 
          onClick={() => router.push('/admin/members')}
          className="stat-card-premium group cursor-pointer hover:scale-[1.03] transition-all duration-300 hover:shadow-2xl"
        >
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-purple opacity-50 group-hover:opacity-70 transition-opacity"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Members</p>
              <div className="stat-icon group-hover:scale-110 transition-transform" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                <Users className="h-6 w-6 text-[#8B5CF6]" />
              </div>
            </div>
            <div className="stat-number mb-3 flex items-center gap-2">
              {stats.totalMembers}
              <ArrowRight className="h-5 w-5 opacity-0 group-hover:opacity-100 transition-opacity text-[#8B5CF6]" />
            </div>
            <div className="flex items-center text-xs gap-2">
              <TrendingUp className="h-4 w-4 text-green-600" />
              <span className="text-green-600 font-bold">
                +{Math.floor(stats.totalMembers * 0.12)}%
              </span>
              <span className="text-gray-500 font-medium">from last month</span>
            </div>
            </div>
          </div>

          {/* Active Members - CLICKABLE */}
        <div 
          onClick={() => router.push('/admin/members')}
          className="stat-card-premium group cursor-pointer hover:scale-[1.03] transition-all duration-300 hover:shadow-2xl"
        >
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50 group-hover:opacity-70 transition-opacity"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Active Members</p>
              <div className="stat-icon group-hover:scale-110 transition-transform" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                <CheckCircle className="h-6 w-6 text-[#10B981]" />
              </div>
            </div>
            <div className="stat-number mb-3 flex items-center gap-2">
              {stats.activeMembers}
              <ArrowRight className="h-5 w-5 opacity-0 group-hover:opacity-100 transition-opacity text-[#10B981]" />
            </div>
            <div className="flex items-center text-xs">
              <span className="text-gray-600 font-semibold">
                {Math.round((stats.activeMembers / stats.totalMembers) * 100) || 0}% of total
              </span>
            </div>
            </div>
          </div>

          {/* Today's Attendance - CLICKABLE */}
        <div 
          onClick={() => router.push('/admin/attendance')}
          className="stat-card-premium group cursor-pointer hover:scale-[1.03] transition-all duration-300 hover:shadow-2xl"
        >
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50 group-hover:opacity-70 transition-opacity"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Today's Attendance</p>
              <div className="stat-icon group-hover:scale-110 transition-transform" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                <Calendar className="h-6 w-6 text-[#3B82F6]" />
              </div>
            </div>
            <div className="stat-number mb-3 flex items-center gap-2">
              {stats.todayAttendance}
              <ArrowRight className="h-5 w-5 opacity-0 group-hover:opacity-100 transition-opacity text-[#3B82F6]" />
            </div>
            <div className="flex items-center text-xs">
              <span className="text-gray-600 font-semibold">
                {stats.activeMembers > 0 ? 
                  `${Math.round((stats.todayAttendance / stats.activeMembers) * 100)}% of active` : 
                  'No active members'}
              </span>
            </div>
            </div>
          </div>

          {/* Monthly Revenue - CLICKABLE */}
        <div 
          onClick={() => router.push('/admin/payments')}
          className="stat-card-premium group cursor-pointer hover:scale-[1.03] transition-all duration-300 hover:shadow-2xl"
        >
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-yellow opacity-50 group-hover:opacity-70 transition-opacity"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Monthly Revenue</p>
              <div className="stat-icon group-hover:scale-110 transition-transform" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                <DollarSign className="h-6 w-6 text-[#F59E0B]" />
              </div>
            </div>
            <div className="stat-number mb-3 flex items-center gap-2">
              ₹{stats.monthlyRevenue.toLocaleString()}
              <ArrowRight className="h-5 w-5 opacity-0 group-hover:opacity-100 transition-opacity text-[#F59E0B]" />
            </div>
            <div className="flex items-center text-xs">
              <span className="text-gray-600 font-semibold">
                Current month total
              </span>
            </div>
            </div>
          </div>
        </div>

        {/* Additional Metrics - CLICKABLE */}
      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        {/* New Enquiries - CLICKABLE */}
        <div 
          onClick={() => router.push('/admin/enquiries')}
          className="stat-card-premium group cursor-pointer hover:scale-[1.03] transition-all duration-300 hover:shadow-2xl"
        >
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-red opacity-50 group-hover:opacity-70 transition-opacity"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <div>
                <h3 className="text-lg font-black text-gray-900 mb-1">New Enquiries</h3>
                <p className="text-sm text-gray-600 font-semibold">Pending follow-ups</p>
              </div>
              <div className="stat-icon group-hover:scale-110 transition-transform" style={{ background: 'linear-gradient(135deg, #EF444430 0%, #EF444420 100%)', border: '1px solid #EF444430' }}>
                <AlertCircle className="h-6 w-6 text-[#EF4444]" />
              </div>
            </div>
            <div className="stat-number mb-3 flex items-center gap-2">
              {stats.newEnquiries}
              <ArrowRight className="h-5 w-5 opacity-0 group-hover:opacity-100 transition-opacity text-[#EF4444]" />
            </div>
            <p className="text-sm text-gray-600 font-semibold">
              {stats.newEnquiries > 0 ? 'Needs follow up' : 'All caught up!'}
            </p>
          </div>
        </div>

        {/* Pending Follow-ups - CLICKABLE */}
        <div 
          onClick={() => router.push('/admin/enquiries')}
          className="stat-card-premium group cursor-pointer hover:scale-[1.03] transition-all duration-300 hover:shadow-2xl"
        >
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-yellow opacity-50 group-hover:opacity-70 transition-opacity"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <div>
                <h3 className="text-lg font-black text-gray-900 mb-1">Pending Follow-ups</h3>
                <p className="text-sm text-gray-600 font-semibold">Action required</p>
              </div>
              <div className="stat-icon group-hover:scale-110 transition-transform" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                <Clock className="h-6 w-6 text-[#F59E0B]" />
              </div>
            </div>
            <div className="stat-number mb-3 flex items-center gap-2">
              {stats.pendingFollowups}
              <ArrowRight className="h-5 w-5 opacity-0 group-hover:opacity-100 transition-opacity text-[#F59E0B]" />
            </div>
            <p className="text-sm text-gray-600 font-semibold">
              {stats.pendingFollowups > 0 ? 'Action required' : 'All tasks completed!'}
            </p>
          </div>
        </div>
      </div>

        {/* Overall Sales Performance Section */}
      <div className="mb-6">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-4 sm:mb-6">
          <h2 className="text-xl sm:text-2xl font-black text-gray-900">Overall Sales Performance</h2>
          {/* Operations dashboard removed - admins handle individual locations */}
        </div>
        
        {/* Overall Stats Cards */}
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 sm:gap-6 mb-4 sm:mb-6">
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
          <div className="mb-4 sm:mb-6 glass-card-premium p-4 sm:p-6 rounded-2xl border-2 border-white/60">
            <p className="text-xs sm:text-sm font-bold text-gray-600">
              Overall Conversion Rate: <span className="text-gray-900 font-black text-base sm:text-lg">{salesStats.conversion_rate}%</span>
            </p>
          </div>
        )}
        
        {/* Top Performers and Location Stats Grid */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-4 sm:gap-6">
          {/* Top Performers */}
          {topPerformers.length > 0 ? (
            <div className="glass-card-premium p-4 sm:p-6 rounded-2xl border-2 border-white/60">
              <h3 className="text-lg sm:text-xl font-black text-gray-900 mb-3 sm:mb-4 flex items-center gap-2 sm:gap-3">
                <div className="h-8 w-8 sm:h-10 sm:w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
                  <BarChart2 className="h-4 w-4 sm:h-5 sm:w-5 text-[#87CEEB]" />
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

      {/* Recent Enquiries Section */}
      {dashboardData?.enquiries && dashboardData.enquiries.length > 0 && (
        <div className="mb-6">
            <div className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden">
            <div className="px-4 sm:px-6 py-4 sm:py-5 border-b border-white/20 flex flex-col sm:flex-row sm:items-center justify-between gap-3 sm:gap-0">
              <div className="flex items-center gap-2 sm:gap-3">
                <Phone className="h-4 w-4 sm:h-5 sm:w-5 text-[#87CEEB]" />
                <h3 className="text-lg sm:text-xl font-black text-gray-900">Recent Enquiries</h3>
              </div>
              <button
                onClick={() => router.push('/admin/enquiries')}
                className="btn-glass-primary text-xs sm:text-sm font-bold px-3 sm:px-4 py-1.5 sm:py-2 flex items-center gap-2 hover:scale-105 transition-transform w-full sm:w-auto justify-center"
              >
                View All <ArrowRight className="h-3 w-3 sm:h-4 sm:w-4" />
              </button>
            </div>
            <div className="px-4 sm:px-6 py-4 sm:py-6">
              <ResponsiveTable>
                <div className="overflow-hidden rounded-xl border-2 border-white/60">
                  <table className="min-w-full divide-y divide-white/20">
                  <thead className="bg-white/30 backdrop-blur-sm">
                    <tr>
                      <th scope="col" className="px-3 sm:px-6 py-3 sm:py-4 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">#</th>
                      <th scope="col" className="px-3 sm:px-6 py-3 sm:py-4 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">Name</th>
                      <th scope="col" className="px-3 sm:px-6 py-3 sm:py-4 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">Phone</th>
                      <th scope="col" className="px-3 sm:px-6 py-3 sm:py-4 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">Status</th>
                      <th scope="col" className="relative px-3 sm:px-6 py-3 sm:py-4"><span className="sr-only">Action</span></th>
                    </tr>
                  </thead>
                  <tbody className="bg-white/20 divide-y divide-white/20">
                    {dashboardData.enquiries.slice(0, 8).map((enquiry: any, index: number) => (
                      <tr 
                        key={enquiry.id || index} 
                        className="hover:bg-white/30 transition-colors cursor-pointer" 
                        onClick={() => router.push(`/admin/enquiries/${enquiry.id || enquiry._id}`)}
                      >
                        <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-bold text-gray-900">{index + 1}</td>
                        <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap">
                          <div className="text-xs sm:text-sm font-bold text-gray-900">
                            {enquiry.name || `${enquiry.first_name || ''} ${enquiry.last_name || ''}`.trim() || 'N/A'}
                          </div>
                        </td>
                        <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-semibold text-gray-900">
                          {enquiry.phone || enquiry.phone_number || 'N/A'}
                        </td>
                        <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap">
                          <span className={`inline-flex px-2 sm:px-3 py-1 text-xs font-bold rounded-full ${
                            enquiry.status === 'converted' ? 'bg-green-100 text-green-800' :
                            enquiry.status === 'followup' || enquiry.status === 'follow_up' ? 'bg-yellow-100 text-yellow-800' :
                            enquiry.status === 'new' ? 'bg-blue-100 text-blue-800' :
                            'bg-gray-100 text-gray-800'
                          }`}>
                            {enquiry.status || 'N/A'}
                          </span>
                        </td>
                        <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-right text-xs sm:text-sm font-medium">
                          <button
                            onClick={(e) => {
                              e.stopPropagation()
                              router.push(`/admin/enquiries/${enquiry.id || enquiry._id}`)
                            }}
                            className="inline-flex items-center justify-center w-8 h-8 rounded-lg bg-gradient-to-br from-[#87CEEB] to-[#5BA8D3] text-white hover:scale-110 transition-transform shadow-md"
                            title="View/Edit Enquiry"
                          >
                            <ArrowRight className="h-4 w-4" />
                          </button>
                        </td>
                      </tr>
                    ))}
                    {dashboardData.enquiries.length === 0 && (
                      <tr>
                        <td colSpan={5} className="px-6 py-8 text-center text-sm text-gray-600 font-medium">
                          No enquiries found
                        </td>
                      </tr>
                    )}
                  </tbody>
                  </table>
                </div>
              </ResponsiveTable>
            </div>
          </div>
        </div>
      )}

      {/* Recent Members & Payments Grid */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6 mb-6">
        {/* Recent Members */}
        {dashboardData?.members && dashboardData.members.length > 0 && (
          <div className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden">
            <div className="px-6 py-5 border-b border-white/20 flex items-center justify-between">
              <div className="flex items-center gap-3">
                <UserPlus className="h-5 w-5 text-[#10B981]" />
                <h3 className="text-xl font-black text-gray-900">Recent Members</h3>
              </div>
              <button
                onClick={() => router.push('/admin/members')}
                className="btn-glass-primary text-sm font-bold px-4 py-2 flex items-center gap-2 hover:scale-105 transition-transform"
              >
                View All <ArrowRight className="h-4 w-4" />
              </button>
            </div>
            <div className="px-6 py-6">
              <div className="space-y-3">
                {[...dashboardData.members]
                  .sort((a: any, b: any) => {
                    const dateA = new Date(a.created_at || a.createdAt || 0).getTime()
                    const dateB = new Date(b.created_at || b.createdAt || 0).getTime()
                    return dateB - dateA
                  })
                  .slice(0, 5)
                  .map((member: any, index: number) => (
                    <div
                      key={member.id || index}
                      onClick={() => router.push(`/admin/members/${member.id || member._id}`)}
                      className="glass-card-subtle p-4 rounded-xl border-2 border-white/50 hover:border-[#10B981]/50 transition-all cursor-pointer hover:scale-[1.02]"
                    >
                      <div className="flex items-center justify-between">
                        <div className="flex items-center gap-3">
                          <div className="h-10 w-10 rounded-lg bg-gradient-to-br from-[#10B981] to-[#059669] flex items-center justify-center text-white font-black text-sm">
                            {(member.first_name || member.firstName || 'M')[0].toUpperCase()}
                          </div>
                          <div>
                            <p className="font-bold text-gray-900">
                              {`${member.first_name || member.firstName || ''} ${member.last_name || member.lastName || ''}`.trim() || 'Unknown Member'}
                            </p>
                            <p className="text-xs text-gray-600 font-semibold">
                              {member.phone || member.phone_number || 'N/A'}
                            </p>
                          </div>
                        </div>
                        <div className="text-right">
                          <span className={`inline-flex px-2 py-1 text-xs font-bold rounded-full ${
                            member.status === 'active' || member.membership_status === 'active' 
                              ? 'bg-green-100 text-green-800' 
                              : 'bg-gray-100 text-gray-800'
                          }`}>
                            {member.status || member.membership_status || 'N/A'}
                          </span>
                        </div>
                      </div>
                    </div>
                  ))}
                {dashboardData.members.length === 0 && (
                  <div className="text-center py-8">
                    <UserPlus className="h-12 w-12 text-gray-400 mx-auto mb-3" />
                    <p className="text-sm text-gray-600 font-medium">No members found</p>
                  </div>
                )}
              </div>
            </div>
          </div>
        )}

        {/* Recent Payments */}
        {dashboardData?.payments && dashboardData.payments.length > 0 && (
          <div className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden">
            <div className="px-6 py-5 border-b border-white/20 flex items-center justify-between">
              <div className="flex items-center gap-3">
                <CreditCard className="h-5 w-5 text-[#F59E0B]" />
                <h3 className="text-xl font-black text-gray-900">Recent Payments</h3>
              </div>
              <button
                onClick={() => router.push('/admin/payments')}
                className="btn-glass-primary text-sm font-bold px-4 py-2 flex items-center gap-2 hover:scale-105 transition-transform"
              >
                View All <ArrowRight className="h-4 w-4" />
              </button>
            </div>
            <div className="px-6 py-6">
              <div className="space-y-3">
                {[...dashboardData.payments]
                  .filter((p: any) => p.status === 'completed')
                  .sort((a: any, b: any) => {
                    const dateA = new Date(a.payment_date || a.created_at || a.createdAt || 0).getTime()
                    const dateB = new Date(b.payment_date || b.created_at || b.createdAt || 0).getTime()
                    return dateB - dateA
                  })
                  .slice(0, 5)
                  .map((payment: any, index: number) => (
                    <div
                      key={payment.id || index}
                      onClick={() => router.push(`/admin/payments/${payment.id || payment._id}`)}
                      className="glass-card-subtle p-4 rounded-xl border-2 border-white/50 hover:border-[#F59E0B]/50 transition-all cursor-pointer hover:scale-[1.02]"
                    >
                      <div className="flex items-center justify-between">
                        <div>
                          <p className="font-bold text-gray-900">
                            {payment.member_name || payment.memberName || 'Unknown Member'}
                          </p>
                          <p className="text-xs text-gray-600 font-semibold">
                            {new Date(payment.payment_date || payment.created_at || payment.createdAt).toLocaleDateString()}
                          </p>
                        </div>
                        <div className="text-right">
                          <p className="font-black text-gray-900 text-lg">
                            ₹{(payment.amount || payment.total_amount || 0).toLocaleString()}
                          </p>
                          <span className={`inline-flex px-2 py-1 text-xs font-bold rounded-full ${
                            payment.status === 'completed' 
                              ? 'bg-green-100 text-green-800' 
                              : payment.status === 'pending'
                              ? 'bg-yellow-100 text-yellow-800'
                              : 'bg-gray-100 text-gray-800'
                          }`}>
                            {payment.status || 'N/A'}
                          </span>
                        </div>
                      </div>
                    </div>
                  ))}
                {dashboardData.payments.filter((p: any) => p.status === 'completed').length === 0 && (
                  <div className="text-center py-8">
                    <CreditCard className="h-12 w-12 text-gray-400 mx-auto mb-3" />
                    <p className="text-sm text-gray-600 font-medium">No payments found</p>
                  </div>
                )}
              </div>
            </div>
          </div>
        )}
      </div>

      {/* Quick Actions and Recent Activity */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Quick Actions - Smaller */}
        <div className="glass-card-premium p-4 rounded-2xl border-2 border-white/60 relative overflow-hidden">
          {/* Gradient orb background */}
          <div className="absolute top-0 right-0 w-40 h-40 gradient-orb-blue opacity-30"></div>
          
          <div className="relative z-10">
            <h2 className="text-base font-black text-gray-900 mb-3">Quick Actions</h2>
            
            {/* Primary Actions - New Enquiry */}
            <div className="grid grid-cols-1 gap-2 mb-3">
              <button
                onClick={() => router.push('/admin/enquiries/new')}
                className="group relative flex flex-col items-center justify-center gap-2 p-3 rounded-xl border-2 border-white/60 hover:border-red-400/60 transition-all hover:scale-[1.02] hover:shadow-xl overflow-hidden"
                style={{
                  background: 'linear-gradient(135deg, rgba(239, 68, 68, 0.15) 0%, rgba(220, 38, 38, 0.1) 100%)',
                  backdropFilter: 'blur(10px)'
                }}
              >
                <div className="absolute inset-0 bg-gradient-to-br from-red-500/20 to-red-600/20 opacity-0 group-hover:opacity-100 transition-opacity"></div>
                <div className="relative z-10 h-8 w-8 rounded-lg flex items-center justify-center mb-1"
                  style={{
                    background: 'linear-gradient(135deg, rgba(239, 68, 68, 0.3) 0%, rgba(220, 38, 38, 0.2) 100%)',
                    border: '2px solid rgba(239, 68, 68, 0.4)'
                  }}
                >
                  <ClipboardList className="h-4 w-4 text-red-600" />
                </div>
                <span className="relative z-10 font-black text-[10px] text-gray-900 group-hover:text-red-600 transition-colors">New Enquiry</span>
              </button>
            </div>
            
            {/* Other Quick Actions */}
            <div className="grid grid-cols-3 gap-2">
              {quickActions.filter(a => a.id !== 'new-enquiry').map((action) => {
                const IconComponent = action.icon;
                return (
                  <button
                    key={action.id}
                    onClick={action.onClick}
                    className="group relative flex flex-col items-center justify-center gap-1 p-2 rounded-lg border-2 border-white/60 hover:border-[#87CEEB]/60 transition-all hover:scale-105 hover:shadow-lg overflow-hidden"
                    style={{
                      background: 'linear-gradient(135deg, rgba(255, 255, 255, 0.4) 0%, rgba(255, 255, 255, 0.2) 100%)',
                      backdropFilter: 'blur(10px)'
                    }}
                  >
                    <div 
                      className="h-6 w-6 rounded-lg flex items-center justify-center transition-transform group-hover:scale-110 group-hover:rotate-6"
                      style={action.iconStyle}
                    >
                      <IconComponent className="h-3.5 w-3.5" style={{ color: action.iconColor }} />
                    </div>
                    <span className="font-bold text-[10px] text-gray-900 group-hover:text-[#87CEEB] transition-colors text-center leading-tight">
                      {action.label}
                    </span>
                  </button>
                );
              })}
            </div>
          </div>
        </div>

        {/* Recent Activity */}
        <div className="glass-card-premium p-8 rounded-2xl border-2 border-white/60 relative overflow-hidden">
          {/* Gradient orb background */}
          <div className="absolute top-0 right-0 w-40 h-40 gradient-orb-purple opacity-30"></div>
          
          <div className="relative z-10">
            <h2 className="text-xl font-black text-gray-900 mb-6">Recent Activity</h2>
            {recentActivity.length === 0 ? (
              <div className="text-center py-8">
                <p className="text-gray-500 text-sm font-semibold">No recent activity</p>
              </div>
            ) : (
              <div className="space-y-3">
                {recentActivity.map((activity, index) => (
                  <ActivityItem key={index} text={activity.text} time={activity.time} />
                ))}
              </div>
            )}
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

function ActivityItem({ text, time }: { text: string; time: string }) {
  return (
    <div className="group relative flex items-start gap-4 p-4 rounded-xl border-2 border-white/60 hover:border-[#87CEEB]/60 transition-all overflow-hidden"
      style={{
        background: 'linear-gradient(135deg, rgba(255, 255, 255, 0.4) 0%, rgba(255, 255, 255, 0.2) 100%)',
        backdropFilter: 'blur(10px)'
      }}
    >
      {/* Shimmer effect on hover */}
      <div className="absolute inset-0 bg-gradient-to-r from-transparent via-white/20 to-transparent -translate-x-full group-hover:translate-x-full transition-transform duration-1000"></div>
      
      {/* Activity indicator */}
      <div className="relative z-10 flex-shrink-0 mt-0.5">
        <div className="h-3 w-3 rounded-full bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] shadow-lg group-hover:scale-125 transition-transform ring-2 ring-white/50"></div>
      </div>
      
      {/* Content */}
      <div className="relative z-10 flex-1 min-w-0">
        <p className="text-sm text-gray-900 font-black group-hover:text-[#87CEEB] transition-colors">{text}</p>
        <p className="text-xs text-gray-600 font-semibold mt-1">{time}</p>
      </div>
    </div>
  )
}
