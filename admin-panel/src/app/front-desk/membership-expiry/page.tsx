"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi } from "@/lib/services/api.service"
import { Calendar, AlertTriangle, Clock, User, Filter } from "lucide-react"
import { format, addDays, subMonths, addMonths, startOfMonth, endOfMonth } from "date-fns"

export default function MembershipExpiryPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [activeTab, setActiveTab] = useState<'today' | 'this-month' | 'previous-months' | 'next-month' | 'next-3-months' | 'next-6-months'>('today')
  const [expiringMembers, setExpiringMembers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)

  const fetchExpiringMembers = async () => {
    try {
      setLoading(true)
      const today = new Date()
      let startDate = ''
      let endDate = ''

      switch (activeTab) {
        case 'today':
          startDate = format(today, 'yyyy-MM-dd')
          endDate = format(today, 'yyyy-MM-dd')
          break
        case 'this-month':
          startDate = format(startOfMonth(today), 'yyyy-MM-dd')
          endDate = format(endOfMonth(today), 'yyyy-MM-dd')
          break
        case 'previous-months':
          startDate = format(startOfMonth(subMonths(today, 3)), 'yyyy-MM-dd')
          endDate = format(endOfMonth(subMonths(today, 1)), 'yyyy-MM-dd')
          break
        case 'next-month':
          startDate = format(startOfMonth(addMonths(today, 1)), 'yyyy-MM-dd')
          endDate = format(endOfMonth(addMonths(today, 1)), 'yyyy-MM-dd')
          break
        case 'next-3-months':
          startDate = format(today, 'yyyy-MM-dd')
          endDate = format(addMonths(today, 3), 'yyyy-MM-dd')
          break
        case 'next-6-months':
          startDate = format(today, 'yyyy-MM-dd')
          endDate = format(addMonths(today, 6), 'yyyy-MM-dd')
          break
      }

      const response = await membersApi.getAll({ 
        expiry_date_from: startDate,
        expiry_date_to: endDate 
      })
      const membersData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setExpiringMembers(membersData.filter((m: any) => {
        const expiryDate = m.membership_expiry_date || m.expiry_date
        if (!expiryDate) return false
        const expiry = new Date(expiryDate)
        return expiry >= new Date(startDate) && expiry <= new Date(endDate)
      }))
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch expiring members")
      setExpiringMembers([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['front_desk', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchExpiringMembers()
  }, [session, status, router, activeTab])

  const getDaysUntilExpiry = (expiryDate: string) => {
    const expiry = new Date(expiryDate)
    const today = new Date()
    const diffTime = expiry.getTime() - today.getTime()
    const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24))
    return diffDays
  }

  return (
    <div className="glass-container-premium p-8">
      <div className="mb-8">
        <h1 className="text-3xl font-bold text-white">Membership Expiry Alerts</h1>
        <p className="text-base text-white/70 mt-2">
          Track and manage membership expiries
        </p>
      </div>

      {/* Tabs */}
      <div className="glass-card-premium overflow-hidden mb-6">
        <div className="border-b-2 border-white/50">
          <nav className="flex -mb-px">
            {[
              { id: 'today', label: 'Expiries of the Day', count: 0 },
              { id: 'this-month', label: 'This Month', count: 0 },
              { id: 'previous-months', label: 'Previous 3 Months', count: 0 },
              { id: 'next-month', label: 'Next Month', count: 0 },
              { id: 'next-3-months', label: 'Next 3 Months', count: 0 },
              { id: 'next-6-months', label: 'Next 6 Months', count: 0 },
            ].map((tab) => (
              <button
                key={tab.id}
                onClick={() => setActiveTab(tab.id as any)}
                className={`py-4 px-6 text-center border-b-2 font-bold text-sm transition-colors ${
                  activeTab === tab.id
                    ? 'glass-tab-button-active'
                    : 'glass-tab-button'
                }`}
              >
                {tab.label}
                {tab.count > 0 && (
                  <span className="ml-2 glass-badge">{tab.count}</span>
                )}
              </button>
            ))}
          </nav>
        </div>

        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : expiringMembers.length === 0 ? (
            <div className="text-center py-12">
              <AlertTriangle className="mx-auto h-12 w-12 text-white/40" />
              <h3 className="mt-2 text-sm font-bold text-white">No expiring members</h3>
              <p className="mt-1 text-sm font-semibold text-white/70">
                No members found for the selected period
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {expiringMembers.map((member: any) => {
                const expiryDate = member.membership_expiry_date || member.expiry_date
                const daysUntil = getDaysUntilExpiry(expiryDate)
                const isExpired = daysUntil < 0
                const isUrgent = daysUntil >= 0 && daysUntil <= 7

                return (
                  <div key={member.id || member._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                    <div className="flex items-start justify-between">
                      <div className="flex-1">
                        <div className="flex items-center gap-3 mb-2">
                          <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #EF444430 0%, #EF444420 100%)', border: '1px solid #EF444430' }}>
                            <User size={24} className="text-[#EF4444]" />
                          </div>
                          <div>
                            <h3 className="font-bold text-lg text-white">
                              {member.first_name || member.firstName} {member.last_name || member.lastName}
                            </h3>
                            <p className="text-sm text-white/70 font-semibold">
                              {member.membership_type || member.membershipType} • ID: {member.member_id || member.memberId}
                            </p>
                          </div>
                        </div>
                        <div className="flex items-center gap-4 mt-3 text-sm">
                          <span className="flex items-center gap-1 text-white/70 font-semibold">
                            <Calendar size={14} />
                            Expires: {format(new Date(expiryDate), 'MMM dd, yyyy')}
                          </span>
                          <span className={`flex items-center gap-1 font-bold ${
                            isExpired ? 'text-red-400' : isUrgent ? 'text-yellow-400' : 'text-white/70'
                          }`}>
                            <Clock size={14} />
                            {isExpired ? `Expired ${Math.abs(daysUntil)} days ago` : `${daysUntil} days remaining`}
                          </span>
                        </div>
                      </div>
                      <div className="ml-4 flex-shrink-0">
                        <button
                          onClick={() => router.push(`/front-desk/follow-up?member_id=${member.id || member._id}`)}
                          className="btn-glass-primary text-xs font-bold px-4 py-2"
                        >
                          Follow Up
                        </button>
                      </div>
                    </div>
                  </div>
                )
              })}
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

