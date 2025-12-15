"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { ptManagerApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Calendar, Clock, User, CheckCircle, XCircle, MapPin } from "lucide-react"
import { format, startOfDay, endOfDay, isToday } from "date-fns"

export default function AppointmentSheetPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [selectedDate, setSelectedDate] = useState(new Date())
  const [appointments, setAppointments] = useState<any[]>([])
  const [therapists, setTherapists] = useState<any[]>([])
  const [loading, setLoading] = useState(true)

  const fetchAppointments = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const dateStr = format(selectedDate, 'yyyy-MM-dd')
      const locationParams = userLocationId ? { date: dateStr, location_id: userLocationId } : { date: dateStr }
      const response = await ptManagerApi.getAppointmentSlots(locationParams)
      let appointmentsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Client-side filtering as fallback
      if (userLocationId) {
        appointmentsData = appointmentsData.filter((a: any) => a.location_id === userLocationId)
      }
      
      setAppointments(appointmentsData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch appointments")
      setAppointments([])
    } finally {
      setLoading(false)
    }
  }

  const fetchTherapists = async () => {
    try {
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      const response = await ptManagerApi.getMassageTherapists(locationParams)
      let therapistsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Client-side filtering as fallback
      if (userLocationId) {
        therapistsData = therapistsData.filter((t: any) => t.location_id === userLocationId)
      }
      
      setTherapists(therapistsData)
    } catch (error: any) {
      console.error("Error:", error)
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
    fetchTherapists()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router, selectedDate])

  const getTherapistName = (therapistId: string) => {
    const therapist = therapists.find(t => (t.id || t._id) === therapistId)
    return therapist ? therapist.name : 'Unknown'
  }

  const getAvailableSlots = () => {
    const timeSlots = []
    for (let hour = 7; hour <= 21; hour++) {
      for (let minute = 0; minute < 60; minute += 30) {
        const time = `${hour.toString().padStart(2, '0')}:${minute.toString().padStart(2, '0')}`
        const isBooked = appointments.some(apt => apt.time === time)
        timeSlots.push({ time, isBooked })
      }
    }
    return timeSlots
  }

  const appointmentsByTherapist = therapists.map(therapist => ({
    therapist,
    appointments: appointments.filter(apt => (apt.therapist_id || apt.therapistId) === (therapist.id || therapist._id))
  }))

  return (
    <div className="glass-container-premium p-8">
      <div className="flex justify-between items-center mb-8">
        <div>
          <div className="flex items-center gap-3 mb-2">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">Appointment Sheet</h1>
            {userLocationName && (
              <span className="glass-badge flex items-center gap-1.5 px-3 py-1 rounded-full text-sm font-bold">
                <MapPin size={14} className="text-gray-600" />
                <span className="text-gray-900">{userLocationName}</span>
              </span>
            )}
          </div>
          <p className="text-base text-gray-600 font-semibold">
            View appointments and available slots for {isToday(selectedDate) ? 'today' : format(selectedDate, 'MMMM dd, yyyy')}
          </p>
        </div>
        <div className="flex items-center gap-4">
          <input
            type="date"
            value={format(selectedDate, 'yyyy-MM-dd')}
            onChange={(e) => setSelectedDate(new Date(e.target.value))}
            className="glass-input px-4 py-2.5 rounded-xl font-medium"
          />
        </div>
      </div>

      {/* Available Slots Summary */}
      <div className="glass-card-premium p-6 mb-6">
        <h2 className="text-xl font-black text-gray-900 mb-4">Available Slots</h2>
        <div className="grid grid-cols-6 gap-2">
          {getAvailableSlots().map((slot, index) => (
            <div
              key={index}
              className={`p-2 rounded-lg text-center text-xs font-semibold ${
                slot.isBooked
                  ? 'bg-red-500/20 text-red-400 border border-red-500/30'
                  : 'bg-green-500/20 text-green-400 border border-green-500/30'
              }`}
            >
              {slot.time}
            </div>
          ))}
        </div>
        <div className="flex gap-4 mt-4">
          <div className="flex items-center gap-2">
            <div className="w-4 h-4 bg-green-500/20 border border-green-500/30 rounded"></div>
            <span className="text-sm text-white/70 font-semibold">Available</span>
          </div>
          <div className="flex items-center gap-2">
            <div className="w-4 h-4 bg-red-500/20 border border-red-500/30 rounded"></div>
            <span className="text-sm text-white/70 font-semibold">Booked</span>
          </div>
        </div>
      </div>

      {/* Appointments by Therapist */}
      <div className="space-y-6">
        {appointmentsByTherapist.map(({ therapist, appointments: therapistAppointments }) => (
          <div key={therapist.id || therapist._id} className="glass-card-premium p-6">
            <div className="flex items-center gap-3 mb-4">
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                <User size={24} className="text-[#8B5CF6]" />
              </div>
              <div>
                <h3 className="font-bold text-lg text-white">{therapist.name}</h3>
                <p className="text-sm text-white/70 font-semibold">
                  {therapistAppointments.length} appointment{therapistAppointments.length !== 1 ? 's' : ''} scheduled
                </p>
              </div>
            </div>

            {loading ? (
              <div className="flex justify-center items-center h-32">
                <div className="animate-spin rounded-full h-8 w-8 border-t-2 border-b-2 border-[#87CEEB]"></div>
              </div>
            ) : therapistAppointments.length === 0 ? (
              <p className="text-center py-8 text-white/70 font-semibold">No appointments scheduled</p>
            ) : (
              <div className="space-y-3">
                {therapistAppointments.map((appointment: any) => (
                  <div key={appointment.id || appointment._id} className="glass-list-item p-4 rounded-xl">
                    <div className="flex items-center justify-between">
                      <div className="flex items-center gap-4">
                        <div className="flex items-center gap-2">
                          <Clock size={16} className="text-white/70" />
                          <span className="font-bold text-white">{appointment.time}</span>
                        </div>
                        <div className="flex items-center gap-2">
                          <User size={16} className="text-white/70" />
                          <span className="text-white/70 font-semibold">{appointment.member_name || appointment.member_id}</span>
                        </div>
                        {appointment.status && (
                          <span className={`glass-badge ${
                            appointment.status === 'completed' ? 'bg-green-500/20 text-green-400 border-green-500/30' :
                            appointment.status === 'cancelled' ? 'bg-red-500/20 text-red-400 border-red-500/30' :
                            'bg-yellow-500/20 text-yellow-400 border-yellow-500/30'
                          }`}>
                            {appointment.status}
                          </span>
                        )}
                      </div>
                      <div className="flex gap-2">
                        {appointment.status !== 'completed' && (
                          <button
                            onClick={() => {
                              // Mark as completed
                              toast.success("Appointment marked as completed")
                            }}
                            className="btn-glass-success text-xs font-bold px-3 py-1"
                          >
                            <CheckCircle size={14} className="mr-1" />
                            Complete
                          </button>
                        )}
                        {appointment.status !== 'cancelled' && (
                          <button
                            onClick={() => {
                              // Cancel appointment
                              toast.success("Appointment cancelled")
                            }}
                            className="btn-glass-danger text-xs font-bold px-3 py-1"
                          >
                            <XCircle size={14} className="mr-1" />
                            Cancel
                          </button>
                        )}
                      </div>
                    </div>
                    {appointment.notes && (
                      <p className="mt-2 text-sm text-white/70 font-semibold">{appointment.notes}</p>
                    )}
                  </div>
                ))}
              </div>
            )}
          </div>
        ))}
      </div>
    </div>
  )
}

