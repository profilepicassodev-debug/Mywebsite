"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { ptManagerApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Heart, Plus, Users, Calendar, MessageSquare, Package, MapPin } from "lucide-react"

export default function MassageManagementPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [activeTab, setActiveTab] = useState<'therapists' | 'appointments' | 'slots' | 'feedback' | 'stock'>('therapists')
  const [stats, setStats] = useState({
    therapists: 0,
    appointments: 0,
    feedback: 0
  })

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['pt_manager', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchStats()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const fetchStats = async () => {
    try {
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [therapistsResponse, appointmentsResponse, feedbackResponse] = await Promise.all([
        ptManagerApi.getMassageTherapists(locationParams),
        ptManagerApi.getAppointmentSlots(locationParams),
        ptManagerApi.getMassageFeedback(locationParams)
      ])
      let therapists = Array.isArray(therapistsResponse?.data) ? therapistsResponse.data : (Array.isArray(therapistsResponse) ? therapistsResponse : [])
      let appointments = Array.isArray(appointmentsResponse?.data) ? appointmentsResponse.data : (Array.isArray(appointmentsResponse) ? appointmentsResponse : [])
      let feedback = Array.isArray(feedbackResponse?.data) ? feedbackResponse.data : (Array.isArray(feedbackResponse) ? feedbackResponse : [])
      
      // Client-side filtering as fallback
      if (userLocationId) {
        therapists = therapists.filter((t: any) => t.location_id === userLocationId)
        appointments = appointments.filter((a: any) => a.location_id === userLocationId)
        feedback = feedback.filter((f: any) => f.location_id === userLocationId)
      }
      
      setStats({
        therapists: therapists.length,
        appointments: appointments.length,
        feedback: feedback.length
      })
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch massage stats")
    }
  }

  return (
    <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Massage Management</h1>
          {userLocationName && (
            <span className="glass-badge flex items-center gap-1.5 px-2 sm:px-3 py-1 rounded-lg sm:rounded-full text-xs sm:text-sm font-bold w-fit">
              <MapPin size={12} className="sm:w-3.5 sm:h-3.5 text-gray-600" />
              <span className="text-gray-900 truncate">{userLocationName}</span>
            </span>
          )}
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
          Manage massage therapists, appointments, and operations
        </p>
      </div>

      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-6 mb-4 sm:mb-6">
        <StatCard title="Therapists" value={stats.therapists} icon={<Users />} color="brand-light-blue" />
        <StatCard title="Appointments" value={stats.appointments} icon={<Calendar />} color="green" />
        <StatCard title="Feedback" value={stats.feedback} icon={<MessageSquare />} color="purple" />
      </div>

      <div className="glass-card-premium mb-6">
        <div className="border-b border-white/20">
          <nav className="flex space-x-8 px-6">
            {[
              { id: 'therapists', label: 'Therapists', icon: Users },
              { id: 'appointments', label: 'Appointments', icon: Calendar },
              { id: 'slots', label: 'Slots', icon: Calendar },
              { id: 'feedback', label: 'Feedback', icon: MessageSquare },
              { id: 'stock', label: 'Stock', icon: Package }
            ].map((tab) => (
              <button
                key={tab.id}
                onClick={() => setActiveTab(tab.id as any)}
                className={`glass-tab-button ${activeTab === tab.id ? 'glass-tab-button-active' : ''} font-bold`}
              >
                <tab.icon className="h-4 w-4 inline mr-2" />
                {tab.label}
              </button>
            ))}
          </nav>
        </div>
      </div>

      {activeTab === 'therapists' && <TherapistsTab />}
      {activeTab === 'appointments' && <AppointmentsTab />}
      {activeTab === 'slots' && <SlotsTab />}
      {activeTab === 'feedback' && <FeedbackTab />}
      {activeTab === 'stock' && <StockTab />}
    </div>
  )
}

