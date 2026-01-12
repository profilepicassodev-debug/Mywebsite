"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { ptManagerApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { ClipboardCheck, CheckCircle, Circle, Calendar, User, MapPin } from "lucide-react"
import { format } from "date-fns"

type ChecklistItem = {
  id: string
  label: string
  completed: boolean
  completed_by?: string
  completed_at?: string
}

export default function MassageChecklistPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [appointments, setAppointments] = useState<any[]>([])
  const [selectedAppointment, setSelectedAppointment] = useState<string | null>(null)
  const [checklist, setChecklist] = useState<ChecklistItem[]>([])
  const [loading, setLoading] = useState(true)

  const defaultChecklist: ChecklistItem[] = [
    { id: 'preparation', label: 'Preparation & Setup', completed: false },
    { id: 'equipment', label: 'Equipment Check', completed: false },
    { id: 'hygiene', label: 'Hygiene & Sanitization', completed: false },
    { id: 'client_consultation', label: 'Client Consultation', completed: false },
    { id: 'massage_performed', label: 'Massage Performed', completed: false },
    { id: 'post_massage', label: 'Post-Massage Care', completed: false },
    { id: 'feedback', label: 'Client Feedback Collected', completed: false },
    { id: 'cleanup', label: 'Cleanup & Documentation', completed: false },
  ]

  const fetchAppointments = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const today = format(new Date(), 'yyyy-MM-dd')
      const locationParams = userLocationId ? { date: today, location_id: userLocationId } : { date: today }
      const response = await ptManagerApi.getAppointmentSlots(locationParams)
      let appointmentsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Client-side filtering as fallback
      if (userLocationId) {
        appointmentsData = appointmentsData.filter((a: any) => a.location_id === userLocationId)
      }
      
      setAppointments(appointmentsData.filter((apt: any) => apt.status !== 'completed' && apt.status !== 'cancelled'))
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch appointments")
      setAppointments([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['pt_manager', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchAppointments()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  useEffect(() => {
    if (selectedAppointment) {
      const appointment = appointments.find(apt => (apt.id || apt._id) === selectedAppointment)
      if (appointment) {
        setChecklist(appointment.checklist || defaultChecklist.map(item => ({ ...item, completed: false })))
      }
    }
  }, [selectedAppointment, appointments])

  const toggleChecklistItem = async (itemId: string) => {
    if (!selectedAppointment) return

    try {
      const updatedChecklist = checklist.map(item =>
        item.id === itemId
          ? {
              ...item,
              completed: !item.completed,
              completed_by: !item.completed ? session?.user?.email : undefined,
              completed_at: !item.completed ? new Date().toISOString() : undefined
            }
          : item
      )

      setChecklist(updatedChecklist)

      // Update appointment with checklist
      const userLocationId = session?.user?.location_id
      const payload: any = { checklist: updatedChecklist }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await ptManagerApi.updateAppointmentSlot(selectedAppointment, payload)

      toast.success("Checklist updated")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to update checklist")
    }
  }

  const getCompletionPercentage = () => {
    const completed = checklist.filter(item => item.completed).length
    return Math.round((completed / checklist.length) * 100)
  }

  const selectedAppointmentData = appointments.find(apt => (apt.id || apt._id) === selectedAppointment)

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Massage Checklist</h1>
          {userLocationName && (
            <span className="glass-badge flex items-center gap-1.5 px-2 sm:px-3 py-1 rounded-lg sm:rounded-full text-xs sm:text-sm font-bold w-fit">
              <MapPin size={12} className="sm:w-3.5 sm:h-3.5 text-gray-600" />
              <span className="text-gray-900 truncate">{userLocationName}</span>
            </span>
          )}
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
          Complete checklist for each massage appointment
        </p>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Appointments List */}
        <div className="lg:col-span-1">
          <div className="glass-card-premium p-6">
            <h2 className="text-xl font-black text-gray-900 mb-4">Today's Appointments</h2>
            {loading ? (
              <div className="flex justify-center items-center h-64">
                <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
              </div>
            ) : appointments.length === 0 ? (
              <p className="text-center py-12 text-gray-600 font-semibold">No appointments today</p>
            ) : (
              <div className="space-y-2">
                {appointments.map((appointment: any) => (
                  <button
                    key={appointment.id || appointment._id}
                    onClick={() => setSelectedAppointment(appointment.id || appointment._id)}
                    className={`w-full text-left p-4 rounded-xl transition-all ${
                      selectedAppointment === (appointment.id || appointment._id)
                        ? 'glass-card-premium bg-white/30'
                        : 'glass-list-item hover:bg-white/20'
                    }`}
                  >
                    <div className="flex items-center justify-between">
                      <div>
                        <p className="font-bold text-white">{appointment.member_name || appointment.member_id}</p>
                        <p className="text-sm text-white/70 font-semibold">{appointment.time}</p>
                      </div>
                      {appointment.checklist && (
                        <div className="text-xs text-white/70 font-semibold">
                          {appointment.checklist.filter((item: ChecklistItem) => item.completed).length}/{appointment.checklist.length}
                        </div>
                      )}
                    </div>
                  </button>
                ))}
              </div>
            )}
          </div>
        </div>

        {/* Checklist */}
        <div className="lg:col-span-2">
          {selectedAppointment ? (
            <div className="glass-card-premium p-6">
              <div className="flex items-center justify-between mb-6">
                <div>
                  <h2 className="text-xl font-bold text-white">
                    {selectedAppointmentData?.member_name || selectedAppointmentData?.member_id}
                  </h2>
                  <p className="text-sm text-white/70 font-semibold">
                    {selectedAppointmentData?.time} • {selectedAppointmentData?.therapist_name || 'Therapist'}
                  </p>
                </div>
                <div className="text-right">
                  <div className="text-2xl font-bold text-white">{getCompletionPercentage()}%</div>
                  <div className="text-sm text-white/70 font-semibold">Complete</div>
                </div>
              </div>

              {/* Progress Bar */}
              <div className="mb-6">
                <div className="w-full bg-white/20 rounded-full h-2">
                  <div
                    className="bg-gradient-to-r from-brand-light-blue to-brand-yellow h-2 rounded-full transition-all"
                    style={{ width: `${getCompletionPercentage()}%` }}
                  />
                </div>
              </div>

              {/* Checklist Items */}
              <div className="space-y-3">
                {checklist.map((item) => (
                  <div
                    key={item.id}
                    className="flex items-center justify-between p-4 glass-list-item rounded-xl cursor-pointer hover:bg-white/20 transition-all"
                    onClick={() => toggleChecklistItem(item.id)}
                  >
                    <div className="flex items-center gap-3">
                      {item.completed ? (
                        <CheckCircle size={24} className="text-green-400" />
                      ) : (
                        <Circle size={24} className="text-white/40" />
                      )}
                      <span className={`font-semibold ${item.completed ? 'text-white line-through' : 'text-white'}`}>
                        {item.label}
                      </span>
                    </div>
                    {item.completed && item.completed_at && (
                      <span className="text-xs text-white/70 font-semibold">
                        {format(new Date(item.completed_at), 'HH:mm')}
                      </span>
                    )}
                  </div>
                ))}
              </div>
            </div>
          ) : (
            <div className="glass-card-premium p-12 text-center">
              <ClipboardCheck className="mx-auto h-16 w-16 text-white/40 mb-4" />
              <h3 className="text-lg font-bold text-white mb-2">Select an Appointment</h3>
              <p className="text-white/70 font-semibold">
                Choose an appointment from the list to view and complete the checklist
              </p>
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

