"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi } from "@/lib/services/api.service"
import { UserPlus, Phone, Clock, Gift, Calendar, Plus, AlertCircle } from "lucide-react"
import { format, addMinutes, differenceInMinutes } from "date-fns"

export default function BuddyReferralsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [referrals, setReferrals] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    member_id: "",
    referral_name: "",
    referral_phone: "",
    referral_email: "",
    preferred_call_time: "",
    notes: ""
  })

  const fetchReferrals = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (front desk users are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      // Fetch referrals from members who have buddy referrals
      const response = await membersApi.getAll(locationParams)
      let membersData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        membersData = membersData.filter((m: any) => m.location_id === userLocationId)
      }
      
      setMembers(membersData)
      
      // Extract referrals from members
      const allReferrals: any[] = []
      membersData.forEach((member: any) => {
        if (member.buddy_referrals && Array.isArray(member.buddy_referrals)) {
          member.buddy_referrals.forEach((ref: any) => {
            allReferrals.push({
              ...ref,
              member_id: member.id || member._id,
              member_name: `${member.first_name || member.firstName} ${member.last_name || member.lastName}`
            })
          })
        }
      })
      setReferrals(allReferrals)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch referrals")
      setReferrals([])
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
    fetchReferrals()
  }, [session, status, router])

  // Check for referrals that need to be called within 30 minutes
  useEffect(() => {
    const checkReferralCalls = () => {
      referrals.forEach((referral: any) => {
        if (referral.status === 'pending' && referral.member_admission_date) {
          const admissionDate = new Date(referral.member_admission_date)
          const now = new Date()
          const minutesSinceAdmission = differenceInMinutes(now, admissionDate)
          
          // If 30 minutes passed and not called, transfer to another counsellor
          if (minutesSinceAdmission >= 30 && !referral.called) {
            toast.warning(`Referral ${referral.referral_name} needs to be transferred - 30 minutes passed`)
          }
        }
      })
    }
    
    const interval = setInterval(checkReferralCalls, 60000) // Check every minute
    return () => clearInterval(interval)
  }, [referrals])

  const handleAddReferral = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Add referral to member's buddy_referrals array
      const member = members.find(m => (m.id || m._id) === formData.member_id)
      if (!member) {
        toast.error("Member not found")
        return
      }

      const newReferral = {
        referral_name: formData.referral_name,
        referral_phone: formData.referral_phone,
        referral_email: formData.referral_email,
        preferred_call_time: formData.preferred_call_time,
        notes: formData.notes,
        status: 'pending',
        created_at: new Date().toISOString(),
        called: false,
        called_at: null,
        assigned_counsellor: session?.user?.email || ''
      }

      const updatedReferrals = [...(member.buddy_referrals || []), newReferral]
      await membersApi.update(member.id || member._id, {
        buddy_referrals: updatedReferrals
      })

      toast.success("Referral added successfully")
      setShowForm(false)
      setFormData({
        member_id: "",
        referral_name: "",
        referral_phone: "",
        referral_email: "",
        preferred_call_time: "",
        notes: ""
      })
      fetchReferrals()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to add referral")
    }
  }

  const handleCallReferral = async (referral: any, memberId: string) => {
    try {
      const member = members.find(m => (m.id || m._id) === memberId)
      if (!member) return

      const updatedReferrals = member.buddy_referrals.map((ref: any) => 
        ref.referral_phone === referral.referral_phone
          ? { ...ref, called: true, called_at: new Date().toISOString(), status: 'called' }
          : ref
      )

      await membersApi.update(memberId, {
        buddy_referrals: updatedReferrals
      })

      toast.success("Referral call recorded")
      fetchReferrals()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to record call")
    }
  }

  const handleTransferReferral = async (referral: any, memberId: string) => {
    try {
      const member = members.find(m => (m.id || m._id) === memberId)
      if (!member) return

      const updatedReferrals = member.buddy_referrals.map((ref: any) => 
        ref.referral_phone === referral.referral_phone
          ? { ...ref, assigned_counsellor: '', status: 'transferred', transferred_at: new Date().toISOString() }
          : ref
      )

      await membersApi.update(memberId, {
        buddy_referrals: updatedReferrals
      })

      toast.success("Referral transferred to another counsellor")
      fetchReferrals()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to transfer referral")
    }
  }

  const getMinutesUntilCall = (admissionDate: string) => {
    if (!admissionDate) return null
    const admission = new Date(admissionDate)
    const now = new Date()
    const minutesSince = differenceInMinutes(now, admission)
    const remaining = 30 - minutesSince
    return remaining > 0 ? remaining : 0
  }

  return (
    <div className="glass-container-premium p-8">
      <div className="flex justify-between items-center mb-8">
        <div>
          <div className="flex items-center gap-3 mb-2">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">Buddy Referrals</h1>
            {(session?.user as any)?.location_name && (
              <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
                {(session?.user as any)?.location_name}
              </span>
            )}
          </div>
          <p className="text-base text-gray-600 font-semibold">
            Manage buddy referrals with 30-minute call requirement
          </p>
        </div>
        <button
          onClick={() => setShowForm(!showForm)}
          className="btn-glass-primary font-bold flex items-center"
        >
          <Plus size={18} className="mr-2" />
          Add Referral
        </button>
      </div>

      {/* Add Referral Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-bold text-white mb-4">Add Buddy Referral</h2>
          <form onSubmit={handleAddReferral} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-white mb-2">Member *</label>
                <select
                  required
                  value={formData.member_id}
                  onChange={(e) => setFormData({...formData, member_id: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="">Select member</option>
                  {members.map((member: any) => (
                    <option key={member.id || member._id} value={member.id || member._id}>
                      {member.first_name || member.firstName} {member.last_name || member.lastName}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Referral Name *</label>
                <input
                  type="text"
                  required
                  value={formData.referral_name}
                  onChange={(e) => setFormData({...formData, referral_name: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Referral Phone *</label>
                <input
                  type="tel"
                  required
                  value={formData.referral_phone}
                  onChange={(e) => setFormData({...formData, referral_phone: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Referral Email</label>
                <input
                  type="email"
                  value={formData.referral_email}
                  onChange={(e) => setFormData({...formData, referral_email: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Preferred Call Time</label>
                <input
                  type="time"
                  value={formData.preferred_call_time}
                  onChange={(e) => setFormData({...formData, preferred_call_time: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
            </div>
            <div>
              <label className="block text-sm font-bold text-white mb-2">Notes</label>
              <textarea
                value={formData.notes}
                onChange={(e) => setFormData({...formData, notes: e.target.value})}
                rows={3}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Referral notes..."
              />
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Add Referral
              </button>
              <button
                type="button"
                onClick={() => setShowForm(false)}
                className="btn-glass-secondary font-bold"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Referrals List */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : referrals.length === 0 ? (
            <div className="text-center py-12">
              <UserPlus className="mx-auto h-12 w-12 text-white/40" />
              <h3 className="mt-2 text-sm font-bold text-white">No referrals</h3>
              <p className="mt-1 text-sm font-semibold text-white/70">
                No buddy referrals found
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {referrals.map((referral: any, index: number) => {
                const minutesRemaining = referral.member_admission_date 
                  ? getMinutesUntilCall(referral.member_admission_date)
                  : null
                const isUrgent = minutesRemaining !== null && minutesRemaining > 0 && minutesRemaining <= 30
                const isOverdue = minutesRemaining !== null && minutesRemaining === 0 && !referral.called

                return (
                  <div key={index} className={`glass-card-premium p-4 hover:bg-white/30 transition-all ${
                    isOverdue ? 'border-2 border-red-500/50' : isUrgent ? 'border-2 border-yellow-500/50' : ''
                  }`}>
                    <div className="flex items-start justify-between">
                      <div className="flex-1">
                        <div className="flex items-center gap-3 mb-2">
                          <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                            <UserPlus size={24} className="text-[#8B5CF6]" />
                          </div>
                          <div>
                            <h3 className="font-bold text-lg text-white">
                              {referral.referral_name}
                            </h3>
                            <p className="text-sm text-white/70 font-semibold">
                              Referred by: {referral.member_name}
                            </p>
                          </div>
                        </div>
                        <div className="flex items-center gap-4 mt-3 text-sm flex-wrap">
                          <span className="flex items-center gap-1 text-white/70 font-semibold">
                            <Phone size={14} />
                            {referral.referral_phone}
                          </span>
                          {referral.preferred_call_time && (
                            <span className="flex items-center gap-1 text-white/70 font-semibold">
                              <Clock size={14} />
                              Preferred: {referral.preferred_call_time}
                            </span>
                          )}
                          {isUrgent && (
                            <span className="flex items-center gap-1 text-yellow-400 font-bold">
                              <AlertCircle size={14} />
                              {minutesRemaining} minutes remaining
                            </span>
                          )}
                          {isOverdue && (
                            <span className="glass-badge bg-red-500/20 text-red-400 border-red-500/30">
                              Overdue - Transfer Required
                            </span>
                          )}
                          {referral.called && (
                            <span className="glass-badge bg-green-500/20 text-green-400 border-green-500/30">
                              Called
                            </span>
                          )}
                          {referral.status === 'transferred' && (
                            <span className="glass-badge bg-blue-500/20 text-blue-400 border-blue-500/30">
                              Transferred
                            </span>
                          )}
                        </div>
                        {referral.notes && (
                          <p className="mt-2 text-sm text-white/70 font-semibold">{referral.notes}</p>
                        )}
                      </div>
                      <div className="ml-4 flex-shrink-0 flex gap-2">
                        {!referral.called && (
                          <button
                            onClick={() => handleCallReferral(referral, referral.member_id)}
                            className="btn-glass-success text-xs font-bold px-4 py-2"
                          >
                            <Phone size={14} className="mr-1" />
                            Call
                          </button>
                        )}
                        {isOverdue && (
                          <button
                            onClick={() => handleTransferReferral(referral, referral.member_id)}
                            className="btn-glass-secondary text-xs font-bold px-4 py-2"
                          >
                            Transfer
                          </button>
                        )}
                      </div>
                    </div>
                  </div>
                )
              })}
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

