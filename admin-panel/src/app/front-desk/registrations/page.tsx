"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi } from "@/lib/services/api.service"
import { UserPlus, Phone, Mail, Calendar, Plus, User, CreditCard, CheckCircle, ChevronLeft, ChevronRight, BarChart3, Search, Filter, Download, Eye, Edit, Trash2 } from "lucide-react"
import { format } from "date-fns"
import { StatusBadge } from "@/components/ui/status-badge"
import Link from "next/link"
import { ResponsiveTable } from "@/components/responsive/ResponsiveTable"
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table'

export default function RegistrationsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [registrations, setRegistrations] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [currentPage, setCurrentPage] = useState(1)
  const [totalPages, setTotalPages] = useState(1)
  const [totalCount, setTotalCount] = useState(0)
  const [searchTerm, setSearchTerm] = useState("")
  const [filterStatus, setFilterStatus] = useState("all")
  const pageSize = 50

  const fetchRegistrations = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (front desk users are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams: any = userLocationId ? { location_id: userLocationId } : {}
      // NO location filtering for members - show ALL members
      const params: any = {
        page: currentPage,
        limit: pageSize
      }
      if (searchTerm) {
        params.search = searchTerm
      }
      if (filterStatus !== 'all') {
        params.status = filterStatus
      }
      
      const response = await membersApi.getAll(params)
      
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
  }, [session, status, router, currentPage, searchTerm, filterStatus])

  // Reset to page 1 when location changes
  useEffect(() => {
    if (currentPage !== 1) {
      setCurrentPage(1)
    }
  }, [session?.user?.location_id])

  const getStatusBadge = (status: string) => {
    return (
      <StatusBadge
        value={status || "active"}
        map={{
          active: "green",
          inactive: "gray",
          frozen: "yellow",
          expired: "red",
        }}
      />
    )
  }

  const getMembershipBadge = (type: string) => {
    const typeLower = (type || '').toLowerCase();
    switch (typeLower) {
      case 'premium':
      case 'platinum':
        return (
          <span className="inline-flex items-center px-3 py-1.5 rounded-xl bg-purple-100/80 border-2 border-purple-300/50 text-purple-700 font-black text-xs">
            Platinum
          </span>
        );
      case 'standard':
      case 'gold':
        return (
          <span className="inline-flex items-center px-3 py-1.5 rounded-xl bg-blue-100/80 border-2 border-blue-300/50 text-blue-700 font-black text-xs">
            Gold
          </span>
        );
      case 'basic':
      case 'silver':
        return (
          <span className="inline-flex items-center px-3 py-1.5 rounded-xl bg-gray-100/80 border-2 border-gray-300/50 text-gray-700 font-black text-xs">
            Silver
          </span>
        );
      case 'vip':
        return (
          <span className="inline-flex items-center px-3 py-1.5 rounded-xl bg-yellow-100/80 border-2 border-yellow-300/50 text-yellow-700 font-black text-xs">
            VIP
          </span>
        );
      default:
    return (
          <span className="inline-flex items-center px-3 py-1.5 rounded-xl bg-gray-100/80 border-2 border-gray-300/50 text-gray-700 font-black text-xs capitalize">
            {type || 'N/A'}
          </span>
        );
    }
  }

  // Map registrations to display format (matching admin members page format)
  const filteredRegistrations = registrations.map((registration: any) => ({
    id: registration.id || registration._id,
    firstName: registration.first_name || registration.firstName || '',
    lastName: registration.last_name || registration.lastName || '',
    email: registration.email || '',
    phone: registration.phone || registration.phone_number || '',
    membershipType: registration.membership_plan || registration.membership_type || registration.membershipType || '',
    joinDate: registration.join_date || registration.joinDate || registration.created_at || registration.createdAt,
    status: registration.status || 'active',
    membershipId: registration.membership_id || '',
    srNo: registration.sr_no || '',
  }))

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up min-h-screen">
      {/* Header Section */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div className="relative flex-1 min-w-0">
          <div className="absolute top-0 right-0 w-24 sm:w-32 h-24 sm:h-32 gradient-orb-blue opacity-30"></div>
          <div className="relative z-10">
            <div className="flex items-center gap-2 sm:gap-3 mb-2">
              <div className="h-8 w-8 sm:h-10 sm:w-10 rounded-lg sm:rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-lg flex-shrink-0">
                <User className="h-4 w-4 sm:h-5 sm:w-5 text-white" />
              </div>
              <div className="flex-1 min-w-0">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Registrations</h1>
            {(session?.user as any)?.location_name && (
                  <p className="text-xs sm:text-sm text-gray-600 font-semibold mt-1 truncate">
                    Location: {(session?.user as any)?.location_name}
                  </p>
                )}
              </div>
            </div>
            <p className="text-sm sm:text-base text-gray-600 font-semibold">
              Manage your gym members and their memberships
            </p>
          </div>
        </div>
      </div>

      {/* Main Content Card */}
      <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60 relative overflow-hidden">
        {/* Gradient orb background */}
        <div className="absolute top-0 right-0 w-40 h-40 gradient-orb-purple opacity-20"></div>

        {/* Search and Filters Section */}
        <div className="relative z-10 flex flex-col lg:flex-row justify-between items-start lg:items-center mb-4 sm:mb-6 gap-3 sm:gap-4">
          {/* Search Input */}
          <div className="relative w-full lg:w-80 group">
            <div className="absolute left-3 sm:left-4 top-1/2 -translate-y-1/2 z-10">
              <Search className="h-4 w-4 sm:h-5 sm:w-5 text-gray-400 group-focus-within:text-[#87CEEB] transition-colors" />
            </div>
            <input
              type="search"
              id="registration-search"
              name="registration-search"
              placeholder="Search registrations..."
              className="w-full pl-10 sm:pl-12 pr-3 sm:pr-4 h-10 sm:h-12 text-sm sm:text-base rounded-xl glass-input border-2 border-white/60 focus:border-[#87CEEB]/60 font-medium transition-all"
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
            />
          </div>
          
          {/* Filters and Actions */}
          <div className="flex items-center gap-2 sm:gap-3 w-full lg:w-auto flex-wrap">
            <select
              className="h-10 sm:h-12 px-3 sm:px-4 text-sm sm:text-base rounded-xl glass-input border-2 border-white/60 focus:border-[#87CEEB]/60 font-bold text-gray-900 transition-all w-full sm:w-auto"
              value={filterStatus}
              onChange={(e) => setFilterStatus(e.target.value)}
            >
              <option value="all">All Status</option>
              <option value="active">Active</option>
              <option value="inactive">Inactive</option>
              <option value="frozen">Frozen</option>
            </select>
            <button className="glass-card-subtle flex items-center justify-center px-3 sm:px-4 py-2 sm:py-3 rounded-xl border-2 border-gray-100/50 hover:border-[#87CEEB]/50 transition-all font-bold text-xs sm:text-sm hover:scale-105 w-full sm:w-auto">
              <Filter className="h-3 w-3 sm:h-4 sm:w-4 mr-2" />
              More Filters
            </button>
            <button className="glass-card-subtle flex items-center justify-center px-3 sm:px-4 py-2 sm:py-3 rounded-xl border-2 border-gray-100/50 hover:border-[#87CEEB]/50 transition-all font-bold text-xs sm:text-sm hover:scale-105 w-full sm:w-auto">
              <Download className="h-3 w-3 sm:h-4 sm:w-4 mr-2" />
              Export
            </button>
          <button
            onClick={() => router.push('/admin/members/new?return=/front-desk/registrations')}
              className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-3 sm:px-4 py-2 sm:py-3 w-full sm:w-auto"
          >
              <UserPlus className="h-3 w-3 sm:h-4 sm:w-4 mr-2" />
            New Registration
          </button>
        </div>
      </div>

        {/* Table Section */}
        <div className="relative z-10 rounded-2xl border-2 border-white/40 overflow-hidden glass-card-subtle">
          <ResponsiveTable>
            <Table>
            <TableHeader>
              <TableRow className="bg-gradient-to-r from-gray-50/80 to-gray-100/80 border-b-2 border-gray-200/50">
                <TableHead className="font-black text-gray-900 py-4">Name</TableHead>
                <TableHead className="font-black text-gray-900 py-4">Email</TableHead>
                <TableHead className="font-black text-gray-900 py-4">Phone</TableHead>
                <TableHead className="font-black text-gray-900 py-4">Membership</TableHead>
                <TableHead className="font-black text-gray-900 py-4">Status</TableHead>
                <TableHead className="font-black text-gray-900 py-4">Join Date</TableHead>
                <TableHead className="font-black text-gray-900 py-4">Actions</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
        {loading ? (
                <TableRow>
                  <TableCell colSpan={7} className="text-center py-16">
                    <div className="flex flex-col items-center justify-center">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB] mx-auto mb-3"></div>
            <p className="text-gray-600 font-semibold">Loading registrations...</p>
          </div>
                  </TableCell>
                </TableRow>
              ) : filteredRegistrations.length === 0 ? (
                <TableRow>
                  <TableCell colSpan={7} className="text-center py-16">
                    <div className="flex flex-col items-center justify-center">
                      <div className="h-20 w-20 rounded-2xl glass-card-subtle flex items-center justify-center mb-6 border-2 border-gray-200/50">
                        <User className="h-10 w-10 text-gray-400" />
                      </div>
                      <p className="text-gray-600 font-black text-lg mb-2">No registrations found</p>
                      <p className="text-sm text-gray-500 font-medium mb-4">Try adjusting your search or filters</p>
                      <button
                        onClick={() => router.push('/admin/members/new?return=/front-desk/registrations')}
                        className="btn-glass-primary flex items-center"
                      >
                        <UserPlus className="h-4 w-4 mr-2" />
                        Add First Registration
                      </button>
                    </div>
                  </TableCell>
                </TableRow>
              ) : (
                filteredRegistrations.map((registration) => (
                  <TableRow 
                    key={registration.id} 
                    className="hover:bg-white/40 transition-all duration-200 border-b border-gray-100/50 group"
                  >
                    <TableCell className="py-4">
                      <div className="flex items-center gap-3">
                        <div className="h-12 w-12 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center text-white font-black text-sm shadow-lg group-hover:scale-110 transition-transform">
                          {registration.firstName?.[0]}{registration.lastName?.[0]}
                        </div>
                        <div>
                          <p className="font-black text-gray-900">{registration.firstName} {registration.lastName}</p>
                          {registration.email && (
                            <p className="text-xs text-gray-500 font-medium mt-0.5">{registration.email}</p>
                          )}
                  </div>
                </div>
                    </TableCell>
                    <TableCell className="py-4">
                      <div className="flex items-center gap-2">
                        <Mail className="h-4 w-4 text-gray-400" />
                        <span className="text-gray-700 font-semibold">{registration.email || 'N/A'}</span>
                      </div>
                    </TableCell>
                    <TableCell className="py-4">
                      <div className="flex items-center gap-2">
                        <Phone className="h-4 w-4 text-gray-400" />
                        <span className="text-gray-700 font-semibold">{registration.phone}</span>
                      </div>
                    </TableCell>
                    <TableCell className="py-4">{getMembershipBadge(registration.membershipType)}</TableCell>
                    <TableCell className="py-4">{getStatusBadge(registration.status)}</TableCell>
                    <TableCell className="py-4">
                      <span className="text-gray-700 font-semibold">
                        {registration.joinDate ? format(new Date(registration.joinDate), 'MMM dd, yyyy') : 'N/A'}
                      </span>
                    </TableCell>
                    <TableCell className="py-4">
                      <div className="flex items-center gap-2">
                        <Link
                          href={`/admin/members/${registration.id}`}
                          className="glass-card-subtle p-2 rounded-xl border border-gray-200/50 hover:border-[#87CEEB]/50 hover:bg-[#87CEEB]/10 transition-all inline-flex items-center group/btn"
                          title="View Details"
                        >
                          <Eye className="h-4 w-4 text-gray-600 group-hover/btn:text-[#87CEEB] transition-colors" />
                        </Link>
                        <button
                          onClick={() => router.push(`/admin/members/new?id=${registration.id}&edit=true&return=/front-desk/registrations`)}
                          className="glass-card-subtle p-2 rounded-xl border border-gray-200/50 hover:border-blue-500/50 hover:bg-blue-50/50 transition-all inline-flex items-center group/btn"
                          title="Edit Registration"
                        >
                          <Edit className="h-4 w-4 text-gray-600 group-hover/btn:text-blue-600 transition-colors" />
                        </button>
                        <Link
                          href={`/admin/members/${registration.id}?view=journey`}
                          className="glass-card-subtle p-2 rounded-xl border border-gray-200/50 hover:border-purple-500/50 hover:bg-purple-50/50 transition-all inline-flex items-center group/btn"
                          title="View Journey"
                        >
                          <BarChart3 className="h-4 w-4 text-gray-600 group-hover/btn:text-purple-600 transition-colors" />
                        </Link>
          </div>
                    </TableCell>
                  </TableRow>
                ))
              )}
            </TableBody>
          </Table>
          </ResponsiveTable>
        </div>

        {/* Pagination - Always show if we have registrations */}
        {filteredRegistrations.length > 0 && (
          <div className="relative z-10 flex items-center justify-between mt-6 pt-4 border-t border-white/20">
            <div className="text-sm text-gray-600 font-semibold">
              Showing {(currentPage - 1) * pageSize + 1} to {Math.min(currentPage * pageSize, totalCount || filteredRegistrations.length)} of {totalCount || filteredRegistrations.length} registrations
              {totalPages > 1 && ` (Page ${currentPage} of ${totalPages})`}
            </div>
            {(totalPages > 1 || filteredRegistrations.length >= pageSize || totalCount > pageSize) && (
            <div className="flex items-center gap-2">
              <button
                onClick={() => setCurrentPage(prev => Math.max(1, prev - 1))}
                  disabled={currentPage === 1 || loading}
                  className="glass-card-subtle p-2 rounded-xl border-2 border-white/60 hover:border-[#87CEEB]/60 disabled:opacity-50 disabled:cursor-not-allowed transition-all"
                  title="Previous page"
              >
                  <ChevronLeft className="h-5 w-5 text-gray-600" />
              </button>
                
              <div className="flex items-center gap-1">
                {Array.from({ length: Math.min(5, totalPages) }, (_, i) => {
                    let pageNum;
                  if (totalPages <= 5) {
                      pageNum = i + 1;
                  } else if (currentPage <= 3) {
                      pageNum = i + 1;
                  } else if (currentPage >= totalPages - 2) {
                      pageNum = totalPages - 4 + i;
                  } else {
                      pageNum = currentPage - 2 + i;
                  }
                    
                  return (
                    <button
                      key={pageNum}
                      onClick={() => setCurrentPage(pageNum)}
                        disabled={loading}
                        className={`px-4 py-2 rounded-xl font-bold text-sm transition-all ${
                        currentPage === pageNum
                            ? 'bg-[#87CEEB] text-white border-2 border-[#87CEEB]'
                            : 'glass-card-subtle border-2 border-white/60 hover:border-[#87CEEB]/60 text-gray-700'
                        } disabled:opacity-50 disabled:cursor-not-allowed`}
                    >
                      {pageNum}
                    </button>
                    );
                })}
              </div>

              <button
                  onClick={() => setCurrentPage(prev => Math.min(totalPages || 1, prev + 1))}
                  disabled={(totalPages > 0 && currentPage === totalPages) || loading}
                  className="glass-card-subtle p-2 rounded-xl border-2 border-white/60 hover:border-[#87CEEB]/60 disabled:opacity-50 disabled:cursor-not-allowed transition-all"
                  title="Next page"
              >
                  <ChevronRight className="h-5 w-5 text-gray-600" />
              </button>
            </div>
            )}
          </div>
        )}
      </div>
    </div>
  )
}
