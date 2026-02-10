"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { ptSessionsApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Calendar, Plus, Users, MapPin } from "lucide-react"
import { format } from 'date-fns'
import { StatusBadge } from "@/components/ui/status-badge"

export default function PTSessionsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [sessions, setSessions] = useState<any[]>([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['pt_manager', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchSessions()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const fetchSessions = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      const response = await ptSessionsApi.getAll(locationParams)
      let ptSessions = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Client-side filtering as fallback
      if (userLocationId) {
        ptSessions = ptSessions.filter((s: any) => s.location_id === userLocationId)
      }
      
      setSessions(ptSessions)
    } catch (error: any) {
      console.error("Error fetching sessions:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch PT sessions")
      setSessions([])
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">PT Sessions</h1>
          {userLocationName && (
            <span className="glass-badge flex items-center gap-1.5 px-2 sm:px-3 py-1 rounded-lg sm:rounded-full text-xs sm:text-sm font-bold w-fit">
              <MapPin size={12} className="sm:w-3.5 sm:h-3.5 text-gray-600" />
              <span className="text-gray-900 truncate">{userLocationName}</span>
            </span>
          )}
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
          View and manage all Personal Training sessions
        </p>
      </div>

      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : (
        <div className="glass-card-premium overflow-hidden">
          <div className="overflow-x-auto">
            <table className="w-full min-w-[640px]">
              <thead className="glass-table-header">
                <tr>
                  <th className="px-3 sm:px-6 py-2 sm:py-3 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">Member ID</th>
                  <th className="px-3 sm:px-6 py-2 sm:py-3 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">Trainer ID</th>
                  <th className="px-3 sm:px-6 py-2 sm:py-3 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">Start Time</th>
                  <th className="px-3 sm:px-6 py-2 sm:py-3 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">End Time</th>
                  <th className="px-3 sm:px-6 py-2 sm:py-3 text-left text-xs font-bold text-gray-900 uppercase tracking-wider">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-white/20">
                {sessions.map((session) => (
                  <tr key={session.id} className="glass-table-row">
                    <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm text-gray-900 font-semibold">{session.member_id}</td>
                    <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm text-gray-600 font-semibold">{session.staff_id || "N/A"}</td>
                    <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm text-gray-600 font-semibold">
                      {session.start_time && format(new Date(session.start_time), "MMM dd, yyyy HH:mm")}
                    </td>
                    <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm text-gray-600 font-semibold">
                      {session.end_time && format(new Date(session.end_time), "MMM dd, yyyy HH:mm")}
                    </td>
                    <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap">
                      <StatusBadge
                        value={session.status}
                        map={{
                          confirmed: "green",
                          completed: "green",
                          pending: "yellow",
                          cancelled: "red",
                          rejected: "red",
                        }}
                      />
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


