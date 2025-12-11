"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { floorSupervisorApi, staffApi } from "@/lib/services/api.service"
import { Users, Calendar, CheckCircle, XCircle } from "lucide-react"

export default function TrainersPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [trainers, setTrainers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['operations', 'floor_supervisor', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchTrainers()
  }, [session, status, router])

  const fetchTrainers = async () => {
    try {
      setLoading(true)
      const response = await floorSupervisorApi.getTrainers()
      const trainersData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setTrainers(trainersData.map((t: any) => ({
        id: t.id || t._id,
        name: t.name || `${t.first_name || t.firstName} ${t.last_name || t.lastName}`,
        email: t.email,
        status: t.status || 'active',
      })))
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch trainers")
      setTrainers([])
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="mb-8">
          <h1 className="text-3xl font-bold text-white">Trainers</h1>
          <p className="text-base text-white/70 mt-2">
            View all trainers under your supervision
          </p>
        </div>

        {loading ? (
          <div className="text-center py-12">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-brand-light-blue mx-auto"></div>
          </div>
        ) : trainers.length === 0 ? (
          <div className="text-center py-12 bg-white dark:bg-gray-800 rounded-lg">
            <Users className="h-12 w-12 text-gray-400 mx-auto mb-4" />
            <p className="text-white/70">No trainers found</p>
          </div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            {trainers.map((trainer) => (
              <div key={trainer.id} className="glass-card-modern rounded-2xl p-6">
                <div className="flex items-center space-x-4 mb-4">
                  <div className="w-12 h-12 bg-brand-light-blue rounded-full flex items-center justify-center text-white font-semibold">
                    {trainer.name?.charAt(0) || "T"}
                  </div>
                  <div>
                    <h3 className="text-lg font-semibold">{trainer.name}</h3>
                    <p className="text-sm text-gray-500">{trainer.email}</p>
                  </div>
                </div>
                <div className="space-y-2">
                  <div className="flex items-center justify-between">
                    <span className="text-sm text-white/70">Status</span>
                    <span className={`px-2 py-1 rounded text-xs ${
                      trainer.status === "active" 
                        ? "bg-green-100 text-green-800 dark:bg-green-900 dark:text-green-200"
                        : "bg-gray-100 text-gray-800 dark:bg-gray-700 dark:text-gray-200"
                    }`}>
                      {trainer.status || "Active"}
                    </span>
                  </div>
                  <button
                    onClick={() => router.push(`/floor-supervisor/trainers/${trainer.id}/leaves`)}
                    className="w-full mt-4 px-4 py-2 bg-brand-light-blue text-white rounded-lg hover:bg-brand-light-blue/90 transition-colors"
                  >
                    View Leave History
                  </button>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  )
}


