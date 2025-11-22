"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { classesApi } from "@/lib/services/api.service"
import { Calendar, Plus, Clock, Users } from "lucide-react"
import { format } from 'date-fns'

export default function ClassSchedulePage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [classes, setClasses] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [selectedDate, setSelectedDate] = useState(new Date())

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || (session?.user?.role !== "admin" && session?.user?.role !== "super_admin")) {
      router.push("/login")
      return
    }
    fetchClasses()
  }, [session, status, router, selectedDate])

  const fetchClasses = async () => {
    try {
      setLoading(true)
      const dateStr = format(selectedDate, 'yyyy-MM-dd')
      const response = await classesApi.getAll({ date: dateStr })
      const classesData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setClasses(classesData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch classes")
      setClasses([])
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="mb-8">
          <h1 className="text-3xl font-bold">Class Schedule</h1>
          <p className="text-gray-600 dark:text-gray-400 mt-2">
            View and manage class schedules
          </p>
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6 mb-6">
          <div className="flex items-center space-x-4 mb-4">
            <Calendar className="h-5 w-5 text-gray-400" />
            <input
              type="date"
              value={format(selectedDate, 'yyyy-MM-dd')}
              onChange={(e) => setSelectedDate(new Date(e.target.value))}
              className="px-4 py-2 border rounded-lg dark:bg-gray-700"
            />
          </div>
        </div>

        {loading ? (
          <div className="text-center py-12">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-blue-500 mx-auto"></div>
          </div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            {classes.map((classItem) => (
              <div key={classItem.id} className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
                <h3 className="text-xl font-semibold mb-2">{classItem.name || classItem.class_name}</h3>
                <div className="space-y-2 text-sm text-gray-600 dark:text-gray-400">
                  <div className="flex items-center space-x-2">
                    <Clock className="h-4 w-4" />
                    <span>{classItem.time || classItem.start_time} - {classItem.end_time}</span>
                  </div>
                  <div className="flex items-center space-x-2">
                    <Users className="h-4 w-4" />
                    <span>{classItem.capacity || 0} / {classItem.max_capacity || 0} members</span>
                  </div>
                  <div className="flex items-center space-x-2">
                    <Calendar className="h-4 w-4" />
                    <span>{classItem.instructor || classItem.trainer_name || 'TBA'}</span>
                  </div>
                </div>
              </div>
            ))}
            {classes.length === 0 && (
              <div className="col-span-full text-center py-12 text-gray-500">
                No classes scheduled for this date
              </div>
            )}
          </div>
        )}
      </div>
    </div>
  )
}

