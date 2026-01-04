"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { frontDeskApi, membersApi, nutritionistApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Calendar, User, Clock, Plus, CheckCircle, MapPin } from "lucide-react"
import { format, addDays } from "date-fns"

export default function BCNutritionAppointmentPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [appointments, setAppointments] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [nutritionists, setNutritionists] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    member_id: "",
    appointment_type: "bc", // bc, nutrition, both
    appointment_date: format(addDays(new Date(), 1), 'yyyy-MM-dd'),
    appointment_time: "",
    nutritionist_id: "",
    notes: ""
  })

  const fetchData = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [appointmentsResponse, membersResponse, nutritionistsResponse] = await Promise.all([
        frontDeskApi.getBCNutritionAppointments(locationParams),
        membersApi.getAll({ ...locationParams, limit: 5000, page: 1 }), // Fetch all members (current: ~1834)
        nutritionistApi.getMemberAssignments(locationParams)
      ])
      let appointmentsData = Array.isArray(appointmentsResponse?.data) ? appointmentsResponse.data : (Array.isArray(appointmentsResponse) ? appointmentsResponse : [])
      
      // Handle members response - both paginated and array formats
      let membersData: any[] = []
      if (membersResponse?.data) {
        if (Array.isArray(membersResponse.data)) {
          membersData = membersResponse.data
        } else if (membersResponse.data?.data && Array.isArray(membersResponse.data.data)) {
          membersData = membersResponse.data.data
        }
      } else if (Array.isArray(membersResponse)) {
        membersData = membersResponse
      }
      
      let nutritionistsData = Array.isArray(nutritionistsResponse?.data) ? nutritionistsResponse.data : (Array.isArray(nutritionistsResponse) ? nutritionistsResponse : [])
      
      // Client-side filtering as fallback (backend should already filter)
      if (userLocationId) {
        appointmentsData = appointmentsData.filter((a: any) => !a.location_id || a.location_id === userLocationId)
        membersData = membersData.filter((m: any) => !m.location_id || m.location_id === userLocationId)
        nutritionistsData = nutritionistsData.filter((n: any) => !n.location_id || n.location_id === userLocationId)
      }
      
      setAppointments(appointmentsData)
      setMembers(membersData)
      setNutritionists(nutritionistsData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
      setAppointments([])
      setMembers([])
      setNutritionists([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['front_desk', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchData()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  // Auto-schedule 1st BC & Nutrition appointment for new members
  useEffect(() => {
    if (members.length > 0 && appointments.length > 0 && !loading) {
      const autoScheduleAppointments = async () => {
        for (const member of members) {
          const joinDate = new Date(member.join_date || member.created_at)
          const today = new Date()
          const daysSinceJoin = Math.floor((today.getTime() - joinDate.getTime()) / (1000 * 60 * 60 * 24))
          
          // Schedule first appointment within 7 days of joining
          if (daysSinceJoin <= 7 && daysSinceJoin >= 0) {
            const existingAppointment = appointments.find((apt: any) => 
              (apt.member_id || apt.memberId) === (member.id || member._id) && 
              apt.is_first_appointment
            )
            if (!existingAppointment) {
              // Auto-create first appointment
              try {
                await handleCreateAppointment({
                  member_id: member.id || member._id,
                  appointment_type: 'both',
                  appointment_date: format(addDays(joinDate, 3), 'yyyy-MM-dd'),
                  appointment_time: '10:00',
                  nutritionist_id: '',
                  notes: 'First BC & Nutrition Counselling Appointment - Auto-scheduled',
                  is_first_appointment: true
                })
              } catch (error) {
                console.warn("Failed to auto-schedule appointment for member:", member.id, error)
              }
            }
          }
        }
      }
      autoScheduleAppointments()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [members.length, appointments.length, loading])

  const handleCreateAppointment = async (data: any) => {
    try {
      // Add location_id to payload
      const userLocationId = session?.user?.location_id
      const appointmentData: any = { ...data }
      if (userLocationId) {
        appointmentData.location_id = userLocationId
      }
      appointmentData.created_by = session?.user?.email || session?.user?.name
      appointmentData.created_at = new Date().toISOString()
      
      await frontDeskApi.createBCNutritionAppointment(appointmentData)
      toast.success("Appointment scheduled successfully")
      await fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to schedule appointment")
      throw error // Re-throw so handleSubmit can handle it
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      await handleCreateAppointment(formData)
      setShowForm(false)
      setFormData({
        member_id: "",
        appointment_type: "bc",
        appointment_date: format(addDays(new Date(), 1), 'yyyy-MM-dd'),
        appointment_time: "",
        nutritionist_id: "",
        notes: ""
      })
    } catch (error) {
      // Error already handled in handleCreateAppointment
    }
  }

  const getMemberName = (memberId: string) => {
    const member = members.find(m => (m.id || m._id) === memberId)
    return member ? `${member.first_name || member.firstName} ${member.last_name || member.lastName}` : 'Unknown'
  }

  const getNutritionistName = (nutritionistId: string) => {
    const nutritionist = nutritionists.find(n => (n.id || n._id || n.nutritionist_id) === nutritionistId)
    return nutritionist ? nutritionist.name || nutritionist.nutritionist_name : 'Not Assigned'
  }

  const appointmentTypeLabels: any = {
    'bc': 'BC Only',
    'nutrition': 'Nutrition Only',
    'both': 'BC & Nutrition'
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <div className="flex items-center justify-between mb-2">
          <div className="flex items-center gap-3">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">BC & Nutrition Counselling Appointments</h1>
            {(session?.user as any)?.location_name && (
              <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
                {(session?.user as any)?.location_name}
              </span>
            )}
          </div>
          <button
            onClick={() => setShowForm(!showForm)}
            className="btn-glass-primary font-bold flex items-center"
          >
            <Plus size={20} className="mr-2" />
            Schedule Appointment
          </button>
        </div>
        <p className="text-base text-gray-600 font-semibold">
          Schedule 1st BC & Nutrition Counselling appointments for new members
        </p>
      </div>

      {/* Schedule Form */}
      {showForm && (
        <div className="glass-card-premium rounded-2xl border-2 border-white/60 p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-6">Schedule Appointment</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Member *</label>
                <select
                  required
                  value={formData.member_id}
                  onChange={(e) => setFormData({...formData, member_id: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium text-gray-900"
                >
                  <option value="">Select member</option>
                  {members.map((member: any) => (
                    <option key={member.id || member._id} value={member.id || member._id}>
                      {member.first_name || member.firstName} {member.last_name || member.lastName}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Appointment Type *</label>
                <select
                  required
                  value={formData.appointment_type}
                  onChange={(e) => setFormData({...formData, appointment_type: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium text-gray-900"
                >
                  <option value="bc">BC Only</option>
                  <option value="nutrition">Nutrition Only</option>
                  <option value="both">BC & Nutrition</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Appointment Date *</label>
                <input
                  type="date"
                  required
                  value={formData.appointment_date}
                  onChange={(e) => setFormData({...formData, appointment_date: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium text-gray-900"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Appointment Time *</label>
                <input
                  type="time"
                  required
                  value={formData.appointment_time}
                  onChange={(e) => setFormData({...formData, appointment_time: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium text-gray-900"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Nutritionist</label>
                <select
                  value={formData.nutritionist_id}
                  onChange={(e) => setFormData({...formData, nutritionist_id: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium text-gray-900"
                >
                  <option value="">Auto-assign</option>
                  {nutritionists.map((nut: any) => (
                    <option key={nut.id || nut._id || nut.nutritionist_id} value={nut.id || nut._id || nut.nutritionist_id}>
                      {nut.name || nut.nutritionist_name}
                    </option>
                  ))}
                </select>
              </div>
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Notes</label>
              <textarea
                value={formData.notes}
                onChange={(e) => setFormData({...formData, notes: e.target.value})}
                rows={3}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium text-gray-900"
                placeholder="Appointment notes..."
              />
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Schedule Appointment
              </button>
              <button
                type="button"
                onClick={() => setShowForm(false)}
                className="btn-glass-premium font-bold"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Appointments List */}
      <div className="glass-card-premium rounded-2xl border-2 border-white/60 p-6">
        <h2 className="text-xl font-black text-gray-900 mb-6">Scheduled Appointments</h2>
        {loading ? (
          <div className="flex justify-center items-center h-64">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            <p className="ml-4 text-gray-600 font-semibold">Loading appointments...</p>
          </div>
        ) : appointments.length === 0 ? (
          <div className="text-center py-12">
            <Calendar className="mx-auto h-12 w-12 text-gray-400" />
            <h3 className="mt-2 text-lg font-black text-gray-900">No appointments</h3>
            <p className="mt-1 text-sm text-gray-600 font-semibold">
              No BC & Nutrition appointments scheduled
            </p>
          </div>
        ) : (
          <div className="space-y-4">
            {appointments.map((appointment: any) => (
              <div key={appointment.id || appointment._id} className="glass-card-premium p-4 rounded-xl border-2 border-white/50 hover:border-[#87CEEB]/50 transition-all">
                <div className="flex items-start justify-between">
                  <div className="flex-1">
                    <div className="flex items-center gap-3 mb-2">
                      <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                        <Calendar size={20} className="text-[#10B981]" />
                      </div>
                      <div>
                        <h3 className="font-black text-lg text-gray-900">
                          {getMemberName(appointment.member_id || appointment.memberId)}
                        </h3>
                        <p className="text-sm text-gray-600 font-semibold">
                          {appointmentTypeLabels[appointment.appointment_type] || appointment.appointment_type}
                          {appointment.is_first_appointment && ' • First Appointment'}
                        </p>
                      </div>
                    </div>
                    <div className="mt-3 flex items-center gap-4 text-sm flex-wrap">
                      <span className="flex items-center gap-1 text-gray-600 font-semibold">
                        <Calendar size={14} />
                        {format(new Date(appointment.appointment_date), 'MMM dd, yyyy')}
                      </span>
                      <span className="flex items-center gap-1 text-gray-600 font-semibold">
                        <Clock size={14} />
                        {appointment.appointment_time}
                      </span>
                      <span className="flex items-center gap-1 text-gray-600 font-semibold">
                        <User size={14} />
                        {getNutritionistName(appointment.nutritionist_id)}
                      </span>
                      {appointment.status && (
                        <span className={`px-2 py-1 rounded text-xs font-bold ${
                          appointment.status === 'completed' ? 'bg-green-100 text-green-800' :
                          appointment.status === 'cancelled' ? 'bg-red-100 text-red-800' :
                          'bg-yellow-100 text-yellow-800'
                        }`}>
                          {appointment.status}
                        </span>
                      )}
                    </div>
                    {appointment.notes && (
                      <p className="mt-2 text-sm text-gray-600 font-semibold">{appointment.notes}</p>
                    )}
                  </div>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  )
}

