"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { trainerApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Users, Target, Calendar, TrendingUp, MapPin } from "lucide-react"
import { DashboardLoader } from "@/components/dashboard-loader"

export default function TrainerDashboard() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [stats, setStats] = useState({
    activePT: 0,
    expiringPT: 0,
    monthlyTarget: 0,
    achieved: 0
  })
  const [loading, setLoading] = useState(true)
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
    
    const allowedRoles = ['trainer', 'admin', 'super_admin', 'superadmin', 'pt_manager'] // Operations manager removed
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
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [activePTResponse, expiringPTResponse, targetsResponse] = await Promise.all([
        trainerApi.getActivePT(locationParams),
        trainerApi.getExpiringPT(locationParams),
        trainerApi.getPTTarget(locationParams)
      ])
      let activePT = Array.isArray(activePTResponse?.data) ? activePTResponse.data : (Array.isArray(activePTResponse) ? activePTResponse : [])
      let expiringPT = Array.isArray(expiringPTResponse?.data) ? expiringPTResponse.data : (Array.isArray(expiringPTResponse) ? expiringPTResponse : [])
      let targets = Array.isArray(targetsResponse?.data) ? targetsResponse.data : (Array.isArray(targetsResponse) ? targetsResponse : [])
      
      // Client-side filtering as fallback
      if (userLocationId) {
        activePT = activePT.filter((pt: any) => pt.location_id === userLocationId)
        expiringPT = expiringPT.filter((pt: any) => pt.location_id === userLocationId)
        targets = targets.filter((t: any) => t.location_id === userLocationId)
      }
      
      setStats({
        activePT: activePT.length,
        expiringPT: expiringPT.length,
        monthlyTarget: targets[0]?.target || targets[0]?.target_month || 20,
        achieved: targets[0]?.achieved || 12
      })
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch dashboard stats")
    } finally {
      setLoading(false)
    }
  }

  return (
    <DashboardLoader isLoading={loading}>
      <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <div className="flex items-center gap-3 mb-2">
          <h1 className="text-3xl font-black text-gray-900 tracking-tight">Trainer Dashboard</h1>
          {userLocationName && (
            <span className="glass-badge flex items-center gap-1.5 px-3 py-1 rounded-full text-sm font-bold">
              <MapPin size={14} className="text-gray-600" />
              <span className="text-gray-900">{userLocationName}</span>
            </span>
          )}
        </div>
        <p className="text-base text-gray-600 font-semibold">PT sessions and performance overview</p>
      </div>
      
      {/* Stats Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        <StatCard title="Active PT Sessions" value={stats.activePT} icon={Users} color="blue" />
        <StatCard title="Expiring Soon" value={stats.expiringPT} icon={Calendar} color="orange" />
        <StatCard title="Monthly Target" value={stats.monthlyTarget} icon={Target} color="green" />
        <StatCard title="Achieved" value={stats.achieved} icon={TrendingUp} color="purple" />
      </div>

      {/* Quick Actions & Target Progress */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <QuickActions router={router} />
        <TargetProgress stats={stats} />
      </div>
      </div>
    </DashboardLoader>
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
        <button onClick={() => router.push("/trainer/profile")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">My Profile</span>
        </button>
        <button onClick={() => router.push("/trainer/pt-sessions")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">PT Sessions</span>
        </button>
        <button onClick={() => router.push("/trainer/leave")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">Apply for Leave</span>
        </button>
        <button onClick={() => router.push("/trainer/targets")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">View Targets</span>
        </button>
      </div>
    </div>
  )
}

function TargetProgress({ stats }: any) {
  const percentage = (stats.achieved / stats.monthlyTarget) * 100

  return (
    <div className="glass-card-premium p-6">
      <h2 className="text-xl font-semibold text-white mb-4">Monthly Target Progress</h2>
      <div>
        <div className="flex justify-between items-center mb-2">
          <span className="text-sm font-bold text-gray-600">Progress</span>
          <span className="text-sm font-black text-gray-900">{stats.achieved} / {stats.monthlyTarget}</span>
        </div>
        <div className="glass-card-premium p-1">
          <div className="h-4 rounded-xl bg-gradient-to-r from-[#10B981] to-[#059669] transition-all" style={{ width: `${Math.min(percentage, 100)}%` }}></div>
        </div>
        <p className="text-sm text-gray-600 font-semibold mt-3">{percentage.toFixed(0)}% completed</p>
      </div>
    </div>
  )
}
