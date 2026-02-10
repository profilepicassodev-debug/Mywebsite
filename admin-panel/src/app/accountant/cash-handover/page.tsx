"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { accountantApi } from "@/lib/services/api.service"
import { DollarSign, Plus, Calendar } from "lucide-react"
import { format } from 'date-fns'

export default function CashHandoverPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [handovers, setHandovers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    amount: "",
    handed_over_to: "",
    notes: "",
    date: new Date().toISOString().split('T')[0]
  })

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['accountant', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchHandovers()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const fetchHandovers = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (accountants are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await accountantApi.getCashHandover(locationParams)
      let handoversData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        handoversData = handoversData.filter((h: any) => h.location_id === userLocationId)
      }
      
      setHandovers(handoversData)
    } catch (error: any) {
      console.error("Error fetching cash handovers:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch cash handovers")
      setHandovers([])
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
      
      await accountantApi.createCashHandover(payload)
      setShowForm(false)
      setFormData({ amount: "", handed_over_to: "", notes: "", date: new Date().toISOString().split('T')[0] })
      fetchHandovers()
      toast.success("Cash handover recorded successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to record cash handover")
    }
  }

  const totalAmount = handovers.reduce((sum: number, h: any) => sum + (parseFloat(h.amount) || 0), 0)

  return (
    <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      {/* Header */}
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Cash Handover</h1>
            {(session?.user as any)?.location_name && (
              <span className="px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
                {(session?.user as any)?.location_name}
              </span>
            )}
          </div>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Record and track cash handovers
          </p>
        </div>
        <button
          onClick={() => setShowForm(true)}
          className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
        >
          <Plus className="h-4 w-4 mr-2" />
          <span>Record Handover</span>
        </button>
      </div>

      {/* Total Amount Card */}
      <div className="stat-card-premium group">
        <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
        <div className="relative z-10">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Cash Handed Over</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
              <DollarSign className="h-6 w-6 text-[#10B981]" />
            </div>
          </div>
          <div className="stat-number mb-3">₹{totalAmount.toLocaleString()}</div>
        </div>
      </div>

      {/* Record Handover Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">Record Cash Handover</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Amount (₹)</label>
                <input
                  type="number"
                  required
                  value={formData.amount}
                  onChange={(e) => setFormData({...formData, amount: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter amount"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Handed Over To</label>
                <input
                  type="text"
                  required
                  value={formData.handed_over_to}
                  onChange={(e) => setFormData({...formData, handed_over_to: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter recipient"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Date</label>
                <input
                  type="date"
                  required
                  value={formData.date}
                  onChange={(e) => setFormData({...formData, date: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Notes</label>
                <input
                  type="text"
                  value={formData.notes}
                  onChange={(e) => setFormData({...formData, notes: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Optional notes"
                />
              </div>
            </div>
            <div className="flex space-x-2 pt-4">
              <button
                type="submit"
                className="btn-glass-primary font-bold"
              >
                Record Handover
              </button>
              <button
                type="button"
                onClick={() => setShowForm(false)}
                className="btn-glass-secondary font-bold"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Handovers Table */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : (
        <div className="glass-card-premium overflow-hidden">
          <div className="p-6">
            {handovers.length === 0 ? (
              <div className="text-center py-12">
                <DollarSign className="mx-auto h-12 w-12 text-gray-400" />
                <h3 className="mt-2 text-sm font-bold text-gray-900">No cash handovers</h3>
                <p className="mt-1 text-sm font-semibold text-gray-600">No cash handovers found</p>
              </div>
            ) : (
              <div className="overflow-x-auto">
                <table className="w-full">
                  <thead>
                    <tr className="glass-table-header">
                      <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Date</th>
                      <th className="px-6 py-4 text-left text-xs font-bold text-white uppercase tracking-wider">Amount</th>
                      <th className="px-6 py-4 text-left text-xs font-bold text-white uppercase tracking-wider">Handed Over To</th>
                      <th className="px-6 py-4 text-left text-xs font-bold text-white uppercase tracking-wider">Notes</th>
                    </tr>
                  </thead>
                  <tbody>
                    {handovers.map((handover: any) => (
                      <tr key={handover.id || handover._id} className="glass-table-row">
                        <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">
                          {handover.date && format(new Date(handover.date), "MMM dd, yyyy")}
                          {handover.timestamp && format(new Date(handover.timestamp), "MMM dd, yyyy")}
                        </td>
                        <td className="px-6 py-4 whitespace-nowrap text-sm font-black text-gray-900">₹{parseFloat(handover.amount || 0).toLocaleString()}</td>
                        <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">{handover.handed_over_to || "N/A"}</td>
                        <td className="px-6 py-4 text-sm font-semibold text-gray-600">{handover.notes || "N/A"}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
          </div>
        </div>
      )}
    </div>
  )
}


