"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSearchParams } from "next/navigation"
import { useSession } from "next-auth/react"
import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query"
import { toast } from "sonner"
import { membersApi, bookingsApi, staffApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { 
  Calendar, Clock, User, Plus, X, Search, ChevronLeft, ChevronRight,
  Filter, Check, XCircle, AlertCircle, Users, MapPin, Phone, Mail,
  Edit, Trash2, CalendarDays, Timer, UserCircle
} from "lucide-react"
import { format, addDays, startOfWeek, endOfWeek, isSameDay, parseISO, addWeeks, subWeeks } from "date-fns"
import { StatusBadge } from "@/components/ui/status-badge"

interface Booking {
  id: string
  member_id: string
  service_type: string
  therapist_id?: string
  therapist_name?: string
  location_id?: string
  booking_date: string
  start_time: string
  end_time: string
  duration_minutes: number
  lane_number?: number
  status: string
  booking_source: string
  notes?: string
  members?: {
    id: string
    full_name?: string
    first_name?: string
    last_name?: string
    email?: string
    phone?: string
  }
}

interface BookingSlot {
  id: string
  slot_name: string
  service_type: string
  location_id?: string
  day_of_week?: number
  specific_date?: string
  start_time: string
  end_time: string
  duration_minutes: number
  max_capacity: number
  therapist_id?: string
  therapist_name?: string
  lane_number?: number
  is_active: boolean
  price?: number
  description?: string
  color?: string
}

const SERVICE_TYPES = [
  { value: 'spa', label: 'Spa', icon: '💆', color: '#EC4899' },
  { value: 'massage', label: 'Massage', icon: '💆‍♂️', color: '#8B5CF6' },
  { value: 'physiotherapy', label: 'Physiotherapy', icon: '🏥', color: '#3B82F6' },
  { value: 'swimming', label: 'Swimming', icon: '🏊', color: '#06B6D4' },
  { value: 'pt', label: 'Personal Training', icon: '💪', color: '#F59E0B' },
  { value: 'nutrition', label: 'Nutrition', icon: '🥗', color: '#10B981' },
]

const STATUS_COLORS = {
  confirmed: 'bg-green-100 text-green-800 border-green-300',
  completed: 'bg-blue-100 text-blue-800 border-blue-300',
  cancelled: 'bg-red-100 text-red-800 border-red-300',
  no_show: 'bg-gray-100 text-gray-800 border-gray-300',
  rescheduled: 'bg-yellow-100 text-yellow-800 border-yellow-300',
}

export default function BookingsPage() {
  const router = useRouter()
  const searchParams = useSearchParams()
  const { data: session, status } = useSession()
  const { selectedLocation, isSuperAdmin } = useLocation()
  const queryClient = useQueryClient()

  const [viewMode, setViewMode] = useState<'calendar' | 'list'>('calendar')
  const [selectedDate, setSelectedDate] = useState(new Date())
  const [currentWeek, setCurrentWeek] = useState(new Date())
  const [selectedService, setSelectedService] = useState<string>('all')
  const [searchTerm, setSearchTerm] = useState("")
  const [showBookingModal, setShowBookingModal] = useState(false)
  const [showSlotModal, setShowSlotModal] = useState(false)
  const [editingBooking, setEditingBooking] = useState<Booking | null>(null)
  const [selectedSlot, setSelectedSlot] = useState<any>(null)

  // Get location_id for queries
  const userLocationId = session?.user?.location_id || null
  const locationId = isSuperAdmin ? selectedLocation : userLocationId
  
  console.log('[LOCATION] User location from session:', userLocationId)
  console.log('[LOCATION] Final locationId for queries:', locationId)
  console.log('[LOCATION] Session user:', session?.user)
  console.log('[LOCATION] User email:', session?.user?.email)
  
  // IMPORTANT: If user's location was recently changed in admin panel,
  // they need to log out and log back in for the session to update
  // OR we can force a session update using next-auth's update() function
  useEffect(() => {
    if (session?.user?.email?.includes('kolhapur') && userLocationId !== 'b2c3d4e5-f6a7-8901-bcde-f12345678901') {
      console.warn('⚠️ [LOCATION] User email suggests Kolhapur but location_id mismatch. Session may need refresh.')
      console.warn('⚠️ [LOCATION] User should log out and log back in to refresh session.')
    }
  }, [session, userLocationId])

  // Authentication check
  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['front_desk', 'admin', 'superadmin', 'super_admin', 'accountant']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
    }
  }, [status, session, router])

  // Preselect service from query param (used by dashboard shortcuts)
  useEffect(() => {
    const service = (searchParams?.get('service') || searchParams?.get('service_type') || '').toLowerCase()
    if (!service) return
    const allowed = new Set(SERVICE_TYPES.map(s => s.value))
    if (allowed.has(service)) {
      setSelectedService(service)
    }
  }, [searchParams])

  // Fetch bookings
  const { data: bookingsData = [], isLoading: bookingsLoading, refetch: refetchBookings } = useQuery({
    queryKey: ['bookings', locationId, selectedDate],
    queryFn: async () => {
      const startDate = format(startOfWeek(currentWeek), 'yyyy-MM-dd')
      const endDate = format(endOfWeek(currentWeek), 'yyyy-MM-dd')
      
      const params: any = {
        date_from: startDate,
        date_to: endDate,
        limit: 1000
      }
      
      if (locationId) params.location_id = locationId
      if (selectedService !== 'all') params.service_type = selectedService
      
      const response = await bookingsApi.getAll(params)
      return Array.isArray(response) ? response : []
    },
    enabled: status === 'authenticated',
  })
  
  // Ensure bookings is always an array
  const bookings = Array.isArray(bookingsData) ? bookingsData : []

  // Fetch members - DO NOT filter by location, get ALL members for dropdown
  const { data: membersData = [], isLoading: membersLoading } = useQuery({
    queryKey: ['members-all-locations'], // Remove locationId from key to share cache across locations
    queryFn: async () => {
      try {
        // Fetch ALL members without any filters to ensure dropdown has everyone
        const params: any = { 
          limit: 10000, 
          page: 1
          // No status filter - get all members regardless of status
          // No location_id filter - get all members regardless of location
        }
        
        console.log('[MEMBERS] Fetching ALL members (no filters) with params:', params)
        const response = await membersApi.getAll(params)
        console.log('[MEMBERS] Raw response:', response)
        console.log('[MEMBERS] Response type:', typeof response)
        console.log('[MEMBERS] Is array?', Array.isArray(response))
        console.log('[MEMBERS] response.data:', response?.data)
        console.log('[MEMBERS] response.data type:', typeof response?.data)
        console.log('[MEMBERS] response.data.data:', response?.data?.data)
        console.log('[MEMBERS] Keys in response:', Object.keys(response || {}))
        console.log('[MEMBERS] Keys in response.data:', Object.keys(response?.data || {}))
        
        let allMembers: any[] = []
        
        // Handle different response formats
        if (Array.isArray(response)) {
          console.log('[MEMBERS] Response is direct array, length:', response.length)
          allMembers = response
        } else if (response?.data) {
          if (Array.isArray(response.data)) {
            console.log('[MEMBERS] response.data is array, length:', response.data.length)
            allMembers = response.data
          } else if (response.data?.data && Array.isArray(response.data.data)) {
            console.log('[MEMBERS] response.data.data is array, length:', response.data.data.length)
            allMembers = response.data.data
          } else {
            console.log('[MEMBERS] Unhandled response.data format:', response.data)
          }
        } else {
          console.log('[MEMBERS] Unhandled response format')
        }
        
        console.log('[MEMBERS] Final allMembers length:', allMembers.length)
        console.log('[MEMBERS] Sample member:', allMembers[0])
        
        // Sort by name for better UX
        allMembers.sort((a: any, b: any) => {
          const nameA = a.full_name || `${a.first_name || ''} ${a.last_name || ''}`.trim() || ''
          const nameB = b.full_name || `${b.first_name || ''} ${b.last_name || ''}`.trim() || ''
          return nameA.localeCompare(nameB)
        })
        
        console.log(`✅ Loaded ${allMembers.length} members for bookings (all locations)`)
        return allMembers
      } catch (error) {
        console.error('❌ Error fetching members:', error)
        return []
      }
    },
    enabled: status === 'authenticated',
    staleTime: 5 * 60 * 1000, // Cache for 5 minutes - members don't change often
  })
  
  // Ensure members is always an array
  const members = Array.isArray(membersData) ? membersData : []

  // Fetch therapists/staff
  const { data: therapistsData = [], isLoading: therapistsLoading } = useQuery({
    queryKey: ['therapists', locationId],
    queryFn: async () => {
      const params: any = {}
      if (locationId) params.location_id = locationId
      
      const response = await staffApi.getAll(params)
      return Array.isArray(response) ? response : (response?.data || [])
    },
    enabled: status === 'authenticated',
  })
  
  // Ensure therapists is always an array
  const therapists = Array.isArray(therapistsData) ? therapistsData : []

  // Fetch booking slots
  const { data: bookingSlotsData = [], isLoading: slotsLoading } = useQuery({
    queryKey: ['booking-slots', locationId, selectedService],
    queryFn: async () => {
      const params: any = { is_active: true }
      if (locationId) params.location_id = locationId
      if (selectedService !== 'all') params.service_type = selectedService
      
      const response = await bookingsApi.getSlots(params)
      return Array.isArray(response) ? response : []
    },
    enabled: status === 'authenticated',
  })
  
  // Ensure bookingSlots is always an array
  const bookingSlots = Array.isArray(bookingSlotsData) ? bookingSlotsData : []

  // Create booking mutation
  const createBookingMutation = useMutation({
    mutationFn: (data: any) => bookingsApi.create(data),
    onSuccess: () => {
      toast.success('Booking created successfully!')
      queryClient.invalidateQueries({ queryKey: ['bookings'] })
      setShowBookingModal(false)
    },
    onError: (error: any) => {
      toast.error(error?.response?.data?.detail || 'Failed to create booking')
    },
  })

  // Update booking mutation
  const updateBookingMutation = useMutation({
    mutationFn: ({ id, data }: { id: string; data: any }) => bookingsApi.update(id, data),
    onSuccess: () => {
      toast.success('Booking updated successfully!')
      queryClient.invalidateQueries({ queryKey: ['bookings'] })
      setShowBookingModal(false)
      setEditingBooking(null)
    },
    onError: (error: any) => {
      toast.error(error?.response?.data?.detail || 'Failed to update booking')
    },
  })

  // Cancel booking mutation
  const cancelBookingMutation = useMutation({
    mutationFn: ({ id, reason }: { id: string; reason?: string }) => bookingsApi.cancel(id, reason),
    onSuccess: () => {
      toast.success('Booking cancelled successfully!')
      queryClient.invalidateQueries({ queryKey: ['bookings'] })
    },
    onError: (error: any) => {
      toast.error(error?.response?.data?.detail || 'Failed to cancel booking')
    },
  })

  // Get week days
  const getWeekDays = () => {
    const start = startOfWeek(currentWeek)
    return Array.from({ length: 7 }, (_, i) => addDays(start, i))
  }

  // Get bookings for a specific date and time slot
  const getBookingsForSlot = (date: Date, startTime: string) => {
    const dateStr = format(date, 'yyyy-MM-dd')
    return bookings.filter((b: Booking) => 
      b.booking_date === dateStr && 
      b.start_time === startTime &&
      b.status !== 'cancelled'
    )
  }

  // Generate time slots (6 AM to 10 PM, every 30 minutes)
  const generateTimeSlots = () => {
    const slots = []
    for (let hour = 6; hour <= 22; hour++) {
      for (let minute = 0; minute < 60; minute += 30) {
        const time = `${hour.toString().padStart(2, '0')}:${minute.toString().padStart(2, '0')}:00`
        slots.push(time)
      }
    }
    return slots
  }

  const timeSlots = generateTimeSlots()

  // Handle booking creation/update
  const handleSaveBooking = (formData: any) => {
    if (editingBooking) {
      updateBookingMutation.mutate({ id: editingBooking.id, data: formData })
    } else {
      createBookingMutation.mutate(formData)
    }
  }

  // Handle booking cancellation
  const handleCancelBooking = (bookingId: string) => {
    if (confirm('Are you sure you want to cancel this booking?')) {
      const reason = prompt('Cancellation reason (optional):')
      cancelBookingMutation.mutate({ id: bookingId, reason: reason || undefined })
    }
  }

  // Filter bookings by search term
  const filteredBookings = bookings.filter((booking: Booking) => {
    if (!searchTerm) return true
    const memberName = booking.members?.full_name || `${booking.members?.first_name || ''} ${booking.members?.last_name || ''}`.trim()
    const therapistName = booking.therapist_name || ''
    return (
      memberName.toLowerCase().includes(searchTerm.toLowerCase()) ||
      therapistName.toLowerCase().includes(searchTerm.toLowerCase()) ||
      booking.service_type.toLowerCase().includes(searchTerm.toLowerCase())
    )
  })

  if (status === "loading" || bookingsLoading) {
    return (
      <div className="flex items-center justify-center min-h-screen">
        <div className="text-center">
          <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-[#87CEEB] mx-auto mb-4"></div>
          <p className="text-gray-600">Loading bookings...</p>
        </div>
      </div>
    )
  }

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6">
      {/* Header */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div className="flex-1 min-w-0">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 leading-tight truncate">Slot Bookings</h1>
          <p className="text-xs sm:text-sm text-gray-600 mt-1">Manage member bookings - Google Calendar style</p>
        </div>
        <div className="flex flex-col sm:flex-row items-stretch sm:items-center gap-2 sm:gap-3 w-full sm:w-auto">
          <button
            onClick={() => setShowSlotModal(true)}
            className="btn-glass-subtle flex items-center justify-center gap-2 text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
          >
            <Timer className="h-4 w-4" />
            Manage Slots
          </button>
          <button
            onClick={() => {
              setEditingBooking(null)
              setShowBookingModal(true)
            }}
            className="btn-glass-premium flex items-center justify-center gap-2 text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
          >
            <Plus className="h-4 w-4" />
            New Booking
          </button>
        </div>
      </div>

      {/* Info Banner */}
      <div className="flex items-center gap-3 px-4 py-3 bg-blue-50 border border-blue-200 rounded-lg">
        <AlertCircle className="h-5 w-5 text-blue-600 flex-shrink-0" />
        <p className="text-sm text-blue-800">
          <strong>Note:</strong> You can book slots for members from any location. The member dropdown shows all active members across all locations.
          {locationId && <span className="ml-1">Currently viewing bookings for your location.</span>}
        </p>
      </div>

      {/* Filters & Controls */}
      <div className="glass-card-premium p-3 sm:p-4">
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4">
          {/* Search */}
          <div className="relative">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 h-4 w-4 text-gray-400" />
            <input
              type="text"
              id="search-bookings"
              name="search-bookings"
              placeholder="Search bookings..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="w-full pl-10 pr-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-[#87CEEB] focus:border-transparent"
            />
          </div>

          {/* Service Filter */}
          <select
            id="service-filter"
            name="service-filter"
            value={selectedService}
            onChange={(e) => setSelectedService(e.target.value)}
            className="px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-[#87CEEB] focus:border-transparent"
          >
            <option value="all">All Services</option>
            {SERVICE_TYPES.map((service) => (
              <option key={service.value} value={service.value}>
                {service.icon} {service.label}
              </option>
            ))}
          </select>

          {/* View Mode Toggle */}
          <div className="flex items-center gap-2 bg-white/50 rounded-lg p-1">
            <button
              onClick={() => setViewMode('calendar')}
              className={`flex-1 px-4 py-2 rounded-md font-bold transition-all ${
                viewMode === 'calendar'
                  ? 'bg-gradient-to-r from-[#87CEEB] to-[#5BA8D3] text-white shadow-md'
                  : 'text-gray-600 hover:bg-white/50'
              }`}
            >
              <CalendarDays className="h-4 w-4 inline mr-2" />
              Calendar
            </button>
            <button
              onClick={() => setViewMode('list')}
              className={`flex-1 px-4 py-2 rounded-md font-bold transition-all ${
                viewMode === 'list'
                  ? 'bg-gradient-to-r from-[#87CEEB] to-[#5BA8D3] text-white shadow-md'
                  : 'text-gray-600 hover:bg-white/50'
              }`}
            >
              <Users className="h-4 w-4 inline mr-2" />
              List
            </button>
          </div>

          {/* Week Navigation */}
          <div className="flex items-center gap-2">
            <button
              onClick={() => setCurrentWeek(subWeeks(currentWeek, 1))}
              className="p-2 hover:bg-white/50 rounded-lg transition-colors"
            >
              <ChevronLeft className="h-5 w-5" />
            </button>
            <button
              onClick={() => setCurrentWeek(new Date())}
              className="px-4 py-2 text-sm font-bold text-gray-700 hover:bg-white/50 rounded-lg transition-colors"
            >
              Today
            </button>
            <button
              onClick={() => setCurrentWeek(addWeeks(currentWeek, 1))}
              className="p-2 hover:bg-white/50 rounded-lg transition-colors"
            >
              <ChevronRight className="h-5 w-5" />
            </button>
          </div>
        </div>
      </div>

      {/* Service Legend */}
      {viewMode === 'calendar' && (
        <div className="glass-card-premium p-4">
          <div className="flex items-center justify-between flex-wrap gap-3">
            <div className="flex items-center gap-2 text-sm font-bold text-gray-700">
              <span>Service Types:</span>
            </div>
            <div className="flex items-center gap-3 flex-wrap">
              {SERVICE_TYPES.map((service) => (
                <div
                  key={service.value}
                  className="flex items-center gap-2 px-3 py-1.5 rounded-lg border-2"
                  style={{
                    backgroundColor: `${service.color}15`,
                    borderColor: service.color,
                    borderLeftWidth: '4px',
                  }}
                >
                  <span className="text-base">{service.icon}</span>
                  <span className="text-xs font-bold text-gray-900">{service.label}</span>
                </div>
              ))}
            </div>
          </div>
        </div>
      )}

      {/* Calendar View */}
      {viewMode === 'calendar' && (
        <div className="glass-card-premium p-6 overflow-x-auto">
          <div className="min-w-[1400px]">
            {/* Calendar Grid Container */}
            <div className="border-2 border-gray-300 rounded-xl overflow-hidden bg-white/50">
              {/* Week Header */}
              <div className="grid grid-cols-8 border-b-2 border-gray-300">
                <div className="font-bold text-gray-700 text-sm p-4 bg-gray-100 border-r-2 border-gray-300 flex items-center justify-center">
                  Time
                </div>
                {getWeekDays().map((day, index) => (
                  <div
                    key={day.toISOString()}
                    className={`text-center p-4 ${
                      isSameDay(day, new Date())
                        ? 'bg-gradient-to-br from-[#87CEEB] to-[#5BA8D3] text-white'
                        : 'bg-gray-50'
                    } ${index < 6 ? 'border-r border-gray-300' : ''}`}
                  >
                    <div className="font-black text-sm">{format(day, 'EEE')}</div>
                    <div className="text-2xl font-black">{format(day, 'd')}</div>
                    <div className="text-xs opacity-75">{format(day, 'MMM')}</div>
                  </div>
                ))}
              </div>

              {/* Time Slots Grid */}
              <div>
                {timeSlots.map((timeSlot, rowIndex) => (
                  <div 
                    key={timeSlot} 
                    className={`grid grid-cols-8 ${rowIndex < timeSlots.length - 1 ? 'border-b border-gray-200' : ''}`}
                  >
                    {/* Time Column */}
                    <div className="text-xs font-bold text-gray-700 py-3 px-2 bg-gray-100 border-r-2 border-gray-300 flex items-start justify-center">
                      {timeSlot.substring(0, 5)}
                    </div>
                    
                    {/* Day Columns */}
                    {getWeekDays().map((day, colIndex) => {
                      const slotBookings = getBookingsForSlot(day, timeSlot)
                      const isToday = isSameDay(day, new Date())
                      
                      return (
                        <div
                          key={`${day.toISOString()}-${timeSlot}`}
                          className={`min-h-[70px] p-2 transition-all cursor-pointer relative group
                            ${isToday ? 'bg-blue-50/50' : 'bg-white hover:bg-blue-50/30'}
                            ${colIndex < 6 ? 'border-r border-gray-200' : ''}
                          `}
                          onClick={(e) => {
                            // Only open modal if clicking on empty space (not on a booking)
                            if (e.target === e.currentTarget || (e.target as HTMLElement).closest('.slot-cell-content')) {
                              setSelectedDate(day)
                              setSelectedSlot({ date: format(day, 'yyyy-MM-dd'), time: timeSlot })
                              setEditingBooking(null)
                              setShowBookingModal(true)
                            }
                          }}
                        >
                          {/* Hover indicator for empty slots */}
                          {slotBookings.length === 0 && (
                            <div className="absolute inset-0 flex items-center justify-center opacity-0 group-hover:opacity-100 transition-opacity pointer-events-none">
                              <Plus className="h-6 w-6 text-[#87CEEB]" />
                            </div>
                          )}
                          
                          {/* Bookings */}
                          <div className="slot-cell-content space-y-1 relative z-10">
                            {slotBookings.map((booking: Booking) => {
                              const memberName = booking.members?.full_name || `${booking.members?.first_name || ''} ${booking.members?.last_name || ''}`.trim() || 'Unknown'
                              const serviceType = SERVICE_TYPES.find(s => s.value === booking.service_type)
                              
                              return (
                                <div
                                  key={booking.id}
                                  className="text-xs p-2 rounded-lg border-2 cursor-pointer hover:shadow-lg hover:scale-[1.02] transition-all"
                                  onClick={(e) => {
                                    e.stopPropagation()
                                    setEditingBooking(booking)
                                    setShowBookingModal(true)
                                  }}
                                  style={{
                                    backgroundColor: serviceType?.color ? `${serviceType.color}15` : '#f3f4f6',
                                    borderColor: serviceType?.color || '#d1d5db',
                                    borderLeftWidth: '4px',
                                  }}
                                >
                                  <div className="font-bold truncate flex items-center gap-1">
                                    <span>{serviceType?.icon}</span>
                                    <span className="text-gray-900">{memberName}</span>
                                  </div>
                                  {booking.therapist_name && (
                                    <div className="text-xs text-gray-600 truncate mt-0.5">
                                      👤 {booking.therapist_name}
                                    </div>
                                  )}
                                  <div className="text-xs text-gray-500 mt-0.5">
                                    {booking.start_time.substring(0, 5)} - {booking.end_time.substring(0, 5)}
                                  </div>
                                </div>
                              )
                            })}
                          </div>
                        </div>
                      )
                    })}
                  </div>
                ))}
              </div>
            </div>
          </div>
        </div>
      )}

      {/* List View */}
      {viewMode === 'list' && (
        <div className="glass-card-premium overflow-hidden">
          <div className="overflow-x-auto">
            <table className="w-full">
              <thead className="bg-white/30 border-b-2 border-white/60">
                <tr>
                  <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Member</th>
                  <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Service</th>
                  <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Date & Time</th>
                  <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Therapist</th>
                  <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Status</th>
                  <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Source</th>
                  <th className="px-6 py-4 text-right text-xs font-black text-gray-900 uppercase tracking-wider">Actions</th>
                </tr>
              </thead>
              <tbody className="bg-white/20 divide-y divide-white/20">
                {filteredBookings.map((booking: Booking) => {
                  const memberName = booking.members?.full_name || `${booking.members?.first_name || ''} ${booking.members?.last_name || ''}`.trim() || 'Unknown'
                  const serviceType = SERVICE_TYPES.find(s => s.value === booking.service_type)
                  
                  return (
                    <tr key={booking.id} className="hover:bg-white/30 transition-colors">
                      <td className="px-6 py-4 whitespace-nowrap">
                        <div className="flex items-center">
                          <UserCircle className="h-8 w-8 text-gray-400 mr-3" />
                          <div>
                            <div className="text-sm font-bold text-gray-900">{memberName}</div>
                            <div className="text-xs text-gray-600">{booking.members?.phone || 'No phone'}</div>
                          </div>
                        </div>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <span className="inline-flex items-center px-3 py-1 rounded-full text-xs font-bold" style={{ backgroundColor: `${serviceType?.color}20`, color: serviceType?.color }}>
                          {serviceType?.icon} {serviceType?.label || booking.service_type}
                        </span>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <div className="text-sm font-bold text-gray-900">{format(parseISO(booking.booking_date), 'MMM d, yyyy')}</div>
                        <div className="text-xs text-gray-600">{booking.start_time.substring(0, 5)} - {booking.end_time.substring(0, 5)}</div>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                        {booking.therapist_name || 'Not assigned'}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <div className="inline-flex items-center gap-2">
                          {booking.status === 'confirmed' && <Check className="h-3 w-3 text-green-700" />}
                          {booking.status === 'cancelled' && <XCircle className="h-3 w-3 text-red-700" />}
                          <StatusBadge
                            value={booking.status}
                            map={{
                              confirmed: "green",
                              completed: "green",
                              cancelled: "red",
                              no_show: "red",
                              rescheduled: "yellow",
                              pending: "yellow",
                            }}
                          />
                        </div>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-600">
                        {booking.booking_source === 'mobile_app' ? '📱 Mobile App' : '🖥️ Front Desk'}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-right text-sm font-medium">
                        <div className="flex items-center justify-end gap-2">
                          <button
                            onClick={() => {
                              setEditingBooking(booking)
                              setShowBookingModal(true)
                            }}
                            className="p-2 hover:bg-blue-100 rounded-lg transition-colors"
                            title="Edit"
                          >
                            <Edit className="h-4 w-4 text-blue-600" />
                          </button>
                          {booking.status !== 'cancelled' && (
                            <button
                              onClick={() => handleCancelBooking(booking.id)}
                              className="p-2 hover:bg-red-100 rounded-lg transition-colors"
                              title="Cancel"
                            >
                              <XCircle className="h-4 w-4 text-red-600" />
                            </button>
                          )}
                        </div>
                      </td>
                    </tr>
                  )
                })}
                {filteredBookings.length === 0 && (
                  <tr>
                    <td colSpan={7} className="px-6 py-12 text-center">
                      <Calendar className="h-12 w-12 text-gray-400 mx-auto mb-3" />
                      <p className="text-gray-600 font-medium">No bookings found</p>
                      <p className="text-sm text-gray-500 mt-1">Create a new booking to get started</p>
                    </td>
                  </tr>
                )}
              </tbody>
            </table>
          </div>
        </div>
      )}

      {/* Booking Modal - Will be implemented in next chunk */}
      {showBookingModal && (
        <BookingModal
          booking={editingBooking}
          selectedSlot={selectedSlot}
          members={members}
          therapists={therapists}
          onClose={() => {
            setShowBookingModal(false)
            setEditingBooking(null)
            setSelectedSlot(null)
          }}
          onSave={handleSaveBooking}
          locationId={locationId}
        />
      )}

      {/* Slot Management Modal - Will be implemented */}
      {showSlotModal && (
        <SlotManagementModal
          slots={bookingSlots}
          therapists={therapists}
          onClose={() => setShowSlotModal(false)}
          locationId={locationId}
        />
      )}
    </div>
  )
}

// Booking Modal Component
function BookingModal({ booking, selectedSlot, members, therapists, onClose, onSave, locationId }: any) {
  // Helper function to calculate end_time from start_time and duration
  const calculateEndTime = (startTime: string, durationMinutes: number) => {
    const [hours, minutes] = startTime.split(':').map(Number)
    const startDate = new Date(2000, 0, 1, hours, minutes)
    const endDate = new Date(startDate.getTime() + durationMinutes * 60000)
    return `${String(endDate.getHours()).padStart(2, '0')}:${String(endDate.getMinutes()).padStart(2, '0')}:00`
  }

  const initialStartTime = booking?.start_time || selectedSlot?.time || '09:00:00'
  const initialDuration = booking?.duration_minutes || 60
  const initialEndTime = booking?.end_time || calculateEndTime(initialStartTime, initialDuration)

  const [formData, setFormData] = useState({
    member_id: booking?.member_id || '',
    service_type: booking?.service_type || 'spa',
    therapist_id: booking?.therapist_id || '',
    booking_date: booking?.booking_date || selectedSlot?.date || format(new Date(), 'yyyy-MM-dd'),
    start_time: initialStartTime,
    end_time: initialEndTime,
    duration_minutes: initialDuration,
    lane_number: booking?.lane_number || '',
    notes: booking?.notes || '',
    location_id: booking?.location_id || locationId,
  })

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault()
    onSave(formData)
  }

  return (
    <div className="fixed inset-0 bg-black/60 backdrop-blur-sm flex items-center justify-center p-4 z-50">
      <div className="glass-card-premium rounded-2xl shadow-2xl w-full max-w-2xl max-h-[90vh] overflow-y-auto">
        <div className="p-6 border-b border-white/20">
          <div className="flex items-center justify-between">
            <h2 className="text-2xl font-black text-gray-900">
              {booking ? 'Edit Booking' : 'New Booking'}
            </h2>
            <button onClick={onClose} className="p-2 hover:bg-white/50 rounded-lg transition-colors">
              <X className="h-5 w-5" />
            </button>
          </div>
        </div>

        <form onSubmit={handleSubmit} className="p-6 space-y-4">
          {/* Member Selection */}
          <div>
            <label htmlFor="member_id" className="block text-sm font-bold text-gray-900 mb-2">
              Member *
            </label>
            <select
              id="member_id"
              name="member_id"
              value={formData.member_id}
              onChange={(e) => setFormData({ ...formData, member_id: e.target.value })}
              className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-[#87CEEB] focus:border-transparent"
              required
            >
              <option value="">Select Member (All Locations)</option>
              {members.length === 0 && (
                <option disabled>Loading members...</option>
              )}
              {members.map((member: any) => {
                const memberName = member.full_name || `${member.first_name || ''} ${member.last_name || ''}`.trim()
                const contactInfo = member.phone || member.email || ''
                const locationInfo = member.location_name ? ` [${member.location_name}]` : ''
                return (
                  <option key={member.id} value={member.id}>
                    {memberName} - {contactInfo}{locationInfo}
                  </option>
                )
              })}
            </select>
          </div>

          {/* Service Type */}
          <div>
            <label htmlFor="service_type" className="block text-sm font-bold text-gray-900 mb-2">
              Service Type *
            </label>
            <select
              id="service_type"
              name="service_type"
              value={formData.service_type}
              onChange={(e) => setFormData({ ...formData, service_type: e.target.value })}
              className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-[#87CEEB] focus:border-transparent"
              required
            >
              {SERVICE_TYPES.map((service) => (
                <option key={service.value} value={service.value}>
                  {service.icon} {service.label}
                </option>
              ))}
            </select>
          </div>

          {/* Date */}
          <div>
            <label htmlFor="booking_date" className="block text-sm font-bold text-gray-900 mb-2">
              Date *
            </label>
            <input
              type="date"
              id="booking_date"
              name="booking_date"
              value={formData.booking_date}
              onChange={(e) => setFormData({ ...formData, booking_date: e.target.value })}
              className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-[#87CEEB] focus:border-transparent"
              required
            />
          </div>

          {/* Start Time and End Time */}
          <div className="grid grid-cols-2 gap-4">
            <div>
              <label htmlFor="start_time" className="block text-sm font-bold text-gray-900 mb-2">
                Start Time *
              </label>
              <input
                type="time"
                id="start_time"
                name="start_time"
                value={formData.start_time.substring(0, 5)}
                onChange={(e) => {
                  const newStartTime = e.target.value + ':00'
                  // Calculate end_time if duration_minutes is set
                  let newEndTime = formData.end_time
                  if (formData.duration_minutes) {
                    const [hours, minutes] = e.target.value.split(':').map(Number)
                    const startDate = new Date(2000, 0, 1, hours, minutes)
                    const endDate = new Date(startDate.getTime() + formData.duration_minutes * 60000)
                    newEndTime = `${String(endDate.getHours()).padStart(2, '0')}:${String(endDate.getMinutes()).padStart(2, '0')}:00`
                  }
                  setFormData({ ...formData, start_time: newStartTime, end_time: newEndTime })
                }}
                className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-[#87CEEB] focus:border-transparent"
                required
              />
            </div>
            <div>
              <label htmlFor="end_time" className="block text-sm font-bold text-gray-900 mb-2">
                End Time *
              </label>
              <input
                type="time"
                id="end_time"
                name="end_time"
                value={formData.end_time.substring(0, 5)}
                onChange={(e) => {
                  const newEndTime = e.target.value + ':00'
                  // Calculate duration_minutes from start_time and end_time
                  const [startHours, startMins] = formData.start_time.split(':').map(Number)
                  const [endHours, endMins] = e.target.value.split(':').map(Number)
                  const startDate = new Date(2000, 0, 1, startHours, startMins)
                  const endDate = new Date(2000, 0, 1, endHours, endMins)
                  const durationMinutes = Math.round((endDate.getTime() - startDate.getTime()) / 60000)
                  setFormData({ ...formData, end_time: newEndTime, duration_minutes: durationMinutes > 0 ? durationMinutes : 60 })
                }}
                className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-[#87CEEB] focus:border-transparent"
                required
              />
            </div>
          </div>

          {/* Therapist and Duration */}
          <div className="grid grid-cols-2 gap-4">
            <div>
              <label htmlFor="therapist_id" className="block text-sm font-bold text-gray-900 mb-2">
                Therapist/Trainer
              </label>
              <select
                id="therapist_id"
                name="therapist_id"
                value={formData.therapist_id}
                onChange={(e) => setFormData({ ...formData, therapist_id: e.target.value })}
                className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-[#87CEEB] focus:border-transparent"
              >
                <option value="">Not assigned</option>
                {therapists.map((therapist: any) => (
                  <option key={therapist.id} value={therapist.id}>
                    {therapist.name || therapist.full_name}
                  </option>
                ))}
              </select>
            </div>
            <div>
              <label htmlFor="duration_minutes" className="block text-sm font-bold text-gray-900 mb-2">
                Duration (minutes)
              </label>
              <input
                type="number"
                id="duration_minutes"
                name="duration_minutes"
                value={formData.duration_minutes}
                onChange={(e) => {
                  const duration = parseInt(e.target.value) || 60
                  // Calculate end_time from start_time + duration
                  const [startHours, startMins] = formData.start_time.split(':').map(Number)
                  const startDate = new Date(2000, 0, 1, startHours, startMins)
                  const endDate = new Date(startDate.getTime() + duration * 60000)
                  const newEndTime = `${String(endDate.getHours()).padStart(2, '0')}:${String(endDate.getMinutes()).padStart(2, '0')}:00`
                  setFormData({ ...formData, duration_minutes: duration, end_time: newEndTime })
                }}
                className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-[#87CEEB] focus:border-transparent"
                min="15"
                step="15"
              />
            </div>
          </div>

          {/* Notes */}
          <div>
            <label htmlFor="notes" className="block text-sm font-bold text-gray-900 mb-2">
              Notes
            </label>
            <textarea
              id="notes"
              name="notes"
              value={formData.notes}
              onChange={(e) => setFormData({ ...formData, notes: e.target.value })}
              rows={3}
              className="w-full px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-[#87CEEB] focus:border-transparent"
              placeholder="Add any special instructions or notes..."
            />
          </div>

          {/* Actions */}
          <div className="flex items-center justify-end gap-3 pt-4 border-t border-white/20">
            <button
              type="button"
              onClick={onClose}
              className="btn-glass-subtle"
            >
              Cancel
            </button>
            <button
              type="submit"
              className="btn-glass-premium"
            >
              {booking ? 'Update Booking' : 'Create Booking'}
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}

// Slot Management Modal (Simplified - can be expanded)
function SlotManagementModal({ slots, therapists, onClose, locationId }: any) {
  return (
    <div className="fixed inset-0 bg-black/60 backdrop-blur-sm flex items-center justify-center p-4 z-50">
      <div className="glass-card-premium rounded-2xl shadow-2xl w-full max-w-4xl max-h-[90vh] overflow-y-auto">
        <div className="p-6 border-b border-white/20">
          <div className="flex items-center justify-between">
            <h2 className="text-2xl font-black text-gray-900">Manage Booking Slots</h2>
            <button onClick={onClose} className="p-2 hover:bg-white/50 rounded-lg transition-colors">
              <X className="h-5 w-5" />
            </button>
          </div>
        </div>

        <div className="p-6">
          <p className="text-gray-600 mb-4">
            Booking slots configuration. Contact admin to add or modify slots.
          </p>
          
          {/* Display existing slots */}
          <div className="space-y-3">
            {slots.map((slot: BookingSlot) => (
              <div key={slot.id} className="glass-card-subtle p-4 rounded-xl border-2 border-white/50">
                <div className="flex items-center justify-between">
                  <div>
                    <h3 className="font-bold text-gray-900">{slot.slot_name}</h3>
                    <p className="text-sm text-gray-600">
                      {slot.service_type} • {slot.start_time.substring(0, 5)} - {slot.end_time.substring(0, 5)} • 
                      Capacity: {slot.max_capacity}
                    </p>
                  </div>
                  <span className={`px-3 py-1 rounded-full text-xs font-bold ${slot.is_active ? 'bg-green-100 text-green-800' : 'bg-gray-100 text-gray-800'}`}>
                    {slot.is_active ? 'Active' : 'Inactive'}
                  </span>
                </div>
              </div>
            ))}
            {slots.length === 0 && (
              <div className="text-center py-8">
                <AlertCircle className="h-12 w-12 text-gray-400 mx-auto mb-3" />
                <p className="text-gray-600">No booking slots configured</p>
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  )
}
