"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi } from "@/lib/services/api.service"
import { UserPlus, Phone, Mail, Calendar, Plus, User, CreditCard, CheckCircle, ChevronLeft, ChevronRight } from "lucide-react"
import { format } from "date-fns"

export default function RegistrationsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [registrations, setRegistrations] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [currentPage, setCurrentPage] = useState(1)
  const [totalPages, setTotalPages] = useState(1)
  const [totalCount, setTotalCount] = useState(0)
  const pageSize = 50

  const fetchRegistrations = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (front desk users are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams: any = userLocationId ? { location_id: userLocationId } : {}
      locationParams.page = currentPage
      locationParams.limit = pageSize
      
      const response = await membersApi.getAll(locationParams)
      
      // Handle paginated response
      let membersData: any[] = []
      let paginationInfo = null
      
      if (response?.data?.data) {
        // New paginated format: { data: [...], pagination: {...} }
        membersData = Array.isArray(response.data.data) ? response.data.data : []
        paginationInfo = response.data.pagination
      } else if (Array.isArray(response?.data)) {
        // Old format: direct array
        membersData = response.data
      } else if (Array.isArray(response)) {
        membersData = response
      }
      
      // Filter by location on client side as fallback (backend should already filter)
      if (userLocationId) {
        membersData = membersData.filter((m: any) => !m.location_id || m.location_id === userLocationId)
      }
      
      // Sort by created_at (most recent first)
      const sortedRegistrations = membersData.sort((a: any, b: any) => {
        const dateA = new Date(a.created_at || a.createdAt || 0).getTime()
        const dateB = new Date(b.created_at || b.createdAt || 0).getTime()
        return dateB - dateA
      })
      
      setRegistrations(sortedRegistrations)
      
      // Set pagination info
      if (paginationInfo) {
        setTotalPages(paginationInfo.total_pages || 1)
        setTotalCount(paginationInfo.total || sortedRegistrations.length)
      } else {
        // Fallback: fetch actual count from API when no pagination info
        let totalCount = sortedRegistrations.length;
        try {
          const countParams: any = {};
          if (userLocationId) {
            countParams.location_id = userLocationId;
          }
          const countResponse = await membersApi.getCount(countParams);
          const actualCount = countResponse?.count;
          if (actualCount !== undefined && actualCount !== null) {
            totalCount = actualCount;
          }
        } catch (countError) {
          console.warn('Failed to fetch count, using received count:', countError);
        }
        const totalPages = Math.ceil(totalCount / pageSize) || 1;
        setTotalPages(totalPages);
        setTotalCount(totalCount);
      }
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch registrations")
      setRegistrations([])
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

    // Check if we're returning from form submission (has refresh param)
    if (typeof window !== 'undefined') {
      const urlParams = new URLSearchParams(window.location.search)
      const refreshParam = urlParams.get('refresh')
      if (refreshParam) {
        fetchRegistrations()
        // Clean up the URL by removing the refresh parameter
        const url = new URL(window.location.href)
        url.searchParams.delete('refresh')
        window.history.replaceState({}, '', url.toString())
      }
    }

    fetchRegistrations()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router, currentPage])

  // Reset to page 1 when location changes
  useEffect(() => {
    if (currentPage !== 1) {
      setCurrentPage(1)
    }
  }, [session?.user?.location_id])

  const getStatusBadge = (status: string) => {
    const statusMap: Record<string, { bg: string; text: string }> = {
      active: { bg: 'bg-green-100', text: 'text-green-800' },
      inactive: { bg: 'bg-gray-100', text: 'text-gray-800' },
      frozen: { bg: 'bg-yellow-100', text: 'text-yellow-800' },
      expired: { bg: 'bg-red-100', text: 'text-red-800' },
    }
    const colors = statusMap[status?.toLowerCase()] || statusMap.inactive
    return (
      <span className={`px-2 py-1 rounded text-xs font-bold ${colors.bg} ${colors.text}`}>
        {status?.toUpperCase() || 'ACTIVE'}
      </span>
    )
  }

  const getMembershipBadge = (type: string) => {
    const typeMap: Record<string, { bg: string; text: string }> = {
      monthly: { bg: 'bg-blue-100', text: 'text-blue-800' },
      quarterly: { bg: 'bg-purple-100', text: 'text-purple-800' },
      'half-yearly': { bg: 'bg-indigo-100', text: 'text-indigo-800' },
      yearly: { bg: 'bg-green-100', text: 'text-green-800' },
    }
    const colors = typeMap[type?.toLowerCase()] || { bg: 'bg-gray-100', text: 'text-gray-800' }
    return (
      <span className={`px-2 py-1 rounded text-xs font-bold ${colors.bg} ${colors.text}`}>
        {type?.toUpperCase() || 'N/A'}
      </span>
    )
  }

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mb-2">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 flex-1 min-w-0">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Registrations</h1>
            {(session?.user as any)?.location_name && (
              <span className="inline-block px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
                {(session?.user as any)?.location_name}
              </span>
            )}
          </div>
          <button
            onClick={() => router.push('/admin/members/new?return=/front-desk/registrations')}
            className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
          >
            <Plus size={16} className="sm:w-5 sm:h-5 mr-2" />
            New Registration
          </button>
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">View and manage member registrations</p>
      </div>

      {/* Registrations List */}
      <div className="glass-card-premium rounded-2xl border-2 border-white/60 p-6">
        <h2 className="text-xl font-black text-gray-900 mb-6">Recent Registrations</h2>
        {loading ? (
          <div className="text-center py-12">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB] mx-auto mb-3"></div>
            <p className="text-gray-600 font-semibold">Loading registrations...</p>
          </div>
        ) : registrations.length === 0 ? (
          <p className="text-center py-12 text-gray-600 font-semibold">No registrations found</p>
        ) : (
          <div className="space-y-4">
            {registrations.map((registration: any) => {
              const memberName = `${registration.first_name || registration.firstName || ''} ${registration.last_name || registration.lastName || ''}`.trim() || 'N/A'
              const createdDate = registration.created_at || registration.createdAt || registration.join_date || registration.joinDate
              
              return (
                <div key={registration.id || registration._id} className="glass-card-premium p-4 rounded-xl border-2 border-white/50 hover:border-[#87CEEB]/50 transition-all">
                  <div className="flex justify-between items-start">
                    <div className="flex-1">
                      <div className="flex items-center gap-3 mb-2">
                        <h3 className="font-black text-lg text-gray-900">{memberName}</h3>
                        {getStatusBadge(registration.status)}
                        {registration.membership_type && getMembershipBadge(registration.membership_type)}
                      </div>
                      <div className="flex flex-wrap gap-4 mt-2 text-sm">
                        {registration.phone && (
                          <span className="flex items-center gap-1 text-gray-600 font-semibold">
                            <Phone size={14} />
                            {registration.phone}
                          </span>
                        )}
                        {registration.email && (
                          <span className="flex items-center gap-1 text-gray-600 font-semibold">
                            <Mail size={14} />
                            {registration.email}
                          </span>
                        )}
                        {createdDate && (
                          <span className="flex items-center gap-1 text-gray-600 font-semibold">
                            <Calendar size={14} />
                            {format(new Date(createdDate), 'MMM d, yyyy')}
                          </span>
                        )}
                        {registration.membership_id && (
                          <span className="flex items-center gap-1 text-gray-600 font-semibold">
                            <CreditCard size={14} />
                            ID: {registration.membership_id}
                          </span>
                        )}
                        {registration.sr_no && (
                          <span className="flex items-center gap-1 text-gray-600 font-semibold">
                            <User size={14} />
                            Sr. No: {registration.sr_no}
                          </span>
                        )}
                      </div>
                      {registration.membership_start && (
                        <p className="mt-2 text-sm text-gray-600 font-semibold">
                          Membership Start: {format(new Date(registration.membership_start), 'MMM d, yyyy')}
                        </p>
                      )}
                    </div>
                    <div className="flex gap-2 ml-4">
                      <button
                        onClick={() => router.push(`/admin/members/${registration.id || registration._id}`)}
                        className="btn-glass-premium text-blue-700 font-bold text-xs"
                      >
                        View
                      </button>
                      <button
                        onClick={() => router.push(`/admin/members/${registration.id || registration._id}?edit=true`)}
                        className="btn-glass-primary font-bold text-xs"
                      >
                        Edit
                      </button>
                    </div>
                  </div>
                </div>
              )
            })}
          </div>
        )}

        {/* Pagination */}
        {!loading && registrations.length > 0 && totalPages > 1 && (
          <div className="mt-6 flex items-center justify-between border-t border-white/20 pt-6">
            <div className="text-sm text-gray-600 font-semibold">
              Showing {(currentPage - 1) * pageSize + 1} to {Math.min(currentPage * pageSize, totalCount)} of {totalCount} registrations
            </div>
            <div className="flex items-center gap-2">
              <button
                onClick={() => setCurrentPage(prev => Math.max(1, prev - 1))}
                disabled={currentPage === 1}
                className="px-4 py-2 rounded-xl font-bold transition-all disabled:opacity-50 disabled:cursor-not-allowed glass-card-subtle hover:bg-white/30 border border-white/50"
              >
                <ChevronLeft className="h-4 w-4" />
              </button>
              <div className="flex items-center gap-1">
                {Array.from({ length: Math.min(5, totalPages) }, (_, i) => {
                  let pageNum: number
                  if (totalPages <= 5) {
                    pageNum = i + 1
                  } else if (currentPage <= 3) {
                    pageNum = i + 1
                  } else if (currentPage >= totalPages - 2) {
                    pageNum = totalPages - 4 + i
                  } else {
                    pageNum = currentPage - 2 + i
                  }
                  return (
                    <button
                      key={pageNum}
                      onClick={() => setCurrentPage(pageNum)}
                      className={`px-4 py-2 rounded-xl font-bold transition-all ${
                        currentPage === pageNum
                          ? 'bg-[#87CEEB] text-white shadow-lg'
                          : 'glass-card-subtle hover:bg-white/30 border border-white/50'
                      }`}
                    >
                      {pageNum}
                    </button>
                  )
                })}
              </div>
              <button
                onClick={() => setCurrentPage(prev => Math.min(totalPages, prev + 1))}
                disabled={currentPage === totalPages}
                className="px-4 py-2 rounded-xl font-bold transition-all disabled:opacity-50 disabled:cursor-not-allowed glass-card-subtle hover:bg-white/30 border border-white/50"
              >
                <ChevronRight className="h-4 w-4" />
              </button>
            </div>
          </div>
        )}
      </div>
    </div>
  )
}
