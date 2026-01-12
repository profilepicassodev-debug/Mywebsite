"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { cafeApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Gift, Calendar, Phone, Cake, Celebration, Search, X, CheckCircle } from "lucide-react"
import { format, isToday, differenceInDays } from "date-fns"

export default function CafeBirthdayWishesPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [wishes, setWishes] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [filter, setFilter] = useState<'today' | 'upcoming'>('today')
  const [searchTerm, setSearchTerm] = useState("")

  const fetchWishes = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const response = await cafeApi.getBirthdayAnniversaryCalls({
        days_ahead: 7,
        ...(userLocationId ? { location_id: userLocationId } : {})
      })
      
      let wishesData: any[] = []
      if (Array.isArray(response?.data)) {
        wishesData = response.data
      } else if (Array.isArray(response)) {
        wishesData = response
      }

      setWishes(wishesData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch birthday/anniversary calls")
      setWishes([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['cafe', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchWishes()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router, filter])

  const handleRecordCall = async (memberId: string, eventType: string) => {
    try {
      await cafeApi.recordBirthdayAnniversaryCall({
        member_id: memberId,
        event_type: eventType,
      })
      toast.success("Call recorded successfully")
      fetchWishes()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to record call")
    }
  }

  const filteredWishes = wishes.filter((wish) => {
    // Filter by date
    const daysUntil = wish.days_until ?? 999
    if (filter === 'today' && daysUntil !== 0) return false
    if (filter === 'upcoming' && (daysUntil <= 0 || daysUntil > 7)) return false

    // Filter by search
    if (searchTerm) {
      const memberName = `${wish.first_name || ''} ${wish.last_name || ''}`.toLowerCase()
      const phone = (wish.phone || '').toLowerCase()
      return memberName.includes(searchTerm.toLowerCase()) || phone.includes(searchTerm.toLowerCase())
    }

    return true
  })

  const getMemberName = (wish: any) => {
    return `${wish.first_name || ''} ${wish.last_name || ''}`.trim() || 'Unknown Member'
  }

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6">
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Birthday & Anniversary Wishes</h1>
          {userLocationName && (
            <span className="glass-badge flex items-center gap-1.5 px-2 sm:px-3 py-1 rounded-lg sm:rounded-full text-xs sm:text-sm font-bold w-fit">
              <span className="text-gray-900 truncate">{userLocationName}</span>
            </span>
          )}
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
          Call members to wish them on their birthdays and anniversaries
        </p>
      </div>

      {/* Filters */}
      <div className="glass-card-premium p-4 sm:p-6 mb-4 sm:mb-6">
        <div className="flex flex-col sm:flex-row items-stretch sm:items-center gap-3 sm:gap-4 mb-4">
          <div className="flex gap-2 flex-1 sm:flex-none">
            <button
              onClick={() => setFilter('today')}
              className={`flex-1 sm:flex-none px-3 sm:px-4 py-2 rounded-lg sm:rounded-xl text-xs sm:text-sm font-bold transition-colors ${
                filter === 'today'
                  ? "bg-[#87CEEB] text-gray-900"
                  : "bg-white/20 text-gray-700 hover:bg-white/30"
              }`}
            >
              Today
            </button>
            <button
              onClick={() => setFilter('upcoming')}
              className={`flex-1 sm:flex-none px-3 sm:px-4 py-2 rounded-lg sm:rounded-xl text-xs sm:text-sm font-bold transition-colors ${
                filter === 'upcoming'
                  ? "bg-[#87CEEB] text-gray-900"
                  : "bg-white/20 text-gray-700 hover:bg-white/30"
              }`}
            >
              <span className="hidden sm:inline">Upcoming (7 days)</span>
              <span className="sm:hidden">Upcoming</span>
            </button>
          </div>
        </div>
        <div className="relative">
          <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 h-4 w-4 sm:h-5 sm:w-5 text-gray-400" />
          <input
            type="text"
            placeholder="Search by member name or phone..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="w-full pl-9 sm:pl-10 pr-3 sm:pr-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl border-2 border-white/60 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium text-gray-900 text-sm sm:text-base"
          />
        </div>
      </div>

      {/* Wishes List */}
      {loading ? (
        <div className="flex justify-center items-center h-48 sm:h-64">
          <div className="animate-spin rounded-full h-10 w-10 sm:h-12 sm:w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : filteredWishes.length === 0 ? (
        <div className="glass-card-premium p-8 sm:p-12 text-center">
          <Gift className="h-12 w-12 sm:h-16 sm:w-16 text-gray-400 mx-auto mb-3 sm:mb-4" />
          <p className="text-sm sm:text-base text-gray-600 font-semibold">No birthdays or anniversaries found</p>
        </div>
      ) : (
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-6">
          {filteredWishes.map((wish: any) => {
            const memberName = getMemberName(wish)
            const eventType = wish.event_type || 'birthday'
            const daysUntil = wish.days_until ?? 999
            const isToday = daysUntil === 0
            const eventDate = wish.event_date ? new Date(wish.event_date) : null
            const called = wish.called || wish.call_recorded

            return (
              <div
                key={wish.id || wish._id}
                className={`glass-card-premium p-4 sm:p-6 hover:scale-[1.02] transition-transform ${
                  isToday ? 'border-2 border-yellow-400' : ''
                }`}
              >
                <div className="flex items-start justify-between mb-3 sm:mb-4 gap-2">
                  <div className="flex items-center gap-2 sm:gap-3 flex-1 min-w-0">
                    <div className={`p-2 sm:p-3 rounded-lg sm:rounded-xl flex-shrink-0 ${
                      eventType === 'birthday' ? 'bg-pink-100' : 'bg-purple-100'
                    }`}>
                      {eventType === 'birthday' ? (
                        <Cake className="h-4 w-4 sm:h-5 sm:w-5 text-pink-600" />
                      ) : (
                        <Celebration className="h-4 w-4 sm:h-5 sm:w-5 text-purple-600" />
                      )}
                    </div>
                    <div className="flex-1 min-w-0">
                      <h3 className="font-bold text-gray-900 text-base sm:text-lg truncate">{memberName}</h3>
                      <p className="text-xs sm:text-sm text-gray-600 capitalize truncate">{eventType}</p>
                    </div>
                  </div>
                  {isToday && (
                    <span className="px-2 sm:px-3 py-0.5 sm:py-1 rounded-full text-[10px] sm:text-xs font-bold bg-yellow-100 text-yellow-700 whitespace-nowrap flex-shrink-0">
                      Today!
                    </span>
                  )}
                </div>

                {eventDate && (
                  <div className="flex items-center gap-1.5 sm:gap-2 text-xs sm:text-sm text-gray-600 mb-2">
                    <Calendar size={12} className="sm:hidden" />
                    <Calendar size={14} className="hidden sm:block" />
                    <span className="truncate">{format(eventDate, 'MMM dd, yyyy')}</span>
                  </div>
                )}

                {daysUntil > 0 && daysUntil <= 7 && (
                  <div className="text-xs sm:text-sm text-gray-600 mb-2">
                    In {daysUntil} day{daysUntil === 1 ? '' : 's'}
                  </div>
                )}

                {wish.phone && (
                  <div className="flex items-center gap-1.5 sm:gap-2 text-xs sm:text-sm text-gray-600 mb-3 sm:mb-4">
                    <Phone size={12} className="sm:hidden" />
                    <Phone size={14} className="hidden sm:block" />
                    <span className="truncate">{wish.phone}</span>
                  </div>
                )}

                {!called ? (
                  <button
                    onClick={() => handleRecordCall(wish.id || wish._id, eventType)}
                    className="w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl bg-[#87CEEB] text-gray-900 font-bold hover:bg-[#87CEEB]/80 transition-colors text-xs sm:text-sm"
                  >
                    Record Call
                  </button>
                ) : (
                  <div className="w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl bg-green-100 text-green-700 font-bold text-center flex items-center justify-center gap-1.5 sm:gap-2 text-xs sm:text-sm">
                    <CheckCircle size={16} className="sm:hidden" />
                    <CheckCircle size={18} className="hidden sm:block" />
                    <span>Call Recorded</span>
                  </div>
                )}
              </div>
            )
          })}
        </div>
      )}
    </div>
  )
}
