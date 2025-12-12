"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { classesApi } from "@/lib/services/api.service"
import { Calendar, Clock, Users } from "lucide-react"
import { format } from 'date-fns'

export default function FrontDeskClassesPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [classes, setClasses] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [selectedDate, setSelectedDate] = useState(new Date())

  const fetchClasses = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (front desk users are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const dateStr = format(selectedDate, 'yyyy-MM-dd')
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await classesApi.getAll({ date: dateStr, ...locationParams })
      let classesData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        classesData = classesData.filter((c: any) => c.location_id === userLocationId)
      }
      
      setClasses(classesData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch classes")
      setClasses([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['front_desk', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchClasses()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router, selectedDate])

  return (
    <div className="glass-container-premium p-8">
      {/* Header */}
      <div className="mb-8">
        <div className="flex items-center gap-3 mb-2">
          <h1 className="text-3xl font-black text-gray-900 tracking-tight">Class Schedule</h1>
          {(session?.user as any)?.location_name && (
            <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
              {(session?.user as any)?.location_name}
            </span>
          )}
        </div>
        <p className="text-base text-gray-600 font-semibold">
          View class schedules and manage bookings
        </p>
      </div>

      {/* Date Filter */}
      <div className="glass-card-premium p-6 mb-6">
        <div className="flex items-center space-x-4">
          <Calendar className="h-5 w-5 text-gray-400" />
          <input
            type="date"
            value={format(selectedDate, 'yyyy-MM-dd')}
            onChange={(e) => setSelectedDate(new Date(e.target.value))}
            className="glass-input px-4 py-2.5 rounded-xl font-medium"
          />
        </div>
      </div>

      {/* Classes Grid */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {classes.length === 0 ? (
            <div className="col-span-full text-center py-12">
              <p className="text-gray-600 font-semibold">No classes scheduled for this date</p>
            </div>
          ) : (
            classes.map((classItem) => (
              <div key={classItem.id} className="glass-card-premium p-6">
                <h3 className="text-xl font-black text-gray-900 mb-4">{classItem.name || classItem.class_name}</h3>
                <div className="space-y-3 text-sm">
                  <div className="flex items-center space-x-2">
                    <Clock className="h-4 w-4 text-gray-600" />
                    <span className="text-gray-900 font-bold">{classItem.time || classItem.start_time} - {classItem.end_time}</span>
                  </div>
                  <div className="flex items-center space-x-2">
                    <Users className="h-4 w-4 text-gray-600" />
                    <span className="text-gray-900 font-bold">{classItem.capacity || 0} / {classItem.max_capacity || 0} members</span>
                  </div>
                  <div className="flex items-center space-x-2">
                    <Calendar className="h-4 w-4 text-gray-600" />
                    <span className="text-gray-900 font-bold">{classItem.instructor || classItem.trainer_name || 'TBA'}</span>
                  </div>
                </div>
              </div>
            ))
          )}
        </div>
      )}
    </div>
  )
}

