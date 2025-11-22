"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi } from "@/lib/services/api.service"
import { Activity, Plus, FileText } from "lucide-react"
import { format } from 'date-fns'

export default function BCCounsellingPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [counsellings, setCounsellings] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    member_id: "",
    bc_data: "",
    counselling_notes: "",
    next_appointment: ""
  })

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "nutritionist") {
      router.push("/login")
      return
    }
    fetchCounsellings()
  }, [session, status, router])

  const fetchCounsellings = async () => {
    try {
      setLoading(true)
      const response = await nutritionistApi.getBCCounselling()
      const counsellingsData = Array.isArray(response.data) ? response.data : response
      setCounsellings(counsellingsData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch BC counselling records")
      setCounsellings([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      await nutritionistApi.createBCCounselling({
        ...formData,
        bc_data: formData.bc_data ? JSON.parse(formData.bc_data) : {}
      })
      setShowForm(false)
      setFormData({ member_id: "", bc_data: "", counselling_notes: "", next_appointment: "" })
      fetchCounsellings()
      toast.success("BC counselling created successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create BC counselling")
    }
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="flex justify-between items-center mb-8">
          <div>
            <h1 className="text-3xl font-bold">BC Counselling</h1>
            <p className="text-gray-600 dark:text-gray-400 mt-2">
              Manage Body Composition counselling sessions
            </p>
          </div>
          <button
            onClick={() => setShowForm(true)}
            className="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 flex items-center space-x-2"
          >
            <Plus className="h-4 w-4" />
            <span>New Counselling</span>
          </button>
        </div>

        {showForm && (
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6 mb-6">
            <h2 className="text-xl font-semibold mb-4">Create BC Counselling</h2>
            <form onSubmit={handleSubmit} className="space-y-4">
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm font-medium mb-2">Member ID</label>
                  <input
                    type="text"
                    required
                    value={formData.member_id}
                    onChange={(e) => setFormData({...formData, member_id: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">Next Appointment</label>
                  <input
                    type="date"
                    value={formData.next_appointment}
                    onChange={(e) => setFormData({...formData, next_appointment: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
              </div>
              <div>
                <label className="block text-sm font-medium mb-2">BC Data (JSON)</label>
                <textarea
                  value={formData.bc_data}
                  onChange={(e) => setFormData({...formData, bc_data: e.target.value})}
                  className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  rows={4}
                  placeholder='{"weight": 70, "body_fat": 15, ...}'
                />
              </div>
              <div>
                <label className="block text-sm font-medium mb-2">Counselling Notes</label>
                <textarea
                  required
                  value={formData.counselling_notes}
                  onChange={(e) => setFormData({...formData, counselling_notes: e.target.value})}
                  className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  rows={4}
                />
              </div>
              <div className="flex space-x-2">
                <button
                  type="submit"
                  className="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700"
                >
                  Create Counselling
                </button>
                <button
                  type="button"
                  onClick={() => setShowForm(false)}
                  className="px-4 py-2 bg-gray-300 dark:bg-gray-600 rounded-lg"
                >
                  Cancel
                </button>
              </div>
            </form>
          </div>
        )}

        {loading ? (
          <div className="text-center py-12">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-blue-500 mx-auto"></div>
          </div>
        ) : (
          <div className="space-y-4">
            {counsellings.map((counselling) => (
              <div key={counselling.id} className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
                <div className="flex justify-between items-start mb-4">
                  <div>
                    <h3 className="text-lg font-semibold">Member: {counselling.member_id}</h3>
                    <p className="text-sm text-gray-500">Nutritionist: {counselling.nutritionist_id}</p>
                  </div>
                  {counselling.next_appointment && (
                    <div className="text-sm text-gray-500">
                      Next: {format(new Date(counselling.next_appointment), "MMM dd, yyyy")}
                    </div>
                  )}
                </div>
                <div className="mb-2">
                  <p className="text-sm font-medium">Counselling Notes:</p>
                  <p className="text-gray-600">{counselling.counselling_notes}</p>
                </div>
                {counselling.bc_data && (
                  <div className="mt-2 p-3 bg-gray-50 dark:bg-gray-700 rounded">
                    <p className="text-sm font-medium">BC Data:</p>
                    <pre className="text-xs mt-1">{JSON.stringify(counselling.bc_data, null, 2)}</pre>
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

