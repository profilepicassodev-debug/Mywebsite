"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi, attendanceApi } from "@/lib/services/api.service"
import { Phone, Calendar, AlertCircle, CheckCircle, Clock } from "lucide-react"
import { format, subDays, differenceInDays } from "date-fns"

export default function AbsentFollowUpPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [absentMembers, setAbsentMembers] = useState<any[]>([])
  const [followUps, setFollowUps] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [selectedMember, setSelectedMember] = useState<string | null>(null)
  const [formData, setFormData] = useState({
    member_id: "",
    call_date: format(new Date(), 'yyyy-MM-dd'),
    call_time: format(new Date(), 'HH:mm'),
    remarks: "",
    outcome: "contacted" // contacted, not_contacted, interested, not_interested
  })

  const fetchData = async () => {
    try {
      setLoading(true)
      const [membersResponse, attendanceResponse] = await Promise.all([
        membersApi.getAll(),
        attendanceApi.getAll({ dateFrom: format(subDays(new Date(), 7), 'yyyy-MM-dd') })
      ])
      const membersData = Array.isArray(membersResponse?.data) ? membersResponse.data : (Array.isArray(membersResponse) ? membersResponse : [])
      const attendanceData = Array.isArray(attendanceResponse?.data) ? attendanceResponse.data : (Array.isArray(attendanceResponse) ? attendanceResponse : [])

      // Find members who haven't attended in last 3 days
      const today = new Date()
      const threeDaysAgo = subDays(today, 3)
      const absentList: any[] = []

      membersData.forEach((member: any) => {
        const memberAttendance = attendanceData.filter((att: any) => 
          (att.member_id || att.memberId) === (member.id || member._id)
        )
        const lastAttendance = memberAttendance.length > 0 
          ? new Date(Math.max(...memberAttendance.map((a: any) => new Date(a.date || a.attendance_date).getTime())))
          : null

        if (!lastAttendance || lastAttendance < threeDaysAgo) {
          const daysAbsent = lastAttendance ? differenceInDays(today, lastAttendance) : 999
          absentList.push({
            ...member,
            days_absent: daysAbsent,
            last_attendance: lastAttendance
          })
        }
      })

      setAbsentMembers(absentList.sort((a, b) => b.days_absent - a.days_absent))
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
      setAbsentMembers([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "back_office") {
      router.push("/login")
      return
    }
    fetchData()
  }, [session, status, router])

  const handleCreateFollowUp = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Create follow-up call record
      const followUpData = {
        ...formData,
        created_by: session?.user?.email,
        created_at: new Date().toISOString()
      }

      // Update member's follow-up history
      const member = absentMembers.find(m => (m.id || m._id) === formData.member_id)
      if (member) {
        const followUpHistory = member.follow_up_history || []
        followUpHistory.push(followUpData)

        await membersApi.update(formData.member_id, {
          follow_up_history: followUpHistory,
          last_follow_up: new Date().toISOString()
        })
      }

      toast.success("Follow-up call recorded successfully")
      setShowForm(false)
      setSelectedMember(null)
      setFormData({
        member_id: "",
        call_date: format(new Date(), 'yyyy-MM-dd'),
        call_time: format(new Date(), 'HH:mm'),
        remarks: "",
        outcome: "contacted"
      })
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to record follow-up")
    }
  }

  const handleCall = (phone: string) => {
    window.open(`tel:${phone}`)
  }

  return (
    <div className="glass-container-premium p-8">
      <div className="flex justify-between items-center mb-8">
        <div>
          <h1 className="text-3xl font-bold text-white">Absent Member Follow-up</h1>
          <p className="text-base text-white/70 mt-2">
            Follow-up calls for members absent for 3+ days
          </p>
        </div>
        <button
          onClick={() => setShowForm(!showForm)}
          className="btn-glass-primary font-bold flex items-center"
        >
          <Phone size={18} className="mr-2" />
          Record Follow-up
        </button>
      </div>

      {/* Follow-up Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-bold text-white mb-4">Record Follow-up Call</h2>
          <form onSubmit={handleCreateFollowUp} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-white mb-2">Member *</label>
                <select
                  required
                  value={formData.member_id}
                  onChange={(e) => {
                    setFormData({...formData, member_id: e.target.value})
                    setSelectedMember(e.target.value)
                  }}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="">Select member</option>
                  {absentMembers.map((member: any) => (
                    <option key={member.id || member._id} value={member.id || member._id}>
                      {member.first_name || member.firstName} {member.last_name || member.lastName} ({member.days_absent} days absent)
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Call Date *</label>
                <input
                  type="date"
                  required
                  value={formData.call_date}
                  onChange={(e) => setFormData({...formData, call_date: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Call Time *</label>
                <input
                  type="time"
                  required
                  value={formData.call_time}
                  onChange={(e) => setFormData({...formData, call_time: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Outcome *</label>
                <select
                  required
                  value={formData.outcome}
                  onChange={(e) => setFormData({...formData, outcome: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="contacted">Contacted</option>
                  <option value="not_contacted">Not Contacted</option>
                  <option value="interested">Interested in Returning</option>
                  <option value="not_interested">Not Interested</option>
                </select>
              </div>
            </div>
            <div>
              <label className="block text-sm font-bold text-white mb-2">Remarks *</label>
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
                Record Follow-up
              </button>
              <button
                type="button"
                onClick={() => {
                  setShowForm(false)
                  setSelectedMember(null)
                }}
                className="btn-glass-secondary font-bold"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Absent Members List */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : absentMembers.length === 0 ? (
            <div className="text-center py-12">
              <CheckCircle className="mx-auto h-12 w-12 text-green-400/40" />
              <h3 className="mt-2 text-sm font-bold text-white">All members active</h3>
              <p className="mt-1 text-sm font-semibold text-white/70">
                No members absent for 3+ days
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {absentMembers.map((member: any) => {
                const isUrgent = member.days_absent >= 7
                const lastFollowUp = member.follow_up_history?.slice(-1)[0]

                return (
                  <div key={member.id || member._id} className={`glass-card-premium p-4 hover:bg-white/30 transition-all ${
                    isUrgent ? 'border-2 border-red-500/50' : ''
                  }`}>
                    <div className="flex items-start justify-between">
                      <div className="flex-1">
                        <div className="flex items-center gap-3 mb-2">
                          <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #EF444430 0%, #EF444420 100%)', border: '1px solid #EF444430' }}>
                            <AlertCircle size={24} className="text-[#EF4444]" />
                          </div>
                          <div>
                            <h3 className="font-bold text-lg text-white">
                              {member.first_name || member.firstName} {member.last_name || member.lastName}
                            </h3>
                            <p className="text-sm text-white/70 font-semibold">
                              Member ID: {member.member_id || member.memberId}
                            </p>
                          </div>
                        </div>
                        <div className="flex items-center gap-4 mt-3 text-sm flex-wrap">
                          <span className={`flex items-center gap-1 font-bold ${
                            isUrgent ? 'text-red-400' : 'text-yellow-400'
                          }`}>
                            <Calendar size={14} />
                            {member.days_absent} days absent
                          </span>
                          {member.last_attendance && (
                            <span className="flex items-center gap-1 text-white/70 font-semibold">
                              Last attendance: {format(new Date(member.last_attendance), 'MMM dd, yyyy')}
                            </span>
                          )}
                          {member.phone && (
                            <span className="flex items-center gap-1 text-white/70 font-semibold">
                              <Phone size={14} />
                              {member.phone}
                            </span>
                          )}
                          {lastFollowUp && (
                            <span className="text-white/70 font-semibold">
                              Last follow-up: {format(new Date(lastFollowUp.call_date), 'MMM dd, yyyy')}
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
                            setFormData({...formData, member_id: member.id || member._id})
                            setSelectedMember(member.id || member._id)
                            setShowForm(true)
                          }}
                          className="btn-glass-secondary text-xs font-bold px-4 py-2"
                        >
                          Record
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

