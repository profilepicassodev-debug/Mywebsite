"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { useQuery, useMutation, useQueryClient } from "@tanstack/react-query"
import { useRealtimeQuery } from "@/hooks/useRealtimeQuery"
import { membersApi, backOfficeApi, notificationsApi } from "@/lib/services/api.service"
import { Gift, Calendar, Phone, MessageCircle, Send, CheckCircle, RefreshCw, Bell, BellOff } from "lucide-react"
import { format, isToday, addDays, differenceInDays } from "date-fns"

export default function BirthdayWishesPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const queryClient = useQueryClient()
  const [filter, setFilter] = useState<'today' | 'upcoming' | 'this-month'>('today')
  const [wishType, setWishType] = useState<'birthday' | 'anniversary' | 'all'>('all')

  // Get user's location_id for filtering
  const userLocationId = session?.user?.location_id || null
  const locationParams = userLocationId ? { location_id: userLocationId } : {}

  // Real-time data fetching with React Query
  const { data: membersData = [], isLoading: membersLoading } = useRealtimeQuery(
    ['birthday-members', userLocationId],
    async () => {
      const response = await membersApi.getAll({ ...locationParams, limit: 5000, page: 1 })
      
      let data: any[] = []
      if (response?.data) {
        if (Array.isArray(response.data)) {
          data = response.data
        } else if (response.data?.data && Array.isArray(response.data.data)) {
          data = response.data.data
        }
      } else if (Array.isArray(response)) {
        data = response
      }
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        data = data.filter((m: any) => !m.location_id || m.location_id === userLocationId)
      }
      
      return data
    }
  )

  const { data: wishesData = [], isLoading: wishesLoading } = useRealtimeQuery(
    ['birthday-wishes', userLocationId],
    async () => {
      const response = await backOfficeApi.getBirthdayWishes().catch(() => ({ data: [] }))
      return Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
    }
  )

  // Fetch notifications for birthday/anniversary reminders
  const { data: notificationsData = [] } = useQuery({
    queryKey: ['birthday-notifications', userLocationId],
    queryFn: async () => {
      const response = await notificationsApi.getAll({ 
        read: false 
      }).catch(() => ({ data: [] }))
      // Filter for birthday reminders on client side
      const allData = Array.isArray(response?.data) ? response.data : []
      return allData.filter((n: any) => n.type === 'birthday_reminder' || n.message?.toLowerCase().includes('birthday'))
    },
  })

  // Send wish mutation
  const sendWishMutation = useMutation({
    mutationFn: async ({ member, type }: { member: any; type: 'birthday' | 'anniversary' }) => {
      let message = ""
      if (type === 'birthday') {
        message = `🎉 Happy Birthday ${member.first_name || member.firstName}! 🎂 Wishing you a year full of health, happiness, and amazing fitness achievements! 💪`
      } else if (type === 'anniversary') {
        message = `🎊 Happy Anniversary ${member.first_name || member.firstName}! Thank you for being part of The XL Gym family! Here's to another year of fitness success! 💪`
      }

      // Open WhatsApp
      if (member.phone) {
        const whatsappUrl = `https://wa.me/${member.phone}?text=${encodeURIComponent(message)}`
        window.open(whatsappUrl, '_blank')
      }

      // Record wish
      const wishData: any = {
        member_id: member.id || member._id,
        wish_type: type,
        message,
        sent_via: 'whatsapp',
        sent_by: session?.user?.email || session?.user?.name
      }
      if (userLocationId) {
        wishData.location_id = userLocationId
      }
      
      return await backOfficeApi.sendBirthdayWish(wishData)
    },
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['birthday-wishes', userLocationId] })
      toast.success('Wish sent successfully')
    },
    onError: (error: any) => {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to send wish")
    }
  })

  // Auth check
  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['front_desk', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
  }, [session, status, router])

  const members = membersData
  const wishes = wishesData
  const loading = membersLoading || wishesLoading

  const getMembersWithBirthdays = () => {
    const today = new Date()
    return members.filter((member: any) => {
      const birthday = member.date_of_birth || member.dob || member.birthday
      if (!birthday) return false
      const bday = new Date(birthday)
      bday.setFullYear(today.getFullYear())
      
      if (filter === 'today') {
        return isToday(bday)
      } else if (filter === 'upcoming') {
        const daysDiff = differenceInDays(bday, today)
        return daysDiff > 0 && daysDiff <= 7
      } else if (filter === 'this-month') {
        return bday.getMonth() === today.getMonth() && bday >= today
      }
      return false
    }).sort((a: any, b: any) => {
      const aBday = new Date(a.date_of_birth || a.dob || a.birthday)
      const bBday = new Date(b.date_of_birth || b.dob || b.birthday)
      aBday.setFullYear(new Date().getFullYear())
      bBday.setFullYear(new Date().getFullYear())
      return aBday.getTime() - bBday.getTime()
    })
  }

  const getMembersWithAnniversaries = () => {
    const today = new Date()
    return members.filter((member: any) => {
      const anniversary = member.join_date || member.anniversary_date || member.anniversary
      if (!anniversary) return false
      const anniv = new Date(anniversary)
      anniv.setFullYear(today.getFullYear())
      
      if (filter === 'today') {
        return isToday(anniv)
      } else if (filter === 'upcoming') {
        const daysDiff = differenceInDays(anniv, today)
        return daysDiff > 0 && daysDiff <= 7
      } else if (filter === 'this-month') {
        return anniv.getMonth() === today.getMonth() && anniv >= today
      }
      return false
    }).sort((a: any, b: any) => {
      const aAnniv = new Date(a.join_date || a.anniversary_date || a.anniversary)
      const bAnniv = new Date(b.join_date || b.anniversary_date || b.anniversary)
      aAnniv.setFullYear(new Date().getFullYear())
      bAnniv.setFullYear(new Date().getFullYear())
      return aAnniv.getTime() - bAnniv.getTime()
    })
  }

  const handleSendWish = (member: any, type: 'birthday' | 'anniversary') => {
    sendWishMutation.mutate({ member, type })
  }

  const handleCall = (phone: string) => {
    window.open(`tel:${phone}`)
  }

  const hasWishBeenSent = (memberId: string, type: 'birthday' | 'anniversary') => {
    const today = new Date()
    return wishes.some((w: any) => 
      (w.member_id || w.memberId) === memberId && 
      w.wish_type === type &&
      isToday(new Date(w.sent_at || w.created_at))
    )
  }

  const birthdayMembers = getMembersWithBirthdays()
  const anniversaryMembers = getMembersWithAnniversaries()

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mb-2">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 flex-1 min-w-0">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Birthday & Anniversary Wishes</h1>
            {(session?.user as any)?.location_name && (
              <span className="inline-block px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
                {(session?.user as any)?.location_name}
              </span>
            )}
            {notificationsData.length > 0 && (
              <span className="relative inline-flex items-center px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-red-100 border-2 border-red-300 text-xs sm:text-sm font-bold text-red-600 animate-pulse w-fit">
                <Bell size={14} className="sm:w-4 sm:h-4 mr-1" />
                {notificationsData.length} Pending
              </span>
            )}
          </div>
          <button
            onClick={() => {
              queryClient.invalidateQueries({ queryKey: ['birthday-members', userLocationId] })
              queryClient.invalidateQueries({ queryKey: ['birthday-wishes', userLocationId] })
              queryClient.invalidateQueries({ queryKey: ['birthday-notifications', userLocationId] })
            }}
            className="btn-glass-premium font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
            disabled={loading}
          >
            <RefreshCw size={16} className={`sm:w-4 sm:h-4 mr-2 ${loading ? 'animate-spin' : ''}`} />
            Refresh
          </button>
        </div>
        <p className="text-base text-gray-600 font-semibold">
          Send wishes to members on their special days
          {notificationsData.length > 0 && (
            <span className="ml-2 text-red-600">• {notificationsData.length} reminder{notificationsData.length > 1 ? 's' : ''} pending</span>
          )}
        </p>
      </div>

      {/* Filter Tabs */}
      <div className="glass-card-premium rounded-2xl border-2 border-white/60 mb-6">
        <div className="border-b-2 border-white/50">
          <nav className="flex -mb-px">
            {[
              { id: 'birthday', label: 'Birthdays', count: birthdayMembers.length },
              { id: 'anniversary', label: 'Anniversaries', count: anniversaryMembers.length },
              { id: 'all', label: 'All', count: birthdayMembers.length + anniversaryMembers.length },
            ].map((tab) => (
              <button
                key={tab.id}
                onClick={() => setWishType(tab.id as any)}
                className={`py-4 px-6 text-center border-b-2 font-bold text-sm transition-colors ${
                  wishType === tab.id
                    ? 'border-[#87CEEB] text-[#87CEEB]'
                    : 'border-transparent text-gray-600 hover:text-gray-900'
                }`}
              >
                {tab.label}
                {tab.count > 0 && (
                  <span className="ml-2 px-2 py-0.5 rounded-full bg-[#87CEEB]/20 text-[#87CEEB] text-xs font-bold">{tab.count}</span>
                )}
              </button>
            ))}
          </nav>
        </div>

        <div className="p-4 border-b border-white/20">
          <div className="flex gap-2">
            {[
              { id: 'today', label: 'Today' },
              { id: 'upcoming', label: 'Upcoming (7 days)' },
              { id: 'this-month', label: 'This Month' },
            ].map((f) => (
              <button
                key={f.id}
                onClick={() => setFilter(f.id as any)}
                className={`px-4 py-2 rounded-xl font-bold text-sm transition-all ${
                  filter === f.id
                    ? 'bg-gradient-to-br from-[#87CEEB] to-[#5BA8D3] text-white shadow-lg'
                    : 'bg-white/50 text-gray-700 hover:bg-white/70 border-2 border-white/60'
                }`}
              >
                {f.label}
              </button>
            ))}
          </div>
        </div>
      </div>

      {/* Content Grid */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Birthday Wishes */}
        {(wishType === 'birthday' || wishType === 'all') && (
          <div className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden">
            <div className="p-6">
              <h2 className="text-xl font-black text-gray-900 mb-4 flex items-center gap-2">
                <Gift className="text-[#EC4899]" />
                Birthdays
                <span className="px-2 py-0.5 rounded-full bg-[#EC4899]/20 text-[#EC4899] text-xs font-bold ml-2">{birthdayMembers.length}</span>
              </h2>
              {loading ? (
                <div className="flex justify-center items-center h-64">
                  <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
                </div>
              ) : birthdayMembers.length === 0 ? (
                <div className="text-center py-12">
                  <Gift className="mx-auto h-12 w-12 text-gray-400" />
                  <h3 className="mt-2 text-lg font-black text-gray-900">No birthdays</h3>
                  <p className="mt-1 text-sm text-gray-600 font-semibold">
                    No birthdays {filter === 'today' ? 'today' : filter === 'upcoming' ? 'in the next 7 days' : 'this month'}
                  </p>
                </div>
              ) : (
                <div className="space-y-4 max-h-[600px] overflow-y-auto">
                  {birthdayMembers.map((member: any) => {
                    const birthday = new Date(member.date_of_birth || member.dob || member.birthday)
                    birthday.setFullYear(new Date().getFullYear())
                    const daysUntil = differenceInDays(birthday, new Date())
                    const sent = hasWishBeenSent(member.id || member._id, 'birthday')
                    
                    return (
                      <div key={member.id || member._id} className="glass-card-premium p-4 rounded-xl border-2 border-white/50 hover:border-[#EC4899]/50 transition-all">
                        <div className="flex items-start justify-between">
                          <div className="flex-1">
                            <div className="flex items-center gap-3 mb-2">
                              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #EC489930 0%, #EC489920 100%)', border: '1px solid #EC489930' }}>
                                <Gift size={20} className="text-[#EC4899]" />
                              </div>
                              <div>
                                <h3 className="font-black text-lg text-gray-900">
                                  {member.first_name || member.firstName} {member.last_name || member.lastName}
                                </h3>
                                <p className="text-xs text-gray-600 font-semibold">
                                  {format(birthday, 'MMM dd, yyyy')}
                                  {daysUntil === 0 ? ' (Today!)' : daysUntil > 0 ? ` (in ${daysUntil} days)` : ''}
                                </p>
                              </div>
                            </div>
                            {member.phone && (
                              <div className="flex items-center gap-2 mt-2 text-xs text-gray-600 font-semibold">
                                <Phone size={12} />
                                {member.phone}
                              </div>
                            )}
                            {sent && (
                              <div className="mt-2 flex items-center gap-2 text-green-600 text-xs font-bold">
                                <CheckCircle size={14} />
                                Wish sent today
                              </div>
                            )}
                          </div>
                          <div className="ml-4 flex-shrink-0 flex gap-2">
                            {member.phone && (
                              <>
                                {!sent && (
                                  <button
                                    onClick={() => handleSendWish(member, 'birthday')}
                                    className="btn-glass-primary text-xs font-bold px-3 py-2"
                                    title="Send WhatsApp"
                                  >
                                    <MessageCircle size={14} />
                                  </button>
                                )}
                                <button
                                  onClick={() => handleCall(member.phone)}
                                  className="btn-glass-premium text-xs font-bold px-3 py-2"
                                  title="Call"
                                >
                                  <Phone size={14} />
                                </button>
                              </>
                            )}
                          </div>
                        </div>
                      </div>
                    )
                  })}
                </div>
              )}
            </div>
          </div>
        )}

        {/* Anniversary Wishes */}
        {(wishType === 'anniversary' || wishType === 'all') && (
          <div className="glass-card-premium rounded-2xl border-2 border-white/60 overflow-hidden">
            <div className="p-6">
              <h2 className="text-xl font-black text-gray-900 mb-4 flex items-center gap-2">
                <Calendar className="text-[#3B82F6]" />
                Anniversaries
                <span className="px-2 py-0.5 rounded-full bg-[#3B82F6]/20 text-[#3B82F6] text-xs font-bold ml-2">{anniversaryMembers.length}</span>
              </h2>
              {loading ? (
                <div className="flex justify-center items-center h-64">
                  <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
                </div>
              ) : anniversaryMembers.length === 0 ? (
                <div className="text-center py-12">
                  <Calendar className="mx-auto h-12 w-12 text-gray-400" />
                  <h3 className="mt-2 text-lg font-black text-gray-900">No anniversaries</h3>
                  <p className="mt-1 text-sm text-gray-600 font-semibold">
                    No anniversaries {filter === 'today' ? 'today' : filter === 'upcoming' ? 'in the next 7 days' : 'this month'}
                  </p>
                </div>
              ) : (
                <div className="space-y-4 max-h-[600px] overflow-y-auto">
                  {anniversaryMembers.map((member: any) => {
                    const anniversary = new Date(member.join_date || member.anniversary_date || member.anniversary)
                    anniversary.setFullYear(new Date().getFullYear())
                    const daysUntil = differenceInDays(anniversary, new Date())
                    const sent = hasWishBeenSent(member.id || member._id, 'anniversary')
                    
                    return (
                      <div key={member.id || member._id} className="glass-card-premium p-4 rounded-xl border-2 border-white/50 hover:border-[#3B82F6]/50 transition-all">
                        <div className="flex items-start justify-between">
                          <div className="flex-1">
                            <div className="flex items-center gap-3 mb-2">
                              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                                <Calendar size={20} className="text-[#3B82F6]" />
                              </div>
                              <div>
                                <h3 className="font-black text-lg text-gray-900">
                                  {member.first_name || member.firstName} {member.last_name || member.lastName}
                                </h3>
                                <p className="text-xs text-gray-600 font-semibold">
                                  {format(anniversary, 'MMM dd, yyyy')}
                                  {daysUntil === 0 ? ' (Today!)' : daysUntil > 0 ? ` (in ${daysUntil} days)` : ''}
                                </p>
                              </div>
                            </div>
                            {member.phone && (
                              <div className="flex items-center gap-2 mt-2 text-xs text-gray-600 font-semibold">
                                <Phone size={12} />
                                {member.phone}
                              </div>
                            )}
                            {sent && (
                              <div className="mt-2 flex items-center gap-2 text-green-600 text-xs font-bold">
                                <CheckCircle size={14} />
                                Wish sent today
                              </div>
                            )}
                          </div>
                          <div className="ml-4 flex-shrink-0 flex gap-2">
                            {member.phone && (
                              <>
                                {!sent && (
                                  <button
                                    onClick={() => handleSendWish(member, 'anniversary')}
                                    className="btn-glass-primary text-xs font-bold px-3 py-2"
                                    title="Send WhatsApp"
                                  >
                                    <MessageCircle size={14} />
                                  </button>
                                )}
                                <button
                                  onClick={() => handleCall(member.phone)}
                                  className="btn-glass-premium text-xs font-bold px-3 py-2"
                                  title="Call"
                                >
                                  <Phone size={14} />
                                </button>
                              </>
                            )}
                          </div>
                        </div>
                      </div>
                    )
                  })}
                </div>
              )}
            </div>
          </div>
        )}
      </div>
    </div>
  )
}
