"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { cafeApi } from "@/lib/services/api.service"
import { Clock, Plus, Sun, Moon, Calendar } from "lucide-react"

const DAYS_OF_WEEK = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday']

export default function CafeStaffShiftTimingsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [staffShifts, setStaffShifts] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    staff_name: "",
    shift_type: "morning",
    start_time: "07:00",
    end_time: "12:00",
    days: [] as string[]
  })

  const fetchShifts = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (cafe users are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      // Fetch staff shift timings - backend should filter by location
      const response = await cafeApi.getStaffShiftTimings(locationParams)
      let shiftsData: any[] = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        shiftsData = shiftsData.filter((s: any) => s.location_id === userLocationId) as any[]
      }
      
      setStaffShifts(shiftsData.filter((item: any) => item.shift_type || item.shift_timing))
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch shift timings")
      setStaffShifts([])
    } finally {
      setLoading(false)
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
    
    const allowedRoles = ['cafe', 'admin', 'super_admin', 'superadmin']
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
      fetchShifts()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status]) // Only depend on status

  useEffect(() => {
    // Set default times based on shift type
    if (formData.shift_type === 'morning') {
      setFormData(prev => ({ ...prev, start_time: '07:00', end_time: '12:00' }))
    } else if (formData.shift_type === 'evening') {
      setFormData(prev => ({ ...prev, start_time: '17:00', end_time: '21:00' }))
    }
  }, [formData.shift_type])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    if (formData.days.length === 0) {
      toast.error("Please select at least one working day")
      return
    }
    try {
      // Get user's location_id to include in the payload
      const userLocationId = session?.user?.location_id || null
      const payload = userLocationId ? { 
        ...formData, 
        location_id: userLocationId,
        type: 'shift_timing'
      } : { ...formData, type: 'shift_timing' }
      
      // Create staff shift timing
      await cafeApi.createStaffShiftTiming(payload)
      toast.success("Shift timing created successfully")
      setShowForm(false)
      setFormData({
        staff_name: "",
        shift_type: "morning",
        start_time: "07:00",
        end_time: "12:00",
        days: []
      })
      fetchShifts()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create shift timing")
    }
  }

  const toggleDay = (day: string) => {
    setFormData(prev => ({
      ...prev,
      days: prev.days.includes(day)
        ? prev.days.filter(d => d !== day)
        : [...prev.days, day]
    }))
  }

  const stats = {
    morning: staffShifts.filter((s: any) => s.shift_type === 'morning').length,
    evening: staffShifts.filter((s: any) => s.shift_type === 'evening').length
  }

  const userLocationName = (session?.user as any)?.location_name

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      {/* Header */}
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Cafe Staff Shift Timings</h1>
            {userLocationName && (
              <span className="px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
                {userLocationName}
              </span>
            )}
          </div>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Manage shift timings for cafe staff
          </p>
        </div>
        <button
          onClick={() => setShowForm(!showForm)}
          className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
        >
          <Plus className="h-4 w-4 mr-2" />
          {showForm ? 'Cancel' : 'New Shift'}
        </button>
      </div>
      <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 sm:gap-6 mb-4 sm:mb-6">
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-yellow opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Morning Shifts</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                <Sun className="h-6 w-6 text-[#F59E0B]" />
              </div>
            </div>
            <div className="stat-number mb-3">{stats.morning}</div>
          </div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Evening Shifts</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                <Moon className="h-6 w-6 text-[#3B82F6]" />
              </div>
            </div>
            <div className="stat-number mb-3">{stats.evening}</div>
          </div>
        </div>
      </div>

      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">New Shift Timing</h2>
            <form onSubmit={handleSubmit} className="space-y-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Staff Name *</label>
                <input
                  type="text"
                  required
                  value={formData.staff_name}
                  onChange={(e) => setFormData({...formData, staff_name: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter staff name"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Shift Type</label>
                <select
                  value={formData.shift_type}
                  onChange={(e) => setFormData({...formData, shift_type: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="morning">Morning (07:00 - 12:00)</option>
                  <option value="evening">Evening (17:00 - 21:00)</option>
                  <option value="custom">Custom</option>
                </select>
              </div>
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Start Time *</label>
                  <input
                    type="time"
                    required
                    value={formData.start_time}
                    onChange={(e) => setFormData({...formData, start_time: e.target.value})}
                    className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">End Time *</label>
                  <input
                    type="time"
                    required
                    value={formData.end_time}
                    onChange={(e) => setFormData({...formData, end_time: e.target.value})}
                    className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  />
                </div>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Working Days *</label>
                <div className="flex flex-wrap gap-2 mt-2">
                  {DAYS_OF_WEEK.map((day) => (
                    <button
                      key={day}
                      type="button"
                      onClick={() => toggleDay(day)}
                      className={`px-4 py-2 rounded-xl text-sm font-bold transition-colors ${
                        formData.days.includes(day)
                          ? 'bg-[#87CEEB] text-white border-2 border-[#87CEEB]'
                          : 'btn-glass-premium text-gray-700'
                      }`}
                    >
                      {day}
                    </button>
                  ))}
                </div>
              </div>
              <div className="flex gap-4 pt-4">
                <button type="submit" className="btn-glass-primary font-bold">
                  Create Shift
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

      {/* Shift Timings List */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : staffShifts.length === 0 ? (
        <div className="text-center py-12 glass-card-premium">
          <Clock className="h-12 w-12 text-gray-400 mx-auto mb-4" />
          <p className="text-gray-600 font-semibold">No shift timings found</p>
        </div>
      ) : (
        <div className="space-y-4">
          {staffShifts.map((shift: any) => (
            <div key={shift.id || shift._id} className="glass-card-premium p-6">
              <div className="flex items-start justify-between">
                <div className="flex items-start space-x-4">
                  <div className={`stat-icon ${
                    shift.shift_type === 'morning' 
                      ? 'bg-yellow-400/20 border-yellow-400/30' 
                      : 'bg-blue-400/20 border-blue-400/30'
                  }`} style={{ 
                    background: shift.shift_type === 'morning' 
                      ? 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)' 
                      : 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)',
                    border: `1px solid ${shift.shift_type === 'morning' ? '#F59E0B30' : '#3B82F630'}`
                  }}>
                    {shift.shift_type === 'morning' ? (
                      <Sun className="h-6 w-6 text-[#F59E0B]" />
                    ) : (
                      <Moon className="h-6 w-6 text-[#3B82F6]" />
                    )}
                  </div>
                  <div>
                    <h3 className="text-lg font-black text-gray-900 mb-1">
                      {shift.staff_name || shift.name}
                    </h3>
                    <p className="text-sm text-gray-600 font-semibold mb-2">
                      {shift.start_time || '07:00'} - {shift.end_time || '12:00'}
                    </p>
                    <div className="flex items-center space-x-2 text-sm text-gray-600 font-semibold">
                      <Calendar className="h-4 w-4" />
                      <span>
                        {Array.isArray(shift.days) ? shift.days.join(', ') : 'All Days'}
                      </span>
                    </div>
                  </div>
                </div>
                <span className={`px-3 py-1.5 rounded-xl text-xs font-bold border-2 ${
                  shift.shift_type === 'morning'
                    ? 'bg-yellow-100 text-yellow-800 border-yellow-200'
                    : 'bg-blue-100 text-blue-800 border-blue-200'
                }`}>
                  {shift.shift_type?.toUpperCase() || 'CUSTOM'}
                </span>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  )
}

