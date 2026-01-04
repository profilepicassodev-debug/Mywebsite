"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi, backOfficeApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { FileText, Calendar, Clock, Phone, Download, Plus } from "lucide-react"
import { format, startOfDay, endOfDay, isToday } from "date-fns"

export default function DailyFollowUpReportPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [selectedDate, setSelectedDate] = useState(new Date())
  const [followUps, setFollowUps] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    member_id: "",
    call_date: format(new Date(), 'yyyy-MM-dd'),
    calling_time: format(new Date(), 'HH:mm'),
    remarks: "",
    outcome: "contacted"
  })

  const fetchFollowUps = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const dateStr = format(selectedDate, 'yyyy-MM-dd')
      // Use dedicated API endpoint if available, otherwise fallback to member data
      try {
        const response = await backOfficeApi.getDailyFollowUpReport({ date: dateStr, ...locationParams })
        let followUpsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
        
        // Filter by location on client side as fallback
        if (userLocationId) {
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
          followUpsData = followUpsData.filter((f: any) => {
            const member = membersData.find((m: any) => (m.id || m._id) === f.member_id)
            return member?.location_id === userLocationId
          })
        }
        
        setFollowUps(followUpsData)
      } catch {
        // Fallback to member-based approach
        const response = await membersApi.getAll({ ...locationParams, limit: 5000, page: 1 })
        
        // Handle members response - both paginated and array formats
        let membersData: any[] = []
        if (response?.data) {
          if (Array.isArray(response.data)) {
            membersData = response.data
          } else if (response.data?.data && Array.isArray(response.data.data)) {
            membersData = response.data.data
          }
        } else if (Array.isArray(response)) {
          membersData = response
        }
        
        const dailyFollowUps: any[] = []
        membersData.forEach((member: any) => {
          if (member.follow_up_history && Array.isArray(member.follow_up_history)) {
            member.follow_up_history.forEach((followUp: any) => {
              const followUpDate = format(new Date(followUp.call_date || followUp.created_at), 'yyyy-MM-dd')
              if (followUpDate === dateStr) {
                dailyFollowUps.push({
                  ...followUp,
                  member_id: member.id || member._id,
                  member_name: `${member.first_name || member.firstName} ${member.last_name || member.lastName}`,
                  member_phone: member.phone
                })
              }
            })
          }
        })
        setFollowUps(dailyFollowUps.sort((a, b) => {
          const timeA = a.calling_time || a.call_time || '00:00'
          const timeB = b.calling_time || b.call_time || '00:00'
          return timeA.localeCompare(timeB)
        }))
      }
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view follow-up reports.')
      } else {
        toast.error(error?.response?.data?.message || "Failed to fetch follow-ups")
      }
      setFollowUps([])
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
    fetchFollowUps()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router, selectedDate])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Add location_id to payload
      const userLocationId = session?.user?.location_id
      
      // Use dedicated API endpoint if available
      try {
        const { backOfficeApi } = await import('@/lib/services/api.service')
        const payload: any = {
          ...formData,
          date: formData.call_date
        }
        if (userLocationId) {
          payload.location_id = userLocationId
        }
        await backOfficeApi.createDailyFollowUp(payload)
        toast.success("Follow-up call recorded successfully")
      } catch {
        // Fallback to member-based approach
        const member = await membersApi.getById(formData.member_id)
        const memberData = member?.data || member
        const followUpHistory = memberData.follow_up_history || []
        
        const followUpEntry: any = {
          ...formData,
          created_by: session?.user?.email,
          created_at: new Date().toISOString()
        }
        if (userLocationId) {
          followUpEntry.location_id = userLocationId
        }
        followUpHistory.push(followUpEntry)

        await membersApi.update(formData.member_id, {
          follow_up_history: followUpHistory,
          last_follow_up: new Date().toISOString()
        })
        toast.success("Follow-up call recorded successfully")
      }
      setShowForm(false)
      setFormData({
        member_id: "",
        call_date: format(new Date(), 'yyyy-MM-dd'),
        calling_time: format(new Date(), 'HH:mm'),
        remarks: "",
        outcome: "contacted"
      })
      fetchFollowUps()
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to create follow-ups.')
      } else {
        toast.error(error?.response?.data?.message || "Failed to record follow-up")
      }
    }
  }

  const handleExport = () => {
    const csvContent = [
      ['Date', 'Calling Time', 'Member Name', 'Phone', 'Outcome', 'Remarks'].join(','),
      ...followUps.map((f: any) => [
        format(new Date(f.call_date || f.created_at), 'yyyy-MM-dd'),
        f.calling_time || f.call_time || '',
        `"${f.member_name || ''}"`,
        f.member_phone || '',
        f.outcome || '',
        `"${(f.remarks || '').replace(/"/g, '""')}"`
      ].join(','))
    ].join('\n')

    const blob = new Blob([csvContent], { type: 'text/csv' })
    const url = window.URL.createObjectURL(blob)
    const a = document.createElement('a')
    a.href = url
    a.download = `daily-followup-report-${format(selectedDate, 'yyyy-MM-dd')}.csv`
    a.click()
    window.URL.revokeObjectURL(url)
  }

  const stats = {
    total: followUps.length,
    contacted: followUps.filter((f: any) => f.outcome === 'contacted').length,
    not_contacted: followUps.filter((f: any) => f.outcome === 'not_contacted').length,
    interested: followUps.filter((f: any) => f.outcome === 'interested').length
  }

  return (
    <div className="glass-container-premium p-8">
      <div className="flex justify-between items-center mb-8">
        <div>
          <div className="flex items-center gap-3 mb-2">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">Daily Follow-up Call Report</h1>
            {userLocationName && (
              <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
                {userLocationName}
              </span>
            )}
          </div>
          <p className="text-base text-gray-600 font-semibold">
            Track daily follow-up calls with date, calling time, and remarks
          </p>
        </div>
        <div className="flex gap-3">
              <input
                type="date"
            value={format(selectedDate, 'yyyy-MM-dd')}
            onChange={(e) => setSelectedDate(new Date(e.target.value))}
            className="glass-input px-4 py-2.5 rounded-xl font-medium"
          />
          <button
            onClick={handleExport}
            className="btn-glass-secondary font-bold flex items-center"
          >
            <Download size={18} className="mr-2" />
            Export CSV
          </button>
          <button
            onClick={() => setShowForm(!showForm)}
            className="btn-glass-primary font-bold flex items-center"
          >
            <Plus size={18} className="mr-2" />
            Add Follow-up
          </button>
          </div>
        </div>

      {/* Stats */}
      <div className="grid grid-cols-1 md:grid-cols-4 gap-6 mb-6">
        <div className="stat-card-premium">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Calls</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
              <Phone className="h-6 w-6 text-[#3B82F6]" />
            </div>
          </div>
          <div className="stat-number mb-3">{stats.total}</div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Contacted</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
              <Phone className="h-6 w-6 text-[#10B981]" />
            </div>
          </div>
            <div className="stat-number mb-3">{stats.contacted}</div>
          </div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-red opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Not Contacted</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #EF444430 0%, #EF444420 100%)', border: '1px solid #EF444430' }}>
              <Phone className="h-6 w-6 text-[#EF4444]" />
            </div>
          </div>
            <div className="stat-number mb-3">{stats.not_contacted}</div>
          </div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-orange opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Interested</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
              <Phone className="h-6 w-6 text-[#F59E0B]" />
            </div>
          </div>
            <div className="stat-number mb-3">{stats.interested}</div>
          </div>
        </div>
      </div>

      {/* Add Follow-up Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">Add Follow-up Call</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Member *</label>
                <input
                  type="text"
                  required
                  value={formData.member_id}
                  onChange={(e) => setFormData({...formData, member_id: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter member ID or search..."
                />
              </div>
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
                <label className="block text-sm font-bold text-gray-900 mb-2">Calling Time *</label>
                <input
                  type="time"
                  required
                  value={formData.calling_time}
                  onChange={(e) => setFormData({...formData, calling_time: e.target.value})}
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
                  <option value="interested">Interested</option>
                  <option value="not_interested">Not Interested</option>
                </select>
              </div>
                  </div>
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
                Record Follow-up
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

      {/* Follow-ups Table */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
                </div>
          ) : followUps.length === 0 ? (
            <div className="text-center py-12">
              <FileText className="mx-auto h-12 w-12 text-gray-400" />
              <h3 className="mt-2 text-sm font-black text-gray-900">No follow-up calls</h3>
              <p className="mt-1 text-sm font-semibold text-gray-600">
                No follow-up calls recorded for {isToday(selectedDate) ? 'today' : format(selectedDate, 'MMMM dd, yyyy')}
              </p>
              </div>
          ) : (
            <div className="overflow-x-auto">
              <table className="w-full">
                <thead>
                  <tr className="glass-table-header border-b-2 border-white/50">
                    <th className="px-4 py-3 text-left text-sm font-black text-gray-900">Date</th>
                    <th className="px-4 py-3 text-left text-sm font-black text-gray-900">Calling Time</th>
                    <th className="px-4 py-3 text-left text-sm font-black text-gray-900">Member Name</th>
                    <th className="px-4 py-3 text-left text-sm font-black text-gray-900">Phone</th>
                    <th className="px-4 py-3 text-left text-sm font-black text-gray-900">Outcome</th>
                    <th className="px-4 py-3 text-left text-sm font-black text-gray-900">Remarks</th>
                  </tr>
                </thead>
                <tbody>
                  {followUps.map((followUp: any, index: number) => (
                    <tr key={index} className="glass-table-row border-b border-white/20 hover:bg-white/10">
                      <td className="px-4 py-3 text-sm text-gray-600 font-semibold">
                        {format(new Date(followUp.call_date || followUp.created_at), 'MMM dd, yyyy')}
                      </td>
                      <td className="px-4 py-3 text-sm text-gray-600 font-semibold">
                        {followUp.calling_time || followUp.call_time || '-'}
                      </td>
                      <td className="px-4 py-3 text-sm text-gray-900 font-black">
                        {followUp.member_name || 'Unknown'}
                      </td>
                      <td className="px-4 py-3 text-sm text-gray-600 font-semibold">
                        {followUp.member_phone || '-'}
                      </td>
                      <td className="px-4 py-3">
                        <span className={`glass-badge ${
                          followUp.outcome === 'contacted' ? 'bg-green-500/20 text-green-400 border-green-500/30' :
                          followUp.outcome === 'not_contacted' ? 'bg-red-500/20 text-red-400 border-red-500/30' :
                          followUp.outcome === 'interested' ? 'bg-blue-500/20 text-blue-400 border-blue-500/30' :
                          'bg-gray-500/20 text-gray-400 border-gray-500/30'
                        }`}>
                          {followUp.outcome}
                        </span>
                      </td>
                      <td className="px-4 py-3 text-sm text-gray-600 font-semibold">
                        {followUp.remarks || '-'}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
          </div>
        )}
        </div>
      </div>
    </div>
  )
}
