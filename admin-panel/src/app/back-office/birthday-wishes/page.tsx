"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { backOfficeApi, membersApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Gift, Calendar, Send, CheckCircle, Phone } from "lucide-react"
import { format, isToday, parseISO } from "date-fns"

export default function BirthdayWishesPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [members, setMembers] = useState<any[]>([])
  const [wishes, setWishes] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [filter, setFilter] = useState<'today' | 'upcoming' | 'all'>('today')

  const fetchData = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [membersResponse, wishesResponse] = await Promise.all([
        membersApi.getAll({ ...locationParams, limit: 5000, page: 1 }), // Fetch all members (current: ~1834)
        backOfficeApi.getBirthdayWishes()
      ])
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
      
      let wishesData = Array.isArray(wishesResponse?.data) ? wishesResponse.data : (Array.isArray(wishesResponse) ? wishesResponse : [])
      
      // Filter by location on client side as fallback (backend should already filter)
      if (userLocationId) {
        wishesData = wishesData.filter((w: any) => {
          const member = membersData.find((m: any) => (m.id || m._id) === w.member_id)
          return member && (!member.location_id || member.location_id === userLocationId)
        })
      }
      
      setMembers(membersData)
      setWishes(wishesData)
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view birthday wishes.')
      } else {
        toast.error(error?.response?.data?.message || "Failed to fetch data")
      }
      setMembers([])
      setWishes([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['back_office', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchData()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const getMembersWithBirthdays = () => {
    const today = new Date()
    return members.filter((member: any) => {
      if (!member.birthday && !member.date_of_birth) return false
      const birthday = new Date(member.birthday || member.date_of_birth)
      birthday.setFullYear(today.getFullYear())
      
      if (filter === 'today') {
        return isToday(birthday)
      } else if (filter === 'upcoming') {
        const daysDiff = Math.floor((birthday.getTime() - today.getTime()) / (1000 * 60 * 60 * 24))
        return daysDiff > 0 && daysDiff <= 7
      }
      return true
    })
  }

  const getMembersWithAnniversaries = () => {
    const today = new Date()
    return members.filter((member: any) => {
      if (!member.anniversary_date && !member.join_date) return false
      const anniversary = new Date(member.anniversary_date || member.join_date)
      anniversary.setFullYear(today.getFullYear())
      
      if (filter === 'today') {
        return isToday(anniversary)
      } else if (filter === 'upcoming') {
        const daysDiff = Math.floor((anniversary.getTime() - today.getTime()) / (1000 * 60 * 60 * 24))
        return daysDiff > 0 && daysDiff <= 7
      }
      return true
    })
  }

  const getFestivalMembers = () => {
    // This would typically come from a festivals/events API
    // For now, return empty array
    return []
  }

  const handleSendWish = async (memberId: string, type: 'birthday' | 'anniversary' | 'festival', festivalName?: string) => {
    try {
      const member = members.find(m => (m.id || m._id) === memberId)
      if (!member) {
        toast.error("Member not found")
        return
      }

      let message = ""
      if (type === 'birthday') {
        message = `🎉 Happy Birthday ${member.first_name || member.firstName}! 🎂 Wishing you a year full of health, happiness, and amazing fitness achievements! 💪`
      } else if (type === 'anniversary') {
        message = `🎊 Happy Anniversary ${member.first_name || member.firstName}! Thank you for being part of The XL Gym family! Here's to another year of fitness success! 💪`
      } else if (type === 'festival' && festivalName) {
        message = `🎉 Happy ${festivalName} ${member.first_name || member.firstName}! Wishing you and your family a wonderful celebration! 🎊`
      }

      // Open WhatsApp
      if (member.phone) {
        const whatsappUrl = `https://wa.me/${member.phone}?text=${encodeURIComponent(message)}`
        window.open(whatsappUrl, '_blank')
      }

      // Record wish
      await backOfficeApi.sendBirthdayWish({
        member_id: memberId,
        wish_type: type,
        message,
        sent_via: 'whatsapp',
        sent_by: session?.user?.email,
        festival_name: festivalName
      })

      toast.success(`${type === 'birthday' ? 'Birthday' : type === 'anniversary' ? 'Anniversary' : 'Festival'} wish sent successfully`)
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to send wish")
    }
  }

  const hasWishBeenSent = (memberId: string, type: 'birthday' | 'anniversary' | 'festival') => {
    return wishes.some((w: any) => 
      (w.member_id || w.memberId) === memberId && 
      w.wish_type === type &&
      isToday(new Date(w.sent_at || w.created_at))
    )
  }

  const birthdayMembers = getMembersWithBirthdays()
  const anniversaryMembers = getMembersWithAnniversaries()
  const festivalMembers = getFestivalMembers()

  return (
    <div className="glass-container-premium p-8">
      <div className="mb-8">
        <div className="flex items-center gap-3 mb-2">
          <h1 className="text-3xl font-black text-gray-900 tracking-tight">Birthday, Anniversary & Festival Wishes</h1>
          {userLocationName && (
            <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
              {userLocationName}
            </span>
          )}
        </div>
        <p className="text-base text-gray-600 font-semibold">
          Send wishes for birthdays, anniversaries, and festivals to members
        </p>
      </div>

      {/* Filter Tabs */}
      <div className="glass-card-premium overflow-hidden mb-6">
        <div className="border-b-2 border-white/50">
          <nav className="flex -mb-px">
            {[
              { id: 'today', label: 'Today', count: birthdayMembers.length + anniversaryMembers.length },
              { id: 'upcoming', label: 'Upcoming (7 days)', count: getMembersWithBirthdays().length + getMembersWithAnniversaries().length },
              { id: 'all', label: 'All', count: members.length },
            ].map((tab) => (
              <button
                key={tab.id}
                onClick={() => setFilter(tab.id as any)}
                className={`py-4 px-6 text-center border-b-2 font-bold text-sm transition-colors ${
                  filter === tab.id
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
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Birthday Wishes */}
        <div className="glass-card-premium overflow-hidden">
          <div className="p-6">
            <h2 className="text-xl font-black text-gray-900 mb-4 flex items-center gap-2">
              <Gift className="text-pink-400" />
              Birthdays
            </h2>
            {loading ? (
              <div className="flex justify-center items-center h-64">
                <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
              </div>
            ) : birthdayMembers.length === 0 ? (
              <div className="text-center py-12">
                <Gift className="mx-auto h-12 w-12 text-gray-400" />
                <h3 className="mt-2 text-sm font-black text-gray-900">No birthdays</h3>
                <p className="mt-1 text-sm font-semibold text-gray-600">
                  No birthdays {filter === 'today' ? 'today' : filter === 'upcoming' ? 'in the next 7 days' : 'found'}
                </p>
              </div>
            ) : (
              <div className="space-y-4 max-h-96 overflow-y-auto">
                {birthdayMembers.map((member: any) => {
                  const birthday = new Date(member.birthday || member.date_of_birth)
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
                              <h3 className="font-black text-gray-900 text-sm">
                                {member.first_name || member.firstName} {member.last_name || member.lastName}
                              </h3>
                              <p className="text-xs text-gray-600 font-semibold">
                                {format(birthday, 'MMM dd')}
                              </p>
                            </div>
                          </div>
                          {sent && (
                            <div className="mt-2 flex items-center gap-2 text-green-400 text-xs font-semibold">
                              <CheckCircle size={14} />
                              Sent today
                            </div>
                          )}
                        </div>
                        {!sent && (
                          <button
                            onClick={() => handleSendWish(member.id || member._id, 'birthday')}
                            className="btn-glass-primary text-xs font-bold px-3 py-1"
                          >
                            <Send size={12} className="mr-1" />
                            Send
                          </button>
                        )}
                      </div>
                    </div>
                  )
                })}
              </div>
            )}
          </div>
        </div>

        {/* Anniversary Wishes */}
        <div className="glass-card-premium overflow-hidden">
          <div className="p-6">
            <h2 className="text-xl font-black text-gray-900 mb-4 flex items-center gap-2">
              <Calendar className="text-blue-400" />
              Anniversaries
            </h2>
            {loading ? (
              <div className="flex justify-center items-center h-64">
                <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
              </div>
            ) : anniversaryMembers.length === 0 ? (
              <div className="text-center py-12">
                <Calendar className="mx-auto h-12 w-12 text-gray-400" />
                <h3 className="mt-2 text-sm font-black text-gray-900">No anniversaries</h3>
                <p className="mt-1 text-sm font-semibold text-gray-600">
                  No anniversaries {filter === 'today' ? 'today' : filter === 'upcoming' ? 'in the next 7 days' : 'found'}
                </p>
              </div>
            ) : (
              <div className="space-y-4 max-h-96 overflow-y-auto">
                {anniversaryMembers.map((member: any) => {
                  const anniversary = new Date(member.anniversary_date || member.join_date)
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
                              <h3 className="font-black text-gray-900 text-sm">
                                {member.first_name || member.firstName} {member.last_name || member.lastName}
                              </h3>
                              <p className="text-xs text-gray-600 font-semibold">
                                {format(anniversary, 'MMM dd')}
                              </p>
                            </div>
                          </div>
                          {sent && (
                            <div className="mt-2 flex items-center gap-2 text-green-400 text-xs font-semibold">
                              <CheckCircle size={14} />
                              Sent today
                            </div>
                          )}
                        </div>
                        {!sent && (
                          <button
                            onClick={() => handleSendWish(member.id || member._id, 'anniversary')}
                            className="btn-glass-primary text-xs font-bold px-3 py-1"
                          >
                            <Send size={12} className="mr-1" />
                            Send
                          </button>
                        )}
                      </div>
                    </div>
                  )
                })}
              </div>
            )}
          </div>
        </div>

        {/* Festival Wishes */}
        <div className="glass-card-premium overflow-hidden">
          <div className="p-6">
            <h2 className="text-xl font-black text-gray-900 mb-4 flex items-center gap-2">
              <Gift className="text-yellow-400" />
              Festivals
            </h2>
            {loading ? (
              <div className="flex justify-center items-center h-64">
                <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
              </div>
            ) : festivalMembers.length === 0 ? (
              <div className="text-center py-12">
                <Gift className="mx-auto h-12 w-12 text-gray-400" />
                <h3 className="mt-2 text-sm font-black text-gray-900">No festivals</h3>
                <p className="mt-1 text-sm font-semibold text-gray-600">
                  No upcoming festivals
                </p>
              </div>
            ) : (
              <div className="space-y-4 max-h-96 overflow-y-auto">
                {festivalMembers.map((member: any) => (
                  <div key={member.id || member._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                    <div className="flex items-start justify-between">
                      <div className="flex-1">
                        <h3 className="font-black text-gray-900 text-sm">
                          {member.first_name || member.firstName} {member.last_name || member.lastName}
                        </h3>
                        <p className="text-xs text-gray-600 font-semibold">
                          {member.festival_name}
                        </p>
                      </div>
                      <button
                        onClick={() => handleSendWish(member.id || member._id, 'festival', member.festival_name)}
                        className="btn-glass-primary text-xs font-bold px-3 py-1"
                      >
                        <Send size={12} className="mr-1" />
                        Send
                      </button>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  )
}

