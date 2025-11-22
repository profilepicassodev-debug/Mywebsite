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
    if (status === "unauthenticated" || session?.user?.role !== "front_desk") {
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
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="mb-8">
          <h1 className="text-3xl font-bold">Call Assignment</h1>
          <p className="text-gray-600 dark:text-gray-400 mt-2">
            Assign enquiry calls to counsellors with preferred time
          </p>
        </div>

        {loading ? (
          <div className="text-center py-12">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-blue-500 mx-auto"></div>
          </div>
        ) : (
          <div className="space-y-4">
            {enquiries.map((enquiry) => (
              <div key={enquiry.id} className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
                <div className="flex justify-between items-start mb-4">
                  <div>
                    <h3 className="text-lg font-semibold">{enquiry.name}</h3>
                    <p className="text-sm text-gray-500">{enquiry.phone}</p>
                    <p className="text-sm text-gray-500">{enquiry.source || "N/A"}</p>
                  </div>
                  {!enquiry.assigned_counselor_id && (
                    <button
                      onClick={() => setSelectedEnquiry(enquiry.id)}
                      className="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700"
                    >
                      Assign Call
                    </button>
                  )}
                </div>

                {selectedEnquiry === enquiry.id && (
                  <div className="mt-4 p-4 bg-gray-50 dark:bg-gray-700 rounded-lg">
                    <h4 className="font-semibold mb-4">Assign to Counsellor</h4>
                    <div className="space-y-4">
                      <div>
                        <label className="block text-sm font-medium mb-2">Select Counsellor</label>
                        <select
                          value={assignmentData.counsellor_id}
                          onChange={(e) => setAssignmentData({...assignmentData, counsellor_id: e.target.value})}
                          className="w-full px-4 py-2 border rounded-lg dark:bg-gray-600"
                        >
                          <option value="">Select Counsellor</option>
                          {counsellors.map((c) => (
                            <option key={c.uid} value={c.uid}>{c.name || c.uid}</option>
                          ))}
                        </select>
                      </div>
                      <div>
                        <label className="block text-sm font-medium mb-2">Preferred Time to Call</label>
                        <input
                          type="time"
                          value={assignmentData.preferred_time}
                          onChange={(e) => setAssignmentData({...assignmentData, preferred_time: e.target.value})}
                          className="w-full px-4 py-2 border rounded-lg dark:bg-gray-600"
                        />
                      </div>
                      <div>
                        <label className="block text-sm font-medium mb-2">Notes</label>
                        <textarea
                          value={assignmentData.notes}
                          onChange={(e) => setAssignmentData({...assignmentData, notes: e.target.value})}
                          className="w-full px-4 py-2 border rounded-lg dark:bg-gray-600"
                          rows={2}
                        />
                      </div>
                      <div className="flex space-x-2">
                        <button
                          onClick={() => handleAssign(enquiry.id)}
                          className="px-4 py-2 bg-green-600 text-white rounded-lg hover:bg-green-700"
                          disabled={!assignmentData.counsellor_id}
                        >
                          Assign
                        </button>
                        <button
                          onClick={() => {
                            setSelectedEnquiry(null)
                            setAssignmentData({ counsellor_id: "", preferred_time: "", notes: "" })
                          }}
                          className="px-4 py-2 bg-gray-300 dark:bg-gray-600 rounded-lg"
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
    </div>
  )
}

