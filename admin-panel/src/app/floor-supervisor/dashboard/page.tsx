"use client"

import { useEffect, useState } from "react"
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

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "floor_supervisor") {
      router.push("/login")
      return
    }
    fetchStats()
  }, [session, status, router])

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
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="mb-8">
          <h1 className="text-3xl font-bold">Floor Supervisor Dashboard</h1>
          <p className="text-gray-600 dark:text-gray-400 mt-2">
            Manage trainer leave approvals and floor operations
          </p>
        </div>
        
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
          <StatCard 
            title="Pending Approvals" 
            value={stats.pendingApprovals} 
            icon={<Clock className="h-6 w-6" />} 
            color="orange"
            onClick={() => router.push("/floor-supervisor/leave-approvals")}
          />
          <StatCard 
            title="Approved Today" 
            value={stats.approvedToday} 
            icon={<CheckCircle className="h-6 w-6" />} 
            color="green"
          />
          <StatCard 
            title="Total Trainers" 
            value={stats.totalTrainers} 
            icon={<Users className="h-6 w-6" />} 
            color="blue"
            onClick={() => router.push("/floor-supervisor/trainers")}
          />
          <StatCard 
            title="Active Leaves" 
            value={stats.activeLeaves} 
            icon={<AlertCircle className="h-6 w-6" />} 
            color="purple"
          />
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          <QuickActions router={router} />
          <RecentActivity />
        </div>
      </div>
    </div>
  )
}

function StatCard({ title, value, icon, color, onClick }: any) {
  const colors = {
    blue: "bg-blue-500",
    orange: "bg-orange-500",
    green: "bg-green-500",
    purple: "bg-purple-500"
  }

  return (
    <div 
      className={`bg-white dark:bg-gray-800 rounded-lg shadow p-6 ${onClick ? 'cursor-pointer hover:shadow-lg transition-shadow' : ''}`}
      onClick={onClick}
    >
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

function QuickActions({ router }: any) {
  return (
    <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
      <h2 className="text-xl font-semibold mb-4">Quick Actions</h2>
      <div className="space-y-3">
        <button 
          onClick={() => router.push("/floor-supervisor/leave-approvals")} 
          className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg transition-colors"
        >
          Review Leave Applications
        </button>
        <button 
          onClick={() => router.push("/floor-supervisor/trainers")} 
          className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg transition-colors"
        >
          View Trainers
        </button>
        <button 
          onClick={() => router.push("/floor-supervisor/reports")} 
          className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg transition-colors"
        >
          Generate Reports
        </button>
      </div>
    </div>
  )
}

function RecentActivity() {
  return (
    <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
      <h2 className="text-xl font-semibold mb-4">Recent Activity</h2>
      <div className="space-y-3">
        <ActivityItem text="Leave application approved for John Doe" time="2 hours ago" />
        <ActivityItem text="New leave request from Sarah Smith" time="4 hours ago" />
        <ActivityItem text="Leave application approved for Mike Johnson" time="1 day ago" />
      </div>
    </div>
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

