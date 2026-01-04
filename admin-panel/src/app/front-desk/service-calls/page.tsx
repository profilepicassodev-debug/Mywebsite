"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { frontDeskApi, membersApi } from "@/lib/services/api.service"
import api from "@/lib/api"
import { useLocation } from "@/contexts/LocationContext"
import { Phone, Calendar, User, Plus, CheckCircle, Clock, MapPin } from "lucide-react"
import { format, addDays, differenceInDays } from "date-fns"

export default function ServiceCallsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [serviceCalls, setServiceCalls] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    member_id: "",
    call_type: "first", // first, monthly
    call_date: "",
    notes: "",
    outcome: "contacted", // contacted, not_contacted, interested, not_interested
    next_call_date: ""
  })

  const fetchServiceCalls = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      // Fetch both 7-day and monthly service calls
      const [firstCallsResponse, monthlyCallsResponse] = await Promise.all([
        api.get('/front_desk/service_calls', { params: { call_type: '7day', ...locationParams } }).catch(() => ({ data: [] })),
        frontDeskApi.getMonthlyServiceCalls(locationParams).catch(() => ({ data: [] }))
      ])
      let firstCalls = Array.isArray(firstCallsResponse?.data) ? firstCallsResponse.data : (Array.isArray(firstCallsResponse) ? firstCallsResponse : [])
      let monthlyCalls = Array.isArray(monthlyCallsResponse?.data) ? monthlyCallsResponse.data : (Array.isArray(monthlyCallsResponse) ? monthlyCallsResponse : [])
      
      // Combine both types
      let callsData = [...firstCalls, ...monthlyCalls]
      
      // Client-side filtering as fallback
      if (userLocationId) {
        callsData = callsData.filter((call: any) => call.location_id === userLocationId)
      }
      
      setServiceCalls(callsData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch service calls")
      setServiceCalls([])
    } finally {
      setLoading(false)
    }
  }

  const fetchMembers = async () => {
    try {
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      const response = await membersApi.getAll({ ...locationParams, limit: 5000, page: 1 })
      
      // Handle both paginated and array response formats
      let membersData: any[] = []
      if (response?.data) {
        if (Array.isArray(response.data)) {
          membersData = response.data
        } else if (response.data?.data && Array.isArray(response.data.data)) {
          // Paginated format: { data: [...], pagination: {...} }
          membersData = response.data.data
        }
      } else if (Array.isArray(response)) {
        membersData = response
      }
      
      // Client-side filtering as fallback (backend should already filter)
      if (userLocationId) {
        membersData = membersData.filter((m: any) => !m.location_id || m.location_id === userLocationId)
      }
      
      setMembers(membersData)
    } catch (error: any) {
      console.error("Error:", error)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['front_desk', 'back_office', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchServiceCalls()
    fetchMembers()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  // Auto-generate first service call (7 days after joining)
  useEffect(() => {
    if (members.length > 0) {
      const today = new Date()
      members.forEach((member: any) => {
        const joinDate = new Date(member.join_date || member.created_at)
        const daysSinceJoin = differenceInDays(today, joinDate)
        
        // Check if first service call is due (7 days after joining)
        if (daysSinceJoin === 7) {
          const existingCall = serviceCalls.find((call: any) => 
            call.member_id === (member.id || member._id) && call.call_type === 'first'
          )
          if (!existingCall) {
            // Auto-create first service call
            handleCreateServiceCall({
              member_id: member.id || member._id,
              call_type: 'first',
              call_date: format(today, 'yyyy-MM-dd'),
              notes: 'First service call - 7 days after joining',
              outcome: 'pending',
              next_call_date: format(addDays(today, 30), 'yyyy-MM-dd')
            })
          }
        }
      })
    }
  }, [members])

  const handleCreateServiceCall = async (data: any) => {
    try {
      // Add location_id to payload
      const userLocationId = session?.user?.location_id
      const payload = { ...data }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await frontDeskApi.createMonthlyServiceCall(payload)
      toast.success("Service call created successfully")
      fetchServiceCalls()
      setShowForm(false)
      setFormData({
        member_id: "",
        call_type: "first",
        call_date: "",
        notes: "",
        outcome: "contacted",
        next_call_date: ""
      })
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create service call")
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    await handleCreateServiceCall(formData)
  }

  const getMemberName = (memberId: string) => {
    const member = members.find(m => (m.id || m._id) === memberId)
    return member ? `${member.first_name || member.firstName} ${member.last_name || member.lastName}` : 'Unknown'
  }

  return (
    <div className="glass-container-premium p-8">
      <div className="flex justify-between items-center mb-8">
        <div>
          <div className="flex items-center gap-3 mb-2">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">Service Calls</h1>
            {userLocationName && (
              <span className="glass-badge flex items-center gap-1.5 px-3 py-1 rounded-full text-sm font-bold">
                <MapPin size={14} className="text-gray-600" />
                <span className="text-gray-900">{userLocationName}</span>
              </span>
            )}
          </div>
          <p className="text-base text-gray-600 font-semibold">
            Manage service calls (1st after 7 days, then monthly)
          </p>
        </div>
        <button
          onClick={() => setShowForm(!showForm)}
          className="btn-glass-primary font-bold flex items-center"
        >
          <Plus size={18} className="mr-2" />
          New Service Call
        </button>
      </div>

      {/* New Service Call Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">Schedule Service Call</h2>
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
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="first">First Service Call (7 days)</option>
                  <option value="monthly">Monthly Service Call</option>
                </select>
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
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Next Call Date</label>
                <input
                  type="date"
                  value={formData.next_call_date}
                  onChange={(e) => setFormData({...formData, next_call_date: e.target.value})}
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
                placeholder="Service call notes..."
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

      {/* Service Calls List */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : serviceCalls.length === 0 ? (
            <div className="text-center py-12">
              <Phone className="mx-auto h-12 w-12 text-gray-400" />
              <h3 className="mt-2 text-sm font-bold text-gray-900">No service calls</h3>
              <p className="mt-1 text-sm font-semibold text-gray-600">
                No service calls scheduled
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {serviceCalls.map((call: any) => (
                <div key={call.id || call._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                  <div className="flex items-start justify-between">
                    <div className="flex-1">
                      <div className="flex items-center gap-3 mb-2">
                        <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                          <Phone size={24} className="text-[#10B981]" />
                        </div>
                        <div>
                          <h3 className="font-black text-lg text-gray-900">
                            {getMemberName(call.member_id)}
                          </h3>
                          <p className="text-sm text-gray-600 font-semibold">
                            {call.call_type === 'first' ? 'First Service Call' : 'Monthly Service Call'}
                          </p>
                        </div>
                      </div>
                      <div className="flex items-center gap-4 mt-3 text-sm">
                        <span className="flex items-center gap-1 text-gray-600 font-semibold">
                          <Calendar size={14} />
                          {format(new Date(call.call_date || call.created_at), 'MMM dd, yyyy')}
                        </span>
                        <span className={`glass-badge ${
                          call.outcome === 'contacted' ? 'bg-green-500/20 text-green-600 border-green-500/30' :
                          call.outcome === 'not_contacted' ? 'bg-red-500/20 text-red-600 border-red-500/30' :
                          'bg-yellow-500/20 text-yellow-600 border-yellow-500/30'
                        }`}>
                          {call.outcome}
                        </span>
                        {call.next_call_date && (
                          <span className="flex items-center gap-1 text-gray-600 font-semibold">
                            <Clock size={14} />
                            Next: {format(new Date(call.next_call_date), 'MMM dd, yyyy')}
                          </span>
                        )}
                      </div>
                      {call.notes && (
                        <p className="mt-2 text-sm text-gray-600 font-semibold">{call.notes}</p>
                      )}
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

