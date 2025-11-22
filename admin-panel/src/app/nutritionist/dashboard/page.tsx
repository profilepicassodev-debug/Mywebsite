"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi } from "@/lib/services/api.service"
import { Users, Calendar, FileText, Package } from "lucide-react"

export default function NutritionistDashboard() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [stats, setStats] = useState({
    pendingMembers: 0,
    todayAppointments: 0,
    pendingApprovals: 0,
    lowStock: 0
  })

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "nutritionist") {
      router.push("/login")
      return
    }
    fetchStats()
  }, [session, status, router])

  const fetchStats = async () => {
    try {
      const [pendingResponse, appointmentsResponse, plansResponse, supplementsResponse] = await Promise.all([
        nutritionistApi.getPendingMembers(),
        nutritionistApi.getAppointments(),
        nutritionistApi.getNutritionPlansForFollowUp(),
        nutritionistApi.getSupplementStock()
      ])
      const pending = Array.isArray(pendingResponse?.data) ? pendingResponse.data : (Array.isArray(pendingResponse) ? pendingResponse : [])
      const appointments = Array.isArray(appointmentsResponse?.data) ? appointmentsResponse.data : (Array.isArray(appointmentsResponse) ? appointmentsResponse : [])
      const plans = Array.isArray(plansResponse?.data) ? plansResponse.data : (Array.isArray(plansResponse) ? plansResponse : [])
      const supplements = Array.isArray(supplementsResponse?.data) ? supplementsResponse.data : (Array.isArray(supplementsResponse) ? supplementsResponse : [])
      
      const today = new Date().toISOString().split('T')[0]
      setStats({
        pendingMembers: pending.length,
        todayAppointments: appointments.filter((a: any) => (a.appointment_date || a.appointmentDate)?.startsWith(today)).length,
        pendingApprovals: plans.filter((p: any) => !p.approved).length,
        lowStock: supplements.filter((s: any) => (s.quantity || 0) <= (s.reorder_level || s.reorderLevel || 0)).length
      })
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch dashboard stats")
    }
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <h1 className="text-3xl font-bold mb-8">Nutritionist Dashboard</h1>
        
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
          <StatCard title="Pending Members" value={stats.pendingMembers} icon={<Users />} color="blue" />
          <StatCard title="Today's Appointments" value={stats.todayAppointments} icon={<Calendar />} color="green" />
          <StatCard title="Pending Approvals" value={stats.pendingApprovals} icon={<FileText />} color="orange" />
          <StatCard title="Low Stock Items" value={stats.lowStock} icon={<Package />} color="red" />
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          <QuickActions router={router} />
          <RecentActivity />
        </div>
      </div>
    </div>
  )
}

function StatCard({ title, value, icon, color }: any) {
  const colors = {
    blue: "bg-blue-500",
    green: "bg-green-500",
    orange: "bg-orange-500",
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

function QuickActions({ router }: any) {
  return (
    <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
      <h2 className="text-xl font-semibold mb-4">Quick Actions</h2>
      <div className="space-y-3">
        <button onClick={() => router.push("/nutritionist/pending-members")} className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg">
          Pending Members
        </button>
        <button onClick={() => router.push("/nutritionist/appointments")} className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg">
          Appointments
        </button>
        <button onClick={() => router.push("/nutritionist/bc-counselling")} className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg">
          BC Counselling
        </button>
        <button onClick={() => router.push("/nutritionist/supplements")} className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg">
          Supplements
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
    <div className="flex items-start space-x-3">
      <div className="w-2 h-2 bg-green-500 rounded-full mt-2"></div>
      <div className="flex-1">
        <p className="text-sm">{text}</p>
        <p className="text-xs text-gray-500">{time}</p>
      </div>
    </div>
  )
}
