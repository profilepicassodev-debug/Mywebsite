"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { ptManagerApi, classesApi } from "@/lib/services/api.service"
import { Users, Calendar, MessageSquare, Package, Clock, ArrowRight } from "lucide-react"
import Link from "next/link"

export default function PTManagerDashboard() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [stats, setStats] = useState({
    therapists: 0,
    todayAppointments: 0,
    pendingFeedback: 0,
    stockRequests: 0
  })
  const [classes, setClasses] = useState<any[]>([])
  const [loadingClasses, setLoadingClasses] = useState(true)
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
    
    const allowedRoles = ['pt_manager', 'admin', 'super_admin', 'superadmin']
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
      fetchClasses()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status]) // Only depend on status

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

  const fetchClasses = async () => {
    try {
      setLoadingClasses(true)
      const today = new Date().toISOString().split('T')[0]
      const classesResponse = await classesApi.getAll({ date: today }).catch(() => ({ data: [] }))
      
      const classesData = Array.isArray(classesResponse?.data) ? classesResponse.data : (Array.isArray(classesResponse) ? classesResponse : [])
      
      setClasses(classesData.slice(0, 5).map((c: any) => ({
        id: c.id,
        name: c.class_name || c.title || c.name || 'Untitled Class',
        time: c.start_time || c.time || '09:00',
        instructor: c.instructor_name || c.trainer_name || 'TBA',
        capacity: `${c.current_enrollment || 0}/${c.max_capacity || c.capacity || 20}`,
        type: c.class_type || c.type || 'other',
        status: c.status || 'scheduled',
      })))
    } catch (error: any) {
      if (error?.response?.status !== 401) {
        console.error('Error fetching classes:', error)
      }
      setClasses([])
    } finally {
      setLoadingClasses(false)
    }
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">PT Manager Dashboard</h1>
        <p className="text-base text-gray-600 font-semibold">Therapists, appointments, and massage services overview</p>
      </div>
      
      {/* Stats Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        <StatCard title="Massage Therapists" value={stats.therapists} icon={Users} color="blue" />
        <StatCard title="Today's Appointments" value={stats.todayAppointments} icon={Calendar} color="green" />
        <StatCard title="Pending Feedback" value={stats.pendingFeedback} icon={MessageSquare} color="orange" />
        <StatCard title="Stock Requests" value={stats.stockRequests} icon={Package} color="purple" />
      </div>

      {/* Quick Actions & Upcoming Appointments */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <QuickActions router={router} />
        <UpcomingClasses classes={classes} loading={loadingClasses} router={router} />
        <UpcomingAppointments />
      </div>
    </div>
  )
}

function StatCard({ title, value, icon: Icon, color }: any) {
  const colorMap: Record<string, { iconColor: string; orb: string }> = {
    blue: { iconColor: '#3B82F6', orb: 'gradient-orb-blue' },
    green: { iconColor: '#10B981', orb: 'gradient-orb-green' },
    orange: { iconColor: '#F59E0B', orb: 'gradient-orb-yellow' },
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
        <button onClick={() => router.push("/admin/classes")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">View Classes</span>
        </button>
        <button onClick={() => router.push("/pt-manager/massage")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">Manage Therapists</span>
        </button>
        <button onClick={() => router.push("/pt-manager/sessions")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">Appointment Slots</span>
        </button>
        <button onClick={() => router.push("/pt-manager/targets")} className="action-card-premium w-full text-left">
          <span className="font-bold text-sm text-gray-900">Targets</span>
        </button>
      </div>
    </div>
  )
}

function UpcomingClasses({ classes, loading, router }: any) {
  return (
    <div className="glass-card-premium p-6">
      <div className="flex items-center justify-between mb-6">
        <h2 className="text-xl font-black text-gray-900">Today's Classes</h2>
        <Link href="/admin/classes">
          <button className="text-brand-light-blue hover:text-brand-light-blue/80 transition-colors">
            <ArrowRight className="h-5 w-5" />
          </button>
        </Link>
      </div>
      {loading ? (
        <div className="flex justify-center items-center py-8">
          <div className="animate-spin rounded-full h-8 w-8 border-t-2 border-b-2 border-brand-light-blue"></div>
        </div>
      ) : classes.length === 0 ? (
        <div className="text-center py-8">
          <p className="text-gray-600 font-semibold text-sm">No classes scheduled for today</p>
        </div>
      ) : (
        <div className="space-y-4">
          {classes.map((cls: any) => (
            <div 
              key={cls.id} 
              className="glass-card-premium p-4 cursor-pointer hover:bg-white/20 transition-colors"
              onClick={() => router.push("/admin/classes")}
            >
              <div className="flex items-start justify-between">
                <div className="flex-1">
                  <p className="font-bold text-gray-900 text-sm">{cls.name}</p>
                  <div className="flex items-center text-xs text-gray-600 mt-1">
                    <Clock className="mr-1 h-3 w-3" />
                    {cls.time} • {cls.instructor}
                  </div>
                </div>
                <div className="text-xs font-semibold text-gray-700">
                  {cls.capacity}
                </div>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  )
}

function UpcomingAppointments() {
  return (
    <div className="glass-card-premium p-6">
      <h2 className="text-xl font-black text-gray-900 mb-6">Upcoming Appointments</h2>
      <div className="space-y-4">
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
    <div className="glass-card-premium p-4 flex items-center justify-between">
      <div>
        <p className="text-sm font-black text-gray-900">{member}</p>
        <p className="text-xs text-gray-600 font-semibold mt-1">Therapist: {therapist}</p>
      </div>
      <span className="text-sm font-black text-[#87CEEB]">{time}</span>
    </div>
  )
}
