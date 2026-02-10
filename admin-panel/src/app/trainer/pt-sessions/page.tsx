"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { ptSessionsApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Calendar, Clock, User, Search, Filter, Plus, Check, X, Clock as ClockIcon, MapPin, FileText } from "lucide-react"
import { ResponsiveTable } from "@/components/responsive/ResponsiveTable"

export default function PTSessionsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [sessions, setSessions] = useState<any[]>([])
  const [isLoading, setIsLoading] = useState(true)
  const [activeTab, setActiveTab] = useState('upcoming')

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "trainer") {
      router.push("/login")
      return
    }
    fetchSessions()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router, activeTab])

  const fetchSessions = async () => {
    try {
      setIsLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      const response = await ptSessionsApi.getAll({
        trainerId: session?.user?.email,
        status: activeTab === 'upcoming' ? 'scheduled' : activeTab === 'completed' ? 'completed' : undefined,
        ...locationParams
      })
      
      let sessionsData = Array.isArray(response.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Client-side filtering as fallback
      if (userLocationId) {
        sessionsData = sessionsData.filter((s: any) => s.location_id === userLocationId)
      }
      const mockData = sessionsData.map((s: any) => ({
        id: s.id || s._id,
        memberName: s.member_name || s.memberName || `${s.member?.first_name || ''} ${s.member?.last_name || ''}`.trim(),
        date: s.date || s.session_date,
        time: s.time || s.session_time,
        duration: s.duration || '60 mins',
        type: s.type || s.session_type,
        status: s.status,
        lastSession: s.last_session || s.lastSession,
        nextSession: s.next_session || s.nextSession,
        progress: s.progress || 0,
      }))
      
      // Filter based on active tab
      const filteredData = activeTab === 'upcoming' 
        ? mockData.filter((s: any) => s.status === 'scheduled')
        : activeTab === 'completed'
        ? mockData.filter((s: any) => s.status === 'completed')
        : mockData
      
      setSessions(filteredData)
    } catch (error: any) {
      console.error("Error fetching sessions:", error)
      // Handle 403 errors gracefully
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view PT sessions.');
      } else if (error?.response?.status === 404) {
        toast.error('Resource not found. Please check your permissions.');
      } else {
        toast.error(error?.response?.data?.message || "Failed to fetch sessions")
      }
      setSessions([])
    } finally {
      setIsLoading(false)
    }
  }

  const handleStatusUpdate = async (id: number, status: string) => {
    try {
      await ptSessionsApi.update(id.toString(), { status })
      setSessions(sessions.map((s: any) => 
        s.id === id ? { ...s, status } : s
      ))
      toast.success("Session status updated")
    } catch (error: any) {
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to update sessions.');
      } else if (error?.response?.status === 404) {
        toast.error('Session not found. Please check your permissions.');
      } else {
        toast.error(error?.response?.data?.message || "Failed to update session status")
      }
    }
  }

  const columns = [
    { 
      key: 'memberName', 
      label: 'Member',
      render: (value: string, row: any) => (
        <div className="flex items-center gap-3">
          <div className="w-10 h-10 rounded-full bg-gray-200 flex items-center justify-center">
            <User size={18} className="text-gray-500" />
          </div>
          <div>
            <p className="font-medium">{value}</p>
            <p className="text-sm text-gray-500">{row.type}</p>
          </div>
        </div>
      )
    },
    { 
      key: 'date', 
      label: 'Date & Time',
      render: (date: string, row: any) => (
        <div>
          <div className="flex items-center gap-2">
            <Calendar size={16} className="text-gray-400" />
            <span>{new Date(date).toLocaleDateString('en-US', { weekday: 'short', month: 'short', day: 'numeric' })}</span>
          </div>
          <div className="flex items-center gap-2 mt-1">
            <Clock size={16} className="text-gray-400" />
            <span>{row.time} • {row.duration}</span>
          </div>
        </div>
      )
    },
    { 
      key: 'progress', 
      label: 'Progress',
      render: (value: number) => (
        <div className="w-full bg-gray-200 rounded-full h-2.5">
          <div 
            className={`h-2.5 rounded-full ${
              value > 70 ? 'bg-green-500' : value > 40 ? 'bg-yellow-500' : 'bg-red-500'
            }`} 
            style={{ width: `${value}%` }}
          ></div>
          <p className="text-xs mt-1 text-gray-500">{value}% complete</p>
        </div>
      )
    },
    {
      key: 'actions',
      label: 'Actions',
      render: (_: any, row: any) => (
        <div className="flex gap-2">
          {row.status === 'scheduled' && (
            <>
              <button 
                onClick={() => handleStatusUpdate(row.id, 'completed')}
                className="p-2 text-green-600 hover:bg-green-50 rounded-full"
                title="Mark as Completed"
              >
                <Check size={18} />
              </button>
              <button 
                onClick={() => handleStatusUpdate(row.id, 'cancelled')}
                className="p-2 text-red-600 hover:bg-red-50 rounded-full"
                title="Cancel Session"
              >
                <X size={18} />
              </button>
            </>
          )}
          <button 
            onClick={() => {}}
            className="p-2 text-brand-light-blue hover:bg-brand-light-blue/10 rounded-full"
            title="View Details"
          >
            <User size={18} />
          </button>
        </div>
      )
    }
  ]

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">PT Sessions</h1>
            {userLocationName && (
              <span className="glass-badge flex items-center gap-1.5 px-2 sm:px-3 py-1 rounded-lg sm:rounded-full text-xs sm:text-sm font-bold w-fit">
                <MapPin size={12} className="sm:w-3.5 sm:h-3.5 text-gray-600" />
                <span className="text-gray-900 truncate">{userLocationName}</span>
              </span>
            )}
          </div>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Manage your personal training sessions
          </p>
        </div>
        <div className="flex flex-col sm:flex-row gap-2 sm:gap-3 w-full sm:w-auto">
          <div className="relative w-full sm:w-auto">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={16} />
            <input 
              type="text"
              id="member-search-trainer-pt-sessions"
              name="member-search-trainer-pt-sessions"
              placeholder="Search members..." 
              className="glass-input pl-10 pr-4 py-2 sm:py-2.5 rounded-xl font-medium w-full sm:w-auto text-sm sm:text-base"
            />
          </div>
          <button
            onClick={() => router.push("/front-desk/pt-record-card")}
            className="btn-glass-premium font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
          >
            <FileText size={16} className="sm:w-4 sm:h-4 mr-2" />
            PT Record Cards
          </button>
          <button className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto">
            <Plus size={16} className="sm:w-4 sm:h-4 mr-2" />
            New Session
          </button>
        </div>
      </div>

      {/* Tabs Navigation */}
      <div className="glass-card-premium overflow-hidden mb-6">
        <div className="border-b-2 border-white/50">
          <nav className="flex -mb-px">
            <button
              onClick={() => setActiveTab('upcoming')}
              className={`py-2.5 sm:py-4 px-4 sm:px-6 text-center border-b-2 font-bold text-xs sm:text-sm transition-colors ${
                activeTab === 'upcoming'
                  ? 'glass-tab-button-active'
                  : 'glass-tab-button'
              }`}
            >
              <div className="flex items-center justify-center gap-2">
                <ClockIcon size={14} className="sm:w-4 sm:h-4" />
                <span>Upcoming</span>
                <span className="ml-1 glass-badge text-xs">
                  {sessions.filter((s: any) => s.status === 'scheduled').length}
                </span>
              </div>
            </button>
            <button
              onClick={() => setActiveTab('completed')}
              className={`py-2.5 sm:py-4 px-4 sm:px-6 text-center border-b-2 font-bold text-xs sm:text-sm transition-colors ${
                activeTab === 'completed'
                  ? 'glass-tab-button-active'
                  : 'glass-tab-button'
              }`}
            >
              <div className="flex items-center justify-center gap-2">
                <Check size={14} className="sm:w-4 sm:h-4" />
                <span>Completed</span>
                <span className="ml-1 glass-badge text-xs">
                  {sessions.filter((s: any) => s.status === 'completed').length}
                </span>
              </div>
            </button>
          </nav>
        </div>
        
        <div className="p-4 sm:p-6">
          <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-3 sm:gap-4 mb-4">
            <h3 className="text-base sm:text-lg font-black text-gray-900">
              {activeTab === 'upcoming' ? 'Upcoming Sessions' : 'Session History'}
            </h3>
            <div className="flex items-center gap-2 w-full sm:w-auto">
              <button className="btn-glass-premium p-2 text-gray-700 flex-shrink-0">
                <Filter size={16} className="sm:w-4 sm:h-4" />
              </button>
              <button className="btn-glass-premium p-2 text-gray-700 flex-shrink-0">
                <Clock size={16} className="sm:w-4 sm:h-4" />
              </button>
            </div>
          </div>
          
          {isLoading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : sessions.length === 0 ? (
            <div className="text-center py-12">
              <Calendar className="mx-auto h-12 w-12 text-gray-400" />
              <h3 className="mt-2 text-sm font-black text-gray-900">No sessions</h3>
              <p className="mt-1 text-sm text-gray-600 font-semibold">
                {activeTab === 'upcoming' ? 'No upcoming sessions found.' : 'No completed sessions found.'}
              </p>
            </div>
          ) : (
            <ResponsiveTable>
              <table className="w-full min-w-[600px]">
                <thead className="bg-white/30 border-b-2 border-white/50">
                  <tr>
                    <th className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Member</th>
                    <th className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Date & Time</th>
                    <th className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Progress</th>
                    <th className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y-2 divide-white/50">
                  {sessions.map((session: any) => (
                    <tr key={session.id} className="hover:bg-white/20 transition-colors">
                      <td className="px-4 sm:px-6 py-3 sm:py-4">
                        <div className="flex items-center gap-3">
                          <div className="w-10 h-10 rounded-full bg-white/30 flex items-center justify-center border-2 border-white/50">
                            <User size={18} className="text-gray-600" />
                          </div>
                          <div>
                            <p className="font-black text-gray-900">{session.memberName}</p>
                            <p className="text-sm font-semibold text-gray-600">{session.type}</p>
                          </div>
                        </div>
                      </td>
                      <td className="px-4 sm:px-6 py-3 sm:py-4">
                        <div>
                          <div className="flex items-center gap-2">
                            <Calendar size={14} className="sm:w-4 sm:h-4 text-gray-400 flex-shrink-0" />
                            <span className="text-xs sm:text-sm font-semibold text-gray-900">{new Date(session.date).toLocaleDateString('en-US', { weekday: 'short', month: 'short', day: 'numeric' })}</span>
                          </div>
                          <div className="flex items-center gap-2 mt-1">
                            <Clock size={14} className="sm:w-4 sm:h-4 text-gray-400 flex-shrink-0" />
                            <span className="text-xs sm:text-sm font-semibold text-gray-900">{session.time} • {session.duration}</span>
                          </div>
                        </div>
                      </td>
                      <td className="px-4 sm:px-6 py-3 sm:py-4">
                        <div className="w-full bg-white/20 rounded-full h-2.5">
                          <div 
                            className={`h-2.5 rounded-full ${
                              session.progress > 70 ? 'bg-[#10B981]' : session.progress > 40 ? 'bg-[#F59E0B]' : 'bg-[#EF4444]'
                            }`} 
                            style={{ width: `${session.progress}%` }}
                          ></div>
                        </div>
                        <p className="text-xs font-semibold text-gray-600 mt-1">{session.progress}% complete</p>
                      </td>
                      <td className="px-4 sm:px-6 py-3 sm:py-4">
                        <div className="flex gap-1.5 sm:gap-2">
                          {session.status === 'scheduled' && (
                            <>
                              <button 
                                onClick={() => handleStatusUpdate(session.id, 'completed')}
                                className="btn-glass-success p-1.5 sm:p-2"
                                title="Mark as Completed"
                              >
                                <Check size={14} className="sm:w-4 sm:h-4" />
                              </button>
                              <button 
                                onClick={() => handleStatusUpdate(session.id, 'cancelled')}
                                className="btn-glass-danger p-1.5 sm:p-2"
                                title="Cancel Session"
                              >
                                <X size={14} className="sm:w-4 sm:h-4" />
                              </button>
                            </>
                          )}
                          <button 
                            onClick={() => {}}
                            className="btn-glass-premium p-1.5 sm:p-2 text-gray-700"
                            title="View Details"
                          >
                            <User size={14} className="sm:w-4 sm:h-4" />
                          </button>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </ResponsiveTable>
          )}
        </div>
      </div>
      
      {/* Summary Section */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-6">
        <div className="glass-card-premium p-4 sm:p-6">
          <h3 className="text-base sm:text-lg font-black text-gray-900 mb-3 sm:mb-4">Today's Schedule</h3>
          <div className="space-y-4">
            {sessions
              .filter((s: any) => s.status === 'scheduled')
              .slice(0, 3)
              .map((session: any) => (
                <div key={session.id} className="glass-list-item p-3 rounded-xl">
                  <div className="flex justify-between items-start">
                    <div>
                      <p className="font-black text-gray-900">{session.memberName}</p>
                      <p className="text-sm font-semibold text-gray-600 mt-1">{session.time} • {session.duration}</p>
                    </div>
                    <span className="glass-badge">
                      {session.type}
                    </span>
                  </div>
                </div>
              ))}
            {sessions.filter((s: any) => s.status === 'scheduled').length === 0 && (
              <p className="text-sm font-semibold text-gray-600 text-center py-4">No sessions scheduled for today</p>
            )}
          </div>
        </div>
        
        <div className="md:col-span-2 glass-card-premium p-4 sm:p-6 overflow-hidden">
          <h3 className="text-base sm:text-lg font-black text-gray-900 mb-3 sm:mb-4">Member Progress</h3>
          <div className="overflow-x-auto">
            <table className="min-w-full">
              <thead className="bg-white/30 border-b-2 border-white/50">
                <tr>
                  <th className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Member</th>
                  <th className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Last Session</th>
                  <th className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Next Session</th>
                  <th className="px-4 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Progress</th>
                </tr>
              </thead>
              <tbody className="divide-y-2 divide-white/50">
                {sessions.slice(0, 4).map((session: any) => (
                  <tr key={session.id} className="hover:bg-white/20 transition-colors">
                    <td className="px-4 sm:px-6 py-2 sm:py-3">
                      <div className="flex items-center gap-2">
                        <div className="w-8 h-8 rounded-full bg-white/30 flex items-center justify-center border-2 border-white/50">
                          <User size={14} className="text-gray-600" />
                        </div>
                        <span className="font-black text-gray-900">{session.memberName}</span>
                      </div>
                    </td>
                    <td className="px-4 sm:px-6 py-2 sm:py-3 text-xs sm:text-sm font-semibold text-gray-900">
                      {session.lastSession ? new Date(session.lastSession).toLocaleDateString() : 'N/A'}
                    </td>
                    <td className="px-4 sm:px-6 py-2 sm:py-3 text-xs sm:text-sm font-semibold text-gray-900">
                      {session.nextSession ? new Date(session.nextSession).toLocaleDateString() : 'N/A'}
                    </td>
                    <td className="px-4 sm:px-6 py-2 sm:py-3">
                      <div className="w-full bg-white/20 rounded-full h-2">
                        <div 
                          className={`h-2 rounded-full ${
                            session.progress > 70 ? 'bg-[#10B981]' : session.progress > 40 ? 'bg-[#F59E0B]' : 'bg-[#EF4444]'
                          }`} 
                          style={{ width: `${session.progress}%` }}
                        ></div>
                      </div>
                      <p className="text-xs font-semibold text-gray-600 mt-1">{session.progress}% complete</p>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  )
}

