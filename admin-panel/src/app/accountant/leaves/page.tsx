"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { accountantApi } from "@/lib/services/api.service"
import { Calendar, CheckCircle, XCircle, Clock } from "lucide-react"
import { format } from 'date-fns'

export default function LeavesPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [leaves, setLeaves] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [filter, setFilter] = useState<'all' | 'pending' | 'approved' | 'rejected'>('all')

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['accountant', 'admin', 'super_admin', 'superadmin'] // HRM disabled
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchLeaves()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router, filter])

  const fetchLeaves = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (accountants are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await accountantApi.getLeaves({ 
        status: filter !== 'all' ? filter : undefined,
        ...locationParams 
      })
      let filtered = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        filtered = filtered.filter((l: any) => l.location_id === userLocationId)
      }

      if (filter === 'pending') {
        filtered = filtered.filter((l: any) => l.status === "pending")
      } else if (filter === 'approved') {
        filtered = filtered.filter((l: any) => l.status === "approved")
      } else if (filter === 'rejected') {
        filtered = filtered.filter((l: any) => l.status === "rejected")
      }

      setLeaves(filtered)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch leaves")
      setLeaves([])
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      {/* Header */}
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Leave Management</h1>
          {(session?.user as any)?.location_name && (
            <span className="px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
              {(session?.user as any)?.location_name}
            </span>
          )}
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
          View and track employee leave applications
        </p>
      </div>

      {/* Filter Buttons */}
      <div className="glass-card-premium p-4 sm:p-6 mb-4 sm:mb-6">
        <div className="flex flex-wrap gap-2 sm:gap-4">
          {(['all', 'pending', 'approved', 'rejected'] as const).map((f) => (
            <button
              key={f}
              onClick={() => setFilter(f)}
              className={`px-3 sm:px-4 py-1.5 sm:py-2 rounded-xl font-bold text-xs sm:text-sm transition-colors ${
                filter === f
                  ? 'btn-glass-primary'
                  : 'btn-glass-premium text-gray-700'
              }`}
            >
              {f.charAt(0).toUpperCase() + f.slice(1)}
            </button>
          ))}
        </div>
      </div>

      {/* Leaves Table */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : (
        <div className="glass-card-premium overflow-hidden">
          <div className="overflow-x-auto">
            <table className="w-full min-w-[640px]">
              <thead className="bg-white/30 border-b-2 border-white/50">
                <tr>
                  <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Employee</th>
                  <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Leave Type</th>
                  <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Start Date</th>
                  <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">End Date</th>
                  <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y-2 divide-white/50">
                {leaves.length === 0 ? (
                  <tr>
                    <td colSpan={5} className="px-3 sm:px-6 py-8 sm:py-12 text-center text-gray-600 font-semibold text-sm sm:text-base">No leave applications found</td>
                  </tr>
                ) : (
                  leaves.map((leave) => (
                    <tr key={leave.id} className="hover:bg-white/20 transition-colors">
                      <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-black text-gray-900">{leave.trainer_id}</td>
                      <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-semibold text-gray-900">{leave.leave_type || "N/A"}</td>
                      <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-semibold text-gray-900">
                        {leave.start_date && format(new Date(leave.start_date), "MMM dd, yyyy")}
                      </td>
                      <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-semibold text-gray-900">
                        {leave.end_date && format(new Date(leave.end_date), "MMM dd, yyyy")}
                      </td>
                      <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap">
                        <span className={`px-2 sm:px-3 py-1 sm:py-1.5 rounded-xl text-xs font-bold border-2 ${
                          leave.status === "approved" ? "bg-green-100 text-green-800 border-green-200" :
                          leave.status === "rejected" ? "bg-red-100 text-red-800 border-red-200" :
                          "bg-yellow-100 text-yellow-800 border-yellow-200"
                        }`}>
                          {leave.status}
                        </span>
                      </td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>
        </div>
      )}
    </div>
  )
}

