"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { hrmApi } from "@/lib/services/api.service"
import { TrendingUp, Plus, FileText } from "lucide-react"
import { format } from 'date-fns'

export default function PromotionsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [promotions, setPromotions] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    employee_id: "",
    employee_name: "",
    old_position: "",
    new_position: "",
    old_salary: "",
    new_salary: "",
    promotion_date: "",
    reason: "",
    location_id: ""
  })

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'hrm']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchPromotions()
  }, [session, status, router])

  const fetchPromotions = async () => {
    try {
      setLoading(true)
      const response = await hrmApi.getPromotions()
      const promotionsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setPromotions(promotionsData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch promotions")
      setPromotions([])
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
      
      await hrmApi.createPromotion(payload)
      setShowForm(false)
      setFormData({ employee_id: "", employee_name: "", old_position: "", new_position: "", old_salary: "", new_salary: "", promotion_date: "", reason: "", location_id: "" })
      fetchPromotions()
      toast.success("Promotion created successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create promotion")
    }
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="flex justify-between items-center mb-8">
          <div>
            <h1 className="text-3xl font-bold text-white">Promotions</h1>
            <p className="text-base text-white/70 mt-2">
              Manage employee promotions and salary hikes
            </p>
          </div>
          <button
            onClick={() => setShowForm(true)}
            className="px-4 py-2 bg-brand-light-blue text-white rounded-lg hover:bg-brand-light-blue/90 flex items-center space-x-2"
          >
            <Plus className="h-4 w-4" />
            <span>Record Promotion</span>
          </button>
        </div>

        {showForm && (
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6 mb-6">
            <h2 className="text-xl font-semibold text-white mb-4">Record Promotion</h2>
            <form onSubmit={handleSubmit} className="space-y-4 relative">
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm font-medium mb-2">Employee ID</label>
                  <input
                    type="text"
                    required
                    value={formData.employee_id}
                    onChange={(e) => setFormData({...formData, employee_id: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">Employee Name</label>
                  <input
                    type="text"
                    required
                    value={formData.employee_name}
                    onChange={(e) => setFormData({...formData, employee_name: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">Old Position</label>
                  <input
                    type="text"
                    required
                    value={formData.old_position}
                    onChange={(e) => setFormData({...formData, old_position: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">New Position</label>
                  <input
                    type="text"
                    required
                    value={formData.new_position}
                    onChange={(e) => setFormData({...formData, new_position: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">Old Salary (₹)</label>
                  <input
                    type="number"
                    required
                    value={formData.old_salary}
                    onChange={(e) => setFormData({...formData, old_salary: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">New Salary (₹)</label>
                  <input
                    type="number"
                    required
                    value={formData.new_salary}
                    onChange={(e) => setFormData({...formData, new_salary: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium mb-2">Promotion Date</label>
                  <input
                    type="date"
                    required
                    value={formData.promotion_date}
                    onChange={(e) => setFormData({...formData, promotion_date: e.target.value})}
                    className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  />
                </div>
              </div>
              <div>
                <label className="block text-sm font-medium mb-2">Reason for Promotion</label>
                <textarea
                  value={formData.reason}
                  onChange={(e) => setFormData({...formData, reason: e.target.value})}
                  className="w-full px-4 py-2 border rounded-lg dark:bg-gray-700"
                  rows={3}
                />
              </div>
              <div className="flex space-x-2">
                <button
                  type="submit"
                  className="px-4 py-2 bg-brand-light-blue text-white rounded-lg hover:bg-brand-light-blue/90"
                >
                  Record Promotion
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
        ) : promotions.length === 0 ? (
          <div className="text-center py-12 bg-white dark:bg-gray-800 rounded-lg">
            <TrendingUp className="h-12 w-12 text-gray-400 mx-auto mb-4" />
            <p className="text-white/70">No promotions recorded yet</p>
          </div>
        ) : (
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow overflow-hidden border border-gray-200 dark:border-gray-700">
            <table className="w-full">
              <thead className="bg-gray-50 dark:bg-gray-700">
                <tr>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">Employee</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">Old Position</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">New Position</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">Salary Hike</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">Promotion Date</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-200 dark:divide-gray-700">
                {promotions.map((promotion) => {
                  const salaryHike = parseFloat(promotion.new_salary || 0) - parseFloat(promotion.old_salary || 0)
                  return (
                    <tr key={promotion.id}>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <div>
                          <div className="font-medium">{promotion.employee_name}</div>
                          <div className="text-sm text-gray-500">{promotion.employee_id}</div>
                        </div>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">{promotion.old_position}</td>
                      <td className="px-6 py-4 whitespace-nowrap font-semibold text-green-600">{promotion.new_position}</td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <span className="text-green-600 font-semibold">
                          +₹{salaryHike.toLocaleString()}
                        </span>
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        {promotion.promotion_date && format(new Date(promotion.promotion_date), "MMM dd, yyyy")}
                      </td>
                    </tr>
                  )
                })}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  )
}

