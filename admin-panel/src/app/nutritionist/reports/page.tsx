"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi } from "@/lib/services/api.service"
import { FileText, Download, Users, Activity } from "lucide-react"

export default function NutritionReportsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [reports, setReports] = useState({
    newMembers: 0,
    nonMemberBC: 0,
    totalPlans: 0,
    pendingApprovals: 0
  })
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "nutritionist") {
      router.push("/login")
      return
    }
    fetchReports()
  }, [session, status, router])

  const fetchReports = async () => {
    try {
      setLoading(true)
      const [newMembersResponse, plansResponse, pendingPlansResponse] = await Promise.all([
        nutritionistApi.getReports(),
        nutritionistApi.getNutritionPlansForFollowUp(),
        nutritionistApi.getPendingMembers()
      ])
      const newMembers = Array.isArray(newMembersResponse?.data) ? newMembersResponse.data : (Array.isArray(newMembersResponse) ? newMembersResponse : [])
      const plans = Array.isArray(plansResponse?.data) ? plansResponse.data : (Array.isArray(plansResponse) ? plansResponse : [])
      const pendingPlans = Array.isArray(pendingPlansResponse?.data) ? pendingPlansResponse.data : (Array.isArray(pendingPlansResponse) ? pendingPlansResponse : [])
      
      setReports({
        newMembers: newMembers.length,
        nonMemberBC: 0, // TODO: Would need separate endpoint
        totalPlans: plans.length,
        pendingApprovals: pendingPlans.length
      })
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch reports")
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Nutrition Department Reports</h1>
        <p className="text-base text-gray-600 font-semibold">
          View nutrition department statistics and reports
        </p>
      </div>

      {/* Stats Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        <StatCard title="New Members" value={reports.newMembers} icon={Users} color="blue" />
        <StatCard title="Non-Member BC" value={reports.nonMemberBC} icon={Activity} color="orange" />
        <StatCard title="Total Plans" value={reports.totalPlans} icon={FileText} color="green" />
        <StatCard title="Pending Approvals" value={reports.pendingApprovals} icon={FileText} color="red" />
      </div>

      {/* Report Actions */}
      <div className="glass-card-premium p-6">
        <h2 className="text-xl font-black text-gray-900 mb-6">Report Actions</h2>
        <div className="space-y-3">
          <button className="action-card-premium w-full flex items-center justify-between">
            <span className="font-bold text-sm text-gray-900">New Members Report</span>
            <Download className="h-4 w-4 text-gray-600" />
          </button>
          <button className="action-card-premium w-full flex items-center justify-between">
            <span className="font-bold text-sm text-gray-900">Non-Member BC Report</span>
            <Download className="h-4 w-4 text-gray-600" />
          </button>
          <button className="action-card-premium w-full flex items-center justify-between">
            <span className="font-bold text-sm text-gray-900">Nutrition Plans Report</span>
            <Download className="h-4 w-4 text-gray-600" />
          </button>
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
    red: { iconColor: '#EF4444', orb: 'gradient-orb-red' }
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

