"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { frontDeskApi, membersApi, staffApi } from "@/lib/services/api.service"
import { Phone, Calendar, CheckCircle, User } from "lucide-react"
import { format } from 'date-fns'

export default function MonthlyServiceCallPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [calls, setCalls] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [frontDeskEmployees, setFrontDeskEmployees] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    member_id: "",
    assigned_to_front_desk_id: "",
    call_date: new Date().toISOString().split('T')[0],
    call_time: "",
    notes: "",
    status: "scheduled" // Default to scheduled so operations manager can assign
  })

  useEffect(() => {
    if (status === "loading") return
    // Only admin and superadmin can manage monthly service calls (operations manager removed)
    const allowedRoles = ['admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchData()
  }, [session, status, router])

  const fetchData = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [callsResponse, membersResponse, staffResponse] = await Promise.all([
        frontDeskApi.getMonthlyServiceCalls(locationParams),
        membersApi.getAll({ ...locationParams, limit: 5000, page: 1 }), // Fetch all members (current: ~1834)
        staffApi.getAll({ role: 'front_desk', status: 'active', ...locationParams })
      ])
      let callsData = Array.isArray(callsResponse?.data) ? callsResponse.data : (Array.isArray(callsResponse) ? callsResponse : [])
      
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
      
      let staffData = Array.isArray(staffResponse?.data) ? staffResponse.data : (Array.isArray(staffResponse) ? staffResponse : [])
      
      // Filter by location on client side as fallback (backend should already filter)
      if (userLocationId) {
        callsData = callsData.filter((c: any) => !c.location_id || c.location_id === userLocationId)
        membersData = membersData.filter((m: any) => !m.location_id || m.location_id === userLocationId)
        staffData = staffData.filter((s: any) => !s.location_id || s.location_id === userLocationId)
      }
      
      setCalls(callsData)
      setMembers(membersData)
      setFrontDeskEmployees(staffData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
      setCalls([])
      setMembers([])
      setFrontDeskEmployees([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      if (!formData.assigned_to_front_desk_id) {
        toast.error("Please select a front desk employee to assign this call to")
        return
      }
      
      // Add location_id to payload
      const userLocationId = (session?.user as any)?.location_id
      const payload: any = {
        ...formData,
        call_type: "monthly_service",
        assigned_by: session?.user?.id,
        assigned_at: new Date().toISOString()
      }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await frontDeskApi.createMonthlyServiceCall(payload)
      setShowForm(false)
      setFormData({ 
        member_id: "", 
        assigned_to_front_desk_id: "",
        call_date: new Date().toISOString().split('T')[0], 
        call_time: "", 
        notes: "", 
        status: "scheduled" 
      })
      fetchData()
      toast.success("Monthly service call assigned successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to assign service call")
    }
  }

  const getMemberName = (memberId: string) => {
    const member = members.find(m => (m.id || m._id) === memberId)
    if (member) {
      return `${member.first_name || member.firstName || ''} ${member.last_name || member.lastName || ''}`.trim() || member.name || memberId
    }
    return memberId
  }

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">Monthly Service Calls</h1>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Assign and manage monthly service calls to front desk employees
          </p>
        </div>
        <button
          onClick={() => setShowForm(true)}
          className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
        >
          <Phone className="h-4 w-4 mr-2" />
          <span>New Service Call</span>
        </button>
      </div>

      {/* Record Service Call Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">Assign Monthly Service Call</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label htmlFor="member_id" className="block text-sm font-bold text-gray-900 mb-2">Member *</label>
                <select
                  id="member_id"
                  name="member_id"
                  value={formData.member_id}
                  onChange={(e) => setFormData({...formData, member_id: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  required
                >
                  <option value="">Select Member</option>
                  {members.map((member) => (
                    <option key={member.id || member._id} value={member.id || member._id}>
                      {member.first_name || member.firstName} {member.last_name || member.lastName} {member.name ? `(${member.name})` : ''}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label htmlFor="assigned_to_front_desk_id" className="block text-sm font-bold text-gray-900 mb-2">Assign to Front Desk Employee *</label>
                <select
                  id="assigned_to_front_desk_id"
                  name="assigned_to_front_desk_id"
                  value={formData.assigned_to_front_desk_id}
                  onChange={(e) => setFormData({...formData, assigned_to_front_desk_id: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  required
                >
                  <option value="">Select Front Desk Employee</option>
                  {frontDeskEmployees.map((emp) => (
                    <option key={emp.id || emp._id} value={emp.id || emp._id}>
                      {emp.name || emp.first_name} {emp.last_name || ''} ({emp.email || emp.phone || 'N/A'})
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label htmlFor="call_date" className="block text-sm font-bold text-gray-900 mb-2">Call Date *</label>
                <input
                  id="call_date"
                  name="call_date"
                  type="date"
                  required
                  value={formData.call_date}
                  onChange={(e) => setFormData({...formData, call_date: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label htmlFor="call_time" className="block text-sm font-bold text-gray-900 mb-2">Call Time *</label>
                <input
                  id="call_time"
                  name="call_time"
                  type="time"
                  required
                  value={formData.call_time}
                  onChange={(e) => setFormData({...formData, call_time: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label htmlFor="status" className="block text-sm font-bold text-gray-900 mb-2">Status</label>
                <select
                  id="status"
                  name="status"
                  value={formData.status}
                  onChange={(e) => setFormData({...formData, status: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="scheduled">Scheduled</option>
                  <option value="completed">Completed</option>
                  <option value="missed">Missed</option>
                </select>
              </div>
            </div>
            <div>
              <label htmlFor="notes" className="block text-sm font-bold text-gray-900 mb-2">Notes</label>
              <textarea
                id="notes"
                name="notes"
                value={formData.notes}
                onChange={(e) => setFormData({...formData, notes: e.target.value})}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                rows={3}
              />
            </div>
            <div className="flex space-x-2 pt-4">
              <button
                type="submit"
                className="btn-glass-primary font-bold"
                disabled={!formData.member_id || !formData.assigned_to_front_desk_id}
              >
                Assign Call
              </button>
              <button
                type="button"
                onClick={() => setShowForm(false)}
                className="btn-glass-premium text-gray-700 font-bold px-6"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Service Calls Table */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : (
        <div className="glass-card-premium overflow-hidden">
          <table className="w-full">
            <thead className="bg-white/30 border-b-2 border-white/50">
              <tr>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Member</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Assigned To</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Call Date</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Call Time</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Status</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Notes</th>
              </tr>
            </thead>
            <tbody className="divide-y-2 divide-white/50">
              {calls.filter(c => c.call_type === "monthly_service").length === 0 ? (
                <tr>
                  <td colSpan={6} className="px-6 py-12 text-center text-gray-600 font-semibold">No service calls found</td>
                </tr>
              ) : (
                calls.filter(c => c.call_type === "monthly_service").map((call) => {
                  const assignedEmployee = frontDeskEmployees.find(emp => (emp.id || emp._id) === (call.assigned_to_front_desk_id || call.assigned_to))
                  return (
                    <tr key={call.id} className="hover:bg-white/20 transition-colors">
                      <td className="px-6 py-4 whitespace-nowrap text-sm font-black text-gray-900">{getMemberName(call.member_id)}</td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">
                        {assignedEmployee ? `${assignedEmployee.name || assignedEmployee.first_name} ${assignedEmployee.last_name || ''}` : 'Not Assigned'}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">
                        {call.call_date && format(new Date(call.call_date), "MMM dd, yyyy")}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">{call.call_time || "N/A"}</td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <span className={`px-3 py-1.5 rounded-xl text-xs font-bold border-2 ${
                          call.status === "completed" ? "bg-green-100 text-green-800 border-green-200" :
                          call.status === "missed" ? "bg-red-100 text-red-800 border-red-200" :
                          "bg-yellow-100 text-yellow-800 border-yellow-200"
                        }`}>
                          {call.status}
                        </span>
                      </td>
                      <td className="px-6 py-4 text-sm font-semibold text-gray-900">{call.notes || "N/A"}</td>
                    </tr>
                  )
                })
              )}
            </tbody>
          </table>
        </div>
      )}
    </div>
  )
}

