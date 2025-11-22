"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { cafeApi } from "@/lib/services/api.service"
import { Utensils, Search } from "lucide-react"

export default function MemberNutritionPlansPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [plans, setPlans] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [searchTerm, setSearchTerm] = useState("")

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "cafe") {
      router.push("/login")
      return
    }
    fetchPlans()
  }, [session, status, router])

  const fetchPlans = async () => {
    try {
      setLoading(true)
      const response = await cafeApi.getMemberNutritionPlans()
      const plansData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setPlans(plansData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch nutrition plans")
      setPlans([])
    } finally {
      setLoading(false)
    }
  }

  const filteredPlans = plans.filter(plan => {
    if (!searchTerm) return true
    return plan.member_id?.toLowerCase().includes(searchTerm.toLowerCase())
  })

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="mb-8">
          <h1 className="text-3xl font-bold">Member Nutrition Plans</h1>
          <p className="text-gray-600 dark:text-gray-400 mt-2">
            View member nutrition plans for cafe meal preparation
          </p>
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6 mb-6">
          <div className="flex items-center space-x-2">
            <Search className="h-5 w-5 text-gray-400" />
            <input
              type="text"
              placeholder="Search by member ID..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="flex-1 px-4 py-2 border rounded-lg dark:bg-gray-700"
            />
          </div>
        </div>

        {loading ? (
          <div className="text-center py-12">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-blue-500 mx-auto"></div>
          </div>
        ) : filteredPlans.length === 0 ? (
          <div className="text-center py-12 bg-white dark:bg-gray-800 rounded-lg">
            <Utensils className="h-12 w-12 text-gray-400 mx-auto mb-4" />
            <p className="text-gray-600 dark:text-gray-400">No nutrition plans found</p>
          </div>
        ) : (
          <div className="space-y-4">
            {filteredPlans.map((plan) => (
              <div key={plan.id} className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
                <div className="flex justify-between items-start mb-4">
                  <div>
                    <h3 className="text-lg font-semibold">Member: {plan.member_id}</h3>
                    <p className="text-sm text-gray-500">Plan Type: {plan.plan_type}</p>
                    <p className="text-sm text-gray-500">Status: {plan.status}</p>
                  </div>
                  {plan.approved && (
                    <span className="px-2 py-1 bg-green-100 text-green-800 rounded text-xs">
                      Approved
                    </span>
                  )}
                </div>
                {plan.meals && plan.meals.length > 0 && (
                  <div className="mt-4">
                    <p className="text-sm font-medium mb-2">Meals:</p>
                    <div className="grid grid-cols-1 md:grid-cols-3 gap-2">
                      {plan.meals.map((meal: any, index: number) => (
                        <div key={index} className="p-3 bg-gray-50 dark:bg-gray-700 rounded">
                          <p className="text-sm font-medium">{meal.meal_type || `Meal ${index + 1}`}</p>
                          <p className="text-xs text-gray-500">{meal.items || "N/A"}</p>
                        </div>
                      ))}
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

