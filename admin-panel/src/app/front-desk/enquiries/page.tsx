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


  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <div className="flex items-center justify-between mb-2">
          <div className="flex items-center gap-3">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">Enquiries</h1>
            {(session?.user as any)?.location_name && (
              <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
                {(session?.user as any)?.location_name}
              </span>
            )}
          </div>
          <button
            onClick={() => router.push('/admin/enquiries/new?return=/front-desk/enquiries')}
            className="btn-glass-primary font-bold flex items-center"
          >
            <Plus size={20} className="mr-2" />
            New Enquiry
          </button>
        </div>
        <p className="text-base text-gray-600 font-semibold">Manage customer enquiries and follow-ups</p>
      </div>

      {/* Enquiries List */}
      <div className="glass-card-premium rounded-2xl border-2 border-white/60 p-6">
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
                    <button 
                      onClick={() => router.push(`/front-desk/follow-up?enquiry_id=${enquiry.id || enquiry._id}`)}
                      className="btn-glass-premium text-green-700 font-bold text-xs"
                    >
                      Follow Up
                    </button>
                    <button 
                      onClick={() => router.push(`/admin/members/new?enquiry_id=${enquiry.id || enquiry._id}&return=/front-desk/enquiries`)}
                      className="btn-glass-primary font-bold text-xs"
                    >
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
