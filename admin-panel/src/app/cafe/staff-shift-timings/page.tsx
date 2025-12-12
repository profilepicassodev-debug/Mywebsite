"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { cafeApi } from "@/lib/services/api.service"
import { PageContainer, PageHeader, Section } from "@/components/layout/PageContainer"
import { GlassButton } from "@/components/ui/GlassButton"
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
      // Fetch staff shift timings - adjust API endpoint as needed
      const response = await cafeApi.getStaffAttendance()
      // Extract shift timings or use separate endpoint
      const shiftsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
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
      // Create staff shift timing - adjust API call as needed
      await cafeApi.markStaffAttendance({
        ...formData,
        type: 'shift_timing'
      })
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

  return (
    <PageContainer
      title="Cafe Staff Shift Timings"
      subtitle="Manage shift timings for cafe staff"
      actions={
        <GlassButton onClick={() => setShowForm(!showForm)}>
          <Plus className="h-4 w-4 mr-2" />
          {showForm ? 'Cancel' : 'New Shift'}
        </GlassButton>
      }
    >
      <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mb-6">
        <div className="glass-card-strong p-4">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm text-white/70">Morning</p>
              <p className="text-2xl font-bold text-white">{stats.morning}</p>
            </div>
            <Sun className="h-8 w-8 text-yellow-400" />
          </div>
        </div>
        <div className="glass-card-strong p-4">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm text-white/70">Evening</p>
              <p className="text-2xl font-bold text-white">{stats.evening}</p>
            </div>
            <Moon className="h-8 w-8 text-blue-400" />
          </div>
        </div>
      </div>

      {showForm && (
        <Section className="mb-6">
          <div className="glass-card-strong p-6">
            <h2 className="text-xl font-bold text-white mb-4">New Shift Timing</h2>
            <form onSubmit={handleSubmit} className="space-y-4">
              <div>
                <label className="block text-sm font-medium text-white/90 mb-2">Staff Name *</label>
                <input
                  type="text"
                  required
                  value={formData.staff_name}
                  onChange={(e) => setFormData({...formData, staff_name: e.target.value})}
                  className="w-full px-4 py-2 glass-input rounded-lg text-white"
                  placeholder="Enter staff name"
                />
              </div>
              <div>
                <label className="block text-sm font-medium text-white/90 mb-2">Shift Type</label>
                <select
                  value={formData.shift_type}
                  onChange={(e) => setFormData({...formData, shift_type: e.target.value})}
                  className="w-full px-4 py-2 glass-input rounded-lg text-white"
                >
                  <option value="morning">Morning (07:00 - 12:00)</option>
                  <option value="evening">Evening (17:00 - 21:00)</option>
                  <option value="custom">Custom</option>
                </select>
              </div>
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm font-medium text-white/90 mb-2">Start Time *</label>
                  <input
                    type="time"
                    required
                    value={formData.start_time}
                    onChange={(e) => setFormData({...formData, start_time: e.target.value})}
                    className="w-full px-4 py-2 glass-input rounded-lg text-white"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium text-white/90 mb-2">End Time *</label>
                  <input
                    type="time"
                    required
                    value={formData.end_time}
                    onChange={(e) => setFormData({...formData, end_time: e.target.value})}
                    className="w-full px-4 py-2 glass-input rounded-lg text-white"
                  />
                </div>
              </div>
              <div>
                <label className="block text-sm font-medium text-white/90 mb-2">Working Days *</label>
                <div className="flex flex-wrap gap-2 mt-2">
                  {DAYS_OF_WEEK.map((day) => (
                    <button
                      key={day}
                      type="button"
                      onClick={() => toggleDay(day)}
                      className={`px-4 py-2 rounded-lg text-sm font-medium transition-colors ${
                        formData.days.includes(day)
                          ? 'bg-brand-light-blue text-white'
                          : 'glass-card text-white/70 hover:text-white'
                      }`}
                    >
                      {day}
                    </button>
                  ))}
                </div>
              </div>
              <div className="flex gap-3">
                <GlassButton type="submit">Create</GlassButton>
                <GlassButton type="button" variant="secondary" onClick={() => setShowForm(false)}>
                  Cancel
                </GlassButton>
              </div>
            </form>
          </div>
        </Section>
      )}

      <Section title="Shift Timings">
        {loading ? (
          <div className="text-center py-12">
            <div className="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-white"></div>
          </div>
        ) : staffShifts.length === 0 ? (
          <div className="glass-card-strong p-12 text-center">
            <Clock className="h-16 w-16 mx-auto mb-4 text-white/50" />
            <p className="text-white/70">No shift timings found</p>
          </div>
        ) : (
          <div className="grid gap-4">
            {staffShifts.map((shift: any) => (
              <div key={shift.id || shift._id} className="glass-card-strong p-6">
                <div className="flex items-start justify-between">
                  <div className="flex items-start space-x-4">
                    <div className={`p-3 rounded-xl ${
                      shift.shift_type === 'morning' ? 'bg-yellow-400/20' : 'bg-blue-400/20'
                    }`}>
                      {shift.shift_type === 'morning' ? (
                        <Sun className="h-6 w-6 text-yellow-400" />
                      ) : (
                        <Moon className="h-6 w-6 text-blue-400" />
                      )}
                    </div>
                    <div>
                      <h3 className="text-lg font-bold text-white mb-1">
                        {shift.staff_name || shift.name}
                      </h3>
                      <p className="text-sm text-white/70 mb-2">
                        {shift.start_time || '07:00'} - {shift.end_time || '12:00'}
                      </p>
                      <div className="flex items-center space-x-2 text-sm text-white/80">
                        <Calendar className="h-4 w-4" />
                        <span>
                          {Array.isArray(shift.days) ? shift.days.join(', ') : 'All Days'}
                        </span>
                      </div>
                    </div>
                  </div>
                  <span className={`px-3 py-1 rounded-full text-xs font-semibold ${
                    shift.shift_type === 'morning'
                      ? 'bg-yellow-400/20 text-yellow-400'
                      : 'bg-blue-400/20 text-blue-400'
                  }`}>
                    {shift.shift_type?.toUpperCase() || 'CUSTOM'}
                  </span>
                </div>
              </div>
            ))}
          </div>
        )}
      </Section>
    </PageContainer>
  )
}

