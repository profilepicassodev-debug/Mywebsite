"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi } from "@/lib/services/api.service"
import { User, DollarSign, Plus, Calendar, CheckCircle } from "lucide-react"
import { format } from "date-fns"

export default function NonMemberBCPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [bcRecords, setBcRecords] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    client_name: "",
    phone: "",
    email: "",
    bc_date: format(new Date(), 'yyyy-MM-dd'),
    amount: "",
    payment_status: "pending", // pending, paid, partial
    payment_method: "cash", // cash, card, upi, online
    notes: ""
  })

  const fetchBCRecords = async () => {
    try {
      setLoading(true)
      const response = await nutritionistApi.getNonMemberBC()
      const data = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setBcRecords(data)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch BC records")
      setBcRecords([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "nutritionist") {
      router.push("/login")
      return
    }
    fetchBCRecords()
  }, [session, status, router])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      await nutritionistApi.createNonMemberBC(formData)
      toast.success("Non-member BC record created successfully")
      setShowForm(false)
      setFormData({
        client_name: "",
        phone: "",
        email: "",
        bc_date: format(new Date(), 'yyyy-MM-dd'),
        amount: "",
        payment_status: "pending",
        payment_method: "cash",
        notes: ""
      })
      fetchBCRecords()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create BC record")
    }
  }

  const totalRevenue = bcRecords
    .filter((r: any) => r.payment_status === 'paid')
    .reduce((sum, r) => sum + (parseFloat(r.amount) || 0), 0)

  return (
    <div className="glass-container-premium p-8">
      <div className="flex justify-between items-center mb-8">
        <div>
          <h1 className="text-3xl font-bold text-white">Non-member Paid BC</h1>
          <p className="text-base text-white/70 mt-2">
            Manage Body Composition services for non-members
          </p>
        </div>
        <button
          onClick={() => setShowForm(!showForm)}
          className="btn-glass-primary font-bold flex items-center"
        >
          <Plus size={18} className="mr-2" />
          Add BC Record
        </button>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mb-6">
        <div className="stat-card-premium">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-white/70 uppercase tracking-wider">Total Records</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
              <User className="h-6 w-6 text-[#3B82F6]" />
            </div>
          </div>
          <div className="text-3xl font-bold text-white">{bcRecords.length}</div>
        </div>
        <div className="stat-card-premium">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-white/70 uppercase tracking-wider">Paid</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
              <CheckCircle className="h-6 w-6 text-[#10B981]" />
            </div>
          </div>
          <div className="text-3xl font-bold text-white">
            {bcRecords.filter((r: any) => r.payment_status === 'paid').length}
          </div>
        </div>
        <div className="stat-card-premium">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-white/70 uppercase tracking-wider">Total Revenue</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
              <DollarSign className="h-6 w-6 text-[#F59E0B]" />
            </div>
          </div>
          <div className="text-3xl font-bold text-white">₹{totalRevenue.toLocaleString()}</div>
        </div>
      </div>

      {/* Add BC Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-bold text-white mb-4">Add Non-member BC Record</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-white mb-2">Client Name *</label>
                <input
                  type="text"
                  required
                  value={formData.client_name}
                  onChange={(e) => setFormData({...formData, client_name: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Phone *</label>
                <input
                  type="tel"
                  required
                  value={formData.phone}
                  onChange={(e) => setFormData({...formData, phone: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Email</label>
                <input
                  type="email"
                  value={formData.email}
                  onChange={(e) => setFormData({...formData, email: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">BC Date *</label>
                <input
                  type="date"
                  required
                  value={formData.bc_date}
                  onChange={(e) => setFormData({...formData, bc_date: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Amount *</label>
                <input
                  type="number"
                  required
                  step="0.01"
                  value={formData.amount}
                  onChange={(e) => setFormData({...formData, amount: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter amount"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Payment Status *</label>
                <select
                  required
                  value={formData.payment_status}
                  onChange={(e) => setFormData({...formData, payment_status: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="pending">Pending</option>
                  <option value="paid">Paid</option>
                  <option value="partial">Partial</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Payment Method</label>
                <select
                  value={formData.payment_method}
                  onChange={(e) => setFormData({...formData, payment_method: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="cash">Cash</option>
                  <option value="card">Card</option>
                  <option value="upi">UPI</option>
                  <option value="online">Online</option>
                </select>
              </div>
            </div>
            <div>
              <label className="block text-sm font-bold text-white mb-2">Notes</label>
              <textarea
                value={formData.notes}
                onChange={(e) => setFormData({...formData, notes: e.target.value})}
                rows={3}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="BC notes..."
              />
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Create BC Record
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

      {/* BC Records List */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : bcRecords.length === 0 ? (
            <div className="text-center py-12">
              <User className="mx-auto h-12 w-12 text-white/40" />
              <h3 className="mt-2 text-sm font-bold text-white">No BC records</h3>
              <p className="mt-1 text-sm font-semibold text-white/70">
                No non-member BC records found
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {bcRecords.map((record: any) => (
                <div key={record.id || record._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                  <div className="flex items-start justify-between">
                    <div className="flex-1">
                      <div className="flex items-center gap-3 mb-2">
                        <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                          <User size={24} className="text-[#8B5CF6]" />
                        </div>
                        <div>
                          <h3 className="font-bold text-lg text-white">{record.client_name}</h3>
                          <p className="text-sm text-white/70 font-semibold">
                            {record.phone} {record.email && `• ${record.email}`}
                          </p>
                        </div>
                      </div>
                      <div className="mt-3 flex items-center gap-4 text-sm flex-wrap">
                        <span className="flex items-center gap-1 text-white/70 font-semibold">
                          <Calendar size={14} />
                          {format(new Date(record.bc_date || record.created_at), 'MMM dd, yyyy')}
                        </span>
                        <span className="text-white font-bold">₹{parseFloat(record.amount || 0).toLocaleString()}</span>
                        <span className={`glass-badge ${
                          record.payment_status === 'paid' ? 'bg-green-500/20 text-green-400 border-green-500/30' :
                          record.payment_status === 'partial' ? 'bg-yellow-500/20 text-yellow-400 border-yellow-500/30' :
                          'bg-red-500/20 text-red-400 border-red-500/30'
                        }`}>
                          {record.payment_status}
                        </span>
                        {record.payment_method && (
                          <span className="text-white/70 font-semibold">• {record.payment_method}</span>
                        )}
                      </div>
                      {record.notes && (
                        <p className="mt-2 text-sm text-white/70 font-semibold">{record.notes}</p>
                      )}
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

