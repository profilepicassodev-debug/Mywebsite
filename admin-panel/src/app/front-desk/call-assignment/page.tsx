"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { frontDeskApi, staffApi } from "@/lib/services/api.service"
import { Phone, Plus, User, Clock } from "lucide-react"
import { format } from 'date-fns'

export default function CallAssignmentPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [enquiries, setEnquiries] = useState<any[]>([])
  const [frontDeskEmployees, setFrontDeskEmployees] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [selectedEnquiry, setSelectedEnquiry] = useState<string | null>(null)
  const [assignmentData, setAssignmentData] = useState({
    front_desk_employee_id: "",
    preferred_time: "",
    notes: ""
  })

  useEffect(() => {
    if (status === "loading") return
    // Only operations manager, admin, and superadmin can assign calls
    const allowedRoles = ['operations', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchData()
  }, [session, status, router])

  const fetchData = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      // Fetch enquiries and front desk employees
      const [enquiriesResponse, staffResponse] = await Promise.all([
        frontDeskApi.getEnquiries(locationParams),
        staffApi.getAll({ role: 'front_desk', status: 'active', ...locationParams })
      ])
      let enquiriesData = Array.isArray(enquiriesResponse?.data) ? enquiriesResponse.data : (Array.isArray(enquiriesResponse) ? enquiriesResponse : [])
      let staffData = Array.isArray(staffResponse?.data) ? staffResponse.data : (Array.isArray(staffResponse) ? staffResponse : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        enquiriesData = enquiriesData.filter((e: any) => e.location_id === userLocationId)
        staffData = staffData.filter((s: any) => s.location_id === userLocationId)
      }
      
      // Filter enquiries that haven't been assigned to a front desk employee
      setEnquiries(enquiriesData.filter((e: any) => !e.assigned_to_front_desk_id && !e.assigned_counselor_id))
      setFrontDeskEmployees(staffData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
      setEnquiries([])
      setFrontDeskEmployees([])
    } finally {
      setLoading(false)
    }
  }

  const handleAssign = async (enquiryId: string) => {
    try {
      if (!assignmentData.front_desk_employee_id) {
        toast.error("Please select a front desk employee")
        return
      }
      
      const userLocationId = session?.user?.location_id
      await frontDeskApi.updateEnquiry(enquiryId, {
        assigned_to_front_desk_id: assignmentData.front_desk_employee_id,
        preferred_time: assignmentData.preferred_time,
        assignment_notes: assignmentData.notes,
        assigned_by: session?.user?.id,
        assigned_at: new Date().toISOString(),
        ...(userLocationId && { location_id: userLocationId })
      })
      setSelectedEnquiry(null)
      setAssignmentData({ front_desk_employee_id: "", preferred_time: "", notes: "" })
      fetchData()
      toast.success("Call assigned successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to assign call")
    }
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Call Assignment</h1>
        <p className="text-base text-gray-600 font-semibold">
          Assign enquiry calls to front desk employees with preferred time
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
                {!enquiry.assigned_to_front_desk_id && !enquiry.assigned_counselor_id && (
                  <button
                    onClick={() => setSelectedEnquiry(enquiry.id)}
                    className="btn-glass-primary font-bold"
                  >
                    Assign Call
                  </button>
                )}
              </div>

              {selectedEnquiry === enquiry.id && (
                <div className="mt-4 p-4 bg-white rounded-xl border-2 border-gray-300 shadow-lg">
                  <h4 className="font-black text-gray-900 mb-4">Assign to Front Desk Employee</h4>
                  <div className="space-y-4">
                    <div>
                      <label className="block text-sm font-bold text-gray-900 mb-2">Select Front Desk Employee *</label>
                      <select
                        value={assignmentData.front_desk_employee_id}
                        onChange={(e) => setAssignmentData({...assignmentData, front_desk_employee_id: e.target.value})}
                        className="w-full px-4 py-2.5 rounded-xl font-medium bg-white border-2 border-gray-300 text-gray-900 focus:border-[#87CEEB] focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20"
                        required
                      >
                        <option value="" className="text-gray-900 bg-white">Select Front Desk Employee</option>
                        {frontDeskEmployees.map((emp) => (
                          <option key={emp.id || emp._id} value={emp.id || emp._id} className="text-gray-900 bg-white">
                            {emp.name || emp.first_name} {emp.last_name || ''} ({emp.email || emp.phone || 'N/A'})
                          </option>
                        ))}
                      </select>
                    </div>
                    <div>
                      <label className="block text-sm font-bold text-gray-900 mb-2">Preferred Time to Call</label>
                      <input
                        type="time"
                        value={assignmentData.preferred_time}
                        onChange={(e) => setAssignmentData({...assignmentData, preferred_time: e.target.value})}
                        className="w-full px-4 py-2.5 rounded-xl font-medium bg-white border-2 border-gray-300 text-gray-900 focus:border-[#87CEEB] focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20"
                      />
                    </div>
                    <div>
                      <label className="block text-sm font-bold text-gray-900 mb-2">Notes</label>
                      <textarea
                        value={assignmentData.notes}
                        onChange={(e) => setAssignmentData({...assignmentData, notes: e.target.value})}
                        className="w-full px-4 py-2.5 rounded-xl font-medium bg-white border-2 border-gray-300 text-gray-900 placeholder-gray-500 focus:border-[#87CEEB] focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20"
                        rows={2}
                        placeholder="Assignment notes..."
                      />
                    </div>
                    <div className="flex space-x-2 pt-2">
                      <button
                        onClick={() => handleAssign(enquiry.id)}
                        className="btn-glass-success font-bold"
                        disabled={!assignmentData.front_desk_employee_id}
                      >
                        Assign
                      </button>
                      <button
                        onClick={() => {
                          setSelectedEnquiry(null)
                          setAssignmentData({ front_desk_employee_id: "", preferred_time: "", notes: "" })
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

