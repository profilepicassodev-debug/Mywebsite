"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi, membersApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Bell, Send, CheckCircle, Clock, FileText } from "lucide-react"
import { format } from "date-fns"
import { StatusBadge } from "@/components/ui/status-badge"

export default function PlanNotificationsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [notifications, setNotifications] = useState<any[]>([])
  const [plans, setPlans] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)

  const fetchData = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [notificationsResponse, plansResponse, membersResponse] = await Promise.all([
        nutritionistApi.getPlanNotifications(locationParams),
        nutritionistApi.getNutritionPlans(locationParams),
        membersApi.getAll({ ...locationParams, limit: 5000, page: 1 }) // Fetch all members (current: ~1834)
      ])
      let notificationsData = Array.isArray(notificationsResponse?.data) ? notificationsResponse.data : (Array.isArray(notificationsResponse) ? notificationsResponse : [])
      let plansData = Array.isArray(plansResponse?.data) ? plansResponse.data : (Array.isArray(plansResponse) ? plansResponse : [])
      
      // Handle members response - both paginated and array formats
      let membersData: any[] = []
      if (membersResponse?.data) {
        if (Array.isArray(membersResponse.data)) {
          membersData = membersResponse.data
        } else if (membersResponse.data?.data && Array.isArray(membersResponse.data.data)) {
          membersData = membersResponse.data.data
        }
      } else if (Array.isArray(membersResponse)) {
        membersData = membersResponse
      }
      
      // Filter by location on client side as fallback (backend should already filter)
      if (userLocationId) {
        notificationsData = notificationsData.filter((n: any) => !n.location_id || n.location_id === userLocationId)
        plansData = plansData.filter((p: any) => !p.location_id || p.location_id === userLocationId)
        membersData = membersData.filter((m: any) => !m.location_id || m.location_id === userLocationId)
      }
      
      setNotifications(notificationsData)
      setPlans(plansData)
      setMembers(membersData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
      setNotifications([])
      setPlans([])
      setMembers([])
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
    fetchData()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  // Auto-send notification when plan is approved and sent to member
  useEffect(() => {
    const pendingPlans = plans.filter((plan: any) => 
      plan.status === 'approved' && 
      plan.sent_to_member && 
      !notifications.some((n: any) => (n.plan_id || n.planId) === (plan.id || plan._id))
    )

    pendingPlans.forEach(async (plan: any) => {
      try {
        await nutritionistApi.sendPlanNotification({
          plan_id: plan.id || plan._id,
          member_id: plan.member_id || plan.memberId,
          notification_type: 'plan_sent',
          message: `Your nutrition plan has been prepared and sent! Please check your email or app for details.`,
          sent_via: 'whatsapp' // or email, sms
        })
      } catch (error) {
        console.error("Error sending notification:", error)
      }
    })
  }, [plans, notifications])

  const handleSendNotification = async (planId: string, memberId: string) => {
    try {
      const plan = plans.find(p => (p.id || p._id) === planId)
      const member = members.find(m => (m.id || m._id) === memberId)
      
      if (!plan || !member) {
        toast.error("Plan or member not found")
        return
      }

      const message = `Your nutrition plan has been prepared and sent! Please check your email or app for details.`

      // Open WhatsApp
      if (member.phone) {
        const whatsappUrl = `https://wa.me/${member.phone}?text=${encodeURIComponent(message)}`
        window.open(whatsappUrl, '_blank')
      }

      await nutritionistApi.sendPlanNotification({
        plan_id: planId,
        member_id: memberId,
        notification_type: 'plan_sent',
        message,
        sent_via: 'whatsapp',
        sent_by: session?.user?.email
      })

      toast.success("Notification sent successfully")
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to send notification")
    }
  }

  const getMemberName = (memberId: string) => {
    const member = members.find(m => (m.id || m._id) === memberId)
    return member ? `${member.first_name || member.firstName} ${member.last_name || member.lastName}` : 'Unknown'
  }

  const getPlanName = (planId: string) => {
    const plan = plans.find(p => (p.id || p._id) === planId)
    return plan ? plan.name || plan.plan_name || 'Nutrition Plan' : 'Unknown Plan'
  }

  const pendingNotifications = plans.filter((plan: any) => 
    plan.status === 'approved' && 
    plan.sent_to_member && 
    !notifications.some((n: any) => (n.plan_id || n.planId) === (plan.id || plan._id))
  )

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Nutrition Plan Notifications</h1>
          {userLocationName && (
            <span className="inline-block px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
              {userLocationName}
            </span>
          )}
        </div>
        <p className="text-sm sm:text-base text-white/70 mt-2">
          Send notifications to members after nutrition plan is sent
        </p>
      </div>

      {/* Pending Notifications */}
      {pendingNotifications.length > 0 && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-bold text-white mb-4 flex items-center gap-2">
            <Clock className="text-yellow-400" />
            Pending Notifications ({pendingNotifications.length})
          </h2>
          <div className="space-y-4">
            {pendingNotifications.map((plan: any) => (
              <div key={plan.id || plan._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                <div className="flex items-start justify-between">
                  <div className="flex-1">
                    <div className="flex items-center gap-3 mb-2">
                      <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                        <Bell size={24} className="text-[#F59E0B]" />
                      </div>
                      <div>
                        <h3 className="font-bold text-lg text-white">
                          {getMemberName(plan.member_id || plan.memberId)}
                        </h3>
                        <p className="text-sm text-white/70 font-semibold">
                          Plan: {getPlanName(plan.id || plan._id)}
                        </p>
                      </div>
                    </div>
                    <p className="text-sm text-white/90 font-semibold">
                      Plan sent on {format(new Date(plan.sent_at || plan.updated_at), 'MMM dd, yyyy')}
                    </p>
                  </div>
                  <button
                    onClick={() => handleSendNotification(plan.id || plan._id, plan.member_id || plan.memberId)}
                    className="btn-glass-primary text-xs font-bold px-4 py-2"
                  >
                    <Send size={14} className="mr-1" />
                    Send Notification
                  </button>
                </div>
              </div>
            ))}
          </div>
        </div>
      )}

      {/* Sent Notifications */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          <h2 className="text-xl font-bold text-white mb-4 flex items-center gap-2">
            <CheckCircle className="text-green-400" />
            Sent Notifications ({notifications.length})
          </h2>
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : notifications.length === 0 ? (
            <div className="text-center py-12">
              <Bell className="mx-auto h-12 w-12 text-white/40" />
              <h3 className="mt-2 text-sm font-bold text-white">No notifications</h3>
              <p className="mt-1 text-sm font-semibold text-white/70">
                No notifications sent yet
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {notifications.map((notification: any) => (
                <div key={notification.id || notification._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                  <div className="flex items-start justify-between">
                    <div className="flex-1">
                      <div className="flex items-center gap-3 mb-2">
                        <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                          <CheckCircle size={24} className="text-[#10B981]" />
                        </div>
                        <div>
                          <h3 className="font-bold text-lg text-white">
                            {getMemberName(notification.member_id || notification.memberId)}
                          </h3>
                          <p className="text-sm text-white/70 font-semibold">
                            Plan: {getPlanName(notification.plan_id || notification.planId)}
                          </p>
                        </div>
                      </div>
                      <div className="mt-3 flex items-center gap-4 text-sm flex-wrap">
                        <span className="flex items-center gap-1 text-white/70 font-semibold">
                          <Bell size={14} />
                          {format(new Date(notification.sent_at || notification.created_at), 'MMM dd, yyyy HH:mm')}
                        </span>
                        <StatusBadge
                          value={notification.sent_via || "whatsapp"}
                          map={{
                            whatsapp: "green",
                            email: "blue",
                            sms: "yellow",
                          }}
                        />
                      </div>
                      {notification.message && (
                        <div className="mt-3 p-3 glass-list-item rounded-xl">
                          <p className="text-sm text-white/90 font-semibold">{notification.message}</p>
                        </div>
                      )}
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

