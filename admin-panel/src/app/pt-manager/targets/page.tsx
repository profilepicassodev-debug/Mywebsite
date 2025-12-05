"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { ptManagerApi } from "@/lib/services/api.service"
import { Target, Plus, TrendingUp } from "lucide-react"
import { format } from 'date-fns'

export default function PTTargetsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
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
  }, [session, status, router])

  const fetchTargets = async () => {
    try {
      setLoading(true)
      const response = await ptManagerApi.getTargets()
      const targetsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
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
      await ptManagerApi.createTarget(formData)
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
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="flex justify-between items-center mb-8">
          <div>
            <h1 className="text-3xl font-bold text-white">PT Targets</h1>
            <p className="text-base text-white/70 mt-2">
              Manage Personal Training targets for trainers
            </p>
          </div>
          <button
            onClick={() => setShowForm(true)}
            className="px-4 py-2 bg-brand-light-blue text-white rounded-lg hover:bg-brand-light-blue/90 flex items-center space-x-2"
          >
            <Plus className="h-4 w-4" />
            <span>Set Target</span>
          </button>
        </div>

        {showForm && (
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6 mb-6">
            <h2 className="text-xl font-semibold text-white mb-4">Set PT Target</h2>
            <form onSubmit={handleSubmit} className="space-y-4 relative">
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm font-medium mb-2">Trainer ID</label>
                  <input
                    type="text"
                    required
                    value={formData.trainer_id}
                    onChange={(e) => setFormData({...formData, trainer_id: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">Target</label>
                  <input
                    type="number"
                    required
                    value={formData.target}
                    onChange={(e) => setFormData({...formData, target: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">Month</label>
                  <select
                    value={formData.target_month}
                    onChange={(e) => setFormData({...formData, target_month: parseInt(e.target.value)})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  >
                    {Array.from({ length: 12 }, (_, i) => i + 1).map((month) => (
                      <option key={month} value={month}>
                        {format(new Date(2000, month - 1, 1), "MMMM")}
                      </option>
                    ))}
                  </select>
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">Year</label>
                  <select
                    value={formData.target_year}
                    onChange={(e) => setFormData({...formData, target_year: parseInt(e.target.value)})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  >
                    {Array.from({ length: 3 }, (_, i) => new Date().getFullYear() - 1 + i).map((year) => (
                      <option key={year} value={year}>
                        {year}
                      </option>
                    ))}
                  </select>
                </div>
              </div>
              <div className="flex space-x-2">
                <button
                  type="submit"
                  className="px-4 py-2 bg-brand-light-blue text-white rounded-lg hover:bg-brand-light-blue/90"
                >
                  Set Target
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
    </div>
  )
}

