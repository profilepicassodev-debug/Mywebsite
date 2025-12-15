"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Calendar, CheckCircle, Clock } from "lucide-react"
import { format } from 'date-fns'

export default function FollowUpTrackingPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [followUps, setFollowUps] = useState<any[]>([])
  const [loading, setLoading] = useState(true)

  const fetchFollowUps = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await nutritionistApi.getFollowUpTracking(locationParams)
      let plansData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      let assignedPlans = plansData.filter((p: any) => 
        p.nutritionist_id === session?.user?.email || 
        p.nutritionist_id === session?.user?.id ||
        p.nutritionistId === session?.user?.email ||
        p.nutritionistId === session?.user?.id
      )
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        assignedPlans = assignedPlans.filter((p: any) => p.location_id === userLocationId)
      }
      
      // Calculate follow-ups needed (2x per week)
      const followUpsList: any[] = []
      assignedPlans.forEach((plan: any) => {
        // Generate follow-up schedule (2x per week)
        const startDate = new Date(plan.start_date || plan.created_at)
        const endDate = new Date(plan.end_date || new Date())
        const today = new Date()
        
        // Add follow-ups for this week
        for (let i = 0; i < 7; i++) {
          const checkDate = new Date(today)
          checkDate.setDate(today.getDate() + i)
          
          if (checkDate >= startDate && checkDate <= endDate) {
            // Add 2 follow-ups per week (e.g., Monday and Thursday)
            if (checkDate.getDay() === 1 || checkDate.getDay() === 4) {
              followUpsList.push({
                id: `${plan.member_id}-${checkDate.toISOString()}`,
                member_id: plan.member_id,
                date: checkDate.toISOString(),
                status: "pending",
                plan_id: plan.id
              })
            }
          }
        }
      })
      
      setFollowUps(followUpsList)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch follow-ups")
      setFollowUps([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['nutritionist', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchFollowUps()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  return (
    <div className="glass-container-premium p-8">
      {/* Header */}
      <div className="mb-8">
        <div className="flex items-center gap-3 mb-2">
          <h1 className="text-3xl font-black text-gray-900 tracking-tight">Follow-up Tracking</h1>
          {userLocationName && (
            <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
              {userLocationName}
            </span>
          )}
        </div>
        <p className="text-base text-gray-600 font-semibold">
          Track nutrition member follow-ups (2 times per week)
        </p>
      </div>

      {loading ? (
          <div className="text-center py-12">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-brand-light-blue mx-auto"></div>
          </div>
        ) : (
          <div className="space-y-4 relative">
            {followUps.map((followUp) => (
              <div key={followUp.id} className="glass-card-modern rounded-2xl p-6">
                <div className="flex justify-between items-start">
                  <div>
                    <h3 className="text-lg font-semibold">Member: {followUp.member_id}</h3>
                    <p className="text-sm text-gray-500">
                      Follow-up Date: {format(new Date(followUp.date), "MMM dd, yyyy")}
                    </p>
                  </div>
                  <span className={`px-2 py-1 rounded text-xs ${
                    followUp.status === "completed" ? "bg-green-100 text-green-800" :
                    "bg-yellow-100 text-yellow-800"
                  }`}>
                    {followUp.status}
                  </span>
                </div>
                {followUp.status === "pending" && (
                  <button className="btn-glass-primary mt-4 font-bold">
                    Mark as Completed
                  </button>
                )}
              </div>
            ))}
          </div>
        )}
    </div>
  )
}


