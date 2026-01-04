"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi, membersApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Calendar, Clock, User, Search, Filter, Plus, Check, X, Clock as ClockIcon, Calendar as CalendarIcon, ClipboardList } from "lucide-react"

type Appointment = {
  id: number
  memberName: string
  date: string
  time: string
  type: 'diet_plan' | 'progress_review' | 'consultation'
  status: 'scheduled' | 'completed' | 'cancelled'
  notes?: string
}

export default function AppointmentsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [appointments, setAppointments] = useState<Appointment[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [isLoading, setIsLoading] = useState(true)
  const [activeTab, setActiveTab] = useState('today')
  const [selectedDate, setSelectedDate] = useState<Date>(new Date())
  const [showNewAppointment, setShowNewAppointment] = useState(false)
  const [newAppointment, setNewAppointment] = useState({
    member_id: '',
    date: '',
    time: '',
    type: 'consultation',
    notes: ''
  })

  const fetchMembers = async () => {
    try {
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      const response = await membersApi.getAll({ ...locationParams, limit: 5000, page: 1 })
      
      // Handle both paginated and array response formats
      let membersData: any[] = []
      if (response?.data) {
        if (Array.isArray(response.data)) {
          membersData = response.data
        } else if (response.data?.data && Array.isArray(response.data.data)) {
          membersData = response.data.data
        }
      } else if (Array.isArray(response)) {
        membersData = response
      }
      
      // Filter by location on client side as fallback (backend should already filter)
      if (userLocationId) {
        membersData = membersData.filter((m: any) => !m.location_id || m.location_id === userLocationId)
      }
      setMembers(membersData)
    } catch (error: any) {
      console.error("Error fetching members:", error)
    }
  }

  const fetchAppointments = async () => {
    try {
      setIsLoading(true)
      // Get user's location_id for filtering
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await nutritionistApi.getAppointments({
        date: selectedDate ? selectedDate.toISOString().split('T')[0] : undefined,
        status: activeTab !== 'all' ? activeTab : undefined,
        ...locationParams
      })
      
      const appointmentsData = Array.isArray(response.data) ? response.data : (Array.isArray(response) ? response : [])
      const mockData: Appointment[] = appointmentsData.map((a: any) => ({
        id: a.id || a._id,
        memberName: a.member_name || a.memberName || `${a.member?.first_name || ''} ${a.member?.last_name || ''}`.trim(),
        date: a.date || a.appointment_date,
        time: a.time || a.appointment_time,
        type: a.type || a.appointment_type,
        status: a.status,
        notes: a.notes,
      }))
      
      // Filter based on active tab
      let filteredData = [...mockData]
      
      if (activeTab === 'today') {
        const today = new Date().toISOString().split('T')[0]
        filteredData = mockData.filter(a => a.date === today)
      } else if (activeTab === 'upcoming') {
        const today = new Date().toISOString().split('T')[0]
        filteredData = mockData.filter(a => a.date >= today && a.status === 'scheduled')
      } else if (activeTab === 'completed') {
        filteredData = mockData.filter(a => a.status === 'completed')
      } else if (activeTab === 'date' && selectedDate) {
        const selectedDateStr = selectedDate.toISOString().split('T')[0]
        filteredData = mockData.filter(a => a.date === selectedDateStr)
      }
      
      setAppointments(filteredData)
    } catch (error: any) {
      console.error("Error fetching appointments:", error)
      // Handle 403 errors gracefully
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view appointments.');
      } else if (error?.response?.status === 404) {
        toast.error('Resource not found. Please check your permissions.');
      } else {
        toast.error(error?.response?.data?.message || "Failed to fetch appointments")
      }
      setAppointments([])
    } finally {
      setIsLoading(false)
    }
  }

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
    
    const allowedRoles = ['nutritionist', 'admin', 'super_admin', 'superadmin']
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
      setTimeout(() => {
        fetchMembers()
        fetchAppointments()
      }, 100)
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status, activeTab, selectedDate])

  const handleStatusUpdate = (id: number, status: 'completed' | 'cancelled') => {
    setAppointments(appointments.map(a => 
      a.id === id ? { ...a, status } : a
    ))
    // TODO: Call API to update status
  }

  const handleCreateAppointment = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      if (!newAppointment.member_id) {
        toast.error("Please select a member")
        return
      }
      
      // Add location_id to payload
      const userLocationId = session?.user?.location_id
      const appointmentDate = new Date(`${newAppointment.date}T${newAppointment.time}`)
      const payload: any = {
        member_id: newAppointment.member_id,
        appointment_date: appointmentDate.toISOString(),
        type: newAppointment.type,
        status: 'scheduled',
        notes: newAppointment.notes || '',
        nutritionist_id: session?.user?.id || session?.user?.email
      }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await nutritionistApi.createAppointment(payload)
      toast.success("Appointment created successfully")
      setShowNewAppointment(false)
      setNewAppointment({
        member_id: '',
        date: '',
        time: '',
        type: 'consultation',
        notes: ''
      })
      fetchAppointments()
    } catch (error: any) {
      console.error("Error creating appointment:", error)
      toast.error(error?.response?.data?.message || "Failed to create appointment")
    }
  }

  const getAppointmentTypeColor = (type: string) => {
    switch(type) {
      case 'diet_plan':
        return 'bg-brand-light-blue/20 text-brand-light-blue'
      case 'progress_review':
        return 'bg-purple-100 text-purple-800'
      case 'consultation':
        return 'bg-green-100 text-green-800'
      default:
        return 'bg-gray-100 text-gray-800'
    }
  }

  const getAppointmentTypeLabel = (type: string) => {
    return type
      .split('_')
      .map(word => word.charAt(0).toUpperCase() + word.slice(1))
      .join(' ')
  }

  return (
    <div className="glass-container-premium p-6">
      <div className="flex justify-between items-center mb-8">
        <div>
          <div className="flex items-center gap-3 mb-2">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">Appointments</h1>
            {userLocationName && (
              <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
                {userLocationName}
              </span>
            )}
          </div>
          <p className="text-base text-gray-600 font-semibold">
            Manage your nutrition appointments
          </p>
        </div>
        <div className="flex gap-3">
          <div className="relative">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
            <input 
              type="text"
              id="member-search-nutritionist-appointments"
              name="member-search-nutritionist-appointments"
              placeholder="Search members..." 
              className="glass-input pl-10 pr-4 py-2.5 rounded-xl font-medium"
            />
          </div>
          <button 
            onClick={() => setShowNewAppointment(true)}
            className="btn-glass-primary font-bold flex items-center"
          >
            <Plus size={18} className="mr-2" />
            New Appointment
          </button>
        </div>
      </div>
      {/* New Appointment Modal */}
      {showNewAppointment && (
        <div className="fixed inset-0 bg-black/50 backdrop-blur-sm flex items-center justify-center z-50 p-4">
          <div className="glass-dialog w-full max-w-md">
            <div className="p-6 border-b border-white/20">
              <div className="flex justify-between items-center">
                <h3 className="text-lg font-black text-gray-900">New Appointment</h3>
                <button 
                  onClick={() => setShowNewAppointment(false)}
                  className="text-gray-600 hover:text-gray-900"
                >
                  <X size={20} />
                </button>
              </div>
            </div>
            
            <form onSubmit={handleCreateAppointment} className="p-6 space-y-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Member *</label>
                <select
                  required
                  value={newAppointment.member_id}
                  onChange={(e) => setNewAppointment({...newAppointment, member_id: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="">Select member</option>
                  {members.map((member: any) => (
                    <option key={member.id || member._id} value={member.id || member._id}>
                      {member.first_name || member.firstName} {member.last_name || member.lastName}
                    </option>
                  ))}
                </select>
              </div>
              
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Date</label>
                  <div className="relative">
                    <input
                      type="date"
                      required
                      value={newAppointment.date}
                      onChange={(e) => setNewAppointment({...newAppointment, date: e.target.value})}
                      className="glass-input w-full pl-10 pr-4 py-2.5 rounded-xl font-medium"
                    />
                    <CalendarIcon className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={16} />
                  </div>
                </div>
                
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Time</label>
                  <div className="relative">
                    <input
                      type="time"
                      required
                      value={newAppointment.time}
                      onChange={(e) => setNewAppointment({...newAppointment, time: e.target.value})}
                      className="glass-input w-full pl-10 pr-4 py-2.5 rounded-xl font-medium"
                    />
                    <Clock className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={16} />
                  </div>
                </div>
              </div>
              
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Appointment Type</label>
                <select
                  value={newAppointment.type}
                  onChange={(e) => setNewAppointment({...newAppointment, type: e.target.value as any})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="consultation">Consultation</option>
                  <option value="diet_plan">Diet Plan</option>
                  <option value="progress_review">Progress Review</option>
                </select>
              </div>
              
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Notes</label>
                <textarea
                  value={newAppointment.notes}
                  onChange={(e) => setNewAppointment({...newAppointment, notes: e.target.value})}
                  rows={3}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Any additional notes..."
                />
              </div>
              
              <div className="flex justify-end gap-3 pt-4">
                <button
                  type="button"
                  onClick={() => setShowNewAppointment(false)}
                  className="btn-glass-secondary font-bold"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  className="btn-glass-primary font-bold"
                >
                  Schedule Appointment
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
      
      <div className="glass-card-premium overflow-hidden mb-6">
        <div className="border-b-2 border-white/50">
          <nav className="flex -mb-px">
            <button
              onClick={() => setActiveTab('today')}
              className={`py-4 px-6 text-center border-b-2 font-bold text-sm transition-colors ${
                activeTab === 'today'
                  ? 'glass-tab-button-active'
                  : 'glass-tab-button'
              }`}
            >
              <div className="flex items-center justify-center gap-2">
                <Calendar size={16} />
                <span>Today</span>
                <span className="ml-1 glass-badge">
                  {appointments.filter(a => a.status === 'scheduled' && a.date === new Date().toISOString().split('T')[0]).length}
                </span>
              </div>
            </button>
            <button
              onClick={() => setActiveTab('upcoming')}
              className={`py-4 px-6 text-center border-b-2 font-bold text-sm transition-colors ${
                activeTab === 'upcoming'
                  ? 'glass-tab-button-active'
                  : 'glass-tab-button'
              }`}
            >
              <div className="flex items-center justify-center gap-2">
                <ClockIcon size={16} />
                <span>Upcoming</span>
                <span className="ml-1 glass-badge">
                  {appointments.filter(a => a.status === 'scheduled' && a.date >= new Date().toISOString().split('T')[0]).length}
                </span>
              </div>
            </button>
            <button
              onClick={() => setActiveTab('completed')}
              className={`py-4 px-6 text-center border-b-2 font-bold text-sm transition-colors ${
                activeTab === 'completed'
                  ? 'glass-tab-button-active'
                  : 'glass-tab-button'
              }`}
            >
              <div className="flex items-center justify-center gap-2">
                <Check size={16} />
                <span>Completed</span>
                <span className="ml-1 glass-badge">
                  {appointments.filter(a => a.status === 'completed').length}
                </span>
              </div>
            </button>
            <div className="relative flex-1 flex justify-end items-center px-4">
              <div className="flex items-center glass-input rounded-xl overflow-hidden">
                <input
                  type="date"
                  value={activeTab === 'date' && selectedDate ? selectedDate.toISOString().split('T')[0] : ''}
                  onChange={(e) => {
                    setSelectedDate(new Date(e.target.value))
                    setActiveTab('date')
                  }}
                  className="py-2 px-3 focus:outline-none bg-transparent text-gray-900 font-medium"
                />
                <button 
                  type="button"
                  className="p-2 text-gray-600 hover:text-gray-900"
                  onClick={() => {
                    const dateInput = document.querySelector('input[type="date"]') as HTMLInputElement;
                    dateInput?.showPicker();
                  }}
                >
                  <Calendar size={18} />
                </button>
              </div>
            </div>
          </nav>
        </div>
        
        <div className="p-6">
          {isLoading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : appointments.length === 0 ? (
            <div className="text-center py-12">
              <Calendar className="mx-auto h-12 w-12 text-gray-400" />
              <h3 className="mt-2 text-sm font-black text-gray-900">No appointments</h3>
              <p className="mt-1 text-sm font-semibold text-gray-600">
                {activeTab === 'today' 
                  ? 'No appointments scheduled for today.' 
                  : activeTab === 'upcoming' 
                    ? 'No upcoming appointments.' 
                    : activeTab === 'completed' 
                      ? 'No completed appointments yet.' 
                      : 'No appointments on the selected date.'}
              </p>
              <div className="mt-6">
                <button
                  type="button"
                  onClick={() => setShowNewAppointment(true)}
                  className="btn-glass-primary font-bold flex items-center mx-auto"
                >
                  <Plus className="mr-2 h-5 w-5" />
                  New Appointment
                </button>
              </div>
            </div>
          ) : (
            <div className="space-y-4">
              {appointments.map((appointment) => (
                <div 
                  key={appointment.id} 
                  className="glass-card-premium p-4 hover:bg-white/30 transition-all"
                >
                  <div className="flex items-start justify-between">
                    <div className="flex-1">
                      <div className="flex items-center justify-between mb-2">
                        <div className="flex items-center space-x-3">
                          <div className="flex-shrink-0">
                            <div className="h-10 w-10 rounded-full bg-white/30 flex items-center justify-center border-2 border-white/50">
                              <User className="h-5 w-5 text-gray-900" />
                            </div>
                          </div>
                          <div>
                            <p className="text-sm font-black text-gray-900">
                              {appointment.memberName}
                            </p>
                            <div className="flex items-center text-sm text-gray-600 mt-1">
                              <Clock className="flex-shrink-0 mr-1.5 h-4 w-4" />
                              <p className="font-semibold">
                                {new Date(`${appointment.date}T${appointment.time}`).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                              </p>
                            </div>
                          </div>
                        </div>
                        <span className="glass-badge">
                          {getAppointmentTypeLabel(appointment.type)}
                        </span>
                      </div>
                      
                      {appointment.notes && (
                        <div className="mt-2 text-sm text-gray-600 font-semibold">
                          <p>{appointment.notes}</p>
                        </div>
                      )}
                    </div>
                    
                    <div className="ml-4 flex-shrink-0 flex">
                      {appointment.status === 'scheduled' && (
                        <div className="flex space-x-2">
                          <button
                            onClick={() => handleStatusUpdate(appointment.id, 'completed')}
                            className="btn-glass-success text-xs font-bold px-3 py-1.5"
                          >
                            Complete
                          </button>
                          <button
                            onClick={() => handleStatusUpdate(appointment.id, 'cancelled')}
                            className="btn-glass-danger text-xs font-bold px-3 py-1.5"
                          >
                            Cancel
                          </button>
                        </div>
                      )}
                      
                      {appointment.status === 'completed' && (
                        <span className="glass-badge bg-green-500/20 text-green-400 border-green-500/30">
                          Completed
                        </span>
                      )}
                      
                      {appointment.status === 'cancelled' && (
                        <span className="glass-badge bg-red-500/20 text-red-400 border-red-500/30">
                          Cancelled
                        </span>
                      )}
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
      
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
        <div className="glass-card-premium p-6">
          <h3 className="font-black text-gray-900 mb-4">Quick Stats</h3>
          <div className="space-y-4">
            <div className="flex items-center justify-between p-3 glass-list-item rounded-xl">
              <div>
                <p className="text-sm font-semibold text-white/70">Scheduled Today</p>
                <p className="text-xl font-black text-white">
                  {appointments.filter(a => a.status === 'scheduled' && a.date === new Date().toISOString().split('T')[0]).length}
                </p>
              </div>
              <div className="stat-icon">
                <Calendar className="h-6 w-6 text-[#87CEEB]" />
              </div>
            </div>
            
            <div className="flex items-center justify-between p-3 glass-list-item rounded-xl">
              <div>
                <p className="text-sm font-semibold text-white/70">Completed This Week</p>
                <p className="text-xl font-black text-white">
                  {appointments.filter(a => a.status === 'completed' && 
                    new Date(a.date) >= new Date(new Date().setDate(new Date().getDate() - 7))
                  ).length}
                </p>
              </div>
              <div className="stat-icon">
                <Check className="h-6 w-6 text-[#10B981]" />
              </div>
            </div>
            
            <div className="flex items-center justify-between p-3 glass-list-item rounded-xl">
              <div>
                <p className="text-sm font-semibold text-white/70">Diet Plan Consultations</p>
                <p className="text-xl font-black text-white">
                  {appointments.filter(a => a.type === 'diet_plan' && a.status === 'scheduled').length}
                </p>
              </div>
              <div className="stat-icon">
                <ClipboardList className="h-6 w-6 text-[#A855F7]" />
              </div>
            </div>
          </div>
        </div>
        
        <div className="md:col-span-2 glass-card-premium p-6 overflow-hidden">
          <h3 className="font-black text-white mb-4">Upcoming Schedule</h3>
          <div className="overflow-x-auto">
            <table className="min-w-full">
              <thead className="bg-white/30 border-b-2 border-white/50">
                <tr>
                  <th className="px-6 py-4 text-left text-xs font-black text-white uppercase tracking-wider">Time</th>
                  <th className="px-6 py-4 text-left text-xs font-black text-white uppercase tracking-wider">Member</th>
                  <th className="px-6 py-4 text-left text-xs font-black text-white uppercase tracking-wider">Type</th>
                  <th className="px-6 py-4 text-left text-xs font-black text-white uppercase tracking-wider">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y-2 divide-white/50">
                {appointments
                  .filter(a => a.status === 'scheduled')
                  .sort((a, b) => {
                    const timeA = new Date(`${a.date}T${a.time}`).getTime()
                    const timeB = new Date(`${b.date}T${b.time}`).getTime()
                    return timeA - timeB
                  })
                  .slice(0, 5)
                  .map((appointment) => (
                    <tr key={appointment.id} className="hover:bg-white/20 transition-colors">
                      <td className="px-6 py-4 whitespace-nowrap">
                        <div className="text-sm font-black text-white">
                          {new Date(`${appointment.date}T${appointment.time}`).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                        </div>
                        <div className="text-sm font-semibold text-white/70">
                          {new Date(appointment.date).toLocaleDateString('en-US', { weekday: 'short', month: 'short', day: 'numeric' })}
                        </div>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <div className="text-sm font-black text-white">
                          {appointment.memberName}
                        </div>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <span className="glass-badge">
                          {getAppointmentTypeLabel(appointment.type)}
                        </span>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <span className="glass-badge bg-yellow-500/20 text-yellow-400 border-yellow-500/30">
                          Scheduled
                        </span>
                      </td>
                    </tr>
                  ))}
                
                {appointments.filter(a => a.status === 'scheduled').length === 0 && (
                  <tr>
                    <td colSpan={4} className="px-6 py-4 text-center text-sm font-semibold text-white/70">
                      No upcoming appointments found
                    </td>
                  </tr>
                )}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  )
}

