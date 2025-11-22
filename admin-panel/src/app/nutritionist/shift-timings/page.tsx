"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi } from "@/lib/services/api.service"
import { Clock, Save } from "lucide-react"

export default function ShiftTimingsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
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
    if (status === "unauthenticated" || session?.user?.role !== "nutritionist") {
      router.push("/login")
      return
    }
    fetchShiftTimings()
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
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-4xl mx-auto">
        <div className="flex justify-between items-center mb-8">
          <div>
            <h1 className="text-3xl font-bold">Shift Timings</h1>
            <p className="text-gray-600 dark:text-gray-400 mt-2">
              Manage your weekly shift schedule
            </p>
          </div>
          <button
            onClick={handleSave}
            className="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 flex items-center space-x-2"
          >
            <Save className="h-4 w-4" />
            <span>Save Timings</span>
          </button>
        </div>

        {loading ? (
          <div className="text-center py-12">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-blue-500 mx-auto"></div>
          </div>
        ) : (
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow overflow-hidden">
            <table className="w-full">
              <thead className="bg-gray-50 dark:bg-gray-700">
                <tr>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">Day</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">Start Time</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">End Time</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-200 dark:divide-gray-700">
                {days.map((day) => (
                  <tr key={day}>
                    <td className="px-6 py-4 whitespace-nowrap font-medium capitalize">{day}</td>
                    <td className="px-6 py-4 whitespace-nowrap">
                      <input
                        type="time"
                        value={shiftTimings[day as keyof typeof shiftTimings].start}
                        onChange={(e) => updateDay(day, 'start', e.target.value)}
                        className="px-4 py-2 border rounded-lg dark:bg-gray-700"
                      />
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap">
                      <input
                        type="time"
                        value={shiftTimings[day as keyof typeof shiftTimings].end}
                        onChange={(e) => updateDay(day, 'end', e.target.value)}
                        className="px-4 py-2 border rounded-lg dark:bg-gray-700"
                      />
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  )
}

