"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { trainerApi } from "@/lib/services/api.service"
import { Users, Target, Calendar, TrendingUp } from "lucide-react"

export default function TrainerDashboard() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [stats, setStats] = useState({
    activePT: 0,
    expiringPT: 0,
    monthlyTarget: 0,
    achieved: 0
  })

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "trainer") {
      router.push("/login")
      return
    }
    fetchStats()
  }, [session, status, router])

  const fetchStats = async () => {
    try {
      const [activePTResponse, expiringPTResponse, targetsResponse] = await Promise.all([
        trainerApi.getActivePT(),
        trainerApi.getExpiringPT(),
        trainerApi.getPTTarget()
      ])
      const activePT = Array.isArray(activePTResponse?.data) ? activePTResponse.data : (Array.isArray(activePTResponse) ? activePTResponse : [])
      const expiringPT = Array.isArray(expiringPTResponse?.data) ? expiringPTResponse.data : (Array.isArray(expiringPTResponse) ? expiringPTResponse : [])
      const targets = Array.isArray(targetsResponse?.data) ? targetsResponse.data : (Array.isArray(targetsResponse) ? targetsResponse : [])
      
      setStats({
        activePT: activePT.length,
        expiringPT: expiringPT.length,
        monthlyTarget: targets[0]?.target || targets[0]?.target_month || 20,
        achieved: targets[0]?.achieved || 12
      })
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch dashboard stats")
    }
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <h1 className="text-3xl font-bold mb-8">Trainer Dashboard</h1>
        
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
          <StatCard title="Active PT Sessions" value={stats.activePT} icon={<Users />} color="blue" />
          <StatCard title="Expiring Soon" value={stats.expiringPT} icon={<Calendar />} color="orange" />
          <StatCard title="Monthly Target" value={stats.monthlyTarget} icon={<Target />} color="green" />
          <StatCard title="Achieved" value={stats.achieved} icon={<TrendingUp />} color="purple" />
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          <QuickActions router={router} />
          <TargetProgress stats={stats} />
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
        <button onClick={() => router.push("/trainer/profile")} className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg">
          My Profile
        </button>
        <button onClick={() => router.push("/trainer/pt-sessions")} className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg">
          PT Sessions
        </button>
        <button onClick={() => router.push("/trainer/leave")} className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg">
          Apply for Leave
        </button>
        <button onClick={() => router.push("/trainer/targets")} className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg">
          View Targets
        </button>
      </div>
    </div>
  )
}

function TargetProgress({ stats }: any) {
  const percentage = (stats.achieved / stats.monthlyTarget) * 100

  return (
    <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
      <h2 className="text-xl font-semibold mb-4">Monthly Target Progress</h2>
      <div className="space-y-4">
        <div>
          <div className="flex justify-between mb-2">
            <span>Progress</span>
            <span className="font-semibold">{stats.achieved} / {stats.monthlyTarget}</span>
          </div>
          <div className="w-full bg-gray-200 rounded-full h-4">
            <div className="bg-green-500 h-4 rounded-full" style={{ width: `${percentage}%` }}></div>
          </div>
          <p className="text-sm text-gray-600 mt-2">{percentage.toFixed(0)}% completed</p>
        </div>
      </div>
    </div>
  )
}
