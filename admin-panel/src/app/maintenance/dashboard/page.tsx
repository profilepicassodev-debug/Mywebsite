"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { maintenanceApi } from "@/lib/services/api.service"
import { Wrench, FileText, Users, CheckSquare } from "lucide-react"

export default function MaintenanceDashboard() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [stats, setStats] = useState({
    vendors: 0,
    pendingReports: 0,
    completedToday: 0,
    checklistItems: 0
  })

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "maintenance") {
      router.push("/login")
      return
    }
    fetchStats()
  }, [session, status, router])

  const fetchStats = async () => {
    try {
      const [vendorsResponse, reportsResponse, checklistResponse] = await Promise.all([
        maintenanceApi.getVendors(),
        maintenanceApi.getReports(),
        maintenanceApi.getChecklist()
      ])
      const vendors = Array.isArray(vendorsResponse?.data) ? vendorsResponse.data : (Array.isArray(vendorsResponse) ? vendorsResponse : [])
      const reports = Array.isArray(reportsResponse?.data) ? reportsResponse.data : (Array.isArray(reportsResponse) ? reportsResponse : [])
      const checklist = Array.isArray(checklistResponse?.data) ? checklistResponse.data : (Array.isArray(checklistResponse) ? checklistResponse : [])
      
      setStats({
        vendors: vendors.length,
        pendingReports: reports.filter((r: any) => r.status === "pending").length,
        completedToday: reports.filter((r: any) => r.status === "completed").length,
        checklistItems: checklist.length
      })
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch dashboard stats")
    }
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <h1 className="text-3xl font-bold mb-8">Maintenance Dashboard</h1>
        
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
          <StatCard title="Vendors" value={stats.vendors} icon={<Users />} color="blue" />
          <StatCard title="Pending Reports" value={stats.pendingReports} icon={<FileText />} color="orange" />
          <StatCard title="Completed Today" value={stats.completedToday} icon={<CheckSquare />} color="green" />
          <StatCard title="Checklist Items" value={stats.checklistItems} icon={<Wrench />} color="purple" />
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          <QuickActions router={router} />
          <RecentReports />
        </div>
      </div>
    </div>
  )
}

function StatCard({ title, value, icon, color }: any) {
  const colors = {
    blue: "bg-blue-500",
    orange: "bg-orange-500",
    green: "bg-green-500",
    purple: "bg-purple-500"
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

function QuickActions({ router }: any) {
  return (
    <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
      <h2 className="text-xl font-semibold mb-4">Quick Actions</h2>
      <div className="space-y-3">
        <button onClick={() => router.push("/maintenance/vendors")} className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg">
          Manage Vendors
        </button>
        <button onClick={() => router.push("/maintenance/reports")} className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg">
          Maintenance Reports
        </button>
        <button onClick={() => router.push("/maintenance/checklist")} className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg">
          Daily Checklist
        </button>
      </div>
    </div>
  )
}

function RecentReports() {
  return (
    <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
      <h2 className="text-xl font-semibold mb-4">Recent Reports</h2>
      <div className="space-y-3">
        <ReportItem issue="AC not working - Gym Floor" status="Pending" priority="High" />
        <ReportItem issue="Water leak - Washroom" status="In Progress" priority="High" />
        <ReportItem issue="Light bulb replacement" status="Completed" priority="Low" />
        <ReportItem issue="Equipment repair - Treadmill" status="Pending" priority="Medium" />
      </div>
    </div>
  )
}

function ReportItem({ issue, status, priority }: any) {
  const statusColors = {
    Pending: "text-orange-600 bg-orange-100",
    "In Progress": "text-blue-600 bg-blue-100",
    Completed: "text-green-600 bg-green-100"
  }

  const priorityColors = {
    High: "text-red-600",
    Medium: "text-yellow-600",
    Low: "text-gray-600"
  }

  return (
    <div className="p-3 bg-gray-50 dark:bg-gray-700 rounded-lg">
      <div className="flex items-center justify-between mb-1">
        <p className="text-sm font-medium">{issue}</p>
        <span className={`px-2 py-1 rounded-full text-xs ${statusColors[status as keyof typeof statusColors]}`}>
          {status}
        </span>
      </div>
      <p className={`text-xs ${priorityColors[priority as keyof typeof priorityColors]}`}>
        Priority: {priority}
      </p>
    </div>
  )
}
