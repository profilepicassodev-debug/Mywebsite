"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { frontDeskApi, membersApi, nutritionistApi } from "@/lib/services/api.service"
import { Calendar, User, Clock, Plus, CheckCircle } from "lucide-react"
import { format, addDays } from "date-fns"

export default function BCNutritionAppointmentPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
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
      const [appointmentsResponse, membersResponse, nutritionistsResponse] = await Promise.all([
        frontDeskApi.getBCNutritionAppointments(),
        membersApi.getAll(),
        nutritionistApi.getMemberAssignments()
      ])
      const appointmentsData = Array.isArray(appointmentsResponse?.data) ? appointmentsResponse.data : (Array.isArray(appointmentsResponse) ? appointmentsResponse : [])
      const membersData = Array.isArray(membersResponse?.data) ? membersResponse.data : (Array.isArray(membersResponse) ? membersResponse : [])
      const nutritionistsData = Array.isArray(nutritionistsResponse?.data) ? nutritionistsResponse.data : (Array.isArray(nutritionistsResponse) ? nutritionistsResponse : [])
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
  }, [session, status, router])

  // Auto-schedule 1st BC & Nutrition appointment for new members
  useEffect(() => {
    if (members.length > 0) {
      members.forEach((member: any) => {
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
            handleCreateAppointment({
              member_id: member.id || member._id,
              appointment_type: 'both',
              appointment_date: format(addDays(joinDate, 3), 'yyyy-MM-dd'),
              appointment_time: '10:00',
              nutritionist_id: '',
              notes: 'First BC & Nutrition Counselling Appointment - Auto-scheduled',
              is_first_appointment: true
            })
          }
        }
      })
    }
  }, [members])

  const handleCreateAppointment = async (data: any) => {
    try {
      await frontDeskApi.createBCNutritionAppointment(data)
      toast.success("Appointment scheduled successfully")
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to schedule appointment")
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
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
    <div className="glass-container-premium p-8">
      <div className="flex justify-between items-center mb-8">
        <div>
          <h1 className="text-3xl font-bold text-white">BC & Nutrition Counselling Appointments</h1>
          <p className="text-base text-white/70 mt-2">
            Schedule 1st BC & Nutrition Counselling appointments for new members
          </p>
        </div>
        <button
          onClick={() => setShowForm(!showForm)}
          className="btn-glass-primary font-bold flex items-center"
        >
          <Plus size={18} className="mr-2" />
          Schedule Appointment
        </button>
      </div>

      {/* Schedule Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-bold text-white mb-4">Schedule Appointment</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-white mb-2">Member *</label>
                <select
                  required
                  value={formData.member_id}
                  onChange={(e) => setFormData({...formData, member_id: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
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
                <label className="block text-sm font-bold text-white mb-2">Appointment Type *</label>
                <select
                  required
                  value={formData.appointment_type}
                  onChange={(e) => setFormData({...formData, appointment_type: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="bc">BC Only</option>
                  <option value="nutrition">Nutrition Only</option>
                  <option value="both">BC & Nutrition</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Appointment Date *</label>
                <input
                  type="date"
                  required
                  value={formData.appointment_date}
                  onChange={(e) => setFormData({...formData, appointment_date: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Appointment Time *</label>
                <input
                  type="time"
                  required
                  value={formData.appointment_time}
                  onChange={(e) => setFormData({...formData, appointment_time: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Nutritionist</label>
                <select
                  value={formData.nutritionist_id}
                  onChange={(e) => setFormData({...formData, nutritionist_id: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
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
              <label className="block text-sm font-bold text-white mb-2">Notes</label>
              <textarea
                value={formData.notes}
                onChange={(e) => setFormData({...formData, notes: e.target.value})}
                rows={3}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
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
                className="btn-glass-secondary font-bold"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Appointments List */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : appointments.length === 0 ? (
            <div className="text-center py-12">
              <Calendar className="mx-auto h-12 w-12 text-white/40" />
              <h3 className="mt-2 text-sm font-bold text-white">No appointments</h3>
              <p className="mt-1 text-sm font-semibold text-white/70">
                No BC & Nutrition appointments scheduled
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {appointments.map((appointment: any) => (
                <div key={appointment.id || appointment._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                  <div className="flex items-start justify-between">
                    <div className="flex-1">
                      <div className="flex items-center gap-3 mb-2">
                        <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                          <Calendar size={24} className="text-[#10B981]" />
                        </div>
                        <div>
                          <h3 className="font-bold text-lg text-white">
                            {getMemberName(appointment.member_id || appointment.memberId)}
                          </h3>
                          <p className="text-sm text-white/70 font-semibold">
                            {appointmentTypeLabels[appointment.appointment_type] || appointment.appointment_type}
                            {appointment.is_first_appointment && ' • First Appointment'}
                          </p>
                        </div>
                      </div>
                      <div className="mt-3 flex items-center gap-4 text-sm flex-wrap">
                        <span className="flex items-center gap-1 text-white/70 font-semibold">
                          <Calendar size={14} />
                          {format(new Date(appointment.appointment_date), 'MMM dd, yyyy')}
                        </span>
                        <span className="flex items-center gap-1 text-white/70 font-semibold">
                          <Clock size={14} />
                          {appointment.appointment_time}
                        </span>
                        <span className="flex items-center gap-1 text-white/70 font-semibold">
                          <User size={14} />
                          {getNutritionistName(appointment.nutritionist_id)}
                        </span>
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
                      {appointment.notes && (
                        <p className="mt-2 text-sm text-white/70 font-semibold">{appointment.notes}</p>
                      )}
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

