"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { ptManagerApi } from "@/lib/services/api.service"
import { Users, Calendar, MessageSquare, Package } from "lucide-react"

export default function PTManagerDashboard() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [stats, setStats] = useState({
    therapists: 0,
    todayAppointments: 0,
    pendingFeedback: 0,
    stockRequests: 0
  })

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "pt_manager") {
      router.push("/login")
      return
    }
    fetchStats()
  }, [session, status, router])

  const fetchStats = async () => {
    try {
      const [therapistsResponse, appointmentsResponse, feedbackResponse, requisitionsResponse] = await Promise.all([
        ptManagerApi.getMassageTherapists(),
        ptManagerApi.getAppointmentSlots(),
        ptManagerApi.getMassageFeedback(),
        ptManagerApi.getStockRequisition()
      ])
      const therapists = Array.isArray(therapistsResponse?.data) ? therapistsResponse.data : (Array.isArray(therapistsResponse) ? therapistsResponse : [])
      const appointments = Array.isArray(appointmentsResponse?.data) ? appointmentsResponse.data : (Array.isArray(appointmentsResponse) ? appointmentsResponse : [])
      const feedback = Array.isArray(feedbackResponse?.data) ? feedbackResponse.data : (Array.isArray(feedbackResponse) ? feedbackResponse : [])
      const requisitions = Array.isArray(requisitionsResponse?.data) ? requisitionsResponse.data : (Array.isArray(requisitionsResponse) ? requisitionsResponse : [])
      
      const today = new Date().toISOString().split('T')[0]
      setStats({
        therapists: therapists.length,
        todayAppointments: appointments.filter((a: any) => (a.date || a.appointment_date) === today).length,
        pendingFeedback: feedback.filter((f: any) => !f.reviewed).length,
        stockRequests: requisitions.filter((r: any) => r.status === "pending").length
      })
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch dashboard stats")
    }
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <h1 className="text-3xl font-bold mb-8">PT Manager Dashboard</h1>
        
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
          <StatCard title="Massage Therapists" value={stats.therapists} icon={<Users />} color="blue" />
          <StatCard title="Today's Appointments" value={stats.todayAppointments} icon={<Calendar />} color="green" />
          <StatCard title="Pending Feedback" value={stats.pendingFeedback} icon={<MessageSquare />} color="orange" />
          <StatCard title="Stock Requests" value={stats.stockRequests} icon={<Package />} color="purple" />
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          <QuickActions router={router} />
          <UpcomingAppointments />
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
        <button onClick={() => router.push("/pt-manager/therapists")} className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg">
          Manage Therapists
        </button>
        <button onClick={() => router.push("/pt-manager/appointments")} className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg">
          Appointment Slots
        </button>
        <button onClick={() => router.push("/pt-manager/feedback")} className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg">
          View Feedback
        </button>
        <button onClick={() => router.push("/pt-manager/stock")} className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg">
          Stock Requisition
        </button>
      </div>
    </div>
  )
}

function UpcomingAppointments() {
  return (
    <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
      <h2 className="text-xl font-semibold mb-4">Upcoming Appointments</h2>
      <div className="space-y-3">
        <AppointmentItem member="John Doe" therapist="Sarah" time="10:00 AM" />
        <AppointmentItem member="Jane Smith" therapist="Mike" time="11:30 AM" />
        <AppointmentItem member="Bob Wilson" therapist="Sarah" time="2:00 PM" />
        <AppointmentItem member="Alice Brown" therapist="Mike" time="4:00 PM" />
      </div>
    </div>
  )
}

function AppointmentItem({ member, therapist, time }: any) {
  return (
    <div className="flex items-center justify-between p-3 bg-gray-50 dark:bg-gray-700 rounded-lg">
      <div>
        <p className="text-sm font-medium">{member}</p>
        <p className="text-xs text-gray-500">Therapist: {therapist}</p>
      </div>
      <span className="text-sm font-semibold text-blue-600">{time}</span>
    </div>
  )
}
