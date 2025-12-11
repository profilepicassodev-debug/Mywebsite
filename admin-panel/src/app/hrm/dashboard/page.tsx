"use client"

import { useEffect, useState, useRef } from "react"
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
    
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'hrm']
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
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">HRM Dashboard</h1>
        <p className="text-base text-gray-600 font-semibold">
          Human Resources Management
        </p>
      </div>
      
      {/* Stats Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        <StatCard 
          title="Offer Letters" 
          value={stats.offerLetters} 
          icon={FileText} 
          color="blue"
          onClick={() => router.push("/hrm/offer-letters")}
        />
        <StatCard 
          title="Appointment Letters" 
          value={stats.appointmentLetters} 
          icon={FileText} 
          color="green"
          onClick={() => router.push("/hrm/appointment-letters")}
        />
        <StatCard 
          title="Salary Records" 
          value={stats.salaryRecords} 
          icon={DollarSign} 
          color="purple"
          onClick={() => router.push("/hrm/salary")}
        />
        <StatCard 
          title="Pending Actions" 
          value={stats.pendingActions} 
          icon={AlertCircle} 
          color="orange"
        />
      </div>

      {/* Quick Actions */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <QuickActions router={router} />
      </div>
    </div>
  )
}

function StatCard({ title, value, icon: Icon, color, onClick }: any) {
  const colorMap: Record<string, { iconColor: string; orb: string }> = {
    blue: { iconColor: '#3B82F6', orb: 'gradient-orb-blue' },
    green: { iconColor: '#10B981', orb: 'gradient-orb-green' },
    purple: { iconColor: '#8B5CF6', orb: 'gradient-orb-purple' },
    orange: { iconColor: '#F59E0B', orb: 'gradient-orb-yellow' }
  }
  const colors = colorMap[color] || colorMap.blue

  return (
    <div 
      className={`stat-card-premium group ${onClick ? 'cursor-pointer hover:scale-[1.02] transition-transform' : ''}`}
      onClick={onClick}
    >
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
        <button 
          onClick={() => router.push("/hrm/offer-letters")} 
          className="action-card-premium w-full text-left"
        >
          <span className="font-bold text-sm text-gray-900">Create Offer Letter</span>
        </button>
        <button 
          onClick={() => router.push("/hrm/appointment-letters")} 
          className="action-card-premium w-full text-left"
        >
          <span className="font-bold text-sm text-gray-900">Create Appointment Letter</span>
        </button>
        <button 
          onClick={() => router.push("/hrm/salary")} 
          className="action-card-premium w-full text-left"
        >
          <span className="font-bold text-sm text-gray-900">Add Salary Record</span>
        </button>
        <button 
          onClick={() => router.push("/hrm/promotions")} 
          className="action-card-premium w-full text-left"
        >
          <span className="font-bold text-sm text-gray-900">Manage Promotions</span>
        </button>
      </div>
    </div>
  )
}

