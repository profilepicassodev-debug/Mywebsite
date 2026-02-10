"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { ptManagerApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Target, Plus, TrendingUp, MapPin } from "lucide-react"
import { format } from 'date-fns'

export default function PTTargetsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [targets, setTargets] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    trainer_id: "",
    target_month: new Date().getMonth() + 1,
    target_year: new Date().getFullYear(),
    target: "",
    achieved: "0"
  })

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['pt_manager', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchTargets()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const fetchTargets = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      const response = await ptManagerApi.getTargets(locationParams)
      let targetsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Client-side filtering as fallback
      if (userLocationId) {
        targetsData = targetsData.filter((t: any) => t.location_id === userLocationId)
      }
      
      setTargets(targetsData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch targets")
      setTargets([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Add location_id to payload
      const userLocationId = session?.user?.location_id
      const payload: any = { ...formData }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await ptManagerApi.createTarget(payload)
      setShowForm(false)
      setFormData({ trainer_id: "", target_month: new Date().getMonth() + 1, target_year: new Date().getFullYear(), target: "", achieved: "0" })
      fetchTargets()
      toast.success("PT target created successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create PT target")
    }
  }

  return (
    <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">PT Targets</h1>
            {userLocationName && (
              <span className="glass-badge flex items-center gap-1.5 px-2 sm:px-3 py-1 rounded-lg sm:rounded-full text-xs sm:text-sm font-bold w-fit">
                <MapPin size={12} className="sm:w-3.5 sm:h-3.5 text-gray-600" />
                <span className="text-gray-900 truncate">{userLocationName}</span>
              </span>
            )}
          </div>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Manage Personal Training targets for trainers
          </p>
        </div>
        <button
          onClick={() => setShowForm(true)}
          className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
        >
          <Plus className="h-4 w-4 mr-2" />
          Set Target
        </button>
      </div>

        {showForm && (
          <div className="glass-card-premium p-4 sm:p-6 mb-4 sm:mb-6">
            <h2 className="text-lg sm:text-xl font-black text-gray-900 mb-3 sm:mb-4">Set PT Target</h2>
            <form onSubmit={handleSubmit} className="space-y-3 sm:space-y-4 relative">
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Trainer ID</label>
                  <input
                    type="text"
                    required
                    value={formData.trainer_id}
                    onChange={(e) => setFormData({...formData, trainer_id: e.target.value})}
                    className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Target</label>
                  <input
                    type="number"
                    required
                    value={formData.target}
                    onChange={(e) => setFormData({...formData, target: e.target.value})}
                    className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  />
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Month</label>
                  <select
                    value={formData.target_month}
                    onChange={(e) => setFormData({...formData, target_month: parseInt(e.target.value)})}
                    className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  >
                    {Array.from({ length: 12 }, (_, i) => i + 1).map((month) => (
                      <option key={month} value={month}>
                        {format(new Date(2000, month - 1, 1), "MMMM")}
                      </option>
                    ))}
                  </select>
                </div>
                <div>
                  <label className="block text-sm font-bold text-gray-900 mb-2">Year</label>
                  <select
                    value={formData.target_year}
                    onChange={(e) => setFormData({...formData, target_year: parseInt(e.target.value)})}
                    className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  >
                    {Array.from({ length: 3 }, (_, i) => new Date().getFullYear() - 1 + i).map((year) => (
                      <option key={year} value={year}>
                        {year}
                      </option>
                    ))}
                  </select>
                </div>
              </div>
              <div className="flex flex-col sm:flex-row gap-2 sm:space-x-2">
                <button
                  type="submit"
                  className="btn-glass-primary font-bold w-full sm:w-auto px-4 sm:px-6 py-2 sm:py-3 text-sm sm:text-base"
                >
                  Set Target
                </button>
                <button
                  type="button"
                  onClick={() => setShowForm(false)}
                  className="btn-glass-secondary font-bold w-full sm:w-auto px-4 sm:px-6 py-2 sm:py-3 text-sm sm:text-base"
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
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            {targets.map((target) => {
              const percentage = (parseFloat(target.achieved || 0) / parseFloat(target.target || 1)) * 100
              return (
                <div key={target.id} className="glass-card-modern rounded-2xl p-6">
                  <div className="flex items-center justify-between mb-4">
                    <div>
                      <h3 className="text-lg font-semibold">Trainer: {target.trainer_id}</h3>
                      <p className="text-sm text-gray-500">
                        {format(new Date(target.target_year || new Date().getFullYear(), (target.target_month || 1) - 1, 1), "MMMM yyyy")}
                      </p>
                    </div>
                    <Target className="h-8 w-8 text-brand-light-blue" />
                  </div>
                  <div className="mb-4">
                    <div className="flex justify-between mb-2">
                      <span className="text-sm text-gray-600">Progress</span>
                      <span className="text-sm font-semibold">{target.achieved} / {target.target}</span>
                    </div>
                    <div className="w-full bg-gray-200 rounded-full h-4">
                      <div
                        className={`h-4 rounded-full ${
                          percentage >= 100 ? "bg-green-500" :
                          percentage >= 75 ? "bg-brand-light-blue" :
                          percentage >= 50 ? "bg-yellow-500" :
                          "bg-red-500"
                        }`}
                        style={{ width: `${Math.min(percentage, 100)}%` }}
                      ></div>
                    </div>
                    <p className="text-xs text-gray-500 mt-2">{percentage.toFixed(0)}% completed</p>
                  </div>
                </div>
              )
            })}
          </div>
        )}
    </div>
  )
}

