"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { frontDeskApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { PageContainer, PageHeader, Section } from "@/components/layout/PageContainer"
import { GlassButton } from "@/components/ui/GlassButton"
import { Phone, Plus, Sun, Moon, ArrowRightLeft, Filter } from "lucide-react"
import { format } from "date-fns"

export default function PhoneEnquiryProcessPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [enquiries, setEnquiries] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [filter, setFilter] = useState<'all' | 'morning' | 'evening' | 'transferred'>('all')
  const [formData, setFormData] = useState({
    name: "",
    phone: "",
    email: "",
    enquiry_type: "phone",
    shift: "morning",
    enquiry_date: format(new Date(), 'yyyy-MM-dd'),
    preferred_call_time: "",
    notes: ""
  })

  const fetchEnquiries = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId, type: 'phone' } : { type: 'phone' }
      const response = await frontDeskApi.getEnquiries(locationParams)
      let enquiriesData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Client-side filtering as fallback
      if (userLocationId) {
        enquiriesData = enquiriesData.filter((e: any) => e.location_id === userLocationId)
      }
      
      setEnquiries(enquiriesData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch enquiries")
      setEnquiries([])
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
    fetchEnquiries()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Add location_id to payload
      const userLocationId = session?.user?.location_id
      const payload: any = { ...formData }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await frontDeskApi.createEnquiry(payload)
      toast.success("Phone enquiry created successfully")
      setShowForm(false)
      setFormData({
        name: "",
        phone: "",
        email: "",
        enquiry_type: "phone",
        shift: "morning",
        enquiry_date: format(new Date(), 'yyyy-MM-dd'),
        preferred_call_time: "",
        notes: ""
      })
      fetchEnquiries()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create enquiry")
    }
  }

  const handleTransfer = async (enquiryId: string, toShift: 'morning' | 'evening') => {
    try {
      const userLocationId = session?.user?.location_id
      const updateData: any = {
        shift: toShift,
        transferred: true,
        transferred_at: new Date().toISOString()
      }
      if (userLocationId) {
        updateData.location_id = userLocationId
      }
      
      await frontDeskApi.updateEnquiry(enquiryId, updateData)
      toast.success(`Enquiry transferred to ${toShift} shift`)
      fetchEnquiries()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to transfer enquiry")
    }
  }

  const filteredEnquiries = enquiries.filter((enquiry: any) => {
    if (filter === 'all') return true
    if (filter === 'transferred') return enquiry.transferred === true
    return enquiry.shift === filter
  })

  const stats = {
    morning: enquiries.filter((e: any) => e.shift === 'morning').length,
    evening: enquiries.filter((e: any) => e.shift === 'evening').length,
    transferred: enquiries.filter((e: any) => e.transferred === true).length
  }

  return (
    <PageContainer
      title="Phone Enquiry Process"
      subtitle="Manage phone enquiries with morning/evening shift handling"
      actions={
        <GlassButton onClick={() => setShowForm(!showForm)}>
          <Plus className="h-4 w-4 mr-2" />
          {showForm ? 'Cancel' : 'New Enquiry'}
        </GlassButton>
      }
    >
      <div className="grid grid-cols-1 md:grid-cols-3 gap-4 mb-6">
        <div className="glass-card-strong p-4">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm text-white/70">Morning</p>
              <p className="text-2xl font-bold text-white">{stats.morning}</p>
            </div>
            <Sun className="h-8 w-8 text-yellow-400" />
          </div>
        </div>
        <div className="glass-card-strong p-4">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm text-white/70">Evening</p>
              <p className="text-2xl font-bold text-white">{stats.evening}</p>
            </div>
            <Moon className="h-8 w-8 text-blue-400" />
          </div>
        </div>
        <div className="glass-card-strong p-4">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm text-white/70">Transferred</p>
              <p className="text-2xl font-bold text-white">{stats.transferred}</p>
            </div>
            <ArrowRightLeft className="h-8 w-8 text-purple-400" />
          </div>
        </div>
      </div>

      <div className="flex gap-2 mb-6 overflow-x-auto">
        {(['all', 'morning', 'evening', 'transferred'] as const).map((f) => (
          <button
            key={f}
            onClick={() => setFilter(f)}
            className={`px-4 py-2 rounded-lg whitespace-nowrap ${
              filter === f
                ? 'glass-card-strong text-brand-light-blue font-semibold'
                : 'glass-card text-white/70 hover:text-white'
            }`}
          >
            {f.charAt(0).toUpperCase() + f.slice(1)}
          </button>
        ))}
      </div>

      {showForm && (
        <Section className="mb-6">
          <div className="bg-white rounded-2xl border-2 border-gray-300 p-6 shadow-lg">
            <h2 className="text-xl font-black text-gray-900 mb-6">New Phone Enquiry</h2>
            <form onSubmit={handleSubmit} className="space-y-4">
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Name *</label>
                  <input
                    type="text"
                    required
                    value={formData.name}
                    onChange={(e) => setFormData({...formData, name: e.target.value})}
                    className="w-full px-4 py-2.5 rounded-xl font-medium bg-white border-2 border-gray-300 text-gray-900 placeholder-gray-500 focus:border-[#87CEEB] focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20"
                    placeholder="Enter name"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Phone *</label>
                  <input
                    type="tel"
                    required
                    value={formData.phone}
                    onChange={(e) => setFormData({...formData, phone: e.target.value})}
                    className="w-full px-4 py-2.5 rounded-xl font-medium bg-white border-2 border-gray-300 text-gray-900 placeholder-gray-500 focus:border-[#87CEEB] focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20"
                    placeholder="Enter phone number"
                  />
                </div>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Email</label>
                <input
                  type="email"
                  value={formData.email}
                  onChange={(e) => setFormData({...formData, email: e.target.value})}
                  className="w-full px-4 py-2.5 rounded-xl font-medium bg-white border-2 border-gray-300 text-gray-900 placeholder-gray-500 focus:border-[#87CEEB] focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20"
                  placeholder="Enter email"
                />
              </div>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Shift *</label>
                  <select
                    required
                    value={formData.shift}
                    onChange={(e) => setFormData({...formData, shift: e.target.value as 'morning' | 'evening'})}
                    className="w-full px-4 py-2.5 rounded-xl font-medium bg-white border-2 border-gray-300 text-gray-900 focus:border-[#87CEEB] focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20"
                  >
                    <option value="morning" className="text-gray-900 bg-white">Morning Shift</option>
                    <option value="evening" className="text-gray-900 bg-white">Evening Shift</option>
                  </select>
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Enquiry Date *</label>
                  <input
                    type="date"
                    required
                    value={formData.enquiry_date}
                    onChange={(e) => setFormData({...formData, enquiry_date: e.target.value})}
                    className="w-full px-4 py-2.5 rounded-xl font-medium bg-white border-2 border-gray-300 text-gray-900 focus:border-[#87CEEB] focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20"
                  />
                </div>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Preferred Call Time</label>
                <input
                  type="time"
                  value={formData.preferred_call_time}
                  onChange={(e) => setFormData({...formData, preferred_call_time: e.target.value})}
                  className="w-full px-4 py-2.5 rounded-xl font-medium bg-white border-2 border-gray-300 text-gray-900 focus:border-[#87CEEB] focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Notes</label>
                <textarea
                  value={formData.notes}
                  onChange={(e) => setFormData({...formData, notes: e.target.value})}
                  className="w-full px-4 py-2.5 rounded-xl font-medium bg-white border-2 border-gray-300 text-gray-900 placeholder-gray-500 focus:border-[#87CEEB] focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20"
                  rows={3}
                  placeholder="Enter notes"
                />
              </div>
              <div className="flex gap-3">
                <button type="submit" className="btn-glass-primary font-bold">Create</button>
                <button type="button" onClick={() => setShowForm(false)} className="btn-glass-premium font-bold">
                  Cancel
                </button>
              </div>
            </form>
          </div>
        </Section>
      )}

      <Section title="Phone Enquiries">
        {loading ? (
          <div className="text-center py-12">
            <div className="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-white"></div>
          </div>
        ) : filteredEnquiries.length === 0 ? (
          <div className="glass-card-premium p-12 text-center rounded-2xl border-2 border-white/60">
            <Phone className="h-16 w-16 mx-auto mb-4 text-gray-400" />
            <p className="text-gray-600 font-semibold">No enquiries found</p>
          </div>
        ) : (
          <div className="grid gap-4">
            {filteredEnquiries.map((enquiry: any) => (
              <div key={enquiry.id || enquiry._id} className="glass-card-premium p-6 rounded-xl border-2 border-white/50 hover:border-[#87CEEB]/50 transition-all">
                <div className="flex items-start justify-between">
                  <div className="flex items-start space-x-4">
                    <div className={`p-3 rounded-xl ${
                      enquiry.shift === 'morning' ? 'bg-yellow-400/20' : 'bg-blue-400/20'
                    }`}>
                      {enquiry.shift === 'morning' ? (
                        <Sun className="h-6 w-6 text-yellow-400" />
                      ) : (
                        <Moon className="h-6 w-6 text-blue-400" />
                      )}
                    </div>
                    <div>
                      <h3 className="text-lg font-black text-gray-900 mb-1">{enquiry.name}</h3>
                      <p className="text-sm text-gray-600 font-semibold mb-2">{enquiry.phone}</p>
                      <div className="flex flex-wrap gap-4 text-sm">
                        <span className="text-gray-900 font-bold">
                          Date: {enquiry.enquiry_date ? format(new Date(enquiry.enquiry_date), 'dd MMM yyyy') : 'N/A'}
                        </span>
                        {enquiry.preferred_call_time && (
                          <span className="text-gray-900 font-bold">Preferred: {enquiry.preferred_call_time}</span>
                        )}
                      </div>
                      {enquiry.notes && (
                        <p className="text-sm text-gray-600 font-semibold mt-2">{enquiry.notes}</p>
                      )}
                    </div>
                  </div>
                  <div className="flex flex-col items-end gap-2">
                    <span className={`px-3 py-1 rounded-full text-xs font-semibold ${
                      enquiry.shift === 'morning' 
                        ? 'bg-yellow-400/20 text-yellow-400' 
                        : 'bg-blue-400/20 text-blue-400'
                    }`}>
                      {enquiry.shift.toUpperCase()}
                    </span>
                    {enquiry.transferred && (
                      <span className="px-3 py-1 rounded-full text-xs font-semibold bg-purple-400/20 text-purple-400">
                        TRANSFERRED
                      </span>
                    )}
                    {!enquiry.transferred && (
                      <GlassButton
                        variant="secondary"
                        size="sm"
                        onClick={() => handleTransfer(enquiry.id || enquiry._id, enquiry.shift === 'morning' ? 'evening' : 'morning')}
                      >
                        <ArrowRightLeft className="h-4 w-4 mr-1" />
                        Transfer to {enquiry.shift === 'morning' ? 'Evening' : 'Morning'}
                      </GlassButton>
                    )}
                  </div>
                </div>
              </div>
            ))}
          </div>
        )}
      </Section>
    </PageContainer>
  )
}

