"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { frontDeskApi } from "@/lib/services/api.service"
import { Phone, Mail, Calendar, Plus, Clock, User } from "lucide-react"

export default function EnquiriesPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [enquiries, setEnquiries] = useState<any[]>([])
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    name: "",
    phone: "",
    email: "",
    enquiry_type: "walk-in", // walk-in, phone
    source: "walk-in",
    preferred_call_time: "",
    notes: "",
    assigned_counsellor: session?.user?.email || ""
  })

  const fetchEnquiries = async () => {
    try {
      // Get user's location_id for filtering (front desk users are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await frontDeskApi.getEnquiries(locationParams)
      let enquiriesData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        enquiriesData = enquiriesData.filter((e: any) => e.location_id === userLocationId)
      }
      
      setEnquiries(enquiriesData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch enquiries")
      setEnquiries([])
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['front_desk', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchEnquiries()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      await frontDeskApi.createEnquiry(formData)
      setShowForm(false)
      setFormData({ 
        name: "", 
        phone: "", 
        email: "", 
        enquiry_type: "walk-in",
        source: "walk-in", 
        preferred_call_time: "",
        notes: "",
        assigned_counsellor: session?.user?.email || ""
      })
      fetchEnquiries()
      toast.success("Enquiry created successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create enquiry")
    }
  }

  return (
    <div className="glass-container-premium p-8">
      {/* Header */}
      <div className="flex justify-between items-center mb-8">
        <div>
          <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Enquiries</h1>
          <p className="text-base text-gray-600 font-semibold">Manage customer enquiries and follow-ups</p>
        </div>
        <button
          onClick={() => setShowForm(!showForm)}
          className="btn-glass-primary font-bold flex items-center"
        >
          <Plus size={20} className="mr-2" />
          New Enquiry
        </button>
      </div>

      {/* New Enquiry Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">Add New Enquiry</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Name *</label>
                <input
                  type="text"
                  required
                  value={formData.name}
                  onChange={(e) => setFormData({...formData, name: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Phone *</label>
                <input
                  type="tel"
                  required
                  value={formData.phone}
                  onChange={(e) => setFormData({...formData, phone: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Email</label>
                <input
                  type="email"
                  value={formData.email}
                  onChange={(e) => setFormData({...formData, email: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Enquiry Type *</label>
                <select
                  required
                  value={formData.enquiry_type}
                  onChange={(e) => setFormData({...formData, enquiry_type: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="walk-in">Walk-in</option>
                  <option value="phone">Phone Enquiry</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Source</label>
                <select
                  value={formData.source}
                  onChange={(e) => setFormData({...formData, source: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="walk-in">Walk-in</option>
                  <option value="phone">Phone</option>
                  <option value="website">Website</option>
                  <option value="referral">Referral</option>
                  <option value="social-media">Social Media</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Preferred Call Time (for Follow-up)</label>
                <input
                  type="time"
                  value={formData.preferred_call_time}
                  onChange={(e) => setFormData({...formData, preferred_call_time: e.target.value})}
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
              />
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Save Enquiry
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

      {/* Enquiries List */}
      <div className="glass-card-premium p-6">
        <h2 className="text-xl font-black text-gray-900 mb-6">Recent Enquiries</h2>
        <div className="space-y-4">
          {enquiries.length === 0 ? (
            <p className="text-center py-12 text-gray-600 font-semibold">No enquiries found</p>
          ) : (
            enquiries.map((enquiry: any) => (
              <div key={enquiry.id} className="glass-card-premium p-4">
                <div className="flex justify-between items-start">
                  <div className="flex-1">
                    <h3 className="font-black text-lg text-gray-900 mb-2">{enquiry.name}</h3>
                    <div className="flex gap-4 mt-2 text-sm">
                      <span className="flex items-center gap-1 text-gray-600 font-semibold">
                        <Phone size={14} />
                        {enquiry.phone}
                      </span>
                      {enquiry.email && (
                        <span className="flex items-center gap-1 text-gray-600 font-semibold">
                          <Mail size={14} />
                          {enquiry.email}
                        </span>
                      )}
                      <span className="flex items-center gap-1 text-gray-600 font-semibold">
                        <Calendar size={14} />
                        {new Date(enquiry.created_at).toLocaleDateString()}
                      </span>
                      {enquiry.enquiry_type && (
                        <span className={`px-2 py-1 rounded text-xs font-bold ${
                          enquiry.enquiry_type === 'walk-in' 
                            ? 'bg-blue-100 text-blue-800' 
                            : 'bg-purple-100 text-purple-800'
                        }`}>
                          {enquiry.enquiry_type === 'walk-in' ? 'Walk-in' : 'Phone'}
                        </span>
                      )}
                      {enquiry.preferred_call_time && (
                        <span className="flex items-center gap-1 text-gray-600 font-semibold">
                          <Clock size={14} />
                          Preferred: {enquiry.preferred_call_time}
                        </span>
                      )}
                      {enquiry.assigned_counsellor && (
                        <span className="flex items-center gap-1 text-gray-600 font-semibold">
                          <User size={14} />
                          {enquiry.assigned_counsellor}
                        </span>
                      )}
                    </div>
                    {enquiry.notes && (
                      <p className="mt-2 text-sm text-gray-600 font-semibold">{enquiry.notes}</p>
                    )}
                  </div>
                  <div className="flex gap-2 ml-4">
                    <button className="btn-glass-premium text-green-700 font-bold text-xs">
                      Follow Up
                    </button>
                    <button className="btn-glass-primary font-bold text-xs">
                      Convert
                    </button>
                  </div>
                </div>
              </div>
            ))
          )}
        </div>
      </div>
    </div>
  )
}
