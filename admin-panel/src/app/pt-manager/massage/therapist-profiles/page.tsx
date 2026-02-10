"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { ptManagerApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { User, Clock, Bell, Edit, Plus, Calendar, MapPin } from "lucide-react"
import { format } from "date-fns"

export default function TherapistProfilesPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [therapists, setTherapists] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [selectedTherapist, setSelectedTherapist] = useState<string | null>(null)
  const [formData, setFormData] = useState({
    name: "",
    phone: "",
    email: "",
    specialization: "",
    experience: "",
    morning_start: "07:00",
    morning_end: "12:00",
    evening_start: "17:00",
    evening_end: "21:00",
    custom_dates: [] as string[]
  })

  const fetchTherapists = async () => {
    try {
      setLoading(true)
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
      toast.error(error?.response?.data?.message || "Failed to fetch therapists")
      setTherapists([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['pt_manager', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchTherapists()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  useEffect(() => {
    if (selectedTherapist) {
      const therapist = therapists.find(t => (t.id || t._id) === selectedTherapist)
      if (therapist) {
        setFormData({
          name: therapist.name || "",
          phone: therapist.phone || "",
          email: therapist.email || "",
          specialization: therapist.specialization || "",
          experience: therapist.experience || "",
          morning_start: therapist.morning_start || therapist.shift_timings?.morning?.start || "07:00",
          morning_end: therapist.morning_end || therapist.shift_timings?.morning?.end || "12:00",
          evening_start: therapist.evening_start || therapist.shift_timings?.evening?.start || "17:00",
          evening_end: therapist.evening_end || therapist.shift_timings?.evening?.end || "21:00",
          custom_dates: therapist.custom_dates || []
        })
      }
    }
  }, [selectedTherapist, therapists])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      const userLocationId = session?.user?.location_id
      const data: any = {
        ...formData,
        shift_timings: {
          morning: { start: formData.morning_start, end: formData.morning_end },
          evening: { start: formData.evening_start, end: formData.evening_end }
        },
        notifications: {
          morning: { enabled: true, start: "07:00", end: "12:00" },
          evening: { enabled: true, start: "17:00", end: "21:00" }
        }
      }
      
      if (userLocationId) {
        data.location_id = userLocationId
      }

      if (selectedTherapist) {
        await ptManagerApi.updateMassageTherapist(selectedTherapist, data)
        toast.success("Therapist updated successfully")
      } else {
        await ptManagerApi.createMassageTherapist(data)
        toast.success("Therapist created successfully")
      }
      setShowForm(false)
      setSelectedTherapist(null)
      setFormData({
        name: "",
        phone: "",
        email: "",
        specialization: "",
        experience: "",
        morning_start: "07:00",
        morning_end: "12:00",
        evening_start: "17:00",
        evening_end: "21:00",
        custom_dates: []
      })
      fetchTherapists()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to save therapist")
    }
  }

  const addCustomDate = () => {
    const date = prompt("Enter custom date (YYYY-MM-DD):")
    if (date) {
      setFormData({...formData, custom_dates: [...formData.custom_dates, date]})
    }
  }

  return (
    <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Therapist Profiles</h1>
            {userLocationName && (
              <span className="glass-badge flex items-center gap-1.5 px-2 sm:px-3 py-1 rounded-lg sm:rounded-full text-xs sm:text-sm font-bold w-fit">
                <MapPin size={12} className="sm:w-3.5 sm:h-3.5 text-gray-600" />
                <span className="text-gray-900 truncate">{userLocationName}</span>
              </span>
            )}
          </div>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Manage therapist profiles with customised timings and notifications
          </p>
        </div>
        <button
          onClick={() => {
            setSelectedTherapist(null)
            setShowForm(true)
          }}
          className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
        >
          <Plus size={16} className="sm:w-4 sm:h-4 mr-2" />
          Add Therapist
        </button>
      </div>

      {/* Therapist Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">
            {selectedTherapist ? 'Edit Therapist' : 'Add New Therapist'}
          </h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Name *</label>
                <input
                  type="text"
                  required
                  value={formData.name}
                  onChange={(e) => setFormData({...formData, name: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Phone *</label>
                <input
                  type="tel"
                  required
                  value={formData.phone}
                  onChange={(e) => setFormData({...formData, phone: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Email</label>
                <input
                  type="email"
                  value={formData.email}
                  onChange={(e) => setFormData({...formData, email: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Specialization</label>
                <input
                  type="text"
                  value={formData.specialization}
                  onChange={(e) => setFormData({...formData, specialization: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
            </div>

            {/* Shift Timings */}
            <div className="border-t border-white/20 pt-4">
              <h3 className="text-lg font-black text-gray-900 mb-4">Shift Timings</h3>
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Morning Shift Start *</label>
                  <input
                    type="time"
                    required
                    value={formData.morning_start}
                    onChange={(e) => setFormData({...formData, morning_start: e.target.value})}
                    className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Morning Shift End *</label>
                  <input
                    type="time"
                    required
                    value={formData.morning_end}
                    onChange={(e) => setFormData({...formData, morning_end: e.target.value})}
                    className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Evening Shift Start *</label>
                  <input
                    type="time"
                    required
                    value={formData.evening_start}
                    onChange={(e) => setFormData({...formData, evening_start: e.target.value})}
                    className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Evening Shift End *</label>
                  <input
                    type="time"
                    required
                    value={formData.evening_end}
                    onChange={(e) => setFormData({...formData, evening_end: e.target.value})}
                    className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  />
                </div>
              </div>
            </div>

            {/* Custom Dates */}
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Custom Dates</label>
              <div className="flex gap-2 mb-2">
                <button
                  type="button"
                  onClick={addCustomDate}
                  className="btn-glass-secondary text-xs font-bold px-3 py-1"
                >
                  <Plus size={14} className="mr-1" />
                  Add Date
                </button>
              </div>
              {formData.custom_dates.length > 0 && (
                <div className="flex flex-wrap gap-2">
                  {formData.custom_dates.map((date, index) => (
                    <span key={index} className="glass-badge flex items-center gap-1">
                      {format(new Date(date), 'MMM dd, yyyy')}
                      <button
                        type="button"
                        onClick={() => {
                          setFormData({
                            ...formData,
                            custom_dates: formData.custom_dates.filter((_, i) => i !== index)
                          })
                        }}
                        className="ml-1 text-red-400 hover:text-red-300"
                      >
                        ×
                      </button>
                    </span>
                  ))}
                </div>
              )}
            </div>

            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                {selectedTherapist ? 'Update' : 'Create'} Therapist
              </button>
              <button
                type="button"
                onClick={() => {
                  setShowForm(false)
                  setSelectedTherapist(null)
                }}
                className="btn-glass-secondary font-bold"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Therapists List */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : therapists.length === 0 ? (
            <div className="text-center py-12">
              <User className="mx-auto h-12 w-12 text-gray-400" />
              <h3 className="mt-2 text-sm font-bold text-gray-900">No therapists</h3>
              <p className="mt-1 text-sm font-semibold text-gray-600">
                No therapists found. Add one to get started.
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {therapists.map((therapist: any) => {
                const shiftTimings = therapist.shift_timings || {
                  morning: { start: therapist.morning_start || "07:00", end: therapist.morning_end || "12:00" },
                  evening: { start: therapist.evening_start || "17:00", end: therapist.evening_end || "21:00" }
                }

                return (
                  <div key={therapist.id || therapist._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                    <div className="flex items-start justify-between">
                      <div className="flex-1">
                        <div className="flex items-center gap-3 mb-2">
                          <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                            <User size={24} className="text-[#8B5CF6]" />
                          </div>
                          <div>
                            <h3 className="font-bold text-lg text-gray-900">{therapist.name}</h3>
                            <p className="text-sm text-gray-600 font-semibold">
                              {therapist.specialization || 'Massage Therapist'}
                            </p>
                          </div>
                        </div>
                        <div className="mt-3 space-y-2">
                          <div className="flex items-center gap-4 text-sm">
                            <span className="flex items-center gap-1 text-gray-600 font-semibold">
                              <Clock size={14} />
                              Morning: {shiftTimings.morning.start} - {shiftTimings.morning.end}
                            </span>
                            <span className="flex items-center gap-1 text-gray-600 font-semibold">
                              <Clock size={14} />
                              Evening: {shiftTimings.evening.start} - {shiftTimings.evening.end}
                            </span>
                          </div>
                          {therapist.phone && (
                            <p className="text-sm text-gray-600 font-semibold">Phone: {therapist.phone}</p>
                          )}
                          {therapist.email && (
                            <p className="text-sm text-white/70 font-semibold">Email: {therapist.email}</p>
                          )}
                          {therapist.custom_dates && therapist.custom_dates.length > 0 && (
                            <div className="flex items-center gap-2 flex-wrap">
                              <span className="text-sm text-white/70 font-semibold">Custom Dates:</span>
                              {therapist.custom_dates.map((date: string, index: number) => (
                                <span key={index} className="glass-badge text-xs">
                                  {format(new Date(date), 'MMM dd')}
                                </span>
                              ))}
                            </div>
                          )}
                        </div>
                      </div>
                      <div className="ml-4 flex-shrink-0">
                        <button
                          onClick={() => {
                            setSelectedTherapist(therapist.id || therapist._id)
                            setShowForm(true)
                          }}
                          className="btn-glass-secondary text-xs font-bold px-4 py-2"
                        >
                          <Edit size={14} className="mr-1" />
                          Edit
                        </button>
                      </div>
                    </div>
                  </div>
                )
              })}
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

