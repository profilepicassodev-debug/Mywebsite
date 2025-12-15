"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi, membersApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Phone, Calendar, Clock, CheckCircle, XCircle, Plus, AlertCircle } from "lucide-react"
import { format, addDays, differenceInDays, addWeeks } from "date-fns"

export default function FollowUpCallsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [followUps, setFollowUps] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [filter, setFilter] = useState<'all' | 'due' | 'overdue' | 'completed'>('due')
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    member_id: "",
    call_type: "weekly", // weekly, 45_days, bc_appointment
    scheduled_date: "",
    preferred_time: "",
    notes: "",
    status: "pending"
  })

  const fetchData = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [followUpsResponse, membersResponse] = await Promise.all([
        nutritionistApi.getFollowUpTracking(locationParams),
        membersApi.getAll(locationParams)
      ])
      let followUpsData = Array.isArray(followUpsResponse?.data) ? followUpsResponse.data : (Array.isArray(followUpsResponse) ? followUpsResponse : [])
      let membersData = Array.isArray(membersResponse?.data) ? membersResponse.data : (Array.isArray(membersResponse) ? membersResponse : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        followUpsData = followUpsData.filter((f: any) => {
          const member = membersData.find((m: any) => (m.id || m._id) === f.member_id)
          return member?.location_id === userLocationId
        })
        membersData = membersData.filter((m: any) => m.location_id === userLocationId)
      }
      
      setFollowUps(followUpsData)
      setMembers(membersData)
    } catch (error: any) {
      console.error("Error:", error)
      // Handle 403 errors gracefully
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view follow-up calls.');
      } else if (error?.response?.status === 404) {
        toast.error('Resource not found. Please check your permissions.');
      } else {
        toast.error(error?.response?.data?.message || "Failed to fetch data")
      }
      setFollowUps([])
      setMembers([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['nutritionist', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchData()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  // Auto-generate follow-up calls based on plan completion
  useEffect(() => {
    if (members.length > 0) {
      members.forEach((member: any) => {
        const planCompletedDate = member.nutrition_plan_completed_date
        if (!planCompletedDate) return

        const completedDate = new Date(planCompletedDate)
        const today = new Date()
        const daysSinceCompletion = differenceInDays(today, completedDate)

        // 45 Days Follow-up Call
        if (daysSinceCompletion === 45) {
          const existing45Day = followUps.find((f: any) => 
            f.member_id === (member.id || member._id) && f.call_type === '45_days'
          )
          if (!existing45Day) {
            handleCreateFollowUp({
              member_id: member.id || member._id,
              call_type: '45_days',
              scheduled_date: format(today, 'yyyy-MM-dd'),
              preferred_time: '',
              notes: '45 days follow-up call after plan completion',
              status: 'pending'
            })
          }
        }

        // Twice a week follow-up calls (every 3-4 days)
        if (daysSinceCompletion <= 90 && daysSinceCompletion % 3 === 0) {
          const existingWeekly = followUps.find((f: any) => 
            f.member_id === (member.id || member._id) && 
            f.call_type === 'weekly' &&
            format(new Date(f.scheduled_date), 'yyyy-MM-dd') === format(today, 'yyyy-MM-dd')
          )
          if (!existingWeekly) {
            handleCreateFollowUp({
              member_id: member.id || member._id,
              call_type: 'weekly',
              scheduled_date: format(today, 'yyyy-MM-dd'),
              preferred_time: '',
              notes: 'Weekly nutrition tracking follow-up',
              status: 'pending'
            })
          }
        }
      })
    }
  }, [members])

  const handleCreateFollowUp = async (data: any) => {
    try {
      // Add location_id to payload
      const userLocationId = session?.user?.location_id
      const payload: any = { ...data }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await nutritionistApi.createFollowUp(payload)
      toast.success("Follow-up call scheduled")
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to create follow-up calls.');
      } else if (error?.response?.status === 404) {
        toast.error('Resource not found. Please check your permissions.');
      } else {
        toast.error(error?.response?.data?.message || "Failed to create follow-up")
      }
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    await handleCreateFollowUp(formData)
    setShowForm(false)
    setFormData({
      member_id: "",
      call_type: "weekly",
      scheduled_date: "",
      preferred_time: "",
      notes: "",
      status: "pending"
    })
  }

  const handleCompleteCall = async (followUpId: string, outcome: string) => {
    try {
      await nutritionistApi.updateFollowUp(followUpId, {
        status: 'completed',
        outcome,
        completed_at: new Date().toISOString(),
        completed_by: session?.user?.email
      })
      toast.success("Follow-up call completed")
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to update follow-up calls.');
      } else if (error?.response?.status === 404) {
        toast.error('Follow-up call not found. Please check your permissions.');
      } else {
        toast.error(error?.response?.data?.message || "Failed to update follow-up")
      }
    }
  }

  const getMemberName = (memberId: string) => {
    const member = members.find(m => (m.id || m._id) === memberId)
    return member ? `${member.first_name || member.firstName} ${member.last_name || member.lastName}` : 'Unknown'
  }

  const filteredFollowUps = followUps.filter((f: any) => {
    if (filter === 'due') return f.status === 'pending' && new Date(f.scheduled_date) <= new Date()
    if (filter === 'overdue') return f.status === 'pending' && new Date(f.scheduled_date) < new Date()
    if (filter === 'completed') return f.status === 'completed'
    return true
  })

  return (
    <div className="glass-container-premium p-8">
      <div className="flex justify-between items-center mb-8">
        <div>
          <div className="flex items-center gap-3 mb-2">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">Follow-up Calls</h1>
            {userLocationName && (
              <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
                {userLocationName}
              </span>
            )}
          </div>
          <p className="text-base text-gray-600 font-semibold">
            Manage nutrition follow-up calls (Twice a week, 45 days, BC Appointments)
          </p>
        </div>
        <button
          onClick={() => setShowForm(!showForm)}
          className="btn-glass-primary font-bold flex items-center"
        >
          <Plus size={18} className="mr-2" />
          Schedule Call
        </button>
      </div>

      {/* Schedule Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">Schedule Follow-up Call</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Member *</label>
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
                <label className="block text-sm font-bold text-gray-900 mb-2">Call Type *</label>
                <select
                  required
                  value={formData.call_type}
                  onChange={(e) => setFormData({...formData, call_type: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="weekly">Twice a Week (Nutrition Tracking)</option>
                  <option value="45_days">45 Days Follow-up (After Completion)</option>
                  <option value="bc_appointment">Next BC Appointment</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Scheduled Date *</label>
                <input
                  type="date"
                  required
                  value={formData.scheduled_date}
                  onChange={(e) => setFormData({...formData, scheduled_date: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Preferred Time</label>
                <input
                  type="time"
                  value={formData.preferred_time}
                  onChange={(e) => setFormData({...formData, preferred_time: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Notes</label>
              <textarea
                value={formData.notes}
                onChange={(e) => setFormData({...formData, notes: e.target.value})}
                rows={3}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Follow-up call notes..."
              />
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Schedule Call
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

      {/* Filter Tabs */}
      <div className="glass-card-premium overflow-hidden mb-6">
        <div className="border-b-2 border-white/50">
          <nav className="flex -mb-px">
            {[
              { id: 'due', label: 'Due Today', count: followUps.filter((f: any) => f.status === 'pending' && new Date(f.scheduled_date) <= new Date()).length },
              { id: 'overdue', label: 'Overdue', count: followUps.filter((f: any) => f.status === 'pending' && new Date(f.scheduled_date) < new Date()).length },
              { id: 'completed', label: 'Completed', count: followUps.filter((f: any) => f.status === 'completed').length },
              { id: 'all', label: 'All', count: followUps.length },
            ].map((tab) => (
              <button
                key={tab.id}
                onClick={() => setFilter(tab.id as any)}
                className={`py-4 px-6 text-center border-b-2 font-bold text-sm transition-colors ${
                  filter === tab.id
                    ? 'glass-tab-button-active'
                    : 'glass-tab-button'
                }`}
              >
                {tab.label}
                {tab.count > 0 && (
                  <span className="ml-2 glass-badge">{tab.count}</span>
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
          ) : filteredFollowUps.length === 0 ? (
            <div className="text-center py-12">
              <Phone className="mx-auto h-12 w-12 text-gray-400" />
              <h3 className="mt-2 text-sm font-black text-gray-900">No follow-up calls</h3>
              <p className="mt-1 text-sm font-semibold text-gray-600">
                No {filter} follow-up calls found
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {filteredFollowUps.map((followUp: any) => {
                const isOverdue = followUp.status === 'pending' && new Date(followUp.scheduled_date) < new Date()
                const callTypeLabels: any = {
                  'weekly': 'Weekly Nutrition Tracking',
                  '45_days': '45 Days Follow-up',
                  'bc_appointment': 'Next BC Appointment'
                }

                return (
                  <div key={followUp.id || followUp._id} className={`glass-card-premium p-4 hover:bg-white/30 transition-all ${
                    isOverdue ? 'border-2 border-red-500/50' : ''
                  }`}>
                    <div className="flex items-start justify-between">
                      <div className="flex-1">
                        <div className="flex items-center gap-3 mb-2">
                          <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                            <Phone size={24} className="text-[#10B981]" />
                          </div>
                          <div>
                            <h3 className="font-black text-lg text-gray-900">
                              {getMemberName(followUp.member_id)}
                            </h3>
                            <p className="text-sm text-gray-600 font-semibold">
                              {callTypeLabels[followUp.call_type] || followUp.call_type}
                            </p>
                          </div>
                        </div>
                        <div className="flex items-center gap-4 mt-3 text-sm flex-wrap">
                          <span className="flex items-center gap-1 text-gray-600 font-semibold">
                            <Calendar size={14} />
                            {format(new Date(followUp.scheduled_date), 'MMM dd, yyyy')}
                          </span>
                          {followUp.preferred_time && (
                            <span className="flex items-center gap-1 text-gray-600 font-semibold">
                              <Clock size={14} />
                              Preferred: {followUp.preferred_time}
                            </span>
                          )}
                          {isOverdue && (
                            <span className="flex items-center gap-1 text-red-400 font-bold">
                              <AlertCircle size={14} />
                              Overdue
                            </span>
                          )}
                          <span className={`glass-badge ${
                            followUp.status === 'completed' ? 'bg-green-500/20 text-green-400 border-green-500/30' :
                            'bg-yellow-500/20 text-yellow-400 border-yellow-500/30'
                          }`}>
                            {followUp.status}
                          </span>
                        </div>
                        {followUp.notes && (
                          <p className="mt-2 text-sm text-gray-600 font-semibold">{followUp.notes}</p>
                        )}
                      </div>
                      {followUp.status === 'pending' && (
                        <div className="ml-4 flex-shrink-0 flex gap-2">
                          <button
                            onClick={() => {
                              const outcome = prompt('Enter call outcome:')
                              if (outcome) handleCompleteCall(followUp.id || followUp._id, outcome)
                            }}
                            className="btn-glass-success text-xs font-bold px-4 py-2"
                          >
                            <CheckCircle size={14} className="mr-1" />
                            Complete
                          </button>
                          <button
                            onClick={() => window.open(`tel:${members.find(m => (m.id || m._id) === followUp.member_id)?.phone}`)}
                            className="btn-glass-primary text-xs font-bold px-4 py-2"
                          >
                            <Phone size={14} className="mr-1" />
                            Call
                          </button>
                        </div>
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

