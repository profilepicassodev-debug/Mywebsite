"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi, bookingsApi, ptManagerApi } from "@/lib/services/api.service"
import { Calendar, Clock, User, Plus, X, Search, Filter, Waves, HandHeart } from "lucide-react"
import { format } from "date-fns"

type BookingType = 'swimming' | 'massage'

interface Booking {
  id: string
  member_id: string
  service: BookingType
  slot_date: string
  start_time: string
  end_time?: string
  therapist_id?: string
  status: string
  created_at?: string
  member?: {
    first_name?: string
    last_name?: string
    name?: string
    phone?: string
    email?: string
  }
  therapist?: {
    name?: string
  }
}

export default function BookingsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [bookings, setBookings] = useState<Booking[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [therapists, setTherapists] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [selectedType, setSelectedType] = useState<BookingType>('swimming')
  const [filterType, setFilterType] = useState<'all' | 'swimming' | 'massage'>('all')
  const [searchTerm, setSearchTerm] = useState("")
  const [formData, setFormData] = useState({
    member_id: "",
    service: "swimming" as BookingType,
    slot_date: new Date().toISOString().split('T')[0],
    start_time: "",
    end_time: "",
    therapist_id: "",
    lane_number: "",
    notes: ""
  })

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated") {
      router.push("/login")
      return
    }
    fetchData()
  }, [session, status, router])

  const fetchData = async () => {
    try {
      setLoading(true)
      
      // Fetch members
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      const membersResponse = await membersApi.getAll({ ...locationParams, limit: 5000, page: 1 })
      
      // Handle both paginated and array response formats
      let membersData: any[] = []
      if (membersResponse?.data) {
        if (Array.isArray(membersResponse.data)) {
          membersData = membersResponse.data
        } else if (membersResponse.data?.data && Array.isArray(membersResponse.data.data)) {
          // Paginated format: { data: [...], pagination: {...} }
          membersData = membersResponse.data.data
        }
      } else if (Array.isArray(membersResponse)) {
        membersData = membersResponse
      }
      
      // Filter by location on client side as fallback (backend should already filter)
      if (userLocationId) {
        membersData = membersData.filter((m: any) => !m.location_id || m.location_id === userLocationId)
      }
      
      setMembers(membersData)

      // Fetch therapists for massage bookings
      try {
        const therapistsResponse = await ptManagerApi.getMassageTherapists(locationParams)
        const therapistsData = Array.isArray(therapistsResponse?.data) ? therapistsResponse.data : (Array.isArray(therapistsResponse) ? therapistsResponse : [])
        setTherapists(therapistsData.filter((t: any) => t.location_id === userLocationId || !userLocationId))
      } catch (error) {
        console.error("Error fetching therapists:", error)
      }

      // Fetch bookings for both swimming and massage
      await fetchBookings()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
    } finally {
      setLoading(false)
    }
  }

  const fetchBookings = async () => {
    try {
      const userLocationId = session?.user?.location_id
      const allBookings: Booking[] = []

      // Fetch bookings from bookings API (for swimming and other services)
      try {
        const bookingsResponse = await bookingsApi.getAll({ location_id: userLocationId })
        const bookingsData = Array.isArray(bookingsResponse?.data) ? bookingsResponse.data : (Array.isArray(bookingsResponse) ? bookingsResponse : [])
        
        for (const booking of bookingsData) {
          const serviceType = booking.service_type || booking.service || 'swimming'
          if (serviceType === 'swimming' || serviceType === 'massage') {
            const member = members.find((m: any) => (m.id || m._id) === booking.member_id)
            allBookings.push({
              id: booking.id,
              member_id: booking.member_id || '',
              service: serviceType as BookingType,
              slot_date: booking.date || booking.slot_date || '',
              start_time: booking.time_slot || booking.start_time || '',
              end_time: booking.end_time,
              therapist_id: booking.therapist_id || booking.trainer_id,
              status: booking.status || 'confirmed',
              created_at: booking.created_at,
              member: member ? {
                first_name: member.first_name || member.firstName,
                last_name: member.last_name || member.lastName,
                name: member.name,
                phone: member.phone,
                email: member.email
              } : undefined,
              therapist: booking.therapist ? { name: booking.therapist.name } : undefined
            })
          }
        }
      } catch (error) {
        console.error("Error fetching bookings:", error)
      }

      // Also fetch massage appointment slots for compatibility
      try {
        const massageResponse = await ptManagerApi.getAppointmentSlots({ location_id: userLocationId })
        const massageSlots = Array.isArray(massageResponse?.data) ? massageResponse.data : (Array.isArray(massageResponse) ? massageResponse : [])
        
        for (const slot of massageSlots) {
          // Only add if not already in bookings (avoid duplicates)
          if ((slot.booked_by || slot.member_id) && !allBookings.find(b => b.id === slot.id)) {
            const member = members.find((m: any) => (m.id || m._id) === (slot.booked_by || slot.member_id))
            allBookings.push({
              id: slot.id,
              member_id: slot.booked_by || slot.member_id || '',
              service: 'massage',
              slot_date: slot.date || slot.slot_date || '',
              start_time: slot.time_slot || slot.start_time || '',
              end_time: slot.end_time,
              therapist_id: slot.therapist_id,
              status: slot.is_available === false ? 'booked' : 'available',
              created_at: slot.created_at,
              member: member ? {
                first_name: member.first_name || member.firstName,
                last_name: member.last_name || member.lastName,
                name: member.name,
                phone: member.phone,
                email: member.email
              } : undefined,
              therapist: slot.therapist ? { name: slot.therapist.name } : undefined
            })
          }
        }
      } catch (error) {
        console.error("Error fetching massage slots:", error)
      }

      // Sort by date and time
      allBookings.sort((a, b) => {
        const dateA = new Date(`${a.slot_date} ${a.start_time}`).getTime()
        const dateB = new Date(`${b.slot_date} ${b.start_time}`).getTime()
        return dateA - dateB
      })

      setBookings(allBookings)
    } catch (error: any) {
      console.error("Error fetching bookings:", error)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      const userLocationId = session?.user?.location_id

      // Create booking using bookings API (works for both swimming and massage)
      const payload: any = {
        member_id: formData.member_id,
        service_type: formData.service, // 'swimming' or 'massage'
        date: formData.slot_date,
        time_slot: formData.start_time,
        status: 'confirmed',
        location_id: userLocationId
      }

      // Add service-specific fields
      if (formData.service === 'massage' && formData.therapist_id) {
        payload.therapist_id = formData.therapist_id
      }

      if (formData.notes) {
        payload.notes = formData.notes
      }

      // For swimming, store lane_number in notes if provided
      if (formData.service === 'swimming' && formData.lane_number) {
        payload.notes = payload.notes ? `${payload.notes}\nLane: ${formData.lane_number}` : `Lane: ${formData.lane_number}`
      }

      await bookingsApi.create(payload)
      toast.success(`${formData.service === 'swimming' ? 'Swimming' : 'Massage'} slot booked successfully`)

      setShowForm(false)
      setFormData({
        member_id: "",
        service: "swimming",
        slot_date: new Date().toISOString().split('T')[0],
        start_time: "",
        end_time: "",
        therapist_id: "",
        lane_number: "",
        notes: ""
      })
      await fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || error?.response?.data?.detail || "Failed to create booking")
    }
  }

  const calculateEndTime = (startTime: string, duration: number = 60): string => {
    try {
      const [hours, minutes] = startTime.split(':').map(Number)
      const totalMinutes = hours * 60 + minutes + duration
      const endHours = Math.floor(totalMinutes / 60) % 24
      const endMinutes = totalMinutes % 60
      return `${endHours.toString().padStart(2, '0')}:${endMinutes.toString().padStart(2, '0')}`
    } catch {
      return startTime
    }
  }

  const handleCancelBooking = async (bookingId: string, service: BookingType) => {
    if (!confirm("Are you sure you want to cancel this booking?")) return
    
    try {
      // Try to cancel via bookings API first
      try {
        await bookingsApi.update(bookingId, { status: 'cancelled' })
        toast.success("Booking cancelled successfully")
        await fetchData()
        return
      } catch (bookingsError) {
        // If bookings API fails, try appointment_slots for massage
        if (service === 'massage') {
          await ptManagerApi.updateAppointmentSlot(bookingId, {
            is_available: true,
            booked_by: null,
            member_id: null
          })
          toast.success("Booking cancelled successfully")
          await fetchData()
          return
        }
        throw bookingsError
      }
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || error?.response?.data?.detail || "Failed to cancel booking")
    }
  }

  const filteredBookings = bookings.filter((booking) => {
    const matchesType = filterType === 'all' || booking.service === filterType
    const matchesSearch = !searchTerm || 
      (booking.member?.first_name || '').toLowerCase().includes(searchTerm.toLowerCase()) ||
      (booking.member?.last_name || '').toLowerCase().includes(searchTerm.toLowerCase()) ||
      (booking.member?.name || '').toLowerCase().includes(searchTerm.toLowerCase()) ||
      (booking.member?.phone || '').includes(searchTerm)
    return matchesType && matchesSearch
  })

  const getMemberName = (booking: Booking) => {
    if (booking.member) {
      return `${booking.member.first_name || ''} ${booking.member.last_name || ''}`.trim() || booking.member.name || 'Unknown'
    }
    return 'Unknown Member'
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <div className="flex items-center gap-3 mb-2">
          <h1 className="text-3xl font-black text-gray-900 tracking-tight">Slot Bookings</h1>
          {(session?.user as any)?.location_name && (
            <span className="glass-badge flex items-center gap-1.5 px-3 py-1 rounded-full text-sm font-bold">
              <span className="text-gray-900">{(session?.user as any)?.location_name}</span>
            </span>
          )}
        </div>
        <p className="text-base text-gray-600 font-semibold">
          Manage swimming tank and massage slot bookings
        </p>
      </div>

      {/* Actions */}
      <div className="flex items-center justify-between gap-4">
        <div className="flex items-center gap-3 flex-1">
          <div className="relative flex-1 max-w-md">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
            <input
              type="text"
              placeholder="Search by member name or phone..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="glass-input w-full pl-10 pr-4 py-2.5 rounded-xl font-medium"
            />
          </div>
          
          <div className="flex gap-2">
            <button
              onClick={() => setFilterType('all')}
              className={`px-4 py-2 rounded-xl font-bold text-sm transition-all ${
                filterType === 'all'
                  ? 'glass-card-strong text-white'
                  : 'glass-card text-gray-700 hover:text-gray-900'
              }`}
            >
              All
            </button>
            <button
              onClick={() => setFilterType('swimming')}
              className={`px-4 py-2 rounded-xl font-bold text-sm transition-all flex items-center gap-2 ${
                filterType === 'swimming'
                  ? 'glass-card-strong text-white'
                  : 'glass-card text-gray-700 hover:text-gray-900'
              }`}
            >
              <Waves size={16} />
              Swimming
            </button>
            <button
              onClick={() => setFilterType('massage')}
              className={`px-4 py-2 rounded-xl font-bold text-sm transition-all flex items-center gap-2 ${
                filterType === 'massage'
                  ? 'glass-card-strong text-white'
                  : 'glass-card text-gray-700 hover:text-gray-900'
              }`}
            >
              <HandHeart size={16} />
              Massage
            </button>
          </div>
        </div>

        <button
          onClick={() => {
            setShowForm(true)
            setSelectedType('swimming')
            setFormData({
              ...formData,
              service: 'swimming'
            })
          }}
          className="btn-glass-primary font-bold flex items-center px-6 py-3"
        >
          <Plus size={20} className="mr-2" />
          New Booking
        </button>
      </div>

      {/* Booking Form Modal */}
      {showForm && (
        <div className="glass-card-premium p-6">
          <div className="flex items-center justify-between mb-6">
            <h2 className="text-2xl font-black text-gray-900">Create New Booking</h2>
            <button
              onClick={() => setShowForm(false)}
              className="p-2 hover:bg-gray-100 rounded-full transition-colors"
            >
              <X size={20} className="text-gray-600" />
            </button>
          </div>

          {/* Service Type Selection */}
          <div className="flex gap-3 mb-6">
            <button
              onClick={() => {
                setSelectedType('swimming')
                setFormData({ ...formData, service: 'swimming', therapist_id: '' })
              }}
              className={`flex-1 px-6 py-4 rounded-xl font-bold text-lg transition-all flex items-center justify-center gap-3 ${
                selectedType === 'swimming'
                  ? 'glass-card-strong text-white'
                  : 'glass-card text-gray-700 hover:text-gray-900'
              }`}
            >
              <Waves size={24} />
              Swimming Tank
            </button>
            <button
              onClick={() => {
                setSelectedType('massage')
                setFormData({ ...formData, service: 'massage' })
              }}
              className={`flex-1 px-6 py-4 rounded-xl font-bold text-lg transition-all flex items-center justify-center gap-3 ${
                selectedType === 'massage'
                  ? 'glass-card-strong text-white'
                  : 'glass-card text-gray-700 hover:text-gray-900'
              }`}
            >
              <HandHeart size={24} />
              Massage
            </button>
          </div>

          <form onSubmit={handleSubmit} className="space-y-4">
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Member *</label>
              <select
                required
                value={formData.member_id}
                onChange={(e) => setFormData({...formData, member_id: e.target.value})}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              >
                <option value="">Select Member</option>
                {members.map((member) => {
                  const memberId = member.id || member._id
                  const firstName = member.firstName || member.first_name || ""
                  const lastName = member.lastName || member.last_name || ""
                  const fullName = `${firstName} ${lastName}`.trim() || member.name || "Unknown"
                  return (
                    <option key={memberId} value={memberId}>
                      {fullName} - {member.phone || member.email || 'No contact'}
                    </option>
                  )
                })}
              </select>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Date *</label>
                <input
                  type="date"
                  required
                  value={formData.slot_date}
                  onChange={(e) => setFormData({...formData, slot_date: e.target.value})}
                  min={new Date().toISOString().split('T')[0]}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>

              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Start Time *</label>
                <input
                  type="time"
                  required
                  value={formData.start_time}
                  onChange={(e) => {
                    setFormData({
                      ...formData,
                      start_time: e.target.value,
                      end_time: e.target.value ? calculateEndTime(e.target.value) : ''
                    })
                  }}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
            </div>

            {selectedType === 'massage' && (
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Therapist</label>
                <select
                  value={formData.therapist_id}
                  onChange={(e) => setFormData({...formData, therapist_id: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="">Any Available</option>
                  {therapists.map((therapist) => (
                    <option key={therapist.id} value={therapist.id}>
                      {therapist.name || therapist.therapist_name || 'Unknown Therapist'}
                    </option>
                  ))}
                </select>
              </div>
            )}

            {selectedType === 'swimming' && (
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Lane Number (Optional)</label>
                <input
                  type="text"
                  value={formData.lane_number}
                  onChange={(e) => setFormData({...formData, lane_number: e.target.value})}
                  placeholder="e.g., Lane 1, Lane 2"
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
            )}

            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Notes (Optional)</label>
              <textarea
                value={formData.notes}
                onChange={(e) => setFormData({...formData, notes: e.target.value})}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                rows={3}
                placeholder="Additional notes..."
              />
            </div>

            <div className="flex space-x-3 pt-4">
              <button
                type="submit"
                className="btn-glass-primary flex-1 font-bold"
              >
                Create Booking
              </button>
              <button
                type="button"
                onClick={() => setShowForm(false)}
                className="btn-glass-premium text-gray-700 font-bold px-6"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Bookings List */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : filteredBookings.length === 0 ? (
        <div className="text-center py-12 glass-card-premium">
          <Calendar className="h-12 w-12 text-gray-400 mx-auto mb-4" />
          <p className="text-gray-600 font-semibold">No bookings found</p>
        </div>
      ) : (
        <div className="glass-card-premium overflow-hidden">
          <div className="overflow-x-auto">
            <table className="min-w-full divide-y-2 divide-white/50">
              <thead className="bg-white/30">
                <tr>
                  <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Service</th>
                  <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Member</th>
                  <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Date & Time</th>
                  <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Therapist/Lane</th>
                  <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Status</th>
                  <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y-2 divide-white/50">
                {filteredBookings.map((booking) => (
                  <tr key={booking.id} className="hover:bg-white/20 transition-colors">
                    <td className="px-6 py-4 whitespace-nowrap">
                      <div className="flex items-center gap-2">
                        {booking.service === 'swimming' ? (
                          <Waves className="h-5 w-5 text-blue-500" />
                        ) : (
                          <HandHeart className="h-5 w-5 text-pink-500" />
                        )}
                        <span className="text-sm font-black text-gray-900 capitalize">{booking.service}</span>
                      </div>
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap">
                      <div className="text-sm font-black text-gray-900">{getMemberName(booking)}</div>
                      {booking.member?.phone && (
                        <div className="text-xs text-gray-600 font-semibold">{booking.member.phone}</div>
                      )}
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap">
                      <div className="flex items-center gap-2 text-sm font-semibold text-gray-900">
                        <Calendar size={14} />
                        <span>{booking.slot_date ? format(new Date(booking.slot_date), 'MMM dd, yyyy') : 'N/A'}</span>
                      </div>
                      <div className="flex items-center gap-2 text-xs text-gray-600 mt-1">
                        <Clock size={12} />
                        <span>{booking.start_time}{booking.end_time ? ` - ${booking.end_time}` : ''}</span>
                      </div>
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">
                      {booking.service === 'massage' 
                        ? (booking.therapist?.name || booking.therapist_id || 'Any Available')
                        : (booking as any).lane_number || 'Any Available'
                      }
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap">
                      <span className={`px-2 py-1 rounded-full text-xs font-bold ${
                        booking.status === 'booked' || booking.status === 'confirmed'
                          ? 'bg-green-100 text-green-800'
                          : booking.status === 'cancelled'
                          ? 'bg-red-100 text-red-800'
                          : 'bg-yellow-100 text-yellow-800'
                      }`}>
                        {booking.status.charAt(0).toUpperCase() + booking.status.slice(1)}
                      </span>
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap text-sm">
                      <button
                        onClick={() => handleCancelBooking(booking.id, booking.service)}
                        className="px-3 py-1.5 bg-red-100 text-red-700 rounded-lg font-bold hover:bg-red-200 transition-colors text-xs"
                      >
                        Cancel
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      )}
    </div>
  )
}

