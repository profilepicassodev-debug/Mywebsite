"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi } from "@/lib/services/api.service"
import { Calendar, CheckCircle, Clock } from "lucide-react"
import { format } from 'date-fns'

export default function FollowUpTrackingPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [followUps, setFollowUps] = useState<any[]>([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "nutritionist") {
      router.push("/login")
      return
    }
    fetchFollowUps()
  }, [session, status, router])

  const fetchFollowUps = async () => {
    try {
      setLoading(true)
      const response = await nutritionistApi.getFollowUpTracking()
      const plansData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      const assignedPlans = plansData.filter((p: any) => 
        p.nutritionist_id === session?.user?.email || 
        p.nutritionist_id === session?.user?.id ||
        p.nutritionistId === session?.user?.email ||
        p.nutritionistId === session?.user?.id
      )
      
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
    if (status === "unauthenticated" || session?.user?.role !== "nutritionist") {
      router.push("/login")
      return
    }
    fetchFollowUps()
  }, [session, status, router])

  return (
    <div className="glass-container-premium p-8">
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-bold text-white">Follow-up Tracking</h1>
        <p className="text-base text-white/70 mt-2">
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
                  <button className="mt-4 px-4 py-2 bg-brand-light-blue text-white rounded-lg hover:bg-brand-light-blue/90">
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


