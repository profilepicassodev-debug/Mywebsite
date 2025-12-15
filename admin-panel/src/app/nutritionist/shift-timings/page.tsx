"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Clock, Save } from "lucide-react"

export default function ShiftTimingsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [shiftTimings, setShiftTimings] = useState({
    monday: { start: "", end: "" },
    tuesday: { start: "", end: "" },
    wednesday: { start: "", end: "" },
    thursday: { start: "", end: "" },
    friday: { start: "", end: "" },
    saturday: { start: "", end: "" },
    sunday: { start: "", end: "" }
  })
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['nutritionist', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchShiftTimings()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const fetchShiftTimings = async () => {
    try {
      setLoading(true)
      const response = await nutritionistApi.getShiftTimings()
      const profileData = response.data || response
      if (profileData.shift_timings || profileData.shiftTimings) {
        setShiftTimings(profileData.shift_timings || profileData.shiftTimings)
      }
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch shift timings")
    } finally {
      setLoading(false)
    }
  }

  const handleSave = async () => {
    try {
      await nutritionistApi.updateShiftTimings(shiftTimings)
      toast.success("Shift timings saved successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to save shift timings")
    }
  }

  const updateDay = (day: string, field: 'start' | 'end', value: string) => {
    setShiftTimings({
      ...shiftTimings,
      [day]: {
        ...shiftTimings[day as keyof typeof shiftTimings],
        [field]: value
      }
    })
  }

  const days = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday']

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex justify-between items-center mb-8">
        <div>
          <div className="flex items-center gap-3 mb-2">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">Shift Timings</h1>
            {userLocationName && (
              <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
                {userLocationName}
              </span>
            )}
          </div>
          <p className="text-base text-gray-600 font-semibold">
            Manage your weekly shift schedule
          </p>
        </div>
        <button
          onClick={handleSave}
          className="btn-glass-primary font-bold flex items-center"
        >
          <Save className="h-4 w-4 mr-2" />
          <span>Save Timings</span>
        </button>
      </div>

      {/* Shift Timings Table */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : (
        <div className="glass-card-premium overflow-hidden">
          <table className="w-full">
            <thead className="bg-white/30 border-b-2 border-white/50">
              <tr>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Day</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Start Time</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">End Time</th>
              </tr>
            </thead>
            <tbody className="divide-y-2 divide-white/50">
              {days.map((day) => (
                <tr key={day} className="hover:bg-white/20 transition-colors">
                  <td className="px-6 py-4 whitespace-nowrap font-black text-gray-900 capitalize">{day}</td>
                  <td className="px-6 py-4 whitespace-nowrap">
                    <input
                      type="time"
                      value={shiftTimings[day as keyof typeof shiftTimings].start}
                      onChange={(e) => updateDay(day, 'start', e.target.value)}
                      className="glass-input px-4 py-2.5 rounded-xl font-medium"
                    />
                  </td>
                  <td className="px-6 py-4 whitespace-nowrap">
                    <input
                      type="time"
                      value={shiftTimings[day as keyof typeof shiftTimings].end}
                      onChange={(e) => updateDay(day, 'end', e.target.value)}
                      className="glass-input px-4 py-2.5 rounded-xl font-medium"
                    />
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </div>
  )
}

