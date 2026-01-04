"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { frontDeskApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Phone, Search, Filter, Plus, Calendar, User, Clock, MapPin } from "lucide-react"

export default function FollowUpPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [followUps, setFollowUps] = useState<any[]>([])
  const [enquiries, setEnquiries] = useState<any[]>([])
  const [isLoading, setIsLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    enquiry_id: "",
    call_type: "trial", // trial, followup_2, followup_3
    call_date: "",
    preferred_call_time: "",
    notes: "",
    outcome: "pending" // pending, contacted, not_contacted, converted, not_interested
  })

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['front_desk', 'back_office', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchFollowUps()
    fetchEnquiries()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const fetchEnquiries = async () => {
    try {
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      const response = await frontDeskApi.getEnquiries(locationParams)
      let enquiriesData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Client-side filtering as fallback
      if (userLocationId) {
        enquiriesData = enquiriesData.filter((e: any) => e.location_id === userLocationId)
      }
      
      setEnquiries(enquiriesData)
    } catch (error: any) {
      console.error("Error fetching enquiries:", error)
    }
  }

  const fetchFollowUps = async () => {
    try {
      setIsLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      const response = await frontDeskApi.getFollowUps(locationParams)
      let followUpsData = Array.isArray(response.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Client-side filtering as fallback
      if (userLocationId) {
        followUpsData = followUpsData.filter((f: any) => f.location_id === userLocationId)
      }
      
      setFollowUps(followUpsData.map((f: any) => ({
        id: f.id || f._id,
        name: f.name || `${f.member?.first_name || ''} ${f.member?.last_name || ''}`.trim(),
        phone: f.phone || f.phone_number,
        lastCall: f.last_call || f.lastCall,
        nextCall: f.next_call || f.nextCall,
        status: f.status,
        notes: f.notes,
        call_type: f.call_type || 'trial',
        call_number: f.call_number || 1,
        preferred_call_time: f.preferred_call_time,
        outcome: f.outcome || 'pending',
      })))
    } catch (error: any) {
      console.error("Error fetching follow-ups:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch follow-ups")
      setFollowUps([])
    } finally {
      setIsLoading(false)
    }
  }

  const handleCall = (phone: string) => {
    window.open(`tel:${phone}`)
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Add location_id to payload
      const userLocationId = session?.user?.location_id
      const payload: any = { ...formData }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await frontDeskApi.createFollowUp(payload)
      toast.success("Follow-up call scheduled successfully")
      setShowForm(false)
      setFormData({
        enquiry_id: "",
        call_type: "trial",
        call_date: "",
        preferred_call_time: "",
        notes: "",
        outcome: "pending"
      })
      fetchFollowUps()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create follow-up")
    }
  }

  const getCallTypeLabel = (callType: string, callNumber?: number) => {
    if (callType === 'trial') return 'Follow-up Call 1 (Trial Call)'
    if (callType === 'followup_2') return 'Follow-up Call 2'
    if (callType === 'followup_3') return 'Follow-up Call 3'
    if (callNumber) return `Follow-up Call ${callNumber}`
    return 'Follow-up Call'
  }

  const columns = [
    { key: 'name', label: 'Name' },
    { key: 'phone', label: 'Phone' },
    { key: 'lastCall', label: 'Last Call' },
    { key: 'nextCall', label: 'Next Call' },
    { 
      key: 'status', 
      label: 'Status',
      render: (value: string) => (
        <span className={`px-2 py-1 rounded-full text-xs ${
          value === 'completed' ? 'bg-green-100 text-green-800' : 'bg-yellow-100 text-yellow-800'
        }`}>
          {value.charAt(0).toUpperCase() + value.slice(1)}
        </span>
      )
    },
    {
      key: 'actions',
      label: 'Actions',
      render: (_: any, row: any) => (
        <div className="flex gap-2">
          <button 
            onClick={() => handleCall(row.phone)}
            className="p-2 text-brand-light-blue hover:bg-brand-light-blue/10 rounded-full"
            title="Call"
          >
            <Phone size={16} />
          </button>
          <button 
            onClick={() => {}}
            className="p-2 text-gray-600 hover:bg-gray-50 rounded-full"
            title="View Details"
          >
            <User size={16} />
          </button>
        </div>
      )
    }
  ]

  return (
    <div className="glass-container-premium p-8">
      <div className="flex justify-between items-center mb-8">
        <div>
          <div className="flex items-center gap-3 mb-2">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">Follow-up Calls</h1>
            {userLocationName && (
              <span className="glass-badge flex items-center gap-1.5 px-3 py-1 rounded-full text-sm font-bold">
                <MapPin size={14} className="text-gray-600" />
                <span className="text-gray-900">{userLocationName}</span>
              </span>
            )}
          </div>
          <p className="text-base text-gray-600 font-semibold">
            Manage follow-up calls (Trial Call, Follow-up Call 2, Follow-up Call 3)
          </p>
        </div>
        <div className="flex gap-3">
          <div className="relative">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
            <input 
              type="text" 
              placeholder="Search..." 
              className="glass-input pl-10 pr-4 py-2.5 rounded-xl font-medium"
            />
          </div>
          <button 
            onClick={() => setShowForm(!showForm)}
            className="btn-glass-primary font-bold flex items-center"
          >
            <Plus size={18} className="mr-2" />
            New Follow-up
          </button>
        </div>
      </div>

      {/* New Follow-up Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">Schedule Follow-up Call</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label htmlFor="enquiry_id" className="block text-sm font-bold text-gray-900 mb-2">Enquiry *</label>
                <select
                  id="enquiry_id"
                  name="enquiry_id"
                  required
                  value={formData.enquiry_id}
                  onChange={(e) => setFormData({...formData, enquiry_id: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="">Select enquiry</option>
                  {enquiries.map((enquiry: any) => (
                    <option key={enquiry.id || enquiry._id} value={enquiry.id || enquiry._id}>
                      {enquiry.name} - {enquiry.phone}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label htmlFor="call_type" className="block text-sm font-bold text-gray-900 mb-2">Call Type *</label>
                <select
                  id="call_type"
                  name="call_type"
                  required
                  value={formData.call_type}
                  onChange={(e) => setFormData({...formData, call_type: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="trial">Follow-up Call 1 (Trial Call)</option>
                  <option value="followup_2">Follow-up Call 2</option>
                  <option value="followup_3">Follow-up Call 3</option>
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
              <div>
                <label htmlFor="outcome" className="block text-sm font-bold text-gray-900 mb-2">Outcome</label>
                <select
                  id="outcome"
                  name="outcome"
                  value={formData.outcome}
                  onChange={(e) => setFormData({...formData, outcome: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="pending">Pending</option>
                  <option value="contacted">Contacted</option>
                  <option value="not_contacted">Not Contacted</option>
                  <option value="converted">Converted</option>
                  <option value="not_interested">Not Interested</option>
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
      {/* Stats Cards */}
      <div className="grid grid-cols-1 md:grid-cols-4 gap-6 mb-6">
        <div className="stat-card-premium">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Follow-ups</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
              <Phone className="h-6 w-6 text-[#3B82F6]" />
            </div>
          </div>
          <div className="stat-number">{followUps.length}</div>
        </div>
        <div className="stat-card-premium">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Trial Calls</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
              <Phone className="h-6 w-6 text-[#8B5CF6]" />
            </div>
          </div>
          <div className="stat-number">{followUps.filter((f: any) => f.call_type === 'trial').length}</div>
        </div>
        <div className="stat-card-premium">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Pending</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
              <Clock className="h-6 w-6 text-[#F59E0B]" />
            </div>
          </div>
          <div className="stat-number">{followUps.filter((f: any) => f.status === 'pending').length}</div>
        </div>
        <div className="stat-card-premium">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Completed</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
              <Calendar className="h-6 w-6 text-[#10B981]" />
            </div>
          </div>
          <div className="stat-number">{followUps.filter((f: any) => f.status === 'completed').length}</div>
        </div>
      </div>

      {/* Follow-ups List */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {isLoading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : followUps.length === 0 ? (
            <div className="text-center py-12">
              <Phone className="mx-auto h-12 w-12 text-gray-400" />
              <h3 className="mt-2 text-sm font-bold text-gray-900">No follow-ups</h3>
              <p className="mt-1 text-sm font-semibold text-gray-600">
                No follow-up calls scheduled
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {followUps.map((followUp: any) => (
                <div key={followUp.id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                  <div className="flex items-start justify-between">
                    <div className="flex-1">
                      <div className="flex items-center gap-3 mb-2">
                        <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                          <User size={24} className="text-[#3B82F6]" />
                        </div>
                        <div>
                          <h3 className="font-black text-lg text-gray-900">{followUp.name}</h3>
                          <p className="text-sm text-gray-600 font-semibold">
                            {getCallTypeLabel(followUp.call_type, followUp.call_number)}
                          </p>
                        </div>
                      </div>
                      <div className="flex items-center gap-4 mt-3 text-sm flex-wrap">
                        <span className="flex items-center gap-1 text-gray-600 font-semibold">
                          <Phone size={14} />
                          {followUp.phone}
                        </span>
                        {followUp.preferred_call_time && (
                          <span className="flex items-center gap-1 text-gray-600 font-semibold">
                            <Clock size={14} />
                            Preferred: {followUp.preferred_call_time}
                          </span>
                        )}
                        {followUp.nextCall && (
                          <span className="flex items-center gap-1 text-gray-600 font-semibold">
                            <Calendar size={14} />
                            Next: {new Date(followUp.nextCall).toLocaleDateString()}
                          </span>
                        )}
                        <span className={`glass-badge ${
                          followUp.status === 'completed' ? 'bg-green-500/20 text-green-600 border-green-500/30' :
                          followUp.status === 'pending' ? 'bg-yellow-500/20 text-yellow-600 border-yellow-500/30' :
                          'bg-gray-500/20 text-gray-600 border-gray-500/30'
                        }`}>
                          {followUp.status}
                        </span>
                        {followUp.outcome && (
                          <span className="glass-badge">
                            {followUp.outcome}
                          </span>
                        )}
                      </div>
                      {followUp.notes && (
                        <p className="mt-2 text-sm text-gray-600 font-semibold">{followUp.notes}</p>
                      )}
                    </div>
                    <div className="ml-4 flex-shrink-0 flex gap-2">
                      <button
                        onClick={() => handleCall(followUp.phone)}
                        className="btn-glass-success text-xs font-bold px-4 py-2"
                      >
                        <Phone size={14} className="mr-1" />
                        Call
            </button>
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

