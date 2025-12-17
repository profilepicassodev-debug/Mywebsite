"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { accountantApi } from "@/lib/services/api.service"
import { Calendar, Plus, DollarSign } from "lucide-react"
import { format } from 'date-fns'

export default function PTSessionsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [sessions, setSessions] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    member_id: "",
    trainer_id: "",
    session_date: "",
    session_time: "",
    amount: "",
    status: "active"
  })

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['accountant', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchSessions()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const fetchSessions = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (accountants are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await accountantApi.getPTSessions(locationParams)
      let sessionsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        sessionsData = sessionsData.filter((s: any) => s.location_id === userLocationId)
      }
      
      setSessions(sessionsData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch PT sessions")
      setSessions([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Get user's location_id to include in the payload
      const userLocationId = session?.user?.location_id || null
      const payload = userLocationId ? { ...formData, location_id: userLocationId } : formData
      
      await accountantApi.createPTSession(payload)
      setShowForm(false)
      setFormData({ member_id: "", trainer_id: "", session_date: "", session_time: "", amount: "", status: "active" })
      fetchSessions()
      toast.success("PT session created successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create PT session")
    }
  }

  const totalRevenue = sessions.reduce((sum: number, s: any) => sum + (parseFloat(s.amount) || 0), 0)

  return (
    <div className="glass-container-premium p-8">
      {/* Header */}
      <div className="flex justify-between items-center mb-8">
        <div>
          <div className="flex items-center gap-3 mb-2">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">PT Sessions</h1>
            {(session?.user as any)?.location_name && (
              <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
                {(session?.user as any)?.location_name}
              </span>
            )}
          </div>
          <p className="text-base text-gray-600 font-semibold">
            Manage Personal Training sessions and payments
          </p>
        </div>
        <button
          onClick={() => setShowForm(true)}
          className="btn-glass-primary font-bold flex items-center"
        >
          <Plus className="h-4 w-4 mr-2" />
            <span>Add Session</span>
          </button>
        </div>

      {/* Revenue Card */}
      <div className="stat-card-premium group">
        <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
        <div className="relative z-10">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total PT Revenue</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
              <DollarSign className="h-6 w-6 text-[#10B981]" />
            </div>
          </div>
          <div className="stat-number mb-3">₹{totalRevenue.toLocaleString()}</div>
        </div>
      </div>

      {/* Add PT Session Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">Add PT Session</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Member ID</label>
                <input
                  type="text"
                  required
                  value={formData.member_id}
                  onChange={(e) => setFormData({...formData, member_id: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium text-gray-900 bg-white border-2 border-gray-300 placeholder-gray-500"
                  placeholder="Member ID"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Trainer ID</label>
                <input
                  type="text"
                  required
                  value={formData.trainer_id}
                  onChange={(e) => setFormData({...formData, trainer_id: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium text-gray-900 bg-white border-2 border-gray-300 placeholder-gray-500"
                  placeholder="Trainer ID"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Session Date</label>
                <input
                  type="date"
                  required
                  value={formData.session_date}
                  onChange={(e) => setFormData({...formData, session_date: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium text-gray-900 bg-white border-2 border-gray-300"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Session Time</label>
                <input
                  type="time"
                  required
                  value={formData.session_time}
                  onChange={(e) => setFormData({...formData, session_time: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium text-gray-900 bg-white border-2 border-gray-300"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Amount (₹)</label>
                <input
                  type="number"
                  required
                  value={formData.amount}
                  onChange={(e) => setFormData({...formData, amount: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium text-gray-900 bg-white border-2 border-gray-300 placeholder-gray-500"
                  placeholder="Enter amount"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Status</label>
                <select
                  value={formData.status}
                  onChange={(e) => setFormData({...formData, status: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium text-gray-900 bg-white border-2 border-gray-300"
                >
                  <option value="active" className="text-gray-900 bg-white">Active</option>
                  <option value="completed" className="text-gray-900 bg-white">Completed</option>
                  <option value="cancelled" className="text-gray-900 bg-white">Cancelled</option>
                </select>
              </div>
            </div>
            <div className="flex space-x-2 pt-4">
              <button
                type="submit"
                className="btn-glass-primary font-bold"
              >
                Create Session
              </button>
              <button
                type="button"
                onClick={() => setShowForm(false)}
                className="btn-glass-premium text-gray-700 font-bold px-6"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Sessions Table */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : (
        <div className="glass-card-premium overflow-hidden">
          <table className="w-full">
            <thead className="bg-white/30 border-b-2 border-white/50">
              <tr>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Member ID</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Trainer ID</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Date & Time</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Amount</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Status</th>
              </tr>
            </thead>
            <tbody className="divide-y-2 divide-white/50">
              {sessions.length === 0 ? (
                <tr>
                  <td colSpan={5} className="px-6 py-12 text-center text-gray-600 font-semibold">No PT sessions found</td>
                </tr>
              ) : (
                sessions.map((session) => (
                  <tr key={session.id} className="hover:bg-white/20 transition-colors">
                    <td className="px-6 py-4 whitespace-nowrap text-sm font-black text-gray-900">{session.member_id}</td>
                    <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">{session.trainer_id}</td>
                    <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">
                      {session.session_date && format(new Date(session.session_date), "MMM dd, yyyy")} {session.session_time}
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">₹{parseFloat(session.amount || 0).toLocaleString()}</td>
                    <td className="px-6 py-4 whitespace-nowrap">
                      <span className={`px-3 py-1.5 rounded-xl text-xs font-bold border-2 ${
                        session.status === "active" ? "bg-green-100 text-green-800 border-green-200" :
                        session.status === "completed" ? "bg-blue-100 text-blue-800 border-blue-200" :
                        "bg-red-100 text-red-800 border-red-200"
                      }`}>
                        {session.status}
                      </span>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      )}
    </div>
  )
}

