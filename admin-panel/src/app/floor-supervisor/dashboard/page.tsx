"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { floorSupervisorApi, staffApi } from "@/lib/services/api.service"
import { CheckCircle, Clock, Users, FileText, AlertCircle } from "lucide-react"

export default function FloorSupervisorDashboard() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [stats, setStats] = useState({
    pendingApprovals: 0,
    approvedToday: 0,
    totalTrainers: 0,
    activeLeaves: 0
  })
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
    
    const allowedRoles = ['operations', 'floor_supervisor', 'admin', 'super_admin', 'superadmin', 'pt_manager']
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
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status]) // Only depend on status

  const fetchStats = async () => {
    try {
      const [leaveApplicationsResponse, trainersResponse] = await Promise.all([
        floorSupervisorApi.getLeaveApplications(),
        staffApi.getAll({ role: 'trainer' })
      ])
      const leaveApplications = Array.isArray(leaveApplicationsResponse?.data) ? leaveApplicationsResponse.data : (Array.isArray(leaveApplicationsResponse) ? leaveApplicationsResponse : [])
      const trainers = Array.isArray(trainersResponse?.data) ? trainersResponse.data : (Array.isArray(trainersResponse) ? trainersResponse : [])
      
      const pending = leaveApplications.filter((leave: any) => 
        leave.status === "pending" && !leave.first_approval
      )
      
      const approvedToday = leaveApplications.filter((leave: any) => {
        if (!leave.first_approved_at && !leave.firstApprovedAt) return false
        const approvedDate = new Date(leave.first_approved_at || leave.firstApprovedAt)
        const today = new Date()
        return approvedDate.toDateString() === today.toDateString()
      })

      const activeLeaves = leaveApplications.filter((leave: any) => 
        leave.status === "approved" && leave.first_approval && !leave.second_approval
      )

      setStats({
        pendingApprovals: pending.length,
        approvedToday: approvedToday.length,
        totalTrainers: trainers.filter((t: any) => t.role === "trainer").length,
        activeLeaves: activeLeaves.length
      })
    } catch (error) {
      console.error("Error:", error)
    }
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Floor Supervisor Dashboard</h1>
        <p className="text-base text-gray-600 font-semibold">
          Manage trainer leave approvals and floor operations
        </p>
      </div>
      
      {/* Stats Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        <StatCard 
          title="Pending Approvals" 
          value={stats.pendingApprovals} 
          icon={Clock} 
          color="orange"
          onClick={() => router.push("/floor-supervisor/leave-approvals")}
          />
        <StatCard 
          title="Approved Today" 
          value={stats.approvedToday} 
          icon={CheckCircle} 
          color="green"
        />
        <StatCard 
          title="Total Trainers" 
          value={stats.totalTrainers} 
          icon={Users} 
          color="blue"
          onClick={() => router.push("/floor-supervisor/trainers")}
        />
        <StatCard 
          title="Active Leaves" 
          value={stats.activeLeaves} 
          icon={AlertCircle} 
          color="purple"
        />
      </div>

      {/* Quick Actions & Recent Activity */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <QuickActions router={router} />
        <RecentActivity />
      </div>
    </div>
  )
}

function StatCard({ title, value, icon: Icon, color, onClick }: any) {
  const colorMap: Record<string, { iconColor: string; orb: string }> = {
    blue: { iconColor: '#3B82F6', orb: 'gradient-orb-blue' },
    orange: { iconColor: '#F59E0B', orb: 'gradient-orb-yellow' },
    green: { iconColor: '#10B981', orb: 'gradient-orb-green' },
    purple: { iconColor: '#8B5CF6', orb: 'gradient-orb-purple' }
  }
  const colors = colorMap[color] || colorMap.blue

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
        <div className="stat-number mb-3">{value}</div>
      </div>
    </div>
  )
}

function QuickActions({ router }: any) {
  return (
    <div className="glass-card-premium p-6">
      <h2 className="text-xl font-black text-gray-900 mb-6">Quick Actions</h2>
      <div className="space-y-3">
        <button 
          onClick={() => router.push("/floor-supervisor/leave-approvals")} 
          className="action-card-premium w-full text-left"
        >
          <span className="font-bold text-sm text-gray-900">Review Leave Applications</span>
        </button>
        <button 
          onClick={() => router.push("/floor-supervisor/trainers")} 
          className="action-card-premium w-full text-left"
        >
          <span className="font-bold text-sm text-gray-900">View Trainers</span>
        </button>
        <button 
          onClick={() => router.push("/floor-supervisor/reports")} 
          className="action-card-premium w-full text-left"
        >
          <span className="font-bold text-sm text-gray-900">Generate Reports</span>
        </button>
      </div>
    </div>
  )
}

function RecentActivity() {
  return (
    <div className="glass-card-premium p-6">
      <h2 className="text-xl font-black text-gray-900 mb-6">Recent Activity</h2>
      <div className="space-y-4">
        <ActivityItem text="Leave application approved for John Doe" time="2 hours ago" />
        <ActivityItem text="New leave request from Sarah Smith" time="4 hours ago" />
        <ActivityItem text="Leave application approved for Mike Johnson" time="1 day ago" />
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

