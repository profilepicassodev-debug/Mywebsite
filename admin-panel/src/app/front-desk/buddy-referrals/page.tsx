"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query"
import { frontDeskApi, membersApi } from "@/lib/services/api.service"
import { UserPlus, Phone, Clock, Gift, Calendar, Plus, AlertCircle, Loader2, CheckCircle, Edit, Trash2, X, Save } from "lucide-react"
import { format, differenceInMinutes } from "date-fns"

export default function BuddyReferralsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const queryClient = useQueryClient()
  const [showForm, setShowForm] = useState(false)
  const [editingReferral, setEditingReferral] = useState<any>(null)
  const [deletingReferral, setDeletingReferral] = useState<string | null>(null)
  const [formData, setFormData] = useState({
    member_id: "",
    referral_name: "",
    referral_phone: "",
    referral_email: "",
    preferred_call_time: "",
    notes: ""
  })

      const userLocationId = session?.user?.location_id || null

  // Fetch buddy referrals from API
  const { data: referralsData, isLoading: referralsLoading, error: referralsError } = useQuery({
    queryKey: ['buddy-referrals', userLocationId],
    queryFn: async () => {
      try {
        const response = await frontDeskApi.getBuddyReferrals({ location_id: userLocationId || undefined })
        console.log('🔍 [BUDDY-REFERRALS] Raw API Response:', response)
        console.log('🔍 [BUDDY-REFERRALS] response.data:', response?.data)
        console.log('🔍 [BUDDY-REFERRALS] response.data type:', typeof response?.data)
        console.log('🔍 [BUDDY-REFERRALS] Is array?', Array.isArray(response?.data))
        console.log('🔍 [BUDDY-REFERRALS] Full response keys:', Object.keys(response || {}))
        
        // Handle different response formats
        let referrals: any[] = []
        if (Array.isArray(response?.data)) {
          referrals = response.data
          console.log('✅ [BUDDY-REFERRALS] Found array in response.data:', referrals.length)
      } else if (Array.isArray(response)) {
          referrals = response
          console.log('✅ [BUDDY-REFERRALS] Response is direct array:', referrals.length)
        } else if (response?.data?.data && Array.isArray(response.data.data)) {
          referrals = response.data.data
          console.log('✅ [BUDDY-REFERRALS] Found array in response.data.data:', referrals.length)
        } else {
          console.warn('⚠️ [BUDDY-REFERRALS] Unexpected response structure. Full response:', JSON.stringify(response, null, 2))
        }
        
        console.log('✅ [BUDDY-REFERRALS] Final referrals count:', referrals.length)
        if (referrals.length > 0) {
          console.log('✅ [BUDDY-REFERRALS] Sample referral:', referrals[0])
        } else {
          console.warn('⚠️ [BUDDY-REFERRALS] No referrals returned. Check if table exists in database.')
        }
        return referrals
      } catch (error: any) {
        console.error('❌ [BUDDY-REFERRALS] Error fetching referrals:', error)
        console.error('❌ [BUDDY-REFERRALS] Error response:', error?.response?.data)
        toast.error(error?.response?.data?.message || error?.message || 'Failed to fetch referrals')
        return []
      }
    },
    enabled: status === "authenticated" && !!session,
  })

  // Fetch members for dropdown
  const { data: membersData, isLoading: membersLoading } = useQuery({
    queryKey: ['members', 'buddy-referrals', userLocationId],
    queryFn: async () => {
      if (!session) throw new Error('No session');
      const params: any = { page: 1, limit: 10000 };
      if (userLocationId) params.location_id = userLocationId;
      
      let allMembers: any[] = [];
      let currentPage = 1;
      let hasMorePages = true;
      
      while (hasMorePages) {
        const pageParams = { ...params, page: currentPage };
        const response = await membersApi.getAll(pageParams);
        
        let pageMembers: any[] = [];
        if (response?.data?.data && response.data.pagination) {
          pageMembers = response.data.data;
          hasMorePages = currentPage < response.data.pagination.total_pages;
          currentPage++;
        } else if (Array.isArray(response?.data)) {
          pageMembers = response.data;
          hasMorePages = false;
        } else {
          hasMorePages = false;
        }
        
        allMembers = [...allMembers, ...pageMembers];
        if (pageMembers.length === 0 || currentPage > 100) hasMorePages = false;
      }
      
      if (userLocationId && allMembers.length > 0) {
        allMembers = allMembers.filter((m: any) => {
          const memberLocationId = m.location_id || m.locationId
          return !memberLocationId || memberLocationId === userLocationId
        })
      }
      
      if (allMembers.length > 0) {
        allMembers.sort((a: any, b: any) => {
          const nameA = `${a.first_name || a.firstName || ''} ${a.last_name || a.lastName || ''}`.trim().toLowerCase()
          const nameB = `${b.first_name || b.firstName || ''} ${b.last_name || b.lastName || ''}`.trim().toLowerCase()
          return nameA.localeCompare(nameB)
        })
      }
      
      return allMembers
    },
    enabled: status === "authenticated" && !!session,
    staleTime: 10 * 1000,
  })

  // Enrich referrals with member names
  const referrals = referralsData?.map((ref: any) => {
    const member = membersData?.find((m: any) => (m.id || m._id) === ref.member_id)
    return {
      ...ref,
      member_name: member ? `${member.first_name || member.firstName || ''} ${member.last_name || member.lastName || ''}`.trim() : 'Unknown Member'
    }
  }) || []

  // Debug: Log referrals data changes
  useEffect(() => {
    console.log('📊 [BUDDY-REFERRALS] referralsData changed:', referralsData?.length || 0, 'referrals')
    console.log('📊 [BUDDY-REFERRALS] referralsData:', referralsData)
    console.log('📊 [BUDDY-REFERRALS] Final referrals count:', referrals.length)
  }, [referralsData, referrals.length])

  // Auth check
  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['front_desk', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
    }
  }, [status, session, router])

  // Create referral mutation
  const createReferralMutation = useMutation({
    mutationFn: async (data: any) => {
      return await frontDeskApi.createBuddyReferral(data)
    },
    onSuccess: (response) => {
      console.log('✅ [BUDDY-REFERRALS] Create success, response:', response)
      // Invalidate and refetch immediately - match the exact query key
      queryClient.invalidateQueries({ queryKey: ['buddy-referrals', userLocationId] })
      queryClient.refetchQueries({ queryKey: ['buddy-referrals', userLocationId] })
      toast.success("Referral created successfully")
      setShowForm(false)
      setEditingReferral(null)
      setFormData({
        member_id: "",
        referral_name: "",
        referral_phone: "",
        referral_email: "",
        preferred_call_time: "",
        notes: ""
      })
    },
    onError: (error: any) => {
      toast.error(error?.response?.data?.message || "Failed to create referral")
    }
  })

  // Update referral mutation
  const updateReferralMutation = useMutation({
    mutationFn: async ({ id, data }: { id: string; data: any }) => {
      return await frontDeskApi.updateBuddyReferral(id, data)
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['buddy-referrals', userLocationId] })
      queryClient.refetchQueries({ queryKey: ['buddy-referrals', userLocationId] })
      toast.success("Referral updated successfully")
      setEditingReferral(null)
      setShowForm(false)
    },
    onError: (error: any) => {
      toast.error(error?.response?.data?.message || "Failed to update referral")
    }
  })

  // Delete referral mutation
  const deleteReferralMutation = useMutation({
    mutationFn: async (id: string) => {
      return await frontDeskApi.deleteBuddyReferral(id)
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['buddy-referrals', userLocationId] })
      queryClient.refetchQueries({ queryKey: ['buddy-referrals', userLocationId] })
      toast.success("Referral deleted successfully")
      setDeletingReferral(null)
    },
    onError: (error: any) => {
      toast.error(error?.response?.data?.message || "Failed to delete referral")
    }
  })

  // Call referral mutation
  const callReferralMutation = useMutation({
    mutationFn: async ({ id, notes }: { id: string; notes?: string }) => {
      return await frontDeskApi.callBuddyReferral(id, notes)
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['buddy-referrals', userLocationId] })
      queryClient.refetchQueries({ queryKey: ['buddy-referrals', userLocationId] })
      toast.success("Call recorded successfully")
    },
    onError: (error: any) => {
      toast.error(error?.response?.data?.message || "Failed to record call")
    }
  })

  // Convert referral mutation
  const convertReferralMutation = useMutation({
    mutationFn: async (id: string) => {
      return await frontDeskApi.convertBuddyReferral(id)
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['buddy-referrals', userLocationId] })
      queryClient.refetchQueries({ queryKey: ['buddy-referrals', userLocationId] })
      toast.success("Referral marked as converted")
    },
    onError: (error: any) => {
      toast.error(error?.response?.data?.message || "Failed to convert referral")
    }
  })

  const handleAddReferral = async (e: React.FormEvent) => {
    e.preventDefault()
    if (!formData.member_id || !formData.referral_name || !formData.referral_phone) {
      toast.error("Please fill in required fields (Member, Name, and Phone)")
        return
    }
    console.log('🔍 [BUDDY-REFERRALS] Submitting form data:', formData)
    createReferralMutation.mutate(formData)
  }

  const handleEditReferral = (referral: any) => {
    setEditingReferral(referral)
    setFormData({
      member_id: referral.member_id || "",
      referral_name: referral.referral_name || "",
      referral_phone: referral.referral_phone || "",
      referral_email: referral.referral_email || "",
      preferred_call_time: referral.preferred_call_time || "",
      notes: referral.notes || ""
    })
    setShowForm(true)
  }

  const handleUpdateReferral = async (e: React.FormEvent) => {
    e.preventDefault()
    if (!editingReferral?.id) return
    updateReferralMutation.mutate({ id: editingReferral.id, data: formData })
  }

  const handleDeleteReferral = async (id: string) => {
    if (window.confirm("Are you sure you want to delete this referral?")) {
      deleteReferralMutation.mutate(id)
    }
  }

  const handleCallReferral = async (referral: any) => {
    callReferralMutation.mutate({ id: referral.id })
  }

  const handleConvertReferral = async (referral: any) => {
    convertReferralMutation.mutate(referral.id)
  }

  const getMinutesUntilCall = (admissionDate: string) => {
    if (!admissionDate) return null
    const admission = new Date(admissionDate)
    const now = new Date()
    const minutesSince = differenceInMinutes(now, admission)
    const remaining = 30 - minutesSince
    return remaining > 0 ? remaining : 0
  }

  const getStatusBadge = (referral: any) => {
    const minutesRemaining = referral.member_admission_date ? getMinutesUntilCall(referral.member_admission_date) : null
    const isUrgent = minutesRemaining !== null && minutesRemaining > 0 && minutesRemaining <= 30
    const isOverdue = minutesRemaining !== null && minutesRemaining === 0 && !referral.called

    if (referral.status === 'converted') {
      return <span className="px-3 py-1 rounded-full text-xs font-bold bg-green-100 text-green-800 border border-green-300">Converted</span>
    }
    if (referral.status === 'transferred') {
      return <span className="px-3 py-1 rounded-full text-xs font-bold bg-blue-100 text-blue-800 border border-blue-300">Transferred</span>
    }
    if (referral.called) {
      return <span className="px-3 py-1 rounded-full text-xs font-bold bg-emerald-100 text-emerald-800 border border-emerald-300">Called</span>
    }
    if (isOverdue) {
      return <span className="px-3 py-1 rounded-full text-xs font-bold bg-red-100 text-red-800 border border-red-300 animate-pulse">Overdue</span>
    }
    if (isUrgent) {
      return <span className="px-3 py-1 rounded-full text-xs font-bold bg-yellow-100 text-yellow-800 border border-yellow-300"><AlertCircle size={12} className="inline mr-1" />{minutesRemaining}m left</span>
    }
    return <span className="px-3 py-1 rounded-full text-xs font-bold bg-gray-100 text-gray-800 border border-gray-300">Pending</span>
  }

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up min-h-screen bg-gradient-to-br from-gray-50 via-blue-50/30 to-purple-50/20">
      {/* Header */}
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mb-2">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 flex-1 min-w-0">
            <div className="p-2 sm:p-3 rounded-lg sm:rounded-2xl bg-gradient-to-br from-purple-500 to-pink-500 shadow-lg flex-shrink-0 w-fit">
              <UserPlus size={20} className="sm:w-7 sm:h-7 text-white" />
            </div>
            <div className="flex-1 min-w-0">
              <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Buddy Referrals</h1>
              <p className="text-xs sm:text-sm text-gray-600 font-semibold mt-1">Manage member referrals with 30-minute call requirement</p>
            </div>
            {(session?.user as any)?.location_name && (
              <span className="inline-block px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-blue-100/80 border-2 border-blue-300/50 text-xs sm:text-sm font-bold text-blue-700 w-fit">
                {(session?.user as any)?.location_name}
              </span>
            )}
          </div>
          <button
            onClick={() => {
              setEditingReferral(null)
              setFormData({
                member_id: "",
                referral_name: "",
                referral_phone: "",
                referral_email: "",
                preferred_call_time: "",
                notes: ""
              })
              setShowForm(!showForm)
            }}
            className="btn-glass-primary font-bold flex items-center justify-center gap-2 text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 shadow-lg hover:shadow-xl transition-all w-full sm:w-auto"
          >
            <Plus size={16} className="sm:w-5 sm:h-5" />
            {editingReferral ? "Edit Referral" : "New Referral"}
          </button>
        </div>
      </div>

      {/* Add/Edit Referral Form */}
      {showForm && (
        <div className="rounded-2xl border-2 border-gray-200 bg-white/90 backdrop-blur-sm p-6 mb-6 shadow-xl">
          <div className="flex items-center justify-between mb-6">
            <h2 className="text-xl font-black text-gray-900">{editingReferral ? "Edit Buddy Referral" : "Add New Buddy Referral"}</h2>
            <button
              onClick={() => {
                setShowForm(false)
                setEditingReferral(null)
              }}
              className="p-2 hover:bg-gray-100 rounded-lg transition-colors"
            >
              <X size={20} className="text-gray-500" />
            </button>
          </div>
          <form onSubmit={editingReferral ? handleUpdateReferral : handleAddReferral} className="space-y-4">
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div>
                <label htmlFor="member_id" className="block text-sm font-bold text-gray-900 mb-2">Member *</label>
                <select
                  id="member_id"
                  name="member_id"
                  required
                  value={formData.member_id}
                  onChange={(e) => setFormData({...formData, member_id: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  disabled={membersLoading}
                >
                  <option value="">{membersLoading ? "Loading members..." : "Select member"}</option>
                  {membersData && Array.isArray(membersData) && membersData.length > 0 && membersData.map((member: any) => {
                    const memberId = member.id || member._id
                    if (!memberId) return null
                    const firstName = member.first_name || member.firstName || ''
                    const lastName = member.last_name || member.lastName || ''
                    const memberName = `${firstName} ${lastName}`.trim() || 'Unknown Member'
                    const memberPhone = member.phone || member.contact_number || member.mobile || ''
                    const memberEmail = member.email || ''
                    const displayText = memberPhone 
                      ? `${memberName} - ${memberPhone}${memberEmail ? ` (${memberEmail})` : ''}`
                      : memberEmail
                      ? `${memberName} - ${memberEmail}`
                      : memberName
                    return (
                      <option key={memberId} value={memberId}>
                        {displayText}
                    </option>
                    )
                  })}
                </select>
              </div>
              <div>
                <label htmlFor="referral_name" className="block text-sm font-bold text-gray-900 mb-2">Referral Name *</label>
                <input
                  id="referral_name"
                  name="referral_name"
                  type="text"
                  required
                  value={formData.referral_name}
                  onChange={(e) => setFormData({...formData, referral_name: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter referral name"
                />
              </div>
              <div>
                <label htmlFor="referral_phone" className="block text-sm font-bold text-gray-900 mb-2">Referral Phone *</label>
                <input
                  id="referral_phone"
                  name="referral_phone"
                  type="tel"
                  required
                  value={formData.referral_phone}
                  onChange={(e) => setFormData({...formData, referral_phone: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter phone number"
                />
              </div>
              <div>
                <label htmlFor="referral_email" className="block text-sm font-bold text-gray-900 mb-2">Referral Email</label>
                <input
                  id="referral_email"
                  name="referral_email"
                  type="email"
                  value={formData.referral_email}
                  onChange={(e) => setFormData({...formData, referral_email: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter email address"
                />
              </div>
              <div>
                <label htmlFor="preferred_call_time" className="block text-sm font-bold text-gray-900 mb-2">Preferred Call Time</label>
                <input
                  id="preferred_call_time"
                  name="preferred_call_time"
                  type="time"
                  value={formData.preferred_call_time}
                  onChange={(e) => setFormData({...formData, preferred_call_time: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
            </div>
            <div>
              <label htmlFor="notes" className="block text-sm font-bold text-gray-900 mb-2">Notes</label>
              <textarea
                id="notes"
                name="notes"
                value={formData.notes}
                onChange={(e) => setFormData({...formData, notes: e.target.value})}
                rows={3}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Referral notes..."
              />
            </div>
            <div className="flex gap-4 pt-4">
              <button 
                type="submit" 
                className="btn-glass-primary font-bold flex items-center gap-2"
                disabled={createReferralMutation.isPending || updateReferralMutation.isPending}
              >
                {(createReferralMutation.isPending || updateReferralMutation.isPending) ? (
                  <>
                    <Loader2 className="h-4 w-4 animate-spin" />
                    {editingReferral ? "Updating..." : "Adding..."}
                  </>
                ) : (
                  <>
                    <Save size={16} />
                    {editingReferral ? "Update Referral" : "Add Referral"}
                  </>
                )}
              </button>
              <button
                type="button"
                onClick={() => {
                  setShowForm(false)
                  setEditingReferral(null)
                }}
                className="btn-glass-premium font-bold"
                disabled={createReferralMutation.isPending || updateReferralMutation.isPending}
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Referrals List */}
      <div className="glass-card-premium rounded-2xl border-2 border-white/60 p-6 shadow-xl">
        <h2 className="text-xl font-black text-gray-900 mb-6 flex items-center gap-2">
          <Gift size={24} className="text-purple-500" />
          Recent Buddy Referrals
        </h2>
        {referralsLoading ? (
          <div className="flex justify-center items-center h-64">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-purple-500"></div>
            <p className="ml-4 text-gray-600 font-semibold">Loading referrals...</p>
          </div>
        ) : referrals.length === 0 ? (
          <div className="text-center py-12">
            <UserPlus className="mx-auto h-12 w-12 text-gray-400" />
            <h3 className="mt-2 text-lg font-black text-gray-900">No referrals</h3>
            <p className="mt-1 text-sm text-gray-600 font-semibold">
              No buddy referrals found. Click "New Referral" to add one.
            </p>
          </div>
        ) : (
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
            {referrals.map((referral: any) => {
              const minutesRemaining = referral.member_admission_date 
                ? getMinutesUntilCall(referral.member_admission_date)
                : null
              const isUrgent = minutesRemaining !== null && minutesRemaining > 0 && minutesRemaining <= 30
              const isOverdue = minutesRemaining !== null && minutesRemaining === 0 && !referral.called

              return (
                <div key={referral.id} className={`rounded-xl border-2 p-5 transition-all hover:shadow-lg ${
                  isOverdue ? 'border-red-300 bg-red-50/50' : 
                  isUrgent ? 'border-yellow-300 bg-yellow-50/50' : 
                  'border-gray-200 bg-white/80 hover:border-purple-300'
                }`}>
                  <div className="flex items-start justify-between mb-3">
                    <div className="flex items-center gap-3 flex-1">
                      <div className={`p-2 rounded-lg ${
                        isOverdue ? 'bg-red-100' : 
                        isUrgent ? 'bg-yellow-100' : 
                        'bg-purple-100'
                      }`}>
                        <UserPlus size={20} className={isOverdue ? 'text-red-600' : isUrgent ? 'text-yellow-600' : 'text-purple-600'} />
                        </div>
                      <div className="flex-1 min-w-0">
                        <h3 className="font-black text-lg text-gray-900 truncate">
                            {referral.referral_name}
                          </h3>
                        <p className="text-sm text-gray-600 font-semibold truncate">
                            Referred by: {referral.member_name}
                          </p>
                        </div>
                      </div>
                    {getStatusBadge(referral)}
                  </div>
                  
                  <div className="space-y-2 mb-4">
                    <div className="flex items-center gap-2 text-sm text-gray-700">
                      <Phone size={14} className="text-gray-500" />
                      <span className="font-medium">{referral.referral_phone}</span>
                    </div>
                        {referral.referral_email && (
                      <div className="flex items-center gap-2 text-sm text-gray-700">
                        <span className="font-medium">{referral.referral_email}</span>
                      </div>
                        )}
                        {referral.preferred_call_time && (
                      <div className="flex items-center gap-2 text-sm text-gray-700">
                        <Clock size={14} className="text-gray-500" />
                        <span className="font-medium">Preferred: {referral.preferred_call_time}</span>
                      </div>
                    )}
                    {referral.created_at && (
                      <div className="flex items-center gap-2 text-sm text-gray-500">
                        <Calendar size={14} />
                        <span>Created: {format(new Date(referral.created_at), 'MMM dd, yyyy HH:mm')}</span>
                      </div>
                        )}
                      </div>
                  
                      {referral.notes && (
                    <div className="mb-4 p-3 bg-gray-50 rounded-lg">
                      <p className="text-sm text-gray-700 font-medium">{referral.notes}</p>
                    </div>
                  )}
                  
                  <div className="flex gap-2 flex-wrap">
                    {!referral.called && referral.status !== 'converted' && (
                        <button
                        onClick={() => handleCallReferral(referral)}
                        className="btn-glass-primary text-xs font-bold px-4 py-2 flex items-center gap-1"
                        disabled={callReferralMutation.isPending}
                      >
                        {callReferralMutation.isPending ? (
                          <Loader2 size={14} className="animate-spin" />
                        ) : (
                          <Phone size={14} />
                        )}
                          Call
                        </button>
                      )}
                    {referral.called && referral.status !== 'converted' && (
                        <button
                        onClick={() => handleConvertReferral(referral)}
                        className="btn-glass-success text-xs font-bold px-4 py-2 flex items-center gap-1"
                        disabled={convertReferralMutation.isPending}
                      >
                        {convertReferralMutation.isPending ? (
                          <Loader2 size={14} className="animate-spin" />
                        ) : (
                          <CheckCircle size={14} />
                        )}
                        Convert
                        </button>
                      )}
                    <button
                      onClick={() => handleEditReferral(referral)}
                      className="btn-glass-premium text-xs font-bold px-4 py-2 flex items-center gap-1"
                    >
                      <Edit size={14} />
                      Edit
                    </button>
                    <button
                      onClick={() => handleDeleteReferral(referral.id)}
                      className="btn-glass-danger text-xs font-bold px-4 py-2 flex items-center gap-1"
                      disabled={deleteReferralMutation.isPending}
                    >
                      {deleteReferralMutation.isPending ? (
                        <Loader2 size={14} className="animate-spin" />
                      ) : (
                        <Trash2 size={14} />
                      )}
                      Delete
                    </button>
                  </div>
                </div>
              )
            })}
          </div>
        )}
      </div>
    </div>
  )
}
