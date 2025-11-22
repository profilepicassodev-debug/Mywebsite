"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi, attendanceApi, frontDeskApi } from "@/lib/services/api.service"
import { 
  Users, 
  Calendar, 
  DollarSign, 
  Activity, 
  TrendingUp, 
  UserPlus, 
  Clock,
  CheckCircle,
  AlertCircle,
  ArrowRight,
  Plus,
  CreditCard,
  Calendar as CalendarIcon
} from "lucide-react"
import { format } from 'date-fns'

interface DashboardStats {
  totalMembers: number;
  activeMembers: number;
  todayAttendance: number;
  monthlyRevenue: number;
  newEnquiries: number;
  pendingFollowups: number;
  recentActivity: Array<{
    id: string;
    type: 'checkin' | 'registration' | 'payment' | 'enquiry';
    title: string;
    description: string;
    timestamp: Date;
    user?: {
      name: string;
      avatar?: string;
    };
  }>;
  upcomingRenewals: Array<{
    id: string;
    memberName: string;
    planName: string;
    dueDate: Date;
  }>;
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
    recentActivity: [],
    upcomingRenewals: []
  })
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (status === "loading") return
    
    if (status === "unauthenticated") {
      router.push("/login")
      return
    }
    
    if (session?.user?.role !== "admin") {
      router.push("/login")
      return
    }
    
    fetchStats()
  }, [session, status, router])

  const fetchStats = async () => {
    try {
      const [membersResponse, attendanceResponse, enquiriesResponse] = await Promise.all([
        membersApi.getAll(),
        attendanceApi.getAll({ date: new Date().toISOString().split('T')[0] }),
        frontDeskApi.getEnquiries()
      ])
      const members = Array.isArray(membersResponse?.data) ? membersResponse.data : (Array.isArray(membersResponse) ? membersResponse : [])
      const attendance = Array.isArray(attendanceResponse?.data) ? attendanceResponse.data : (Array.isArray(attendanceResponse) ? attendanceResponse : [])
      const enquiries = Array.isArray(enquiriesResponse?.data) ? enquiriesResponse.data : (Array.isArray(enquiriesResponse) ? enquiriesResponse : [])

      // TODO: Add endpoints for recent-activity and upcoming-renewals
      setStats({
        totalMembers: members.length,
        activeMembers: members.filter((m: any) => m.status === "active").length,
        todayAttendance: attendance.length,
        monthlyRevenue: members.reduce((sum: number, m: any) => sum + (m.monthlyPayment || m.monthly_payment || 0), 0),
        newEnquiries: enquiries.filter((e: any) => e.status === "new").length,
        pendingFollowups: enquiries.filter((e: any) => e.status === "followup" || e.status === "follow_up").length,
        recentActivity: [], // TODO: Get from recent-activity API
        upcomingRenewals: [] // TODO: Get from upcoming-renewals API
      })
    } catch (error: any) {
      console.error("Error fetching stats:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch dashboard stats")
    } finally {
      setLoading(false)
    }
  }

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-screen">
        <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-blue-500"></div>
      </div>
    )
  }

  const quickActions = [
    {
      id: 'add-member',
      label: 'Add Member',
      icon: <UserPlus className="h-5 w-5" />,
      onClick: () => router.push('/admin/members/new')
    },
    {
      id: 'record-payment',
      label: 'Record Payment',
      icon: <CreditCard className="h-5 w-5" />,
      onClick: () => router.push('/admin/payments/new')
    },
    {
      id: 'checkin',
      label: 'Check-in Member',
      icon: <CheckCircle className="h-5 w-5" />,
      onClick: () => router.push('/admin/attendance/checkin')
    },
    {
      id: 'schedule',
      label: 'View Schedule',
      icon: <CalendarIcon className="h-5 w-5" />,
      onClick: () => router.push('/admin/classes/schedule')
    }
  ]

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        {/* Header */}
        <div className="mb-8">
          <h1 className="text-3xl font-bold text-gray-900 dark:text-white">Dashboard</h1>
          <p className="text-gray-600 dark:text-gray-400 mt-2">
            Welcome back, {session?.user?.name || session?.user?.email}. Here's what's happening today.
          </p>
        </div>

        {/* Quick Actions */}
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 mb-8">
          {quickActions.map((action) => (
            <button
              key={action.id}
              onClick={action.onClick}
              className="bg-white dark:bg-gray-800 p-4 rounded-lg shadow hover:shadow-md transition-shadow flex items-center space-x-3 text-left"
            >
              <div className="p-2 bg-blue-50 dark:bg-blue-900/30 rounded-lg text-blue-600 dark:text-blue-400">
                {action.icon}
              </div>
              <span className="font-medium text-gray-900 dark:text-white">
                {action.label}
              </span>
            </button>
          ))}
        </div>

        {/* Key Metrics */}
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6 mb-8">
          {/* Total Members */}
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-gray-500 dark:text-gray-400">Total Members</p>
                <p className="text-2xl font-semibold text-gray-900 dark:text-white">{stats.totalMembers}</p>
                <p className="text-sm text-gray-500 dark:text-gray-400 mt-1">
                  <span className="text-green-500 dark:text-green-400 font-medium">
                    +{Math.floor(stats.totalMembers * 0.12)}% 
                  </span>
                  from last month
                </p>
              </div>
              <div className="p-3 rounded-full bg-blue-100 dark:bg-blue-900/30">
                <Users className="h-6 w-6 text-blue-600 dark:text-blue-400" />
              </div>
            </div>
          </div>

          {/* Active Members */}
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-gray-500 dark:text-gray-400">Active Members</p>
                <p className="text-2xl font-semibold text-gray-900 dark:text-white">{stats.activeMembers}</p>
                <p className="text-sm text-gray-500 dark:text-gray-400 mt-1">
                  {Math.round((stats.activeMembers / stats.totalMembers) * 100) || 0}% of total
                </p>
              </div>
              <div className="p-3 rounded-full bg-green-100 dark:bg-green-900/30">
                <CheckCircle className="h-6 w-6 text-green-600 dark:text-green-400" />
              </div>
            </div>
          </div>

          {/* Today's Attendance */}
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-gray-500 dark:text-gray-400">Today's Attendance</p>
                <p className="text-2xl font-semibold text-gray-900 dark:text-white">{stats.todayAttendance}</p>
                <p className="text-sm text-gray-500 dark:text-gray-400 mt-1">
                  {stats.activeMembers > 0 ? 
                    `${Math.round((stats.todayAttendance / stats.activeMembers) * 100)}% of active members` : 
                    'No active members'}
                </p>
              </div>
              <div className="p-3 rounded-full bg-purple-100 dark:bg-purple-900/30">
                <Calendar className="h-6 w-6 text-purple-600 dark:text-purple-400" />
              </div>
            </div>
          </div>

          {/* Monthly Revenue */}
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-gray-500 dark:text-gray-400">Monthly Revenue</p>
                <p className="text-2xl font-semibold text-gray-900 dark:text-white">
                  ${stats.monthlyRevenue.toLocaleString()}
                </p>
                <p className="text-sm text-gray-500 dark:text-gray-400 mt-1">
                  <span className="text-green-500 dark:text-green-400 font-medium">
                    +8.2% 
                  </span>
                  from last month
                </p>
              </div>
              <div className="p-3 rounded-full bg-yellow-100 dark:bg-yellow-900/30">
                <DollarSign className="h-6 w-6 text-yellow-600 dark:text-yellow-400" />
              </div>
            </div>
          </div>

          {/* New Enquiries */}
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-gray-500 dark:text-gray-400">New Enquiries</p>
                <p className="text-2xl font-semibold text-gray-900 dark:text-white">{stats.newEnquiries}</p>
                <p className="text-sm text-gray-500 dark:text-gray-400 mt-1">
                  {stats.newEnquiries > 0 ? 'Needs follow up' : 'No new enquiries'}
                </p>
              </div>
              <div className="p-3 rounded-full bg-red-100 dark:bg-red-900/30">
                <AlertCircle className="h-6 w-6 text-red-600 dark:text-red-400" />
              </div>
            </div>
          </div>

          {/* Pending Follow-ups */}
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-gray-500 dark:text-gray-400">Pending Follow-ups</p>
                <p className="text-2xl font-semibold text-gray-900 dark:text-white">{stats.pendingFollowups}</p>
                <p className="text-sm text-gray-500 dark:text-gray-400 mt-1">
                  {stats.pendingFollowups > 0 ? 'Action required' : 'All caught up'}
                </p>
              </div>
              <div className="p-3 rounded-full bg-orange-100 dark:bg-orange-900/30">
                <Clock className="h-6 w-6 text-orange-600 dark:text-orange-400" />
              </div>
            </div>
          </div>
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
            <h2 className="text-xl font-semibold mb-4">Quick Actions</h2>
            <div className="space-y-3">
              <QuickActionButton onClick={() => router.push("/admin/staff")}>
                Manage Staff
              </QuickActionButton>
              <QuickActionButton onClick={() => router.push("/admin/members")}>
                View Members
              </QuickActionButton>
              <QuickActionButton onClick={() => router.push("/admin/reports")}>
                Generate Reports
              </QuickActionButton>
              <QuickActionButton onClick={() => router.push("/admin/settings")}>
                System Settings
              </QuickActionButton>
            </div>
          </div>

          <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
            <h2 className="text-xl font-semibold mb-4">Recent Activity</h2>
            <div className="space-y-3">
              <ActivityItem text="New member registered: John Doe" time="5 min ago" />
              <ActivityItem text="Payment received: ₹5000" time="15 min ago" />
              <ActivityItem text="Staff added: Jane Smith (Trainer)" time="1 hour ago" />
              <ActivityItem text="Enquiry converted to member" time="2 hours ago" />
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}

function StatCard({ title, value, icon, color }: any) {
  const colors = {
    blue: "bg-blue-500",
    green: "bg-green-500",
    purple: "bg-purple-500",
    yellow: "bg-yellow-500",
    indigo: "bg-indigo-500",
    red: "bg-red-500"
  }

  return (
    <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
      <div className="flex items-center justify-between">
        <div>
          <p className="text-sm text-gray-600 dark:text-gray-400">{title}</p>
          <p className="text-2xl font-bold mt-2">{value}</p>
        </div>
        <div className={`${colors[color as keyof typeof colors]} text-white p-3 rounded-lg`}>
          {icon}
        </div>
      </div>
    </div>
  )
}

function QuickActionButton({ children, onClick }: any) {
  return (
    <button
      onClick={onClick}
      className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg transition-colors"
    >
      {children}
    </button>
  )
}

function ActivityItem({ text, time }: any) {
  return (
    <div className="flex items-start space-x-3">
      <div className="w-2 h-2 bg-blue-500 rounded-full mt-2"></div>
      <div className="flex-1">
        <p className="text-sm">{text}</p>
        <p className="text-xs text-gray-500">{time}</p>
      </div>
    </div>
  )
}
