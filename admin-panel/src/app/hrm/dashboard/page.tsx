"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { hrmApi } from "@/lib/services/api.service"
import { FileText, Users, DollarSign, AlertCircle } from "lucide-react"

export default function HRMDashboard() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [stats, setStats] = useState({
    offerLetters: 0,
    appointmentLetters: 0,
    salaryRecords: 0,
    pendingActions: 0
  })

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || (session?.user?.role !== "admin" && session?.user?.role !== "super_admin")) {
      router.push("/login")
      return
    }
    fetchStats()
  }, [session, status, router])

  const fetchStats = async () => {
    try {
      const [offersResponse, appointmentsResponse, salariesResponse] = await Promise.all([
        hrmApi.getOfferLetters(),
        hrmApi.getAppointmentLetters(),
        hrmApi.getSalary()
      ])
      const offers = Array.isArray(offersResponse?.data) ? offersResponse.data : (Array.isArray(offersResponse) ? offersResponse : [])
      const appointments = Array.isArray(appointmentsResponse?.data) ? appointmentsResponse.data : (Array.isArray(appointmentsResponse) ? appointmentsResponse : [])
      const salaries = Array.isArray(salariesResponse?.data) ? salariesResponse.data : (Array.isArray(salariesResponse) ? salariesResponse : [])
      
      setStats({
        offerLetters: offers.length,
        appointmentLetters: appointments.length,
        salaryRecords: salaries.length,
        pendingActions: 0 // TODO: Calculate from pending items
      })
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch dashboard stats")
    }
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="mb-8">
          <h1 className="text-3xl font-bold">HRM Dashboard</h1>
          <p className="text-gray-600 dark:text-gray-400 mt-2">
            Human Resources Management
          </p>
        </div>
        
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
          <StatCard 
            title="Offer Letters" 
            value={stats.offerLetters} 
            icon={<FileText className="h-6 w-6" />} 
            color="blue"
            onClick={() => router.push("/hrm/offer-letters")}
          />
          <StatCard 
            title="Appointment Letters" 
            value={stats.appointmentLetters} 
            icon={<FileText className="h-6 w-6" />} 
            color="green"
            onClick={() => router.push("/hrm/appointment-letters")}
          />
          <StatCard 
            title="Salary Records" 
            value={stats.salaryRecords} 
            icon={<DollarSign className="h-6 w-6" />} 
            color="purple"
            onClick={() => router.push("/hrm/salary")}
          />
          <StatCard 
            title="Pending Actions" 
            value={stats.pendingActions} 
            icon={<AlertCircle className="h-6 w-6" />} 
            color="orange"
          />
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          <QuickActions router={router} />
        </div>
      </div>
    </div>
  )
}

function StatCard({ title, value, icon, color, onClick }: any) {
  const colors = {
    blue: "bg-blue-500",
    green: "bg-green-500",
    purple: "bg-purple-500",
    orange: "bg-orange-500"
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
          onClick={() => router.push("/hrm/offer-letters/new")} 
          className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg transition-colors"
        >
          Create Offer Letter
        </button>
        <button 
          onClick={() => router.push("/hrm/appointment-letters/new")} 
          className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg transition-colors"
        >
          Create Appointment Letter
        </button>
        <button 
          onClick={() => router.push("/hrm/salary/new")} 
          className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg transition-colors"
        >
          Add Salary Record
        </button>
        <button 
          onClick={() => router.push("/hrm/promotions")} 
          className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg transition-colors"
        >
          Manage Promotions
        </button>
        <button 
          onClick={() => router.push("/hrm/warning-letters")} 
          className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg transition-colors"
        >
          Warning Letters
        </button>
        <button 
          onClick={() => router.push("/hrm/termination-letters")} 
          className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg transition-colors"
        >
          Termination Letters
        </button>
      </div>
    </div>
  )
}

