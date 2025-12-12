"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi, backOfficeApi } from "@/lib/services/api.service"
import { Gift, Calendar, Phone, MessageCircle, Send, CheckCircle, RefreshCw } from "lucide-react"
import { format, isToday, addDays, differenceInDays } from "date-fns"

export default function BirthdayWishesPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [members, setMembers] = useState<any[]>([])
  const [wishes, setWishes] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [filter, setFilter] = useState<'today' | 'upcoming' | 'this-month'>('today')
  const [wishType, setWishType] = useState<'birthday' | 'anniversary' | 'all'>('all')

  const fetchData = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (front desk users are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [membersResponse, wishesResponse] = await Promise.all([
        membersApi.getAll(locationParams),
        backOfficeApi.getBirthdayWishes().catch(() => ({ data: [] }))
      ])
      let membersData = Array.isArray(membersResponse?.data) ? membersResponse.data : (Array.isArray(membersResponse) ? membersResponse : [])
      const wishesData = Array.isArray(wishesResponse?.data) ? wishesResponse.data : (Array.isArray(wishesResponse) ? wishesResponse : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        membersData = membersData.filter((m: any) => m.location_id === userLocationId)
      }
      
      setMembers(membersData)
      setWishes(wishesData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
      setMembers([])
      setWishes([])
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
    fetchData()
  }, [session, status, router])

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

  const handleSendWish = async (member: any, type: 'birthday' | 'anniversary') => {
    try {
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
      try {
        await backOfficeApi.sendBirthdayWish({
          member_id: member.id || member._id,
          wish_type: type,
          message,
          sent_via: 'whatsapp',
          sent_by: session?.user?.email
        })
      } catch (error) {
        // If API fails, still allow sending via WhatsApp
        console.warn("Failed to record wish in database:", error)
      }

      toast.success(`${type === 'birthday' ? 'Birthday' : 'Anniversary'} wish sent successfully`)
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to send wish")
    }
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
    <div className="glass-container-premium p-8">
      <div className="flex justify-between items-center mb-8">
        <div>
          <div className="flex items-center gap-3 mb-2">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">Birthday & Anniversary Wishes</h1>
            {(session?.user as any)?.location_name && (
              <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
                {(session?.user as any)?.location_name}
              </span>
            )}
          </div>
          <p className="text-base text-gray-600 font-semibold">
            Send wishes to members on their special days
          </p>
        </div>
        <button
          onClick={fetchData}
          className="btn-glass-secondary font-bold flex items-center"
        >
          <RefreshCw size={18} className="mr-2" />
          Refresh
        </button>
      </div>

      {/* Filter Tabs */}
      <div className="glass-card-premium overflow-hidden mb-6">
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
      </div>

      {/* Content Grid */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Birthday Wishes */}
        {(wishType === 'birthday' || wishType === 'all') && (
          <div className="glass-card-premium overflow-hidden">
            <div className="p-6">
              <h2 className="text-xl font-bold text-white mb-4 flex items-center gap-2">
                <Gift className="text-pink-400" />
                Birthdays
                <span className="glass-badge ml-2">{birthdayMembers.length}</span>
              </h2>
              {loading ? (
                <div className="flex justify-center items-center h-64">
                  <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
                </div>
              ) : birthdayMembers.length === 0 ? (
                <div className="text-center py-12">
                  <Gift className="mx-auto h-12 w-12 text-white/40" />
                  <h3 className="mt-2 text-sm font-bold text-white">No birthdays</h3>
                  <p className="mt-1 text-sm font-semibold text-white/70">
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
                      <div key={member.id || member._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                        <div className="flex items-start justify-between">
                          <div className="flex-1">
                            <div className="flex items-center gap-3 mb-2">
                              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #EC489930 0%, #EC489920 100%)', border: '1px solid #EC489930' }}>
                                <Gift size={20} className="text-[#EC4899]" />
                              </div>
                              <div>
                                <h3 className="font-bold text-white">
                                  {member.first_name || member.firstName} {member.last_name || member.lastName}
                                </h3>
                                <p className="text-xs text-white/70 font-semibold">
                                  {format(birthday, 'MMM dd, yyyy')}
                                  {daysUntil === 0 ? ' (Today!)' : daysUntil > 0 ? ` (in ${daysUntil} days)` : ''}
                                </p>
                              </div>
                            </div>
                            {member.phone && (
                              <div className="flex items-center gap-2 mt-2 text-xs text-white/70 font-semibold">
                                <Phone size={12} />
                                {member.phone}
                              </div>
                            )}
                            {sent && (
                              <div className="mt-2 flex items-center gap-2 text-green-400 text-xs font-semibold">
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
                                    className="btn-glass-success text-xs font-bold px-3 py-2"
                                    title="Send WhatsApp"
                                  >
                                    <MessageCircle size={14} />
                                  </button>
                                )}
                                <button
                                  onClick={() => handleCall(member.phone)}
                                  className="btn-glass-primary text-xs font-bold px-3 py-2"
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
          <div className="glass-card-premium overflow-hidden">
            <div className="p-6">
              <h2 className="text-xl font-bold text-white mb-4 flex items-center gap-2">
                <Calendar className="text-blue-400" />
                Anniversaries
                <span className="glass-badge ml-2">{anniversaryMembers.length}</span>
              </h2>
              {loading ? (
                <div className="flex justify-center items-center h-64">
                  <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
                </div>
              ) : anniversaryMembers.length === 0 ? (
                <div className="text-center py-12">
                  <Calendar className="mx-auto h-12 w-12 text-white/40" />
                  <h3 className="mt-2 text-sm font-bold text-white">No anniversaries</h3>
                  <p className="mt-1 text-sm font-semibold text-white/70">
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
                      <div key={member.id || member._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                        <div className="flex items-start justify-between">
                          <div className="flex-1">
                            <div className="flex items-center gap-3 mb-2">
                              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                                <Calendar size={20} className="text-[#3B82F6]" />
                              </div>
                              <div>
                                <h3 className="font-bold text-white">
                                  {member.first_name || member.firstName} {member.last_name || member.lastName}
                                </h3>
                                <p className="text-xs text-white/70 font-semibold">
                                  {format(anniversary, 'MMM dd, yyyy')}
                                  {daysUntil === 0 ? ' (Today!)' : daysUntil > 0 ? ` (in ${daysUntil} days)` : ''}
                                </p>
                              </div>
                            </div>
                            {member.phone && (
                              <div className="flex items-center gap-2 mt-2 text-xs text-white/70 font-semibold">
                                <Phone size={12} />
                                {member.phone}
                              </div>
                            )}
                            {sent && (
                              <div className="mt-2 flex items-center gap-2 text-green-400 text-xs font-semibold">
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
                                    className="btn-glass-success text-xs font-bold px-3 py-2"
                                    title="Send WhatsApp"
                                  >
                                    <MessageCircle size={14} />
                                  </button>
                                )}
                                <button
                                  onClick={() => handleCall(member.phone)}
                                  className="btn-glass-primary text-xs font-bold px-3 py-2"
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
