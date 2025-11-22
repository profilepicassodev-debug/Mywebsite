"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { ptSessionsApi } from "@/lib/services/api.service"
import { PageTemplate, DataTable } from "@/components/PageTemplate"
import { Calendar, Clock, User, Search, Filter, Plus, Check, X, Clock as ClockIcon } from "lucide-react"

export default function PTSessionsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [sessions, setSessions] = useState([])
  const [isLoading, setIsLoading] = useState(true)
  const [activeTab, setActiveTab] = useState('upcoming')

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "trainer") {
      router.push("/login")
      return
    }
    fetchSessions()
  }, [session, status, router, activeTab])

  const fetchSessions = async () => {
    try {
      setIsLoading(true)
      const response = await ptSessionsApi.getAll({
        trainerId: session?.user?.email,
        status: activeTab === 'upcoming' ? 'scheduled' : activeTab === 'completed' ? 'completed' : undefined,
      })
      
      const sessionsData = Array.isArray(response.data) ? response.data : response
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
      toast.error(error?.response?.data?.message || "Failed to fetch sessions")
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
      toast.error(error?.response?.data?.message || "Failed to update session status")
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
            className="p-2 text-blue-600 hover:bg-blue-50 rounded-full"
            title="View Details"
          >
            <User size={18} />
          </button>
        </div>
      )
    }
  ]

  return (
    <PageTemplate 
      title="PT Sessions"
      actions={
        <div className="flex gap-3">
          <div className="relative">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
            <input 
              type="text" 
              placeholder="Search members..." 
              className="pl-10 pr-4 py-2 border rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
            />
          </div>
          <button className="flex items-center gap-2 px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700">
            <Plus size={18} />
            New Session
          </button>
        </div>
      }
    >
      <div className="bg-white rounded-lg shadow overflow-hidden mb-6">
        <div className="border-b border-gray-200">
          <nav className="flex -mb-px">
            <button
              onClick={() => setActiveTab('upcoming')}
              className={`py-4 px-6 text-center border-b-2 font-medium text-sm ${
                activeTab === 'upcoming'
                  ? 'border-blue-500 text-blue-600'
                  : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
              }`}
            >
              <div className="flex items-center justify-center gap-2">
                <ClockIcon size={16} />
                <span>Upcoming</span>
                <span className="ml-1 bg-blue-100 text-blue-800 text-xs font-semibold px-2.5 py-0.5 rounded-full">
                  {sessions.filter((s: any) => s.status === 'scheduled').length}
                </span>
              </div>
            </button>
            <button
              onClick={() => setActiveTab('completed')}
              className={`py-4 px-6 text-center border-b-2 font-medium text-sm ${
                activeTab === 'completed'
                  ? 'border-blue-500 text-blue-600'
                  : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
              }`}
            >
              <div className="flex items-center justify-center gap-2">
                <Check size={16} />
                <span>Completed</span>
                <span className="ml-1 bg-green-100 text-green-800 text-xs font-semibold px-2.5 py-0.5 rounded-full">
                  {sessions.filter((s: any) => s.status === 'completed').length}
                </span>
              </div>
            </button>
          </nav>
        </div>
        
        <div className="p-4">
          <div className="flex justify-between items-center mb-4">
            <h3 className="text-lg font-semibold">
              {activeTab === 'upcoming' ? 'Upcoming Sessions' : 'Session History'}
            </h3>
            <div className="flex items-center gap-2">
              <button className="p-2 text-gray-600 hover:bg-gray-100 rounded-lg">
                <Filter size={18} />
              </button>
              <button className="p-2 text-gray-600 hover:bg-gray-100 rounded-lg">
                <Clock size={18} />
              </button>
            </div>
          </div>
          
          <DataTable 
            columns={columns} 
            data={sessions}
            isLoading={isLoading}
            emptyText={`No ${activeTab} sessions found`}
          />
        </div>
      </div>
      
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
        <div className="bg-white p-6 rounded-lg shadow">
          <h3 className="font-semibold mb-4">Today's Schedule</h3>
          <div className="space-y-4">
            {sessions
              .filter((s: any) => s.status === 'scheduled')
              .slice(0, 3)
              .map((session: any) => (
                <div key={session.id} className="p-3 border rounded-lg hover:bg-gray-50">
                  <div className="flex justify-between items-start">
                    <div>
                      <p className="font-medium">{session.memberName}</p>
                      <p className="text-sm text-gray-500">{session.time} • {session.duration}</p>
                    </div>
                    <span className="px-2 py-1 bg-blue-100 text-blue-800 text-xs rounded-full">
                      {session.type}
                    </span>
                  </div>
                </div>
              ))}
            {sessions.filter((s: any) => s.status === 'scheduled').length === 0 && (
              <p className="text-sm text-gray-500 text-center py-4">No sessions scheduled for today</p>
            )}
          </div>
        </div>
        
        <div className="md:col-span-2 bg-white p-6 rounded-lg shadow">
          <h3 className="font-semibold mb-4">Member Progress</h3>
          <div className="overflow-x-auto">
            <table className="min-w-full">
              <thead>
                <tr className="text-left text-sm text-gray-500 border-b">
                  <th className="pb-2">Member</th>
                  <th className="pb-2">Last Session</th>
                  <th className="pb-2">Next Session</th>
                  <th className="pb-2">Progress</th>
                </tr>
              </thead>
              <tbody className="divide-y">
                {sessions.slice(0, 4).map((session: any) => (
                  <tr key={session.id} className="hover:bg-gray-50">
                    <td className="py-3">
                      <div className="flex items-center gap-2">
                        <div className="w-8 h-8 rounded-full bg-gray-200 flex items-center justify-center">
                          <User size={14} className="text-gray-500" />
                        </div>
                        <span className="font-medium">{session.memberName}</span>
                      </div>
                    </td>
                    <td className="text-sm text-gray-600">
                      {new Date(session.lastSession).toLocaleDateString()}
                    </td>
                    <td className="text-sm text-gray-600">
                      {new Date(session.nextSession).toLocaleDateString()}
                    </td>
                    <td>
                      <div className="w-full bg-gray-200 rounded-full h-2">
                        <div 
                          className={`h-2 rounded-full ${
                            session.progress > 70 ? 'bg-green-500' : session.progress > 40 ? 'bg-yellow-500' : 'bg-red-500'
                          }`} 
                          style={{ width: `${session.progress}%` }}
                        ></div>
                      </div>
                      <p className="text-xs text-gray-500 mt-1">{session.progress}% complete</p>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </PageTemplate>
  )
}
