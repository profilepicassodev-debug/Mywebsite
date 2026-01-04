"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi, attendanceApi, backOfficeApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Phone, Calendar, AlertCircle, CheckCircle, Clock, RefreshCw, Zap } from "lucide-react"
import { format, subDays, differenceInDays, addDays, isAfter, isBefore } from "date-fns"

export default function AbsentFollowUpPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [pendingFollowups, setPendingFollowups] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [selectedFollowup, setSelectedFollowup] = useState<string | null>(null)
  const [formData, setFormData] = useState({
    deadline_date: "",
    deadline_reason: "",
    call_date: format(new Date(), 'yyyy-MM-dd'),
    call_time: format(new Date(), 'HH:mm'),
    remarks: "",
    outcome: "contacted" // contacted, not_contacted, interested, not_interested, will_return
  })

  const fetchData = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      // Auto-create follow-ups first
      await backOfficeApi.autoCreateFollowups()
      
      // Get pending follow-ups (includes auto-created ones)
      const response = await backOfficeApi.getPendingFollowups()
      let followupsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Get members for location filtering
      const membersResponse = await membersApi.getAll({ ...locationParams, limit: 5000, page: 1 }).catch(() => ({ data: [] }))
      
      // Handle members response - both paginated and array formats
      let membersData: any[] = []
      if (membersResponse?.data) {
        if (Array.isArray(membersResponse.data)) {
          membersData = membersResponse.data
        } else if (membersResponse.data?.data && Array.isArray(membersResponse.data.data)) {
          membersData = membersResponse.data.data
        }
      } else if (Array.isArray(membersResponse)) {
        membersData = membersResponse
      }
      
      // Filter followups by member location (backend should already filter)
      if (userLocationId) {
        followupsData = followupsData.filter((f: any) => {
          const member = membersData.find((m: any) => (m.id || m._id) === f.member_id)
          return member && (!member.location_id || member.location_id === userLocationId)
        })
      }
      
      // Enrich with member details and calculate days
      const today = new Date()
      const enrichedFollowups = followupsData.map((followup: any) => {
        const member = followup.members || followup.member || {}
        const lastAttendance = member.last_attended ? new Date(member.last_attended) : null
        const daysAbsent = lastAttendance ? differenceInDays(today, lastAttendance) : null
        
        // Check if deadline has passed
        const deadlineDate = followup.deadline_date ? new Date(followup.deadline_date) : null
        const deadlinePassed = deadlineDate ? isBefore(deadlineDate, today) : false
        const deadlineApproaching = deadlineDate ? differenceInDays(deadlineDate, today) <= 1 && !deadlinePassed : false
        
        return {
          ...followup,
          member: member,
          days_absent: daysAbsent,
          last_attendance: lastAttendance,
          deadline_date: followup.deadline_date,
          deadline_reason: followup.deadline_reason,
          deadline_passed: deadlinePassed,
          deadline_approaching: deadlineApproaching,
          auto_created: followup.auto_created || false
        }
      })
      
      setPendingFollowups(enrichedFollowups.sort((a: any, b: any) => {
        // Sort by: deadline passed first, then deadline approaching, then auto-created, then by date
        if (a.deadline_passed && !b.deadline_passed) return -1
        if (!a.deadline_passed && b.deadline_passed) return 1
        if (a.deadline_approaching && !b.deadline_approaching) return -1
        if (!a.deadline_approaching && b.deadline_approaching) return 1
        return new Date(a.created_at || 0).getTime() - new Date(b.created_at || 0).getTime()
      }))
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view follow-ups.')
      } else {
        toast.error(error?.response?.data?.message || "Failed to fetch follow-ups")
      }
      setPendingFollowups([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['back_office', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchData()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const handleUpdateFollowUp = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      if (!selectedFollowup) {
        toast.error("Please select a follow-up to update")
        return
      }
      
      // Update follow-up with deadline information
      const updateData: any = {
        call_date: formData.call_date,
        call_time: formData.call_time,
        remarks: formData.remarks,
        outcome: formData.outcome
      }
      
      // If deadline is set, add it
      if (formData.deadline_date) {
        updateData.deadline_date = formData.deadline_date
        updateData.deadline_reason = formData.deadline_reason || ""
      }
      
      await backOfficeApi.updateFollowup(selectedFollowup, updateData)
      
      toast.success("Follow-up updated successfully")
      setShowForm(false)
      setSelectedFollowup(null)
      setFormData({
        deadline_date: "",
        deadline_reason: "",
        call_date: format(new Date(), 'yyyy-MM-dd'),
        call_time: format(new Date(), 'HH:mm'),
        remarks: "",
        outcome: "contacted"
      })
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to update follow-ups.')
      } else {
        toast.error(error?.response?.data?.message || "Failed to update follow-up")
      }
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
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">Follow-up System</h1>
            {userLocationName && (
              <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
                {userLocationName}
              </span>
            )}
          </div>
          <p className="text-base text-gray-600 font-semibold">
            Automatic follow-ups for absent members (3+ days) and expired memberships. Update with deadlines to track returns.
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
            onClick={async () => {
              try {
                await backOfficeApi.autoCreateFollowups()
                toast.success("Follow-ups refreshed")
                fetchData()
              } catch (error: any) {
                toast.error("Failed to refresh follow-ups")
              }
            }}
            className="btn-glass-primary font-bold flex items-center"
          >
            <Zap size={18} className="mr-2" />
            Auto-Create
          </button>
        </div>
      </div>

      {/* Update Follow-up Form */}
      {showForm && selectedFollowup && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">Update Follow-up</h2>
          <form onSubmit={handleUpdateFollowUp} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Call Date *</label>
                <input
                  type="date"
                  required
                  value={formData.call_date}
                  onChange={(e) => setFormData({...formData, call_date: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Call Time *</label>
                <input
                  type="time"
                  required
                  value={formData.call_time}
                  onChange={(e) => setFormData({...formData, call_time: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Outcome *</label>
                <select
                  required
                  value={formData.outcome}
                  onChange={(e) => setFormData({...formData, outcome: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="contacted">Contacted</option>
                  <option value="not_contacted">Not Contacted</option>
                  <option value="will_return">Will Return</option>
                  <option value="not_interested">Not Interested</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Member Will Return By (Deadline)</label>
                <input
                  type="date"
                  value={formData.deadline_date}
                  onChange={(e) => setFormData({...formData, deadline_date: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  min={format(new Date(), 'yyyy-MM-dd')}
                />
              </div>
            </div>
            {formData.deadline_date && (
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Reason for Deadline *</label>
                <textarea
                  required
                  value={formData.deadline_reason}
                  onChange={(e) => setFormData({...formData, deadline_reason: e.target.value})}
                  rows={2}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="e.g., Coming in 3 days, 5 days due to travel, etc."
                />
              </div>
            )}
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Remarks *</label>
              <textarea
                required
                value={formData.remarks}
                onChange={(e) => setFormData({...formData, remarks: e.target.value})}
                rows={4}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Follow-up call remarks..."
              />
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Update Follow-up
              </button>
              <button
                type="button"
                onClick={() => {
                  setShowForm(false)
                  setSelectedFollowup(null)
                }}
                className="btn-glass-secondary font-bold"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Pending Follow-ups List */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : pendingFollowups.length === 0 ? (
            <div className="text-center py-12">
              <CheckCircle className="mx-auto h-12 w-12 text-gray-400" />
              <h3 className="mt-2 text-sm font-black text-gray-900">No pending follow-ups</h3>
              <p className="mt-1 text-sm font-semibold text-gray-600">
                All follow-ups are up to date
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {pendingFollowups.map((followup: any) => {
                const member = followup.member || followup.members || {}
                const isUrgent = followup.deadline_passed || (followup.days_absent && followup.days_absent >= 7)
                const followupType = followup.followup_type === "expiry" ? "Expired Membership" : "Absent Member"

                return (
                  <div key={followup.id || followup._id} className={`glass-card-premium p-4 hover:bg-white/30 transition-all ${
                    isUrgent ? 'border-2 border-red-500/50' : followup.deadline_approaching ? 'border-2 border-yellow-500/50' : ''
                  }`}>
                    <div className="flex items-start justify-between">
                      <div className="flex-1">
                        <div className="flex items-center gap-3 mb-2">
                          <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #EF444430 0%, #EF444420 100%)', border: '1px solid #EF444430' }}>
                            {followup.auto_created ? <Zap size={24} className="text-[#EF4444]" /> : <AlertCircle size={24} className="text-[#EF4444]" />}
                          </div>
                          <div>
                            <div className="flex items-center gap-2">
                              <h3 className="font-black text-lg text-gray-900">
                                {member.first_name || member.firstName} {member.last_name || member.lastName}
                              </h3>
                              {followup.auto_created && (
                                <span className="px-2 py-0.5 bg-blue-500/20 text-blue-400 text-xs font-bold rounded border border-blue-500/30">
                                  AUTO
                                </span>
                              )}
                            </div>
                            <p className="text-sm text-gray-600 font-semibold">
                              {followupType} • {followup.notes || 'Follow-up required'}
                            </p>
                          </div>
                        </div>
                        <div className="flex items-center gap-4 mt-3 text-sm flex-wrap">
                          {followup.days_absent && (
                            <span className={`flex items-center gap-1 font-bold ${
                              isUrgent ? 'text-red-400' : 'text-yellow-400'
                            }`}>
                              <Calendar size={14} />
                              {followup.days_absent} days absent
                            </span>
                          )}
                          {followup.deadline_date && (
                            <span className={`flex items-center gap-1 font-bold ${
                              followup.deadline_passed ? 'text-red-400' : followup.deadline_approaching ? 'text-yellow-400' : 'text-green-400'
                            }`}>
                              <Clock size={14} />
                              Deadline: {format(new Date(followup.deadline_date), 'MMM dd, yyyy')}
                              {followup.deadline_passed && ' (PASSED)'}
                              {followup.deadline_approaching && ' (APPROACHING)'}
                            </span>
                          )}
                          {followup.deadline_reason && (
                            <span className="text-gray-600 font-semibold">
                              Reason: {followup.deadline_reason}
                            </span>
                          )}
                          {member.phone && (
                            <span className="flex items-center gap-1 text-gray-600 font-semibold">
                              <Phone size={14} />
                              {member.phone}
                            </span>
                          )}
                        </div>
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
                        <button
                          onClick={() => {
                            setSelectedFollowup(followup.id || followup._id)
                            setFormData({
                              deadline_date: followup.deadline_date || "",
                              deadline_reason: followup.deadline_reason || "",
                              call_date: format(new Date(), 'yyyy-MM-dd'),
                              call_time: format(new Date(), 'HH:mm'),
                              remarks: followup.remarks || "",
                              outcome: followup.outcome || "contacted"
                            })
                            setShowForm(true)
                          }}
                          className="btn-glass-secondary text-xs font-bold px-4 py-2"
                        >
                          Update
                        </button>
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

