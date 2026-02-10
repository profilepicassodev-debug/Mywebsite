"use client"

import { useEffect, useState, useMemo } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query"
import { membersApi, backOfficeApi } from "@/lib/services/api.service"
import { Calendar, AlertTriangle, Clock, User, Phone, RefreshCw, Edit, Save, X, Plus, Loader2 } from "lucide-react"
import { format, addDays, subMonths, addMonths, startOfMonth, endOfMonth, differenceInDays, isBefore, addMonths as addMonthsDate } from "date-fns"
import { StatusBadge } from "@/components/ui/status-badge"
import { ResponsiveTable } from "@/components/responsive/ResponsiveTable"

export default function MembershipExpiryPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const queryClient = useQueryClient()
  const [activeTab, setActiveTab] = useState<'expired' | 'expiring-soon' | 'this-month' | 'next-month' | 'next-3-months' | 'next-6-months'>('expired')
  const [currentPage, setCurrentPage] = useState(1)
  const [editingMember, setEditingMember] = useState<any>(null)
  const [renewingMember, setRenewingMember] = useState<any>(null)
  const [renewalForm, setRenewalForm] = useState({
    duration: '1', // months
    new_expiry_date: '',
    notes: ''
  })
  const [editForm, setEditForm] = useState({
    expiry_date: '',
    notes: ''
  })
  const pageSize = 50

  const userLocationId = session?.user?.location_id || null

  // Calculate date range based on active tab
  const dateRange = useMemo(() => {
    const today = new Date()
    let startDate = ''
    let endDate = ''

    switch (activeTab) {
      case 'expired':
        startDate = format(subMonths(today, 12), 'yyyy-MM-dd')
        endDate = format(today, 'yyyy-MM-dd')
        break
      case 'expiring-soon':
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

    return { startDate, endDate }
  }, [activeTab])

  // Fetch ALL members with React Query (no pagination for expiry tracking)
  const { data: membersResponse, isLoading: membersLoading, error: membersError } = useQuery({
    queryKey: ['members', 'expiry', userLocationId],
    queryFn: async () => {
      // Fetch all members for the location (up to 10000 limit)
      const params: any = { page: 1, limit: 10000 }
      if (userLocationId) params.location_id = userLocationId
      return await membersApi.getAll(params)
    },
    enabled: status === "authenticated" && !!session,
    staleTime: 30 * 1000,
  })

  // Fetch follow-ups
  const { data: followupsData } = useQuery({
    queryKey: ['followups', 'expiry', userLocationId],
    queryFn: async () => {
      try {
        const response = await backOfficeApi.getPendingFollowups()
        return Array.isArray(response?.data) ? response.data : []
      } catch {
        return []
      }
    },
    enabled: status === "authenticated" && !!session && activeTab === 'expired',
    staleTime: 30 * 1000,
  })

  // Process and filter members
  const expiringMembers = useMemo(() => {
    if (!membersResponse?.data?.data && !Array.isArray(membersResponse?.data)) return []

    const membersData = Array.isArray(membersResponse?.data?.data) 
      ? membersResponse.data.data 
      : Array.isArray(membersResponse?.data) 
        ? membersResponse.data 
        : []

    const today = new Date()
    const { startDate, endDate } = dateRange

    let filtered = membersData.filter((m: any) => {
      const expiryDate = m.membership_expiry || m.membership_expiry_date || m.end_date
      if (!expiryDate) return false
      const expiry = new Date(expiryDate)
      
      if (activeTab === 'expired') {
        return expiry < today || m.membership_status === 'expired'
      } else {
        return expiry >= new Date(startDate) && expiry <= new Date(endDate)
      }
    })

    // Enrich with follow-up status
    const followups = followupsData || []
    filtered = filtered.map((member: any) => {
      const relatedFollowup = followups.find((f: any) => 
        (f.member_id === member.id || f.member_id === member._id) ||
        (f.members?.id === member.id || f.members?.id === member._id)
      )
      return {
        ...member,
        expiry_date: member.membership_expiry || member.membership_expiry_date || member.end_date,
        has_followup: !!relatedFollowup,
        followup: relatedFollowup
      }
    })

    return filtered
  }, [membersResponse, dateRange, activeTab, followupsData])

  // Renewal mutation
  const renewalMutation = useMutation({
    mutationFn: async ({ memberId, data }: { memberId: string; data: any }) => {
      return await membersApi.update(memberId, data)
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['members', 'expiry'] })
      toast.success("Membership renewed successfully")
      setRenewingMember(null)
      setRenewalForm({ duration: '1', new_expiry_date: '', notes: '' })
    },
    onError: (error: any) => {
      toast.error(error?.response?.data?.message || "Failed to renew membership")
    }
  })

  // Edit expiry mutation
  const editExpiryMutation = useMutation({
    mutationFn: async ({ memberId, data }: { memberId: string; data: any }) => {
      return await membersApi.update(memberId, data)
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['members', 'expiry'] })
      toast.success("Expiry date updated successfully")
      setEditingMember(null)
      setEditForm({ expiry_date: '', notes: '' })
    },
    onError: (error: any) => {
      toast.error(error?.response?.data?.message || "Failed to update expiry date")
    }
  })

  // Auth check
  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['front_desk', 'back_office', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
    }
  }, [status, session, router])

  // Reset page when tab changes
  useEffect(() => {
    setCurrentPage(1)
  }, [activeTab])

  const getDaysUntilExpiry = (expiryDate: string) => {
    const expiry = new Date(expiryDate)
    const today = new Date()
    const diffTime = expiry.getTime() - today.getTime()
    return Math.ceil(diffTime / (1000 * 60 * 60 * 24))
  }

  const handleRenew = (member: any) => {
    setRenewingMember(member)
    const currentExpiry = member.expiry_date || member.membership_expiry || member.end_date
    if (currentExpiry) {
      const newExpiry = addMonthsDate(new Date(currentExpiry), 1)
      setRenewalForm({
        duration: '1',
        new_expiry_date: format(newExpiry, 'yyyy-MM-dd'),
        notes: ''
      })
    }
  }

  const handleSubmitRenewal = async (e: React.FormEvent) => {
    e.preventDefault()
    if (!renewingMember || !renewalForm.new_expiry_date) {
      toast.error("Please select a new expiry date")
      return
    }

    const memberId = renewingMember.id || renewingMember._id
    const updateData: any = {
      membership_expiry: renewalForm.new_expiry_date,
      end_date: renewalForm.new_expiry_date,
      membership_status: 'active'
    }

    if (renewalForm.notes) {
      updateData.notes = (renewingMember.notes || '') + `\n[Renewal: ${format(new Date(), 'MMM dd, yyyy')}] ${renewalForm.notes}`
    }

    renewalMutation.mutate({ memberId, data: updateData })
  }

  const handleEdit = (member: any) => {
    setEditingMember(member)
    const expiryDate = member.expiry_date || member.membership_expiry || member.end_date
    setEditForm({
      expiry_date: expiryDate ? format(new Date(expiryDate), 'yyyy-MM-dd') : '',
      notes: ''
    })
  }

  const handleSubmitEdit = async (e: React.FormEvent) => {
    e.preventDefault()
    if (!editingMember || !editForm.expiry_date) {
      toast.error("Please select an expiry date")
      return
    }

    const memberId = editingMember.id || editingMember._id
    const updateData: any = {
      membership_expiry: editForm.expiry_date,
      end_date: editForm.expiry_date
    }

    if (editForm.notes) {
      updateData.notes = (editingMember.notes || '') + `\n[Expiry Updated: ${format(new Date(), 'MMM dd, yyyy')}] ${editForm.notes}`
    }

    editExpiryMutation.mutate({ memberId, data: updateData })
  }

  const handleCreateFollowup = async (memberId: string) => {
    try {
      const followupData: any = {
        member_id: memberId,
        followup_type: 'expiry',
        notes: 'Membership expired. Follow up to encourage renewal.',
        status: 'pending'
      }
      if (userLocationId) followupData.location_id = userLocationId
      await backOfficeApi.createFollowup(followupData)
      toast.success("Follow-up created successfully")
      queryClient.invalidateQueries({ queryKey: ['followups'] })
    } catch (error: any) {
      toast.error(error?.response?.data?.message || "Failed to create follow-up")
    }
  }

  const handleCall = (phone: string) => {
    window.open(`tel:${phone}`)
  }

  const calculateNewExpiry = (currentExpiry: string, months: number) => {
    const expiry = new Date(currentExpiry)
    const newExpiry = addMonthsDate(expiry, months)
    setRenewalForm(prev => ({ ...prev, new_expiry_date: format(newExpiry, 'yyyy-MM-dd') }))
  }

  const paginationInfo = membersResponse?.data?.pagination
  const totalPages = paginationInfo?.total_pages || 1
  const totalCount = paginationInfo?.total || expiringMembers.length

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium min-h-screen bg-gradient-to-br from-gray-50 via-blue-50/30 to-purple-50/20">
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
            <div className="p-2 sm:p-3 rounded-lg sm:rounded-2xl bg-gradient-to-br from-red-500 to-orange-500 shadow-lg flex-shrink-0 w-fit">
              <Calendar size={20} className="sm:w-7 sm:h-7 text-white" />
            </div>
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Membership Expiry Management</h1>
            {(session?.user as any)?.location_name && (
              <span className="inline-block px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-blue-100/80 border-2 border-blue-300/50 text-xs sm:text-sm font-bold text-blue-700 w-fit">
                {(session?.user as any)?.location_name}
              </span>
            )}
          </div>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Track expired and expiring memberships. Renew memberships and manage expiry dates.
          </p>
        </div>
        <div className="flex gap-2 sm:gap-3 w-full sm:w-auto">
          <button
            onClick={() => queryClient.invalidateQueries({ queryKey: ['members', 'expiry'] })}
            className="btn-glass-secondary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
            disabled={membersLoading}
          >
            <RefreshCw size={16} className={`sm:w-4 sm:h-4 mr-2 ${membersLoading ? 'animate-spin' : ''}`} />
            Refresh
          </button>
        </div>
      </div>

      {/* Tabs */}
      <div className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden mb-4 sm:mb-6 shadow-xl">
        <div className="border-b-2 border-white/50">
          <nav className="flex -mb-px overflow-x-auto scrollbar-hide">
            {[
              { id: 'expired', label: 'Expired Memberships', shortLabel: 'Expired' },
              { id: 'expiring-soon', label: 'Expiring Soon (7 days)', shortLabel: 'Expiring' },
              { id: 'this-month', label: 'This Month', shortLabel: 'This Month' },
              { id: 'next-month', label: 'Next Month', shortLabel: 'Next Month' },
              { id: 'next-3-months', label: 'Next 3 Months', shortLabel: '3 Months' },
              { id: 'next-6-months', label: 'Next 6 Months', shortLabel: '6 Months' },
            ].map((tab) => (
              <button
                key={tab.id}
                onClick={() => setActiveTab(tab.id as any)}
                className={`py-3 sm:py-4 px-3 sm:px-6 text-center border-b-2 font-bold text-xs sm:text-sm transition-colors whitespace-nowrap flex-shrink-0 ${
                  activeTab === tab.id
                    ? 'border-[#87CEEB] text-[#87CEEB] bg-[#87CEEB]/10'
                    : 'border-transparent text-gray-600 hover:text-gray-900 hover:border-gray-300'
                }`}
              >
                <span className="hidden sm:inline">{tab.label}</span>
                <span className="sm:hidden">{tab.shortLabel}</span>
                {activeTab === tab.id && expiringMembers.length > 0 && (
                  <span className="ml-1 sm:ml-2 px-1.5 sm:px-2 py-0.5 bg-[#87CEEB] text-white text-xs font-bold rounded-full">
                    {expiringMembers.length}
                  </span>
                )}
              </button>
            ))}
          </nav>
        </div>

        <div className="p-4 sm:p-6">
          {membersLoading ? (
            <div className="flex justify-center items-center h-64">
              <Loader2 className="h-12 w-12 text-[#87CEEB] animate-spin" />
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
            <ResponsiveTable>
              <table className="w-full border-collapse min-w-[800px]">
                <thead>
                  <tr className="border-b-2 border-white/30">
                    <th className="text-left py-3 sm:py-4 px-2 sm:px-4 text-xs sm:text-sm font-black text-gray-900">Member</th>
                    <th className="text-left py-3 sm:py-4 px-2 sm:px-4 text-xs sm:text-sm font-black text-gray-900">Membership</th>
                    <th className="text-left py-3 sm:py-4 px-2 sm:px-4 text-xs sm:text-sm font-black text-gray-900">Expiry Date</th>
                    <th className="text-left py-3 sm:py-4 px-2 sm:px-4 text-xs sm:text-sm font-black text-gray-900">Status</th>
                    <th className="text-left py-3 sm:py-4 px-2 sm:px-4 text-xs sm:text-sm font-black text-gray-900">Phone</th>
                    <th className="text-center py-3 sm:py-4 px-2 sm:px-4 text-xs sm:text-sm font-black text-gray-900">Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {expiringMembers.map((member: any, index: number) => {
                    const expiryDate = member.expiry_date
                    const daysUntil = getDaysUntilExpiry(expiryDate)
                    const isExpired = daysUntil < 0 || member.membership_status === 'expired'
                    const isUrgent = daysUntil >= 0 && daysUntil <= 7
                    const hasFollowup = member.has_followup

                    return (
                      <tr 
                        key={member.id || member._id} 
                        className={`border-b border-white/20 hover:bg-white/30 transition-colors ${
                          isExpired && !hasFollowup ? 'bg-red-50/30' : 
                          hasFollowup ? 'bg-blue-50/30' : 
                          isUrgent ? 'bg-yellow-50/30' : ''
                        }`}
                      >
                        <td className="py-3 sm:py-4 px-2 sm:px-4">
                          <div className="flex items-center gap-3">
                            <div className={`p-2 rounded-lg ${
                              isExpired ? 'bg-red-100' : isUrgent ? 'bg-yellow-100' : 'bg-blue-100'
                            }`}>
                              <User size={18} className={isExpired ? 'text-red-600' : isUrgent ? 'text-yellow-600' : 'text-blue-600'} />
                            </div>
                            <div>
                              <div className="flex items-center gap-2">
                                <span className="font-black text-gray-900">
                                  {member.first_name || member.firstName} {member.last_name || member.lastName}
                                </span>
                                {hasFollowup && (
                                  <StatusBadge value="follow_up" map={{ follow_up: "blue" }} />
                                )}
                              </div>
                              <p className="text-xs text-gray-600 font-semibold mt-0.5">
                                ID: {member.member_id || member.membership_id || member.id}
                              </p>
                            </div>
                          </div>
                        </td>
                        <td className="py-4 px-4">
                          <span className="text-sm font-semibold text-gray-700">
                            {member.membership_type || member.membership_plan || 'N/A'}
                          </span>
                        </td>
                        <td className="py-4 px-4">
                          <div className="flex items-center gap-2">
                            <Calendar size={14} className="text-gray-500" />
                            <span className="text-sm font-semibold text-gray-700">
                              {format(new Date(expiryDate), 'MMM dd, yyyy')}
                            </span>
                          </div>
                        </td>
                        <td className="py-4 px-4">
                          <div className="flex flex-col gap-1">
                            <div className="flex items-center gap-2">
                              <Clock size={12} className="text-gray-600" />
                              <StatusBadge
                                value={isExpired ? "expired" : isUrgent ? "expiring_soon" : (member.membership_status || "active")}
                                map={{
                                  expired: "red",
                                  expiring_soon: "yellow",
                                  active: "blue",
                                }}
                              />
                              {hasFollowup ? <StatusBadge value="follow_up" map={{ follow_up: "blue" }} /> : null}
                            </div>
                            <p className="text-xs text-gray-600 font-semibold">
                              {isExpired ? `Expired ${Math.abs(daysUntil)}d ago` : `${daysUntil} days left`}
                            </p>
                          </div>
                        </td>
                        <td className="py-4 px-4">
                          {member.phone ? (
                            <a 
                              href={`tel:${member.phone}`}
                              className="text-sm font-semibold text-gray-700 hover:text-[#87CEEB] transition-colors flex items-center gap-1"
                            >
                              <Phone size={14} />
                              {member.phone}
                            </a>
                          ) : (
                            <span className="text-sm text-gray-400">N/A</span>
                          )}
                        </td>
                        <td className="py-4 px-4">
                          <div className="flex items-center justify-center gap-2">
                            {member.phone && (
                              <button
                                onClick={() => handleCall(member.phone)}
                                className="btn-glass-primary text-xs font-bold px-3 py-1.5 flex items-center gap-1"
                                title="Call"
                              >
                                <Phone size={12} />
                              </button>
                            )}
                            <button
                              onClick={() => handleRenew(member)}
                              className="btn-glass-success text-xs font-bold px-3 py-1.5 flex items-center gap-1"
                              title="Renew"
                            >
                              <Plus size={12} />
                            </button>
                            <button
                              onClick={() => handleEdit(member)}
                              className="btn-glass-premium text-xs font-bold px-3 py-1.5 flex items-center gap-1"
                              title="Edit"
                            >
                              <Edit size={12} />
                            </button>
                            {isExpired && !hasFollowup && (
                              <button
                                onClick={() => handleCreateFollowup(member.id || member._id)}
                                className="btn-glass-secondary text-xs font-bold px-3 py-1.5"
                                title="Create Follow-up"
                              >
                                Follow-up
                              </button>
                            )}
                          </div>
                        </td>
                      </tr>
                    )
                  })}
                </tbody>
              </table>
            </ResponsiveTable>
          )}

          {/* Summary */}
          {!membersLoading && expiringMembers.length > 0 && (
            <div className="mt-6 pt-6 border-t border-white/20">
              <div className="flex items-center justify-between text-sm">
                <span className="text-gray-600 font-semibold">
                  Total: <span className="font-black text-gray-900">{expiringMembers.length}</span> {activeTab === 'expired' ? 'expired' : 'expiring'} members
                </span>
                <span className="text-gray-600 font-semibold">
                  Location: <span className="font-black text-gray-900">{(session?.user as any)?.location_name || 'All Locations'}</span>
                </span>
              </div>
            </div>
          )}
        </div>
      </div>

      {/* Renewal Modal */}
      {renewingMember && (
        <div className="fixed inset-0 bg-black/50 backdrop-blur-sm z-50 flex items-center justify-center p-4">
          <div className="glass-card-premium rounded-2xl border-2 border-white/60 p-6 max-w-md w-full shadow-2xl">
            <div className="flex items-center justify-between mb-6">
              <h2 className="text-xl font-black text-gray-900">Renew Membership</h2>
              <button
                onClick={() => {
                  setRenewingMember(null)
                  setRenewalForm({ duration: '1', new_expiry_date: '', notes: '' })
                }}
                className="p-2 hover:bg-gray-100 rounded-lg transition-colors"
              >
                <X size={20} className="text-gray-500" />
              </button>
            </div>
            <form onSubmit={handleSubmitRenewal} className="space-y-4">
              <div>
                <div className="block text-sm font-bold text-gray-900 mb-2">Member</div>
                <p className="text-gray-700 font-semibold">
                  {renewingMember.first_name || renewingMember.firstName} {renewingMember.last_name || renewingMember.lastName}
                </p>
              </div>
              <div>
                <div className="block text-sm font-bold text-gray-900 mb-2">Current Expiry</div>
                <p className="text-gray-700 font-semibold">
                  {format(new Date(renewingMember.expiry_date), 'MMM dd, yyyy')}
                </p>
              </div>
              <div>
                <label htmlFor="duration" className="block text-sm font-bold text-gray-900 mb-2">Renewal Duration (Months)</label>
                <select
                  id="duration"
                  name="duration"
                  value={renewalForm.duration}
                  onChange={(e) => {
                    const months = e.target.value
                    setRenewalForm(prev => ({ ...prev, duration: months }))
                    calculateNewExpiry(renewingMember.expiry_date, parseInt(months))
                  }}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="1">1 Month</option>
                  <option value="3">3 Months</option>
                  <option value="6">6 Months</option>
                  <option value="12">12 Months</option>
                </select>
              </div>
              <div>
                <label htmlFor="new_expiry_date" className="block text-sm font-bold text-gray-900 mb-2">New Expiry Date *</label>
                <input
                  id="new_expiry_date"
                  name="new_expiry_date"
                  type="date"
                  required
                  value={renewalForm.new_expiry_date}
                  onChange={(e) => setRenewalForm(prev => ({ ...prev, new_expiry_date: e.target.value }))}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label htmlFor="renewal_notes" className="block text-sm font-bold text-gray-900 mb-2">Notes</label>
                <textarea
                  id="renewal_notes"
                  name="renewal_notes"
                  value={renewalForm.notes}
                  onChange={(e) => setRenewalForm(prev => ({ ...prev, notes: e.target.value }))}
                  rows={3}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Renewal notes..."
                />
              </div>
              <div className="flex gap-4 pt-4">
                <button
                  type="submit"
                  className="btn-glass-primary font-bold flex items-center gap-2 flex-1"
                  disabled={renewalMutation.isPending}
                >
                  {renewalMutation.isPending ? (
                    <>
                      <Loader2 className="h-4 w-4 animate-spin" />
                      Renewing...
                    </>
                  ) : (
                    <>
                      <Save size={16} />
                      Renew Membership
                    </>
                  )}
                </button>
                <button
                  type="button"
                  onClick={() => {
                    setRenewingMember(null)
                    setRenewalForm({ duration: '1', new_expiry_date: '', notes: '' })
                  }}
                  className="btn-glass-premium font-bold"
                  disabled={renewalMutation.isPending}
                >
                  Cancel
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* Edit Expiry Modal */}
      {editingMember && (
        <div className="fixed inset-0 bg-black/50 backdrop-blur-sm z-50 flex items-center justify-center p-4">
          <div className="glass-card-premium rounded-2xl border-2 border-white/60 p-6 max-w-md w-full shadow-2xl">
            <div className="flex items-center justify-between mb-6">
              <h2 className="text-xl font-black text-gray-900">Edit Expiry Date</h2>
              <button
                onClick={() => {
                  setEditingMember(null)
                  setEditForm({ expiry_date: '', notes: '' })
                }}
                className="p-2 hover:bg-gray-100 rounded-lg transition-colors"
              >
                <X size={20} className="text-gray-500" />
              </button>
            </div>
            <form onSubmit={handleSubmitEdit} className="space-y-4">
              <div>
                <div className="block text-sm font-bold text-gray-900 mb-2">Member</div>
                <p className="text-gray-700 font-semibold">
                  {editingMember.first_name || editingMember.firstName} {editingMember.last_name || editingMember.lastName}
                </p>
              </div>
              <div>
                <label htmlFor="expiry_date" className="block text-sm font-bold text-gray-900 mb-2">Expiry Date *</label>
                <input
                  id="expiry_date"
                  name="expiry_date"
                  type="date"
                  required
                  value={editForm.expiry_date}
                  onChange={(e) => setEditForm(prev => ({ ...prev, expiry_date: e.target.value }))}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label htmlFor="edit_notes" className="block text-sm font-bold text-gray-900 mb-2">Notes</label>
                <textarea
                  id="edit_notes"
                  name="edit_notes"
                  value={editForm.notes}
                  onChange={(e) => setEditForm(prev => ({ ...prev, notes: e.target.value }))}
                  rows={3}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Update notes..."
                />
              </div>
              <div className="flex gap-4 pt-4">
                <button
                  type="submit"
                  className="btn-glass-primary font-bold flex items-center gap-2 flex-1"
                  disabled={editExpiryMutation.isPending}
                >
                  {editExpiryMutation.isPending ? (
                    <>
                      <Loader2 className="h-4 w-4 animate-spin" />
                      Updating...
                    </>
                  ) : (
                    <>
                      <Save size={16} />
                      Update Expiry
                    </>
                  )}
                </button>
                <button
                  type="button"
                  onClick={() => {
                    setEditingMember(null)
                    setEditForm({ expiry_date: '', notes: '' })
                  }}
                  className="btn-glass-premium font-bold"
                  disabled={editExpiryMutation.isPending}
                >
                  Cancel
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  )
}
