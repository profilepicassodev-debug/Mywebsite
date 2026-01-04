"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi, backOfficeApi } from "@/lib/services/api.service"
import { Calendar, AlertTriangle, Clock, User, Phone, RefreshCw, Zap, ChevronLeft, ChevronRight } from "lucide-react"
import { format, addDays, subMonths, addMonths, startOfMonth, endOfMonth, differenceInDays, isBefore } from "date-fns"

export default function MembershipExpiryPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [activeTab, setActiveTab] = useState<'expired' | 'expiring-soon' | 'this-month' | 'next-month' | 'next-3-months' | 'next-6-months'>('expired')
  const [expiringMembers, setExpiringMembers] = useState<any[]>([])
  const [followups, setFollowups] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [currentPage, setCurrentPage] = useState(1)
  const [totalPages, setTotalPages] = useState(1)
  const [totalCount, setTotalCount] = useState(0)
  const pageSize = 50

  const fetchData = async () => {
    try {
      setLoading(true)
      const today = new Date()
      let startDate = ''
      let endDate = ''

      switch (activeTab) {
        case 'expired':
          // Show all expired memberships
          startDate = format(subMonths(today, 12), 'yyyy-MM-dd')
          endDate = format(today, 'yyyy-MM-dd')
          break
        case 'expiring-soon':
          // Show memberships expiring in next 7 days
          startDate = format(today, 'yyyy-MM-dd')
          endDate = format(addDays(today, 7), 'yyyy-MM-dd')
          break
        case 'this-month':
          startDate = format(startOfMonth(today), 'yyyy-MM-dd')
          endDate = format(endOfMonth(today), 'yyyy-MM-dd')
          break
        case 'next-month':
          startDate = format(startOfMonth(addMonths(today, 1)), 'yyyy-MM-dd')
          endDate = format(endOfMonth(addMonths(today, 1)), 'yyyy-MM-dd')
          break
        case 'next-3-months':
          startDate = format(today, 'yyyy-MM-dd')
          endDate = format(addMonths(today, 3), 'yyyy-MM-dd')
          break
        case 'next-6-months':
          startDate = format(today, 'yyyy-MM-dd')
          endDate = format(addMonths(today, 6), 'yyyy-MM-dd')
          break
      }

      // Get user's location_id for filtering (front desk users are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams: any = userLocationId ? { location_id: userLocationId } : {}
      locationParams.page = currentPage
      locationParams.limit = pageSize
      
      // Fetch members with pagination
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
      
      // Filter based on active tab
      let filteredMembers = membersData.filter((m: any) => {
        const expiryDate = m.membership_expiry_date || m.expiry_date || m.end_date
        if (!expiryDate) return false
        const expiry = new Date(expiryDate)
        
        if (activeTab === 'expired') {
          // Show expired memberships (status expired or date passed)
          return expiry < today || m.membership_status === 'expired'
        } else {
          // Show expiring memberships within date range
          return expiry >= new Date(startDate) && expiry <= new Date(endDate)
        }
      })

      // Fetch follow-ups for expired members
      if (activeTab === 'expired') {
        try {
          const followupsResponse = await backOfficeApi.getPendingFollowups()
          const followupsData = Array.isArray(followupsResponse?.data) ? followupsResponse.data : (Array.isArray(followupsResponse) ? followupsResponse : [])
          setFollowups(followupsData.filter((f: any) => f.followup_type === 'expiry'))
        } catch (error) {
          console.error("Error fetching follow-ups:", error)
          setFollowups([])
        }
      }

      // Enrich members with follow-up status
      filteredMembers = filteredMembers.map((member: any) => {
        const expiryDate = member.membership_expiry_date || member.expiry_date || member.end_date
        const relatedFollowup = followups.find((f: any) => 
          (f.member_id === member.id || f.member_id === member._id) || 
          (f.members?.id === member.id || f.members?.id === member._id)
        )
        return {
          ...member,
          expiry_date: expiryDate,
          has_followup: !!relatedFollowup,
          followup: relatedFollowup
        }
      })

      setExpiringMembers(filteredMembers)
      
      // Set pagination info
      if (paginationInfo) {
        setTotalPages(paginationInfo.total_pages || 1)
        setTotalCount(paginationInfo.total || filteredMembers.length)
      } else {
        // Fallback: fetch actual count from API when no pagination info
        // Note: This is the total count before filtering by expiry date
        let totalCount = filteredMembers.length;
        try {
          const countParams: any = {};
          if (userLocationId) {
            countParams.location_id = userLocationId;
          }
          const countResponse = await membersApi.getCount(countParams);
          const actualCount = countResponse?.count;
          if (actualCount !== undefined && actualCount !== null) {
            // Use actual count as base, but filteredMembers.length is already filtered by expiry
            // So we use the larger of the two to ensure pagination works correctly
            totalCount = Math.max(actualCount, filteredMembers.length);
          }
        } catch (countError) {
          console.warn('Failed to fetch count, using filtered count:', countError);
          totalCount = filteredMembers.length;
        }
        const totalPages = Math.ceil(totalCount / pageSize) || 1;
        setTotalPages(totalPages);
        setTotalCount(totalCount);
      }
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch expiring members")
      setExpiringMembers([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    // Membership expiry is accessible to both front desk and back office
    const allowedRoles = ['front_desk', 'back_office', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchData()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router, activeTab, currentPage])

  // Reset to page 1 when tab changes
  useEffect(() => {
    if (currentPage !== 1) {
      setCurrentPage(1)
    }
  }, [activeTab])

  const getDaysUntilExpiry = (expiryDate: string) => {
    const expiry = new Date(expiryDate)
    const today = new Date()
    const diffTime = expiry.getTime() - today.getTime()
    const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24))
    return diffDays
  }

  const handleCreateFollowup = async (memberId: string) => {
    try {
      const userLocationId = session?.user?.location_id
      const followupData: any = {
        member_id: memberId,
        followup_type: 'expiry',
        notes: 'Membership expired. Follow up to encourage renewal.',
        status: 'pending'
      }
      if (userLocationId) {
        followupData.location_id = userLocationId
      }
      await backOfficeApi.createFollowup(followupData)
      toast.success("Follow-up created successfully")
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create follow-up")
    }
  }

  const handleCall = (phone: string) => {
    window.open(`tel:${phone}`)
  }

  return (
    <div className="glass-container-premium p-8">
      <div className="flex justify-between items-center mb-8">
        <div>
          <div className="flex items-center gap-3 mb-2">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">Membership Expiry Management</h1>
            {(session?.user as any)?.location_name && (
              <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
                {(session?.user as any)?.location_name}
              </span>
            )}
          </div>
          <p className="text-base text-gray-600 font-semibold">
            Track expired and expiring memberships. Create follow-ups for renewal pursuit.
          </p>
        </div>
        <div className="flex gap-3">
          <button
            onClick={fetchData}
            className="btn-glass-secondary font-bold flex items-center"
          >
            <RefreshCw size={18} className="mr-2" />
            Refresh
          </button>
          <button
            onClick={() => router.push('/back-office/absent-followup')}
            className="btn-glass-primary font-bold flex items-center"
          >
            <Phone size={18} className="mr-2" />
            View Follow-ups
          </button>
        </div>
      </div>

      {/* Tabs */}
      <div className="glass-card-premium overflow-hidden mb-6">
        <div className="border-b-2 border-white/50">
          <nav className="flex -mb-px">
            {[
              { id: 'expired', label: 'Expired Memberships' },
              { id: 'expiring-soon', label: 'Expiring Soon (7 days)' },
              { id: 'this-month', label: 'This Month' },
              { id: 'next-month', label: 'Next Month' },
              { id: 'next-3-months', label: 'Next 3 Months' },
              { id: 'next-6-months', label: 'Next 6 Months' },
            ].map((tab) => (
              <button
                key={tab.id}
                onClick={() => setActiveTab(tab.id as any)}
                className={`py-4 px-6 text-center border-b-2 font-bold text-sm transition-colors ${
                  activeTab === tab.id
                    ? 'glass-tab-button-active'
                    : 'glass-tab-button'
                }`}
              >
                {tab.label}
                {activeTab === tab.id && expiringMembers.length > 0 && (
                  <span className="ml-2 glass-badge">{expiringMembers.length}</span>
                )}
              </button>
            ))}
          </nav>
        </div>

        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : expiringMembers.length === 0 ? (
            <div className="text-center py-12">
              <AlertTriangle className="mx-auto h-12 w-12 text-gray-400" />
              <h3 className="mt-2 text-lg font-black text-gray-900">No expiring members</h3>
              <p className="mt-1 text-sm font-semibold text-gray-600">
                No members found for the selected period
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {expiringMembers.map((member: any) => {
                const expiryDate = member.expiry_date || member.membership_expiry_date || member.expiry_date || member.end_date
                const daysUntil = getDaysUntilExpiry(expiryDate)
                const isExpired = daysUntil < 0 || member.membership_status === 'expired'
                const isUrgent = daysUntil >= 0 && daysUntil <= 7
                const hasFollowup = member.has_followup || member.followup
                const followup = member.followup

                return (
                  <div key={member.id || member._id} className={`glass-card-premium p-4 hover:bg-white/30 transition-all ${
                    isExpired && !hasFollowup ? 'border-2 border-red-500/50' : hasFollowup ? 'border-2 border-blue-500/50' : ''
                  }`}>
                    <div className="flex items-start justify-between">
                      <div className="flex-1">
                        <div className="flex items-center gap-3 mb-2">
                          <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #EF444430 0%, #EF444420 100%)', border: '1px solid #EF444430' }}>
                            <User size={24} className="text-[#EF4444]" />
                          </div>
                          <div>
                            <div className="flex items-center gap-2">
                              <h3 className="font-black text-lg text-gray-900">
                                {member.first_name || member.firstName} {member.last_name || member.lastName}
                              </h3>
                              {hasFollowup && (
                                <span className="px-2 py-0.5 bg-blue-500/20 text-blue-600 text-xs font-bold rounded border border-blue-500/30">
                                  FOLLOW-UP ACTIVE
                                </span>
                              )}
                              {followup?.auto_created && (
                                <span className="px-2 py-0.5 bg-green-500/20 text-green-600 text-xs font-bold rounded border border-green-500/30">
                                  AUTO
                                </span>
                              )}
                            </div>
                            <p className="text-sm text-gray-600 font-semibold">
                              {member.membership_type || member.membershipType} • ID: {member.member_id || member.memberId || member.id}
                            </p>
                          </div>
                        </div>
                        <div className="flex items-center gap-4 mt-3 text-sm flex-wrap">
                          <span className="flex items-center gap-1 text-gray-600 font-semibold">
                            <Calendar size={14} />
                            {isExpired ? 'Expired' : 'Expires'}: {format(new Date(expiryDate), 'MMM dd, yyyy')}
                          </span>
                          <span className={`flex items-center gap-1 font-bold ${
                            isExpired ? 'text-red-600' : isUrgent ? 'text-yellow-600' : 'text-gray-600'
                          }`}>
                            <Clock size={14} />
                            {isExpired ? `Expired ${Math.abs(daysUntil)} days ago` : `${daysUntil} days remaining`}
                          </span>
                          {member.phone && (
                            <span className="flex items-center gap-1 text-gray-600 font-semibold">
                              <Phone size={14} />
                              {member.phone}
                            </span>
                          )}
                          {followup?.deadline_date && (
                            <span className={`flex items-center gap-1 font-bold ${
                              isBefore(new Date(followup.deadline_date), new Date()) ? 'text-red-600' : 'text-yellow-600'
                            }`}>
                              <Clock size={14} />
                              Deadline: {format(new Date(followup.deadline_date), 'MMM dd, yyyy')}
                            </span>
                          )}
                        </div>
                        {followup?.deadline_reason && (
                          <p className="mt-2 text-sm text-gray-600 font-semibold">
                            Reason: {followup.deadline_reason}
                          </p>
                        )}
                      </div>
                      <div className="ml-4 flex-shrink-0 flex gap-2">
                        {member.phone && (
                          <button
                            onClick={() => handleCall(member.phone)}
                            className="btn-glass-primary text-xs font-bold px-4 py-2"
                          >
                            <Phone size={14} className="mr-1" />
                            Call
                          </button>
                        )}
                        {isExpired && !hasFollowup && (
                          <button
                            onClick={() => handleCreateFollowup(member.id || member._id)}
                            className="btn-glass-primary text-xs font-bold px-4 py-2"
                          >
                            Create Follow-up
                          </button>
                        )}
                        {hasFollowup && (
                          <button
                            onClick={() => router.push('/back-office/absent-followup')}
                            className="btn-glass-secondary text-xs font-bold px-4 py-2"
                          >
                            View Follow-up
                          </button>
                        )}
                      </div>
                    </div>
                  </div>
                )
              })}
            </div>
          )}

          {/* Pagination */}
          {!loading && expiringMembers.length > 0 && totalPages > 1 && (
            <div className="mt-6 flex items-center justify-between border-t border-white/20 pt-6">
              <div className="text-sm text-gray-600 font-semibold">
                Showing {(currentPage - 1) * pageSize + 1} to {Math.min(currentPage * pageSize, totalCount)} of {totalCount} members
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
    </div>
  )
}

