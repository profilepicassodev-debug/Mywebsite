"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi, inbodyApi } from "@/lib/services/api.service"
import { Users, Calendar, FileText, Package, Activity } from "lucide-react"

export default function NutritionistDashboard() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [stats, setStats] = useState({
    pendingMembers: 0,
    todayAppointments: 0,
    pendingApprovals: 0,
    lowStock: 0,
    todayInBodyMeasurements: 0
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
    
    const allowedRoles = ['nutritionist', 'admin', 'super_admin', 'superadmin']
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
      const [pendingResponse, appointmentsResponse, supplementsResponse, inbodyStatsResponse, plansResponse] = await Promise.all([
        nutritionistApi.getPendingMembers(),
        nutritionistApi.getAppointments(),
        nutritionistApi.getSupplementStock(),
        inbodyApi.getStats(),
        nutritionistApi.getNutritionPlans({ status: 'pending' }).catch(() => ({ data: [] }))
      ])
      const pending = Array.isArray(pendingResponse?.data) ? pendingResponse.data : (Array.isArray(pendingResponse) ? pendingResponse : [])
      const appointments = Array.isArray(appointmentsResponse?.data) ? appointmentsResponse.data : (Array.isArray(appointmentsResponse) ? appointmentsResponse : [])
      const supplements = Array.isArray(supplementsResponse?.data) ? supplementsResponse.data : (Array.isArray(supplementsResponse) ? supplementsResponse : [])
      const inbodyStats = inbodyStatsResponse?.data || inbodyStatsResponse || {}
      const plans = Array.isArray(plansResponse?.data) ? plansResponse.data : (Array.isArray(plansResponse) ? plansResponse : [])
      
      const today = new Date().toISOString().split('T')[0]
      setStats({
        pendingMembers: pending.length,
        todayAppointments: appointments.filter((a: any) => (a.appointment_date || a.appointmentDate)?.startsWith(today)).length,
        pendingApprovals: plans.filter((p: any) => !p.approved || p.status === 'pending').length,
        lowStock: supplements.filter((s: any) => (s.quantity || 0) <= (s.reorder_level || s.reorderLevel || 0)).length,
        todayInBodyMeasurements: inbodyStats.today_measurements || 0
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
        <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Nutritionist Dashboard</h1>
        <p className="text-base text-gray-600 font-semibold">
          Members, appointments, and nutrition plans overview
          {session?.user?.role === 'admin' && (session?.user as any)?.location_name && (
            <span className="ml-2 text-sm text-[#87CEEB] font-bold">
              • {(session?.user as any)?.location_name}
            </span>
          )}
        </p>
      </div>
      
      {/* Stats Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-5 gap-6 mb-8">
        <StatCard title="Pending Members" value={stats.pendingMembers} icon={Users} color="blue" />
        <StatCard title="Today's Appointments" value={stats.todayAppointments} icon={Calendar} color="green" />
        <StatCard title="Today's InBody BC" value={stats.todayInBodyMeasurements} icon={Activity} color="purple" />
        <StatCard title="Pending Approvals" value={stats.pendingApprovals} icon={FileText} color="orange" />
        <StatCard title="Low Stock Items" value={stats.lowStock} icon={Package} color="red" />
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
    green: { iconColor: '#10B981', orb: 'gradient-orb-green' },
    orange: { iconColor: '#F59E0B', orb: 'gradient-orb-yellow' },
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

function QuickActions({ router }: any) {
  return (
    <div className="glass-card-premium p-6">
      <h2 className="text-xl font-black text-gray-900 mb-6">Quick Actions</h2>
      <div className="space-y-3">
        <button onClick={() => router.push("/admin/inbody")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">InBody BC Measurements</span>
        </button>
        <button onClick={() => router.push("/nutritionist/pending-members")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">Pending Members</span>
        </button>
        <button onClick={() => router.push("/nutritionist/appointments")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">Appointments</span>
        </button>
        <button onClick={() => router.push("/nutritionist/bc-counselling")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">BC Counselling</span>
        </button>
        <button onClick={() => router.push("/nutritionist/supplements")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">Supplements</span>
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
        <ActivityItem text="Plan approved for John Doe" time="10 min ago" />
        <ActivityItem text="BC counselling completed" time="30 min ago" />
        <ActivityItem text="Supplement sold: Whey Protein" time="1 hour ago" />
        <ActivityItem text="New appointment scheduled" time="2 hours ago" />
      </div>
    </div>
  )
}

function ActivityItem({ text, time }: any) {
  return (
    <div className="glass-card-premium p-4 flex items-start space-x-3">
      <div className="w-3 h-3 bg-gradient-to-br from-[#10B981] to-[#059669] rounded-full mt-1 flex-shrink-0 shadow-lg"></div>
      <div className="flex-1">
        <p className="text-sm font-black text-gray-900">{text}</p>
        <p className="text-xs text-gray-600 font-semibold mt-1">{time}</p>
      </div>
    </div>
  )
}
