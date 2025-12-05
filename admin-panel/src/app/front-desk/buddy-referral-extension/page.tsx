"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { frontDeskApi, membersApi } from "@/lib/services/api.service"
import { Gift, Calendar, Plus, CheckCircle, Clock } from "lucide-react"
import { format, addMonths } from "date-fns"

export default function BuddyReferralExtensionPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [referrals, setReferrals] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    referral_id: "",
    extension_date: format(addMonths(new Date(), 1), 'yyyy-MM-dd'),
    notes: ""
  })

  const fetchData = async () => {
    try {
      setLoading(true)
      const [referralsResponse, membersResponse] = await Promise.all([
        frontDeskApi.getBuddyReferrals(),
        membersApi.getAll()
      ])
      const referralsData = Array.isArray(referralsResponse?.data) ? referralsResponse.data : (Array.isArray(referralsResponse) ? referralsResponse : [])
      const membersData = Array.isArray(membersResponse?.data) ? membersResponse.data : (Array.isArray(membersResponse) ? membersResponse : [])
      
      // Filter referrals that are eligible for extension (completed referrals)
      const eligibleReferrals = referralsData.filter((ref: any) => 
        ref.status === 'completed' && !ref.extension_granted
      )
      
      setReferrals(eligibleReferrals)
      setMembers(membersData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
      setReferrals([])
      setMembers([])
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
    fetchData()
  }, [session, status, router])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      const referral = referrals.find(r => (r.id || r._id) === formData.referral_id)
      if (!referral) {
        toast.error("Referral not found")
        return
      }

      // Get the referred member
      const referredMember = members.find(m => (m.id || m._id) === (referral.referred_member_id || referral.member_id))
      if (!referredMember) {
        toast.error("Referred member not found")
        return
      }

      // Calculate new expiry date (add 1 month)
      const currentExpiry = new Date(referredMember.membership_expiry || referredMember.expiry_date)
      const newExpiry = addMonths(currentExpiry, 1)

      // Update member's membership expiry
      await membersApi.update(referredMember.id || referredMember._id, {
        membership_expiry: newExpiry.toISOString(),
        extension_reason: 'buddy_referral',
        extension_granted_at: new Date().toISOString()
      })

      // Mark referral as extension granted
      await frontDeskApi.grantReferralExtension(formData.referral_id, {
        extension_date: formData.extension_date,
        new_expiry_date: newExpiry.toISOString(),
        notes: formData.notes,
        granted_by: session?.user?.email
      })

      toast.success("1 month extension granted successfully")
      setShowForm(false)
      setFormData({
        referral_id: "",
        extension_date: format(addMonths(new Date(), 1), 'yyyy-MM-dd'),
        notes: ""
      })
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to grant extension")
    }
  }

  const getMemberName = (memberId: string) => {
    const member = members.find(m => (m.id || m._id) === memberId)
    return member ? `${member.first_name || member.firstName} ${member.last_name || member.lastName}` : 'Unknown'
  }

  return (
    <div className="glass-container-premium p-8">
      <div className="flex justify-between items-center mb-8">
        <div>
          <h1 className="text-3xl font-bold text-white">Buddy Referral Extension</h1>
          <p className="text-base text-white/70 mt-2">
            Grant 1 month membership extension for successful buddy referrals
          </p>
        </div>
        <button
          onClick={() => setShowForm(!showForm)}
          className="btn-glass-primary font-bold flex items-center"
        >
          <Plus size={18} className="mr-2" />
          Grant Extension
        </button>
      </div>

      {/* Grant Extension Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-bold text-white mb-4">Grant 1 Month Extension</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-white mb-2">Referral *</label>
                <select
                  required
                  value={formData.referral_id}
                  onChange={(e) => setFormData({...formData, referral_id: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="">Select referral</option>
                  {referrals.map((referral: any) => {
                    const referredMember = members.find(m => (m.id || m._id) === (referral.referred_member_id || referral.member_id))
                    return (
                      <option key={referral.id || referral._id} value={referral.id || referral._id}>
                        {getMemberName(referral.referrer_member_id || referral.referrer_id)} → {getMemberName(referral.referred_member_id || referral.member_id)}
                      </option>
                    )
                  })}
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Extension Date *</label>
                <input
                  type="date"
                  required
                  value={formData.extension_date}
                  onChange={(e) => setFormData({...formData, extension_date: e.target.value})}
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
                placeholder="Extension notes..."
              />
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Grant Extension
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

      {/* Eligible Referrals */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : referrals.length === 0 ? (
            <div className="text-center py-12">
              <Gift className="mx-auto h-12 w-12 text-white/40" />
              <h3 className="mt-2 text-sm font-bold text-white">No eligible referrals</h3>
              <p className="mt-1 text-sm font-semibold text-white/70">
                No completed referrals eligible for extension
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {referrals.map((referral: any) => {
                const referredMember = members.find(m => (m.id || m._id) === (referral.referred_member_id || referral.member_id))
                const currentExpiry = referredMember ? new Date(referredMember.membership_expiry || referredMember.expiry_date) : null
                const newExpiry = currentExpiry ? addMonths(currentExpiry, 1) : null

                return (
                  <div key={referral.id || referral._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                    <div className="flex items-start justify-between">
                      <div className="flex-1">
                        <div className="flex items-center gap-3 mb-2">
                          <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                            <Gift size={24} className="text-[#10B981]" />
                          </div>
                          <div>
                            <h3 className="font-bold text-lg text-white">
                              {getMemberName(referral.referrer_member_id || referral.referrer_id)} → {getMemberName(referral.referred_member_id || referral.member_id)}
                            </h3>
                            <p className="text-sm text-white/70 font-semibold">
                              Referral Date: {format(new Date(referral.referral_date || referral.created_at), 'MMM dd, yyyy')}
                            </p>
                          </div>
                        </div>
                        {currentExpiry && (
                          <div className="mt-3 flex items-center gap-4 text-sm">
                            <span className="text-white/70 font-semibold">
                              Current Expiry: {format(currentExpiry, 'MMM dd, yyyy')}
                            </span>
                            {newExpiry && (
                              <span className="text-green-400 font-bold">
                                New Expiry: {format(newExpiry, 'MMM dd, yyyy')} (+1 month)
                              </span>
                            )}
                          </div>
                        )}
                        {referral.extension_granted && (
                          <div className="mt-2 flex items-center gap-2 text-green-400 text-sm font-semibold">
                            <CheckCircle size={16} />
                            Extension already granted
                          </div>
                        )}
                      </div>
                      {!referral.extension_granted && (
                        <button
                          onClick={() => {
                            setFormData({...formData, referral_id: referral.id || referral._id})
                            setShowForm(true)
                          }}
                          className="btn-glass-primary text-xs font-bold px-4 py-2"
                        >
                          Grant Extension
                        </button>
                      )}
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

