"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { accountantApi, ptSessionsApi, trainerApi, staffApi, membersApi } from "@/lib/services/api.service"
import { Calendar, Clock, User, Plus, CheckCircle } from "lucide-react"
import { format, startOfWeek, endOfWeek, eachDayOfInterval } from "date-fns"

export default function PTSlotSheetPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [slots, setSlots] = useState<any[]>([])
  const [trainers, setTrainers] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [selectedWeek, setSelectedWeek] = useState(new Date())
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    trainer_id: "",
    date: format(new Date(), 'yyyy-MM-dd'),
    time_slot: "",
    member_id: "",
    session_type: "regular", // regular, trial, renewal
    status: "scheduled" // scheduled, completed, cancelled, no_show
  })

  const timeSlots = [
    "06:00", "07:00", "08:00", "09:00", "10:00", "11:00", "12:00",
    "13:00", "14:00", "15:00", "16:00", "17:00", "18:00", "19:00", "20:00", "21:00"
  ]

  const fetchData = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (accountants are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const weekStart = startOfWeek(selectedWeek, { weekStartsOn: 1 })
      const weekEnd = endOfWeek(selectedWeek, { weekStartsOn: 1 })
      
      const [slotsResponse, trainersResponse, membersResponse] = await Promise.all([
        accountantApi.getPTSlotSheet({ 
          dateFrom: format(weekStart, 'yyyy-MM-dd'),
          dateTo: format(weekEnd, 'yyyy-MM-dd'),
          ...locationParams
        }),
        staffApi.getAll({ role: 'trainer', ...locationParams }),
        membersApi.getAll({ limit: 5000, page: 1 })
      ])
      
      let slotsData = Array.isArray(slotsResponse?.data) ? slotsResponse.data : (Array.isArray(slotsResponse) ? slotsResponse : [])
      let staffData = Array.isArray(trainersResponse?.data) ? trainersResponse.data : (Array.isArray(trainersResponse) ? trainersResponse : [])
      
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
      
      // Filter by location on client side as fallback (backend should already filter)
      if (userLocationId) {
        slotsData = slotsData.filter((s: any) => !s.location_id || s.location_id === userLocationId)
        staffData = staffData.filter((s: any) => !s.location_id || s.location_id === userLocationId)
        membersData = membersData.filter((m: any) => !m.location_id || m.location_id === userLocationId)
      }
      
      // Filter trainers
      const trainersData = staffData.filter((staff: any) => 
        staff.role?.toLowerCase().includes('trainer') || 
        staff.department?.toLowerCase() === 'fitness' ||
        staff.position?.toLowerCase().includes('trainer')
      )
      setSlots(slotsData)
      setTrainers(trainersData)
      setMembers(membersData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
      setSlots([])
      setTrainers([])
      setMembers([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['accountant', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchData()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router, selectedWeek])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Get user's location_id to include in the payload
      const userLocationId = session?.user?.location_id || null
      const payload = userLocationId ? { ...formData, location_id: userLocationId } : formData
      
      await accountantApi.createPTSlot(payload)
      toast.success("PT slot created successfully")
      setShowForm(false)
      setFormData({
        trainer_id: "",
        date: format(new Date(), 'yyyy-MM-dd'),
        time_slot: "",
        member_id: "",
        session_type: "regular",
        status: "scheduled"
      })
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create slot")
    }
  }

  const weekDays = eachDayOfInterval({
    start: startOfWeek(selectedWeek, { weekStartsOn: 1 }),
    end: endOfWeek(selectedWeek, { weekStartsOn: 1 })
  })

  const getSlotsForDay = (date: Date) => {
    const dateStr = format(date, 'yyyy-MM-dd')
    return slots.filter((slot: any) => {
      const slotDate = format(new Date(slot.date || slot.session_date), 'yyyy-MM-dd')
      return slotDate === dateStr
    })
  }

  const getTrainerName = (trainerId: string) => {
    const trainer = trainers.find(t => (t.id || t._id) === trainerId)
    return trainer ? `${trainer.first_name || trainer.firstName} ${trainer.last_name || trainer.lastName}` : 'Unknown'
  }

  const totalSessions = slots.length
  const completedSessions = slots.filter((s: any) => s.status === 'completed').length
  const revenue = slots
    .filter((s: any) => s.status === 'completed')
    .reduce((sum, s) => sum + (parseFloat(s.amount || s.price || 0)), 0)

  return (
    <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">PT Slot Sheet</h1>
            {(session?.user as any)?.location_name && (
              <span className="px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
                {(session?.user as any)?.location_name}
              </span>
            )}
          </div>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Track PT sessions and slot bookings
          </p>
        </div>
        <div className="flex flex-col sm:flex-row items-stretch sm:items-center gap-2 sm:gap-4 w-full sm:w-auto">
          <div className="flex items-center gap-2 sm:gap-2">
            <button
              onClick={() => setSelectedWeek(new Date(selectedWeek.getTime() - 7 * 24 * 60 * 60 * 1000))}
              className="btn-glass-secondary font-bold text-xs sm:text-sm px-3 sm:px-4 py-2 flex-1 sm:flex-none"
            >
              ← Prev
            </button>
            <button
              onClick={() => setSelectedWeek(new Date())}
              className="btn-glass-secondary font-bold text-xs sm:text-sm px-3 sm:px-4 py-2 flex-1 sm:flex-none"
            >
              Today
            </button>
            <button
              onClick={() => setSelectedWeek(new Date(selectedWeek.getTime() + 7 * 24 * 60 * 60 * 1000))}
              className="btn-glass-secondary font-bold text-xs sm:text-sm px-3 sm:px-4 py-2 flex-1 sm:flex-none"
            >
              Next →
            </button>
          </div>
          <button
            onClick={() => setShowForm(!showForm)}
            className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
          >
            <Plus size={16} className="sm:w-4 sm:h-4 mr-2" />
            Add Slot
          </button>
        </div>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-6 mb-4 sm:mb-6">
        <div className="stat-card-premium">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Slots</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
              <Calendar className="h-6 w-6 text-[#3B82F6]" />
            </div>
          </div>
          <div className="stat-number mb-3">{totalSessions}</div>
        </div>
        <div className="stat-card-premium">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Completed</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
              <CheckCircle className="h-6 w-6 text-[#10B981]" />
            </div>
          </div>
          <div className="text-3xl font-bold text-gray-900">{completedSessions}</div>
        </div>
        <div className="stat-card-premium">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Revenue</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
              <Clock className="h-6 w-6 text-[#F59E0B]" />
            </div>
          </div>
          <div className="text-3xl font-bold text-gray-900">₹{revenue.toLocaleString()}</div>
        </div>
      </div>

      {/* Add Slot Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">Add PT Slot</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Trainer *</label>
                <select
                  required
                  value={formData.trainer_id}
                  onChange={(e) => setFormData({...formData, trainer_id: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="">Select trainer</option>
                  {trainers.map((trainer: any) => (
                    <option key={trainer.id || trainer._id} value={trainer.id || trainer._id}>
                      {trainer.first_name || trainer.firstName} {trainer.last_name || trainer.lastName}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Date *</label>
                <input
                  type="date"
                  required
                  value={formData.date}
                  onChange={(e) => setFormData({...formData, date: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Time Slot *</label>
                <select
                  required
                  value={formData.time_slot}
                  onChange={(e) => setFormData({...formData, time_slot: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="">Select time</option>
                  {timeSlots.map((time) => (
                    <option key={time} value={time}>{time}</option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Member *</label>
                <select
                  required
                  value={formData.member_id}
                  onChange={(e) => setFormData({...formData, member_id: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="">Select Member</option>
                  {members.map((member: any) => {
                    const memberId = member.id || member._id
                    const firstName = member.first_name || member.firstName || ""
                    const lastName = member.last_name || member.lastName || ""
                    const fullName = `${firstName} ${lastName}`.trim() || member.name || "Unknown"
                    return (
                      <option key={memberId} value={memberId}>
                        {fullName} - {member.phone || member.email || 'No contact'}
                      </option>
                    )
                  })}
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Session Type *</label>
                <select
                  required
                  value={formData.session_type}
                  onChange={(e) => setFormData({...formData, session_type: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="regular">Regular</option>
                  <option value="trial">Trial</option>
                  <option value="renewal">Renewal</option>
                </select>
              </div>
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Create Slot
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

      {/* Weekly Slot Sheet */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">
            Week of {format(startOfWeek(selectedWeek, { weekStartsOn: 1 }), 'MMM dd')} - {format(endOfWeek(selectedWeek, { weekStartsOn: 1 }), 'MMM dd, yyyy')}
          </h2>
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : (
            <div className="overflow-x-auto">
              <table className="w-full">
                <thead>
                  <tr className="glass-table-header">
                    <th className="px-4 py-3 text-left text-sm font-black text-gray-900 uppercase tracking-wider">Time</th>
                    {weekDays.map((day) => (
                      <th key={day.toString()} className="px-4 py-3 text-center text-sm font-black text-gray-900 uppercase tracking-wider">
                        {format(day, 'EEE')}<br />
                        <span className="text-xs text-gray-600 font-semibold">{format(day, 'MMM dd')}</span>
                      </th>
                    ))}
                  </tr>
                </thead>
                <tbody>
                  {timeSlots.map((time) => (
                    <tr key={time} className="glass-table-row">
                      <td className="px-4 py-3 text-sm font-semibold text-gray-900">{time}</td>
                      {weekDays.map((day) => {
                        const daySlots = getSlotsForDay(day).filter((slot: any) => slot.time_slot === time)
                        return (
                          <td key={day.toString()} className="px-2 py-2 text-center">
                            {daySlots.map((slot: any) => (
                              <div
                                key={slot.id || slot._id}
                                className={`glass-badge mb-1 text-xs ${
                                  slot.status === 'completed' ? 'bg-green-500/20 text-green-400 border-green-500/30' :
                                  slot.status === 'cancelled' ? 'bg-red-500/20 text-red-400 border-red-500/30' :
                                  slot.status === 'no_show' ? 'bg-gray-500/20 text-gray-400 border-gray-500/30' :
                                  'bg-blue-500/20 text-blue-400 border-blue-500/30'
                                }`}
                                title={`${getTrainerName(slot.trainer_id)} - ${slot.session_type}`}
                              >
                                {getTrainerName(slot.trainer_id).split(' ')[0]}
                              </div>
                            ))}
                          </td>
                        )
                      })}
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