function StatCard({ title, value, icon, color }: any) {
  const colorMap: Record<string, { iconColor: string; orb: string }> = {
    'brand-light-blue': { iconColor: '#87CEEB', orb: 'gradient-orb-blue' },
    'green': { iconColor: '#10B981', orb: 'gradient-orb-green' },
    'purple': { iconColor: '#8B5CF6', orb: 'gradient-orb-purple' },
    'blue': { iconColor: '#87CEEB', orb: 'gradient-orb-blue' }
  }
  const colors = colorMap[color] || colorMap['brand-light-blue']
  
  return (
    <div className="stat-card-premium group">
      <div className={`absolute top-0 right-0 w-32 h-32 ${colors.orb} opacity-50`}></div>
      <div className="relative z-10">
        <div className="flex items-center justify-between">
          <div>
            <p className="text-sm font-bold text-gray-600">{title}</p>
            <p className="text-2xl font-black text-gray-900 mt-2 stat-number">{value}</p>
          </div>
          <div className="stat-icon" style={{ color: colors.iconColor }}>
            {icon}
          </div>
        </div>
      </div>
    </div>
  )
}

function TherapistsTab() {
  const { data: session } = useSession()
  const [therapists, setTherapists] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    name: "",
    phone: "",
    email: "",
    specialization: "",
    experience: ""
  })

  useEffect(() => {
    fetchTherapists()
  }, [])

  const fetchTherapists = async () => {
    try {
      setLoading(true)
      const response = await ptManagerApi.getMassageTherapists()
      const therapistsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setTherapists(therapistsData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch therapists")
      setTherapists([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Add location_id to payload
      const userLocationId = session?.user?.location_id
      const payload: any = { ...formData }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await ptManagerApi.createMassageTherapist(payload)
      setShowForm(false)
      setFormData({ name: "", phone: "", email: "", specialization: "", experience: "" })
      fetchTherapists()
      toast.success("Therapist created successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create therapist")
    }
  }

  return (
    <div className="glass-card-modern rounded-2xl p-6">
      <div className="flex justify-between items-center mb-6">
        <h2 className="text-xl font-semibold text-white">Massage Therapists</h2>
        <button
          onClick={() => setShowForm(true)}
          className="px-4 py-2 bg-brand-light-blue text-white rounded-lg hover:bg-brand-light-blue/90 flex items-center space-x-2"
        >
          <Plus className="h-4 w-4" />
          <span>Add Therapist</span>
        </button>
      </div>

      {showForm && (
        <div className="mb-6 p-4 bg-gray-50 dark:bg-gray-700 rounded-lg">
          <h3 className="font-semibold mb-4">Add New Therapist</h3>
          <form onSubmit={handleSubmit} className="space-y-4 relative">
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              <input
                type="text"
                placeholder="Name"
                required
                value={formData.name}
                onChange={(e) => setFormData({...formData, name: e.target.value})}
                className="px-4 py-2 border rounded-lg dark:bg-gray-600"
              />
              <input
                type="tel"
                placeholder="Phone"
                required
                value={formData.phone}
                onChange={(e) => setFormData({...formData, phone: e.target.value})}
                className="px-4 py-2 border rounded-lg dark:bg-gray-600"
              />
              <input
                type="email"
                placeholder="Email"
                value={formData.email}
                onChange={(e) => setFormData({...formData, email: e.target.value})}
                className="px-4 py-2 border rounded-lg dark:bg-gray-600"
              />
              <input
                type="text"
                placeholder="Specialization"
                value={formData.specialization}
                onChange={(e) => setFormData({...formData, specialization: e.target.value})}
                className="px-4 py-2 border rounded-lg dark:bg-gray-600"
              />
              <input
                type="text"
                placeholder="Experience (years)"
                value={formData.experience}
                onChange={(e) => setFormData({...formData, experience: e.target.value})}
                className="px-4 py-2 border rounded-lg dark:bg-gray-600"
              />
            </div>
            <div className="flex space-x-2">
              <button type="submit" className="px-4 py-2 bg-brand-light-blue text-white rounded-lg">Create</button>
              <button type="button" onClick={() => setShowForm(false)} className="px-4 py-2 bg-gray-300 rounded-lg">Cancel</button>
            </div>
          </form>
        </div>
      )}

      {loading ? (
        <div className="text-center py-12">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-brand-light-blue mx-auto"></div>
        </div>
      ) : (
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3 sm:gap-4">
          {therapists.map((therapist) => (
            <div key={therapist.id} className="p-4 border rounded-lg">
              <h3 className="font-semibold">{therapist.name}</h3>
              <p className="text-sm text-gray-500">{therapist.phone}</p>
              <p className="text-sm text-gray-500">{therapist.specialization}</p>
            </div>
          ))}
        </div>
      )}
    </div>
  )
}

function AppointmentsTab() {
  const [appointments, setAppointments] = useState<any[]>([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    fetchAppointments()
  }, [])

  const fetchAppointments = async () => {
    try {
      setLoading(true)
      const response = await ptManagerApi.getAppointmentSlots()
      const appointmentsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setAppointments(appointmentsData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch appointments")
      setAppointments([])
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="glass-card-modern rounded-2xl p-6">
      <h2 className="text-xl font-semibold text-white mb-4">Massage Appointments</h2>
      {loading ? (
        <div className="text-center py-12">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-brand-light-blue mx-auto"></div>
        </div>
      ) : (
        <div className="space-y-4 relative">
          {appointments.map((appointment) => (
            <div key={appointment.id} className="p-4 border rounded-lg">
              <div className="flex justify-between mb-2">
                <span className="font-medium">Member: {appointment.member_id || appointment.member_name}</span>
                <span className="text-sm text-gray-500">{appointment.date} {appointment.time}</span>
              </div>
              <p className="text-sm text-gray-600">Therapist: {appointment.therapist_id || appointment.therapist_name}</p>
            </div>
          ))}
          {appointments.length === 0 && (
            <div className="text-center py-12 text-gray-500">
              No appointments found
            </div>
          )}
        </div>
      )}
    </div>
  )
}

function SlotsTab() {
  const { data: session } = useSession()
  const [slots, setSlots] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    therapist_id: "",
    date: "",
    start_time: "",
    end_time: "",
    available: true
  })

  useEffect(() => {
    fetchSlots()
  }, [])

  const fetchSlots = async () => {
    try {
      setLoading(true)
      const response = await ptManagerApi.getAppointmentSlots()
      const slotsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setSlots(slotsData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch slots")
      setSlots([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Add location_id to payload
      const userLocationId = session?.user?.location_id
      const payload: any = { ...formData }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await ptManagerApi.createAppointmentSlot(payload)
      toast.success("Appointment slot created successfully")
      setShowForm(false)
      setFormData({ therapist_id: "", date: "", start_time: "", end_time: "", available: true })
      fetchSlots()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create slot")
    }
  }

  return (
    <div className="glass-card-modern rounded-2xl p-6">
      <div className="flex justify-between items-center mb-4">
        <h2 className="text-xl font-semibold text-white">Appointment Slots</h2>
        <button
          onClick={() => setShowForm(true)}
          className="px-4 py-2 bg-brand-light-blue text-white rounded-lg hover:bg-brand-light-blue/90 flex items-center space-x-2"
        >
          <Plus className="h-4 w-4" />
          <span>Add Slot</span>
        </button>
      </div>

      {showForm && (
        <div className="mb-6 p-4 bg-gray-50 dark:bg-gray-700 rounded-lg">
          <h3 className="font-semibold mb-4">Create Appointment Slot</h3>
          <form onSubmit={handleSubmit} className="space-y-4 relative">
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              <input
                type="text"
                placeholder="Therapist ID"
                required
                value={formData.therapist_id}
                onChange={(e) => setFormData({...formData, therapist_id: e.target.value})}
                className="px-4 py-2 border rounded-lg dark:bg-gray-600"
              />
              <input
                type="date"
                required
                value={formData.date}
                onChange={(e) => setFormData({...formData, date: e.target.value})}
                className="px-4 py-2 border rounded-lg dark:bg-gray-600"
              />
              <input
                type="time"
                placeholder="Start Time"
                required
                value={formData.start_time}
                onChange={(e) => setFormData({...formData, start_time: e.target.value})}
                className="px-4 py-2 border rounded-lg dark:bg-gray-600"
              />
              <input
                type="time"
                placeholder="End Time"
                required
                value={formData.end_time}
                onChange={(e) => setFormData({...formData, end_time: e.target.value})}
                className="px-4 py-2 border rounded-lg dark:bg-gray-600"
              />
            </div>
            <div className="flex space-x-2">
              <button type="submit" className="px-4 py-2 bg-brand-light-blue text-white rounded-lg">Create</button>
              <button type="button" onClick={() => setShowForm(false)} className="px-4 py-2 bg-gray-300 rounded-lg">Cancel</button>
            </div>
          </form>
        </div>
      )}

      {loading ? (
        <div className="text-center py-12">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-brand-light-blue mx-auto"></div>
        </div>
      ) : (
        <div className="space-y-4 relative">
          {slots.map((slot) => (
            <div key={slot.id} className="p-4 border rounded-lg">
              <div className="flex justify-between mb-2">
                <span className="font-medium">Therapist: {slot.therapist_id || slot.therapist_name}</span>
                <span className={`px-2 py-1 text-xs rounded-full ${
                  slot.available ? "bg-green-100 text-green-800" : "bg-red-100 text-red-800"
                }`}>
                  {slot.available ? "Available" : "Booked"}
                </span>
              </div>
              <p className="text-sm text-gray-600">{slot.date} {slot.start_time} - {slot.end_time}</p>
            </div>
          ))}
          {slots.length === 0 && (
            <div className="text-center py-12 text-gray-500">
              No slots found
            </div>
          )}
        </div>
      )}
    </div>
  )
}

function FeedbackTab() {
  const [feedback, setFeedback] = useState<any[]>([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    fetchFeedback()
  }, [])

  const fetchFeedback = async () => {
    try {
      setLoading(true)
      const response = await ptManagerApi.getMassageFeedback()
      const feedbackData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setFeedback(feedbackData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch feedback")
      setFeedback([])
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="glass-card-modern rounded-2xl p-6">
      <h2 className="text-xl font-semibold text-white mb-4">Massage Feedback</h2>
      {loading ? (
        <div className="text-center py-12">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-brand-light-blue mx-auto"></div>
        </div>
      ) : (
        <div className="space-y-4 relative">
          {feedback.map((item) => (
            <div key={item.id} className="p-4 border rounded-lg">
              <div className="flex justify-between mb-2">
                <span className="font-medium">Member: {item.member_id}</span>
                <span className="text-sm text-gray-500">{item.rating}/5 ⭐</span>
              </div>
              <p className="text-gray-600">{item.comments}</p>
            </div>
          ))}
        </div>
      )}
    </div>
  )
}

function StockTab() {
  const [stock, setStock] = useState<any[]>([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    fetchStock()
  }, [])

  const fetchStock = async () => {
    try {
      setLoading(true)
      const requisitionResponse = await ptManagerApi.getStockRequisition()
      const requisition = Array.isArray(requisitionResponse?.data) ? requisitionResponse.data : (Array.isArray(requisitionResponse) ? requisitionResponse : [])
      // TODO: Add stock_checklist API method if needed
      setStock(requisition)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch stock")
      setStock([])
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="glass-card-modern rounded-2xl p-6">
      <h2 className="text-xl font-semibold text-white mb-4">Massage Stock</h2>
      {loading ? (
        <div className="text-center py-12">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-brand-light-blue mx-auto"></div>
        </div>
      ) : (
        <div className="space-y-4 relative">
          {stock.map((item) => (
            <div key={item.id} className="p-4 border rounded-lg">
              <h3 className="font-medium">{item.item_name}</h3>
              <p className="text-sm text-gray-500">Quantity: {item.quantity}</p>
            </div>
          ))}
        </div>
      )}
    </div>
  )
}

