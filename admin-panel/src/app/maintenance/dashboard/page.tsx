"use client"

import { useEffect, useState, useRef } from "react"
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
    
    const allowedRoles = ['maintenance', 'admin', 'super_admin', 'superadmin', 'operations']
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
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Maintenance Dashboard</h1>
        <p className="text-base text-gray-600 font-semibold">Vendors, reports, and maintenance tasks overview</p>
      </div>
      
      {/* Stats Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        <StatCard title="Vendors" value={stats.vendors} icon={Users} color="blue" />
        <StatCard title="Pending Reports" value={stats.pendingReports} icon={FileText} color="orange" />
        <StatCard title="Completed Today" value={stats.completedToday} icon={CheckSquare} color="green" />
        <StatCard title="Checklist Items" value={stats.checklistItems} icon={Wrench} color="purple" />
      </div>

      {/* Quick Actions & Recent Reports */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <QuickActions router={router} />
        <RecentReports />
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
  return (
    <div className="glass-card-premium p-6">
      <h2 className="text-xl font-black text-gray-900 mb-6">Quick Actions</h2>
      <div className="space-y-3">
        <button onClick={() => router.push("/maintenance/vendors")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">Manage Vendors</span>
        </button>
        <button onClick={() => router.push("/maintenance/reports")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">Maintenance Reports</span>
        </button>
        <button onClick={() => router.push("/maintenance/checklist")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">Daily Checklist</span>
        </button>
      </div>
    </div>
  )
}

function RecentReports() {
  return (
    <div className="glass-card-premium p-6">
      <h2 className="text-xl font-black text-gray-900 mb-6">Recent Reports</h2>
      <div className="space-y-4">
        <ReportItem issue="AC not working - Gym Floor" status="Pending" priority="High" />
        <ReportItem issue="Water leak - Washroom" status="In Progress" priority="High" />
        <ReportItem issue="Light bulb replacement" status="Completed" priority="Low" />
        <ReportItem issue="Equipment repair - Treadmill" status="Pending" priority="Medium" />
      </div>
    </div>
  )
}

function ReportItem({ issue, status, priority }: any) {
  const statusColors: Record<string, { bg: string; text: string; border: string }> = {
    Pending: { bg: "bg-yellow-100", text: "text-yellow-800", border: "border-yellow-200" },
    "In Progress": { bg: "bg-[#87CEEB]/20", text: "text-[#87CEEB]", border: "border-[#87CEEB]/30" },
    Completed: { bg: "bg-green-100", text: "text-green-800", border: "border-green-200" }
  }
  const statusColor = statusColors[status] || statusColors.Pending

  const priorityColors: Record<string, string> = {
    High: "text-red-600",
    Medium: "text-yellow-600",
    Low: "text-gray-600"
  }

  return (
    <div className="glass-card-premium p-4">
      <div className="flex items-start justify-between mb-2">
        <p className="text-sm font-black text-gray-900 flex-1">{issue}</p>
        <span className={`px-3 py-1.5 rounded-xl text-xs font-bold border-2 ml-3 ${statusColor.bg} ${statusColor.text} ${statusColor.border}`}>
          {status}
        </span>
      </div>
      <p className={`text-xs font-bold ${priorityColors[priority] || priorityColors.Low}`}>
        Priority: {priority}
      </p>
    </div>
  )
}
