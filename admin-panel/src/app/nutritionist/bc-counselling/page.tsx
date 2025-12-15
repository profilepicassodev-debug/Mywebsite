"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Activity, Plus, FileText } from "lucide-react"
import { format } from 'date-fns'

export default function BCCounsellingPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [counsellings, setCounsellings] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const hasCheckedRef = useRef(false)
  const hasFetchedRef = useRef(false)
  const [formData, setFormData] = useState({
    member_id: "",
    bc_data: "",
    counselling_notes: "",
    next_appointment: ""
  })

  useEffect(() => {
    if (status === "loading") {
      hasCheckedRef.current = false
      return
    }
    
    if (hasCheckedRef.current && status === "authenticated") {
      return
    }
    
    const allowedRoles = ['nutritionist', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      if (!hasCheckedRef.current) {
        hasCheckedRef.current = true
        router.push("/login")
      }
      return
    }
    
    if (status === "authenticated" && !hasFetchedRef.current) {
      hasCheckedRef.current = true
      hasFetchedRef.current = true
      setTimeout(() => {
        fetchCounsellings()
      }, 100)
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status])

  const fetchCounsellings = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await nutritionistApi.getBCCounsellingList(locationParams).catch((err: any) => {
        if (err?.response?.status === 401) {
          console.warn("⚠️ [BC COUNSELLING] 401 Unauthorized - session may have expired")
          return { data: [] }
        }
        throw err
      })
      let counsellingsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        counsellingsData = counsellingsData.filter((c: any) => c.location_id === userLocationId)
      }
      
      setCounsellings(counsellingsData)
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status !== 401) {
        toast.error(error?.response?.data?.message || "Failed to fetch BC counselling records")
      }
      setCounsellings([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Add location_id to payload
      const userLocationId = session?.user?.location_id
      const payload: any = {
        ...formData,
        bc_data: formData.bc_data ? JSON.parse(formData.bc_data) : {}
      }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await nutritionistApi.createBCCounselling(payload)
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
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex justify-between items-center mb-8">
        <div>
          <div className="flex items-center gap-3 mb-2">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">BC Counselling</h1>
            {userLocationName && (
              <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
                {userLocationName}
              </span>
            )}
          </div>
          <p className="text-base text-gray-600 font-semibold">
            Manage Body Composition counselling sessions
          </p>
        </div>
        <button
          onClick={() => setShowForm(true)}
          className="btn-glass-primary font-bold flex items-center"
        >
          <Plus className="h-4 w-4 mr-2" />
          <span>New Counselling</span>
        </button>
      </div>

      {/* Create BC Counselling Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">Create BC Counselling</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Member ID</label>
                <input
                  type="text"
                  required
                  value={formData.member_id}
                  onChange={(e) => setFormData({...formData, member_id: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Next Appointment</label>
                <input
                  type="date"
                  value={formData.next_appointment}
                  onChange={(e) => setFormData({...formData, next_appointment: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">BC Data (JSON)</label>
              <textarea
                value={formData.bc_data}
                onChange={(e) => setFormData({...formData, bc_data: e.target.value})}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                rows={4}
                placeholder='{"weight": 70, "body_fat": 15, ...}'
              />
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Counselling Notes</label>
              <textarea
                required
                value={formData.counselling_notes}
                onChange={(e) => setFormData({...formData, counselling_notes: e.target.value})}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                rows={4}
              />
            </div>
            <div className="flex space-x-2 pt-4">
              <button
                type="submit"
                className="btn-glass-primary font-bold"
              >
                Create Counselling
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

      {/* Counsellings List */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : (
        <div className="space-y-4">
          {counsellings.length === 0 ? (
            <div className="text-center py-12">
              <p className="text-gray-600 font-semibold">No BC counselling records found</p>
            </div>
          ) : (
            counsellings.map((counselling) => (
              <div key={counselling.id} className="glass-card-premium p-6">
                <div className="flex justify-between items-start mb-4">
                  <div>
                    <h3 className="text-lg font-black text-gray-900">Member: {counselling.member_id}</h3>
                    <p className="text-sm text-gray-600 font-semibold mt-1">Nutritionist: {counselling.nutritionist_id}</p>
                  </div>
                  {counselling.next_appointment && (
                    <div className="text-sm text-gray-600 font-semibold">
                      Next: {format(new Date(counselling.next_appointment), "MMM dd, yyyy")}
                    </div>
                  )}
                </div>
                <div className="mb-2">
                  <p className="text-sm font-bold text-gray-900 mb-1">Counselling Notes:</p>
                  <p className="text-gray-600 font-semibold">{counselling.counselling_notes}</p>
                </div>
                {counselling.bc_data && (
                  <div className="mt-2 p-3 glass-card-premium rounded-xl">
                    <p className="text-sm font-bold text-gray-900 mb-1">BC Data:</p>
                    <pre className="text-xs mt-1 text-gray-600 font-semibold">{JSON.stringify(counselling.bc_data, null, 2)}</pre>
                  </div>
                )}
              </div>
            ))
          )}
        </div>
      )}
    </div>
  )
}


