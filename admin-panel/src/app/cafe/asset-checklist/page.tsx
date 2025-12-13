"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { cafeApi } from "@/lib/services/api.service"
import { ClipboardCheck, Plus, CheckCircle } from "lucide-react"
import { format } from 'date-fns'

export default function AssetChecklistPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [checklists, setChecklists] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    checklist_date: new Date().toISOString().split('T')[0],
    assets: [""],
    completed_by: "",
    notes: ""
  })
  const hasCheckedRef = useRef(false)
  const hasFetchedRef = useRef(false)

  useEffect(() => {
    if (status === "loading") {
      hasCheckedRef.current = false
      return
    }
    
    if (hasCheckedRef.current && status === "authenticated") {
      return
    }
    
    const allowedRoles = ['cafe', 'admin', 'super_admin', 'superadmin']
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
      fetchChecklists()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status]) // Only depend on status

  const fetchChecklists = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (cafe users are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await cafeApi.getAssetChecklist(locationParams)
      let checklistsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        checklistsData = checklistsData.filter((c: any) => c.location_id === userLocationId)
      }
      
      setChecklists(checklistsData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch checklists")
      setChecklists([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Get user's location_id to include in the payload
      const userLocationId = session?.user?.location_id || null
      const payload = userLocationId ? { ...formData, location_id: userLocationId } : formData
      
      await cafeApi.createAssetChecklist(payload)
      setShowForm(false)
      setFormData({ checklist_date: new Date().toISOString().split('T')[0], assets: [""], completed_by: "", notes: "" })
      fetchChecklists()
      toast.success("Asset checklist created successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create asset checklist")
    }
  }

  const addAsset = () => {
    setFormData({...formData, assets: [...formData.assets, ""]})
  }

  const updateAsset = (index: number, value: string) => {
    const newAssets = [...formData.assets]
    newAssets[index] = value
    setFormData({...formData, assets: newAssets})
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex justify-between items-center mb-8">
        <div>
          <div className="flex items-center gap-3 mb-2">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">Asset Checklist</h1>
            {(session?.user as any)?.location_name && (
              <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
                {(session?.user as any)?.location_name}
              </span>
            )}
          </div>
          <p className="text-base text-gray-600 font-semibold">
            Manage cafe asset inventory and checklist
          </p>
        </div>
        <button
          onClick={() => setShowForm(true)}
          className="btn-glass-primary font-bold flex items-center"
        >
          <Plus className="h-4 w-4 mr-2" />
          <span>Create Checklist</span>
        </button>
      </div>

      {/* Create Asset Checklist Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">Create Asset Checklist</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Checklist Date</label>
                <input
                  type="date"
                  required
                  value={formData.checklist_date}
                  onChange={(e) => setFormData({...formData, checklist_date: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Completed By</label>
                <input
                  type="text"
                  required
                  value={formData.completed_by}
                  onChange={(e) => setFormData({...formData, completed_by: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Assets</label>
              {formData.assets.map((asset, index) => (
                <div key={index} className="flex space-x-2 mb-2">
                  <input
                    type="text"
                    value={asset}
                    onChange={(e) => updateAsset(index, e.target.value)}
                    placeholder={`Asset ${index + 1}`}
                    className="glass-input flex-1 px-4 py-2.5 rounded-xl font-medium"
                  />
                </div>
              ))}
              <button
                type="button"
                onClick={addAsset}
                className="btn-glass-premium text-gray-700 font-bold text-sm mt-2"
              >
                + Add Asset
              </button>
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Notes</label>
              <textarea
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
              >
                Create Checklist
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

      {/* Checklists List */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : checklists.length === 0 ? (
        <div className="text-center py-12 glass-card-premium">
          <ClipboardCheck className="h-12 w-12 text-gray-400 mx-auto mb-4" />
          <p className="text-gray-600 font-semibold">No asset checklists found</p>
        </div>
      ) : (
        <div className="space-y-4">
          {checklists.map((checklist) => (
            <div key={checklist.id} className="glass-card-premium p-6">
              <div className="flex justify-between items-start mb-4">
                <div>
                  <h3 className="text-lg font-black text-gray-900">
                    {checklist.checklist_date && format(new Date(checklist.checklist_date), "MMM dd, yyyy")}
                  </h3>
                  <p className="text-sm text-gray-600 font-semibold mt-1">Completed by: {checklist.completed_by}</p>
                </div>
                <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                  <CheckCircle className="h-6 w-6 text-[#10B981]" />
                </div>
              </div>
              <div className="space-y-2">
                {checklist.assets && checklist.assets.map((asset: string, index: number) => (
                  <div key={index} className="flex items-center space-x-2 glass-card-premium p-2">
                    <CheckCircle className="h-4 w-4 text-[#10B981]" />
                    <span className="text-sm font-semibold text-gray-900">{asset}</span>
                  </div>
                ))}
              </div>
              {checklist.notes && (
                <div className="mt-4 p-3 glass-card-premium rounded-xl">
                  <p className="text-sm text-gray-600 font-semibold">{checklist.notes}</p>
                </div>
              )}
            </div>
          ))}
        </div>
      )}
    </div>
  )
}

