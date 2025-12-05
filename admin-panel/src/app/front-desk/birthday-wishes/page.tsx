"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi } from "@/lib/services/api.service"
import { Gift, Calendar, Phone, MessageCircle, Send } from "lucide-react"
import { format, isToday, isTomorrow, addDays } from "date-fns"

export default function BirthdayWishesPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [members, setMembers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [filter, setFilter] = useState<'today' | 'tomorrow' | 'this-week' | 'this-month' | 'anniversaries'>('today')
  const [wishType, setWishType] = useState<'birthday' | 'anniversary' | 'festival'>('birthday')

  const fetchMembers = async () => {
    try {
      setLoading(true)
      const response = await membersApi.getAll()
      const membersData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setMembers(membersData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch members")
      setMembers([])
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
    fetchMembers()
  }, [session, status, router])

  const getMembersToWish = () => {
    const today = new Date()
    const tomorrow = addDays(today, 1)

    return members.filter((member: any) => {
      if (wishType === 'birthday') {
        const birthday = member.date_of_birth || member.dob
        if (!birthday) return false
        const bday = new Date(birthday)
        bday.setFullYear(today.getFullYear())

        if (filter === 'today') return isToday(bday)
        if (filter === 'tomorrow') return isTomorrow(bday)
        if (filter === 'this-week') {
          const weekEnd = addDays(today, 7)
          return bday >= today && bday <= weekEnd
        }
        if (filter === 'this-month') {
          return bday.getMonth() === today.getMonth()
        }
      } else if (wishType === 'anniversary') {
        const anniversary = member.join_date || member.anniversary_date
        if (!anniversary) return false
        const anniv = new Date(anniversary)
        anniv.setFullYear(today.getFullYear())

        if (filter === 'today') return isToday(anniv)
        if (filter === 'tomorrow') return isTomorrow(anniv)
        if (filter === 'this-week') {
          const weekEnd = addDays(today, 7)
          return anniv >= today && anniv <= weekEnd
        }
        if (filter === 'this-month') {
          return anniv.getMonth() === today.getMonth()
        }
      }
      return false
    })
  }

  const handleSendWish = async (member: any, method: 'whatsapp' | 'call') => {
    try {
      const wishData = {
        member_id: member.id || member._id,
        wish_type: wishType,
        method,
        sent_by: session?.user?.email,
        sent_at: new Date().toISOString()
      }

      // Update member's wishes history
      const wishesHistory = member.wishes_history || []
      wishesHistory.push(wishData)

      await membersApi.update(member.id || member._id, {
        wishes_history: wishesHistory,
        last_wish_sent: new Date().toISOString()
      })

      if (method === 'whatsapp') {
        const message = wishType === 'birthday' 
          ? `Happy Birthday ${member.first_name || member.firstName}! 🎉🎂`
          : `Happy Anniversary ${member.first_name || member.firstName}! 🎉`
        window.open(`https://wa.me/${member.phone}?text=${encodeURIComponent(message)}`, '_blank')
      } else {
        window.open(`tel:${member.phone}`)
      }

      toast.success(`Wish sent via ${method === 'whatsapp' ? 'WhatsApp' : 'Call'}`)
      fetchMembers()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to send wish")
    }
  }

  const membersToWish = getMembersToWish()

  return (
    <div className="glass-container-premium p-8">
      <div className="mb-8">
        <h1 className="text-3xl font-bold text-white">Birthday & Anniversary Wishes</h1>
        <p className="text-base text-white/70 mt-2">
          Send wishes to members on their special days
        </p>
      </div>

      {/* Filter Tabs */}
      <div className="glass-card-premium overflow-hidden mb-6">
        <div className="border-b-2 border-white/50">
          <nav className="flex -mb-px">
            {[
              { id: 'birthday', label: 'Birthdays' },
              { id: 'anniversary', label: 'Anniversaries' },
              { id: 'festival', label: 'Festivals' },
            ].map((tab) => (
              <button
                key={tab.id}
                onClick={() => setWishType(tab.id as any)}
                className={`py-4 px-6 text-center border-b-2 font-bold text-sm transition-colors ${
                  wishType === tab.id
                    ? 'glass-tab-button-active'
                    : 'glass-tab-button'
                }`}
              >
                {tab.label}
              </button>
            ))}
          </nav>
        </div>

        <div className="p-4 border-b border-white/20">
          <div className="flex gap-2">
            {[
              { id: 'today', label: 'Today' },
              { id: 'tomorrow', label: 'Tomorrow' },
              { id: 'this-week', label: 'This Week' },
              { id: 'this-month', label: 'This Month' },
            ].map((f) => (
              <button
                key={f.id}
                onClick={() => setFilter(f.id as any)}
                className={`px-4 py-2 rounded-lg font-semibold text-sm transition-colors ${
                  filter === f.id
                    ? 'btn-glass-primary'
                    : 'btn-glass-secondary'
                }`}
              >
                {f.label}
              </button>
            ))}
          </div>
        </div>

        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : membersToWish.length === 0 ? (
            <div className="text-center py-12">
              <Gift className="mx-auto h-12 w-12 text-white/40" />
              <h3 className="mt-2 text-sm font-bold text-white">No {wishType}s</h3>
              <p className="mt-1 text-sm font-semibold text-white/70">
                No {wishType}s found for the selected period
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {membersToWish.map((member: any) => {
                const birthday = member.date_of_birth || member.dob
                const anniversary = member.join_date || member.anniversary_date
                const date = wishType === 'birthday' ? birthday : anniversary
                const lastWish = member.wishes_history?.slice(-1)[0]

                return (
                  <div key={member.id || member._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                    <div className="flex items-start justify-between">
                      <div className="flex-1">
                        <div className="flex items-center gap-3 mb-2">
                          <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                            <Gift size={24} className="text-[#F59E0B]" />
                          </div>
                          <div>
                            <h3 className="font-bold text-lg text-white">
                              {member.first_name || member.firstName} {member.last_name || member.lastName}
                            </h3>
                            <p className="text-sm text-white/70 font-semibold">
                              {wishType === 'birthday' ? 'Birthday' : 'Anniversary'}: {format(new Date(date), 'MMM dd, yyyy')}
                            </p>
                          </div>
                        </div>
                        <div className="flex items-center gap-4 mt-3 text-sm">
                          <span className="flex items-center gap-1 text-white/70 font-semibold">
                            <Phone size={14} />
                            {member.phone}
                          </span>
                          {lastWish && (
                            <span className="text-white/70 font-semibold">
                              Last wish: {format(new Date(lastWish.sent_at), 'MMM dd, yyyy')}
                            </span>
                          )}
                        </div>
                      </div>
                      <div className="ml-4 flex-shrink-0 flex gap-2">
                        <button
                          onClick={() => handleSendWish(member, 'whatsapp')}
                          className="btn-glass-success text-xs font-bold px-4 py-2"
                        >
                          <MessageCircle size={14} className="mr-1" />
                          WhatsApp
                        </button>
                        <button
                          onClick={() => handleSendWish(member, 'call')}
                          className="btn-glass-primary text-xs font-bold px-4 py-2"
                        >
                          <Phone size={14} className="mr-1" />
                          Call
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

