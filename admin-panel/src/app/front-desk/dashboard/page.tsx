"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { frontDeskApi, attendanceApi } from "@/lib/services/api.service"
import { Users, Phone, Calendar, CheckCircle, UserPlus, ClipboardList, ArrowRight } from "lucide-react"

export default function FrontDeskDashboard() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [stats, setStats] = useState({
    todayEnquiries: 0,
    pendingFollowups: 0,
    todayRegistrations: 0,
    todayAttendance: 0
  })

  useEffect(() => {
    if (status === "loading") return
    // Allow front_desk, admin, superadmin, super_admin roles
    const allowedRoles = ['front_desk', 'admin', 'superadmin', 'super_admin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchStats()
  }, [session, status, router])

  const fetchStats = async () => {
    try {
      const [enquiriesResponse, attendanceResponse] = await Promise.all([
        frontDeskApi.getEnquiries(),
        attendanceApi.getAll({ date: new Date().toISOString().split('T')[0] })
      ])
      const enquiries = Array.isArray(enquiriesResponse?.data) ? enquiriesResponse.data : (Array.isArray(enquiriesResponse) ? enquiriesResponse : [])
      const attendance = Array.isArray(attendanceResponse?.data) ? attendanceResponse.data : (Array.isArray(attendanceResponse) ? attendanceResponse : [])
      
      const today = new Date().toISOString().split('T')[0]
      setStats({
        todayEnquiries: enquiries.filter((e: any) => (e.created_at || e.createdAt)?.startsWith(today)).length,
        pendingFollowups: enquiries.filter((e: any) => e.status === "followup" || e.status === "follow_up").length,
        todayRegistrations: 5, // TODO: Get from registrations API
        todayAttendance: attendance.length
      })
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch dashboard stats")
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
        <StatCard title="Today's Attendance" value={stats.todayAttendance} icon={CheckCircle} color="purple" />
      </div>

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
    { label: "Manage Enquiries", href: "/front-desk/enquiries", icon: ClipboardList },
    { label: "View All Members", href: "/admin/members", icon: Users },
    { label: "Follow-up Calls", href: "/front-desk/follow-up", icon: Phone },
    { label: "Service Calls", href: "/front-desk/service-calls", icon: Phone },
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
