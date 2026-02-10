"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { ptManagerApi } from "@/lib/services/api.service"
import { Target, Plus, Edit, Trash2, Calendar, TrendingUp, DollarSign } from "lucide-react"
import { format } from "date-fns"

export default function MassageTargetsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [targets, setTargets] = useState<any[]>([])
  const [therapists, setTherapists] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [editingTarget, setEditingTarget] = useState<any>(null)
  const [formData, setFormData] = useState({
    therapist_id: "",
    target_month: new Date().getMonth() + 1,
    target_year: new Date().getFullYear(),
    target_sessions: "",
    target_revenue: "",
    actual_sessions: "",
    actual_revenue: ""
  })

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['pt_manager', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchData()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status])

  const fetchData = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [targetsResponse, therapistsResponse] = await Promise.all([
        ptManagerApi.getMassageTargets(locationParams).catch(() => []),
        ptManagerApi.getMassageTherapists(locationParams).catch(() => [])
      ])
      
      const targetsData = Array.isArray(targetsResponse) ? targetsResponse : (Array.isArray(targetsResponse?.data) ? targetsResponse.data : [])
      const therapistsData = Array.isArray(therapistsResponse) ? therapistsResponse : (Array.isArray(therapistsResponse?.data) ? therapistsResponse.data : [])
      
      setTargets(targetsData)
      setTherapists(therapistsData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
      setTargets([])
      setTherapists([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      const userLocationId = session?.user?.location_id
      const payload: any = {
        therapist_id: formData.therapist_id,
        target_month: formData.target_month,
        target_year: formData.target_year,
        target_sessions: parseInt(formData.target_sessions) || 0,
        target_revenue: formData.target_revenue ? parseFloat(formData.target_revenue) : null,
        actual_sessions: formData.actual_sessions ? parseInt(formData.actual_sessions) : 0,
        actual_revenue: formData.actual_revenue ? parseFloat(formData.actual_revenue) : 0
      }
      if (userLocationId) {
        payload.location_id = userLocationId
      }

      if (editingTarget) {
        await ptManagerApi.updateMassageTarget(editingTarget.id || editingTarget._id, payload)
        toast.success("Target updated successfully")
      } else {
        await ptManagerApi.createMassageTarget(payload)
        toast.success("Target created successfully")
      }
      
      setShowForm(false)
      setEditingTarget(null)
      setFormData({
        therapist_id: "",
        target_month: new Date().getMonth() + 1,
        target_year: new Date().getFullYear(),
        target_sessions: "",
        target_revenue: "",
        actual_sessions: "",
        actual_revenue: ""
      })
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to save target")
    }
  }

  const handleEdit = (target: any) => {
    setEditingTarget(target)
    setFormData({
      therapist_id: target.therapist_id || "",
      target_month: target.target_month || new Date().getMonth() + 1,
      target_year: target.target_year || new Date().getFullYear(),
      target_sessions: target.target_sessions?.toString() || "",
      target_revenue: target.target_revenue?.toString() || "",
      actual_sessions: target.actual_sessions?.toString() || "",
      actual_revenue: target.actual_revenue?.toString() || ""
    })
    setShowForm(true)
  }

  const handleDelete = async (target: any) => {
    if (!confirm("Are you sure you want to delete this target?")) return
    try {
      await ptManagerApi.deleteMassageTarget(target.id || target._id)
      toast.success("Target deleted successfully")
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to delete target")
    }
  }

  const getTherapistName = (therapistId: string) => {
    const therapist = therapists.find((t: any) => (t.id || t._id) === therapistId)
    return therapist?.name || "Unknown Therapist"
  }

  const getProgressPercentage = (actual: number, target: number) => {
    if (!target || target === 0) return 0
    return Math.min((actual / target) * 100, 100)
  }

  const months = [
    "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December"
  ]

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl sm:text-3xl font-black text-gray-900">Massage Targets</h1>
          <p className="text-sm sm:text-base text-gray-600 font-semibold mt-1">
            Set and track monthly targets for massage therapists
          </p>
        </div>
        <button
          onClick={() => {
            setEditingTarget(null)
            setFormData({
              therapist_id: "",
              target_month: new Date().getMonth() + 1,
              target_year: new Date().getFullYear(),
              target_sessions: "",
              target_revenue: "",
              actual_sessions: "",
              actual_revenue: ""
            })
            setShowForm(true)
          }}
          className="btn-glass-primary flex items-center gap-2"
        >
          <Plus className="h-4 w-4" />
          <span>New Target</span>
        </button>
      </div>

      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">
            {editingTarget ? "Edit Target" : "Create New Target"}
          </h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-700 mb-2">Therapist *</label>
                <select
                  required
                  value={formData.therapist_id}
                  onChange={(e) => setFormData({...formData, therapist_id: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="">Select Therapist</option>
                  {therapists.map((therapist: any) => (
                    <option key={therapist.id || therapist._id} value={therapist.id || therapist._id}>
                      {therapist.name}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-700 mb-2">Month *</label>
                <select
                  required
                  value={formData.target_month}
                  onChange={(e) => setFormData({...formData, target_month: parseInt(e.target.value)})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  {months.map((month, index) => (
                    <option key={index + 1} value={index + 1}>
                      {month}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-700 mb-2">Year *</label>
                <input
                  type="number"
                  required
                  value={formData.target_year}
                  onChange={(e) => setFormData({...formData, target_year: parseInt(e.target.value)})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  min="2020"
                  max="2100"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-700 mb-2">Target Sessions *</label>
                <input
                  type="number"
                  required
                  min="0"
                  value={formData.target_sessions}
                  onChange={(e) => setFormData({...formData, target_sessions: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="0"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-700 mb-2">Target Revenue (₹)</label>
                <input
                  type="number"
                  step="0.01"
                  value={formData.target_revenue}
                  onChange={(e) => setFormData({...formData, target_revenue: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="0.00"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-700 mb-2">Actual Sessions</label>
                <input
                  type="number"
                  min="0"
                  value={formData.actual_sessions}
                  onChange={(e) => setFormData({...formData, actual_sessions: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="0"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-700 mb-2">Actual Revenue (₹)</label>
                <input
                  type="number"
                  step="0.01"
                  value={formData.actual_revenue}
                  onChange={(e) => setFormData({...formData, actual_revenue: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="0.00"
                />
              </div>
            </div>
            <div className="flex gap-2">
              <button type="submit" className="btn-glass-primary">
                {editingTarget ? "Update" : "Create"} Target
              </button>
              <button
                type="button"
                onClick={() => {
                  setShowForm(false)
                  setEditingTarget(null)
                }}
                className="btn-glass-secondary"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {loading ? (
        <div className="text-center py-12">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-brand-light-blue mx-auto"></div>
        </div>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-6">
          {targets.map((target: any) => {
            const sessionsProgress = getProgressPercentage(target.actual_sessions || 0, target.target_sessions || 0)
            const revenueProgress = getProgressPercentage(target.actual_revenue || 0, target.target_revenue || 1)
            const targetMonth = months[target.target_month - 1]
            
            return (
              <div key={target.id || target._id} className="glass-card-premium p-6">
                <div className="flex items-start justify-between mb-4">
                  <div className="flex-1">
                    <h3 className="text-lg font-black text-gray-900 mb-1">
                      {getTherapistName(target.therapist_id)}
                    </h3>
                    <div className="flex items-center gap-2 text-sm text-gray-600">
                      <Calendar className="h-4 w-4" />
                      <span>{targetMonth} {target.target_year}</span>
                    </div>
                  </div>
                  <div className="flex gap-2">
                    <button
                      onClick={() => handleEdit(target)}
                      className="p-2 hover:bg-white/20 rounded-lg transition-colors"
                    >
                      <Edit className="h-4 w-4 text-brand-light-blue" />
                    </button>
                    <button
                      onClick={() => handleDelete(target)}
                      className="p-2 hover:bg-white/20 rounded-lg transition-colors"
                    >
                      <Trash2 className="h-4 w-4 text-red-500" />
                    </button>
                  </div>
                </div>
                
                <div className="space-y-3 mb-4">
                  <div>
                    <div className="flex items-center justify-between text-sm mb-1">
                      <span className="text-gray-600 font-semibold">Sessions:</span>
                      <span className="font-black text-gray-900">
                        {target.actual_sessions || 0} / {target.target_sessions || 0}
                      </span>
                    </div>
                    <div className="w-full bg-gray-200 rounded-full h-2">
                      <div
                        className={`h-2 rounded-full transition-all ${
                          sessionsProgress >= 100 ? 'bg-green-500' : sessionsProgress >= 75 ? 'bg-blue-500' : sessionsProgress >= 50 ? 'bg-yellow-500' : 'bg-red-500'
                        }`}
                        style={{ width: `${sessionsProgress}%` }}
                      ></div>
                    </div>
                    <div className="text-xs text-gray-600 font-bold mt-1">
                      {sessionsProgress.toFixed(1)}% of target
                    </div>
                  </div>
                  
                  {target.target_revenue && (
                    <div>
                      <div className="flex items-center justify-between text-sm mb-1">
                        <span className="text-gray-600 font-semibold">Revenue:</span>
                        <span className="font-black text-gray-900">
                          ₹{(target.actual_revenue || 0).toFixed(2)} / ₹{target.target_revenue.toFixed(2)}
                        </span>
                      </div>
                      <div className="w-full bg-gray-200 rounded-full h-2">
                        <div
                          className={`h-2 rounded-full transition-all ${
                            revenueProgress >= 100 ? 'bg-green-500' : revenueProgress >= 75 ? 'bg-blue-500' : revenueProgress >= 50 ? 'bg-yellow-500' : 'bg-red-500'
                          }`}
                          style={{ width: `${revenueProgress}%` }}
                        ></div>
                      </div>
                      <div className="text-xs text-gray-600 font-bold mt-1">
                        {revenueProgress.toFixed(1)}% of target
                      </div>
                    </div>
                  )}
                </div>
              </div>
            )
          })}
          {targets.length === 0 && (
            <div className="col-span-full text-center py-12 text-gray-500">
              No targets found. Create your first target!
            </div>
          )}
        </div>
      )}
    </div>
  )
}
