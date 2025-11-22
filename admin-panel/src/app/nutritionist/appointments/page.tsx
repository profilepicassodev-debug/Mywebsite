"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { PageTemplate } from "@/components/PageTemplate"
import { Calendar, Clock, User, Search, Filter, Plus, Check, X, Clock as ClockIcon, Calendar as CalendarIcon } from "lucide-react"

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
  const [appointments, setAppointments] = useState<Appointment[]>([])
  const [isLoading, setIsLoading] = useState(true)
  const [activeTab, setActiveTab] = useState('today')
  const [selectedDate, setSelectedDate] = useState<Date>(new Date())
  const [showNewAppointment, setShowNewAppointment] = useState(false)
  const [newAppointment, setNewAppointment] = useState({
    memberName: '',
    date: '',
    time: '',
    type: 'consultation',
    notes: ''
  })

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "nutritionist") {
      router.push("/login")
      return
    }
    fetchAppointments()
  }, [session, status, router, activeTab, selectedDate])

  const fetchAppointments = async () => {
    try {
      setIsLoading(true)
      const response = await nutritionistApi.getAppointments({
        date: selectedDate || undefined,
        status: activeTab !== 'all' ? activeTab : undefined,
      })
      
      const appointmentsData = Array.isArray(response.data) ? response.data : response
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
      toast.error(error?.response?.data?.message || "Failed to fetch appointments")
      setAppointments([])
    } finally {
      setIsLoading(false)
    }
  }

  const handleStatusUpdate = (id: number, status: 'completed' | 'cancelled') => {
    setAppointments(appointments.map(a => 
      a.id === id ? { ...a, status } : a
    ))
    // TODO: Call API to update status
  }

  const handleCreateAppointment = (e: React.FormEvent) => {
    e.preventDefault()
    // TODO: Call API to create appointment
    const newAppt: Appointment = {
      id: Math.floor(Math.random() * 1000),
      memberName: newAppointment.memberName,
      date: newAppointment.date,
      time: newAppointment.time,
      type: newAppointment.type as any,
      status: 'scheduled',
      notes: newAppointment.notes
    }
    
    setAppointments([...appointments, newAppt])
    setShowNewAppointment(false)
    setNewAppointment({
      memberName: '',
      date: '',
      time: '',
      type: 'consultation',
      notes: ''
    })
  }

  const getAppointmentTypeColor = (type: string) => {
    switch(type) {
      case 'diet_plan':
        return 'bg-blue-100 text-blue-800'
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
    <PageTemplate 
      title="Appointments"
      actions={
        <div className="flex gap-3">
          <div className="relative">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
            <input 
              type="text" 
              placeholder="Search members..." 
              className="pl-10 pr-4 py-2 border rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
            />
          </div>
          <button 
            onClick={() => setShowNewAppointment(true)}
            className="flex items-center gap-2 px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700"
          >
            <Plus size={18} />
            New Appointment
          </button>
        </div>
      }
    >
      {/* New Appointment Modal */}
      {showNewAppointment && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
          <div className="bg-white rounded-lg shadow-xl w-full max-w-md">
            <div className="p-6">
              <div className="flex justify-between items-center mb-4">
                <h3 className="text-lg font-semibold">New Appointment</h3>
                <button 
                  onClick={() => setShowNewAppointment(false)}
                  className="text-gray-500 hover:text-gray-700"
                >
                  <X size={20} />
                </button>
              </div>
              
              <form onSubmit={handleCreateAppointment} className="space-y-4">
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">Member Name</label>
                  <input
                    type="text"
                    required
                    value={newAppointment.memberName}
                    onChange={(e) => setNewAppointment({...newAppointment, memberName: e.target.value})}
                    className="w-full px-3 py-2 border rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
                    placeholder="Enter member name"
                  />
                </div>
                
                <div className="grid grid-cols-2 gap-4">
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-1">Date</label>
                    <div className="relative">
                      <input
                        type="date"
                        required
                        value={newAppointment.date}
                        onChange={(e) => setNewAppointment({...newAppointment, date: e.target.value})}
                        className="w-full pl-10 pr-3 py-2 border rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
                      />
                      <CalendarIcon className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={16} />
                    </div>
                  </div>
                  
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-1">Time</label>
                    <div className="relative">
                      <input
                        type="time"
                        required
                        value={newAppointment.time}
                        onChange={(e) => setNewAppointment({...newAppointment, time: e.target.value})}
                        className="w-full pl-10 pr-3 py-2 border rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
                      />
                      <Clock className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={16} />
                    </div>
                  </div>
                </div>
                
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">Appointment Type</label>
                  <select
                    value={newAppointment.type}
                    onChange={(e) => setNewAppointment({...newAppointment, type: e.target.value as any})}
                    className="w-full px-3 py-2 border rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
                  >
                    <option value="consultation">Consultation</option>
                    <option value="diet_plan">Diet Plan</option>
                    <option value="progress_review">Progress Review</option>
                  </select>
                </div>
                
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">Notes</label>
                  <textarea
                    value={newAppointment.notes}
                    onChange={(e) => setNewAppointment({...newAppointment, notes: e.target.value})}
                    rows={3}
                    className="w-full px-3 py-2 border rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
                    placeholder="Any additional notes..."
                  />
                </div>
                
                <div className="flex justify-end gap-3 pt-2">
                  <button
                    type="button"
                    onClick={() => setShowNewAppointment(false)}
                    className="px-4 py-2 border border-gray-300 rounded-lg text-gray-700 hover:bg-gray-50"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    className="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700"
                  >
                    Schedule Appointment
                  </button>
                </div>
              </form>
            </div>
          </div>
        </div>
      )}
      
      <div className="bg-white rounded-lg shadow overflow-hidden mb-6">
        <div className="border-b border-gray-200">
          <nav className="flex -mb-px">
            <button
              onClick={() => setActiveTab('today')}
              className={`py-4 px-6 text-center border-b-2 font-medium text-sm ${
                activeTab === 'today'
                  ? 'border-blue-500 text-blue-600'
                  : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
              }`}
            >
              <div className="flex items-center justify-center gap-2">
                <Calendar size={16} />
                <span>Today</span>
                <span className="ml-1 bg-blue-100 text-blue-800 text-xs font-semibold px-2.5 py-0.5 rounded-full">
                  {appointments.filter(a => a.status === 'scheduled' && a.date === new Date().toISOString().split('T')[0]).length}
                </span>
              </div>
            </button>
            <button
              onClick={() => setActiveTab('upcoming')}
              className={`py-4 px-6 text-center border-b-2 font-medium text-sm ${
                activeTab === 'upcoming'
                  ? 'border-blue-500 text-blue-600'
                  : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
              }`}
            >
              <div className="flex items-center justify-center gap-2">
                <ClockIcon size={16} />
                <span>Upcoming</span>
                <span className="ml-1 bg-green-100 text-green-800 text-xs font-semibold px-2.5 py-0.5 rounded-full">
                  {appointments.filter(a => a.status === 'scheduled' && a.date >= new Date().toISOString().split('T')[0]).length}
                </span>
              </div>
            </button>
            <button
              onClick={() => setActiveTab('completed')}
              className={`py-4 px-6 text-center border-b-2 font-medium text-sm ${
                activeTab === 'completed'
                  ? 'border-blue-500 text-blue-600'
                  : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
              }`}
            >
              <div className="flex items-center justify-center gap-2">
                <Check size={16} />
                <span>Completed</span>
                <span className="ml-1 bg-gray-100 text-gray-800 text-xs font-semibold px-2.5 py-0.5 rounded-full">
                  {appointments.filter(a => a.status === 'completed').length}
                </span>
              </div>
            </button>
            <div className="relative flex-1 flex justify-end items-center px-4">
              <div className="flex items-center border rounded-lg overflow-hidden">
                <input
                  type="date"
                  value={activeTab === 'date' && selectedDate ? selectedDate.toISOString().split('T')[0] : ''}
                  onChange={(e) => {
                    setSelectedDate(new Date(e.target.value))
                    setActiveTab('date')
                  }}
                  className="py-2 px-3 focus:outline-none"
                />
                <button 
                  type="button"
                  className="p-2 text-gray-500 hover:text-gray-700"
                  onClick={() => document.querySelector('input[type="date"]')?.showPicker()}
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
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-blue-500"></div>
            </div>
          ) : appointments.length === 0 ? (
            <div className="text-center py-12">
              <Calendar className="mx-auto h-12 w-12 text-gray-400" />
              <h3 className="mt-2 text-sm font-medium text-gray-900">No appointments</h3>
              <p className="mt-1 text-sm text-gray-500">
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
                  className="inline-flex items-center px-4 py-2 border border-transparent shadow-sm text-sm font-medium rounded-md text-white bg-blue-600 hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
                >
                  <Plus className="-ml-1 mr-2 h-5 w-5" />
                  New Appointment
                </button>
              </div>
            </div>
          ) : (
            <div className="space-y-4">
              {appointments.map((appointment) => (
                <div 
                  key={appointment.id} 
                  className="border rounded-lg p-4 hover:shadow-md transition-shadow"
                >
                  <div className="flex items-start justify-between">
                    <div className="flex-1">
                      <div className="flex items-center justify-between">
                        <div className="flex items-center space-x-3">
                          <div className="flex-shrink-0">
                            <div className="h-10 w-10 rounded-full bg-gray-200 flex items-center justify-center">
                              <User className="h-5 w-5 text-gray-500" />
                            </div>
                          </div>
                          <div>
                            <p className="text-sm font-medium text-gray-900">
                              {appointment.memberName}
                            </p>
                            <div className="flex items-center text-sm text-gray-500">
                              <Clock className="flex-shrink-0 mr-1.5 h-4 w-4 text-gray-400" />
                              <p>
                                {new Date(`${appointment.date}T${appointment.time}`).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                              </p>
                            </div>
                          </div>
                        </div>
                        <span className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium ${getAppointmentTypeColor(appointment.type)}`}>
                          {getAppointmentTypeLabel(appointment.type)}
                        </span>
                      </div>
                      
                      {appointment.notes && (
                        <div className="mt-2 text-sm text-gray-500">
                          <p>{appointment.notes}</p>
                        </div>
                      )}
                    </div>
                    
                    <div className="ml-4 flex-shrink-0 flex">
                      {appointment.status === 'scheduled' && (
                        <div className="flex space-x-2">
                          <button
                            onClick={() => handleStatusUpdate(appointment.id, 'completed')}
                            className="inline-flex items-center px-3 py-1.5 border border-transparent text-xs font-medium rounded-md shadow-sm text-white bg-green-600 hover:bg-green-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-green-500"
                          >
                            Complete
                          </button>
                          <button
                            onClick={() => handleStatusUpdate(appointment.id, 'cancelled')}
                            className="inline-flex items-center px-3 py-1.5 border border-gray-300 shadow-sm text-xs font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
                          >
                            Cancel
                          </button>
                        </div>
                      )}
                      
                      {appointment.status === 'completed' && (
                        <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-green-100 text-green-800">
                          Completed
                        </span>
                      )}
                      
                      {appointment.status === 'cancelled' && (
                        <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-red-100 text-red-800">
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
        <div className="bg-white p-6 rounded-lg shadow">
          <h3 className="font-semibold mb-4">Quick Stats</h3>
          <div className="space-y-4">
            <div className="flex items-center justify-between p-3 bg-blue-50 rounded-lg">
              <div>
                <p className="text-sm text-gray-500">Scheduled Today</p>
                <p className="text-xl font-semibold">
                  {appointments.filter(a => a.status === 'scheduled' && a.date === new Date().toISOString().split('T')[0]).length}
                </p>
              </div>
              <div className="p-2 bg-blue-100 rounded-lg">
                <Calendar className="h-6 w-6 text-blue-600" />
              </div>
            </div>
            
            <div className="flex items-center justify-between p-3 bg-green-50 rounded-lg">
              <div>
                <p className="text-sm text-gray-500">Completed This Week</p>
                <p className="text-xl font-semibold">
                  {appointments.filter(a => a.status === 'completed' && 
                    new Date(a.date) >= new Date(new Date().setDate(new Date().getDate() - 7))
                  ).length}
                </p>
              </div>
              <div className="p-2 bg-green-100 rounded-lg">
                <Check className="h-6 w-6 text-green-600" />
              </div>
            </div>
            
            <div className="flex items-center justify-between p-3 bg-purple-50 rounded-lg">
              <div>
                <p className="text-sm text-gray-500">Diet Plan Consultations</p>
                <p className="text-xl font-semibold">
                  {appointments.filter(a => a.type === 'diet_plan' && a.status === 'scheduled').length}
                </p>
              </div>
              <div className="p-2 bg-purple-100 rounded-lg">
                <ClipboardList className="h-6 w-6 text-purple-600" />
              </div>
            </div>
          </div>
        </div>
        
        <div className="md:col-span-2 bg-white p-6 rounded-lg shadow">
          <h3 className="font-semibold mb-4">Upcoming Schedule</h3>
          <div className="overflow-x-auto">
            <table className="min-w-full divide-y divide-gray-200">
              <thead>
                <tr>
                  <th scope="col" className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                    Time
                  </th>
                  <th scope="col" className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                    Member
                  </th>
                  <th scope="col" className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                    Type
                  </th>
                  <th scope="col" className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                    Status
                  </th>
                </tr>
              </thead>
              <tbody className="bg-white divide-y divide-gray-200">
                {appointments
                  .filter(a => a.status === 'scheduled')
                  .sort((a, b) => {
                    const timeA = new Date(`${a.date}T${a.time}`).getTime()
                    const timeB = new Date(`${b.date}T${b.time}`).getTime()
                    return timeA - timeB
                  })
                  .slice(0, 5)
                  .map((appointment) => (
                    <tr key={appointment.id} className="hover:bg-gray-50">
                      <td className="px-6 py-4 whitespace-nowrap">
                        <div className="text-sm font-medium text-gray-900">
                          {new Date(`${appointment.date}T${appointment.time}`).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                        </div>
                        <div className="text-sm text-gray-500">
                          {new Date(appointment.date).toLocaleDateString('en-US', { weekday: 'short', month: 'short', day: 'numeric' })}
                        </div>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <div className="text-sm font-medium text-gray-900">
                          {appointment.memberName}
                        </div>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <span className={`px-2 inline-flex text-xs leading-5 font-semibold rounded-full ${getAppointmentTypeColor(appointment.type)}`}>
                          {getAppointmentTypeLabel(appointment.type)}
                        </span>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <span className="px-2 inline-flex text-xs leading-5 font-semibold rounded-full bg-yellow-100 text-yellow-800">
                          Scheduled
                        </span>
                      </td>
                    </tr>
                  ))}
                
                {appointments.filter(a => a.status === 'scheduled').length === 0 && (
                  <tr>
                    <td colSpan={4} className="px-6 py-4 text-center text-sm text-gray-500">
                      No upcoming appointments found
                    </td>
                  </tr>
                )}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </PageTemplate>
  )
}

// Add missing icon component
function ClipboardList(props: React.SVGProps<SVGSVGElement>) {
  return (
    <svg
      {...props}
      xmlns="http://www.w3.org/2000/svg"
      width="24"
      height="24"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
    >
      <rect width="8" height="4" x="8" y="2" rx="1" ry="1" />
      <path d="M16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2" />
      <path d="M12 11h4" />
      <path d="M12 16h4" />
      <path d="M8 11h.01" />
      <path d="M8 16h.01" />
    </svg>
  )
}
