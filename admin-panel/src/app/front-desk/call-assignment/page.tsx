"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { frontDeskApi } from "@/lib/services/api.service"
import { Phone, Plus, User, Clock } from "lucide-react"
import { format } from 'date-fns'

export default function CallAssignmentPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [enquiries, setEnquiries] = useState<any[]>([])
  const [counsellors, setCounsellors] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [selectedEnquiry, setSelectedEnquiry] = useState<string | null>(null)
  const [assignmentData, setAssignmentData] = useState({
    counsellor_id: "",
    preferred_time: "",
    notes: ""
  })

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['front_desk', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchData()
  }, [session, status, router])

  const fetchData = async () => {
    try {
      setLoading(true)
      const [enquiriesResponse, counsellorsResponse] = await Promise.all([
        frontDeskApi.getEnquiries(),
        frontDeskApi.getCounsellors()
      ])
      const enquiriesData = Array.isArray(enquiriesResponse?.data) ? enquiriesResponse.data : (Array.isArray(enquiriesResponse) ? enquiriesResponse : [])
      const counsellorsData = Array.isArray(counsellorsResponse?.data) ? counsellorsResponse.data : (Array.isArray(counsellorsResponse) ? counsellorsResponse : [])
      setEnquiries(enquiriesData.filter((e: any) => !e.assigned_counselor_id))
      setCounsellors(counsellorsData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
      setEnquiries([])
      setCounsellors([])
    } finally {
      setLoading(false)
    }
  }

  const handleAssign = async (enquiryId: string) => {
    try {
      await frontDeskApi.updateEnquiry(enquiryId, {
        assigned_counselor_id: assignmentData.counsellor_id,
        preferred_time: assignmentData.preferred_time,
        assignment_notes: assignmentData.notes
      })
      setSelectedEnquiry(null)
      setAssignmentData({ counsellor_id: "", preferred_time: "", notes: "" })
      fetchData()
      alert("Call assigned successfully")
    } catch (error) {
      console.error("Error:", error)
      alert("Failed to assign call")
    }
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Call Assignment</h1>
        <p className="text-base text-gray-600 font-semibold">
          Assign enquiry calls to counsellors with preferred time
        </p>
      </div>

      {/* Enquiries List */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : enquiries.length === 0 ? (
        <div className="text-center py-12 glass-card-premium">
          <Phone className="h-12 w-12 text-gray-400 mx-auto mb-4" />
          <p className="text-gray-600 font-semibold">No unassigned enquiries found</p>
        </div>
      ) : (
        <div className="space-y-4">
          {enquiries.map((enquiry) => (
            <div key={enquiry.id} className="glass-card-premium p-6">
              <div className="flex justify-between items-start mb-4">
                <div>
                  <h3 className="text-lg font-black text-gray-900">{enquiry.name}</h3>
                  <p className="text-sm text-gray-600 font-semibold mt-1">{enquiry.phone}</p>
                  <p className="text-sm text-gray-600 font-semibold">{enquiry.source || "N/A"}</p>
                </div>
                {!enquiry.assigned_counselor_id && (
                  <button
                    onClick={() => setSelectedEnquiry(enquiry.id)}
                    className="btn-glass-primary font-bold"
                  >
                    Assign Call
                  </button>
                )}
              </div>

              {selectedEnquiry === enquiry.id && (
                <div className="mt-4 p-4 glass-card-premium rounded-xl">
                  <h4 className="font-black text-gray-900 mb-4">Assign to Counsellor</h4>
                  <div className="space-y-4">
                    <div>
                      <label className="block text-sm font-bold text-gray-900 mb-2">Select Counsellor</label>
                      <select
                        value={assignmentData.counsellor_id}
                        onChange={(e) => setAssignmentData({...assignmentData, counsellor_id: e.target.value})}
                        className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                      >
                        <option value="">Select Counsellor</option>
                        {counsellors.map((c) => (
                          <option key={c.uid} value={c.uid}>{c.name || c.uid}</option>
                        ))}
                      </select>
                    </div>
                    <div>
                      <label className="block text-sm font-bold text-gray-900 mb-2">Preferred Time to Call</label>
                      <input
                        type="time"
                        value={assignmentData.preferred_time}
                        onChange={(e) => setAssignmentData({...assignmentData, preferred_time: e.target.value})}
                        className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                      />
                    </div>
                    <div>
                      <label className="block text-sm font-bold text-gray-900 mb-2">Notes</label>
                      <textarea
                        value={assignmentData.notes}
                        onChange={(e) => setAssignmentData({...assignmentData, notes: e.target.value})}
                        className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                        rows={2}
                      />
                    </div>
                    <div className="flex space-x-2 pt-2">
                      <button
                        onClick={() => handleAssign(enquiry.id)}
                        className="btn-glass-success font-bold"
                        disabled={!assignmentData.counsellor_id}
                      >
                        Assign
                      </button>
                      <button
                        onClick={() => {
                          setSelectedEnquiry(null)
                          setAssignmentData({ counsellor_id: "", preferred_time: "", notes: "" })
                        }}
                        className="btn-glass-premium text-gray-700 font-bold px-6"
                      >
                        Cancel
                      </button>
                    </div>
                  </div>
                </div>
              )}
            </div>
          ))}
        </div>
      )}
    </div>
  )
}

