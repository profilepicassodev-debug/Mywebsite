"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { accountantApi } from "@/lib/services/api.service"
import { DollarSign, Plus, TrendingUp, Filter } from "lucide-react"
import { format, startOfMonth, endOfMonth } from "date-fns"

export default function GymExpensesPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [expenses, setExpenses] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [filter, setFilter] = useState<'all' | 'this_month' | 'last_month'>('this_month')
  const [formData, setFormData] = useState({
    category: "maintenance", // maintenance, utilities, supplies, equipment, staff, other
    amount: "",
    description: "",
    expense_date: format(new Date(), 'yyyy-MM-dd'),
    vendor: "",
    payment_method: "cash", // cash, card, upi, online, cheque
    receipt_number: "",
    notes: "",
    amount_type: "expense" // to distinguish from other expense types
  })

  const fetchExpenses = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (accountants are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      let params: any = { ...locationParams }
      
      if (filter === 'this_month') {
        params.dateFrom = format(startOfMonth(new Date()), 'yyyy-MM-dd')
        params.dateTo = format(endOfMonth(new Date()), 'yyyy-MM-dd')
      } else if (filter === 'last_month') {
        const lastMonth = new Date()
        lastMonth.setMonth(lastMonth.getMonth() - 1)
        params.dateFrom = format(startOfMonth(lastMonth), 'yyyy-MM-dd')
        params.dateTo = format(endOfMonth(lastMonth), 'yyyy-MM-dd')
      }

      const response = await accountantApi.getGymExpenses(params)
      let data = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        data = data.filter((e: any) => e.location_id === userLocationId)
      }
      
      setExpenses(data)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch expenses")
      setExpenses([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['accountant', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchExpenses()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router, filter])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Get user's location_id to include in the payload
      const userLocationId = session?.user?.location_id || null
      const payload = userLocationId ? { ...formData, location_id: userLocationId } : formData
      
      await accountantApi.createGymExpense(payload)
      toast.success("Expense recorded successfully")
      setShowForm(false)
      setFormData({
        category: "maintenance",
        amount: "",
        description: "",
        expense_date: format(new Date(), 'yyyy-MM-dd'),
        vendor: "",
        payment_method: "cash",
        receipt_number: "",
        notes: "",
        amount_type: "expense"
      })
      fetchExpenses()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to record expense")
    }
  }

  const totalExpenses = expenses.reduce((sum, e) => sum + (parseFloat(e.amount) || 0), 0)
  const expensesByCategory = expenses.reduce((acc: any, expense: any) => {
    const cat = expense.category || 'other'
    acc[cat] = (acc[cat] || 0) + (parseFloat(expense.amount) || 0)
    return acc
  }, {})

  return (
    <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Gym Expenses</h1>
            {(session?.user as any)?.location_name && (
              <span className="px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
                {(session?.user as any)?.location_name}
              </span>
            )}
          </div>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Track and manage gym expenses
          </p>
        </div>
        <button
          onClick={() => setShowForm(!showForm)}
          className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
        >
          <Plus size={16} className="sm:w-4 sm:h-4 mr-2" />
          Add Expense
        </button>
      </div>

      {/* Filter Tabs */}
      <div className="glass-card-premium overflow-hidden mb-6">
        <div className="border-b-2 border-white/50">
          <nav className="flex -mb-px">
            {[
              { id: 'this_month', label: 'This Month' },
              { id: 'last_month', label: 'Last Month' },
              { id: 'all', label: 'All Time' },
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
              </button>
            ))}
          </nav>
        </div>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 sm:gap-6 mb-4 sm:mb-6">
        <div className="stat-card-premium">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Expenses</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #EF444430 0%, #EF444420 100%)', border: '1px solid #EF444430' }}>
              <DollarSign className="h-6 w-6 text-[#EF4444]" />
            </div>
          </div>
          <div className="stat-number mb-3">₹{totalExpenses.toLocaleString()}</div>
        </div>
        <div className="stat-card-premium">
          <div className="flex items-center justify-between mb-4">
            <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Records</p>
            <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
              <TrendingUp className="h-6 w-6 text-[#3B82F6]" />
            </div>
          </div>
          <div className="stat-number mb-3">{expenses.length}</div>
        </div>
      </div>

      {/* Add Expense Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-black text-gray-900 mb-4">Add Expense</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Category *</label>
                <select
                  required
                  value={formData.category}
                  onChange={(e) => setFormData({...formData, category: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="maintenance">Maintenance</option>
                  <option value="utilities">Utilities</option>
                  <option value="supplies">Supplies</option>
                  <option value="equipment">Equipment</option>
                  <option value="staff">Staff</option>
                  <option value="other">Other</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Amount *</label>
                <input
                  type="number"
                  required
                  step="0.01"
                  value={formData.amount}
                  onChange={(e) => setFormData({...formData, amount: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium text-gray-900"
                  placeholder="Enter amount"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Expense Date *</label>
                <input
                  type="date"
                  required
                  value={formData.expense_date}
                  onChange={(e) => setFormData({...formData, expense_date: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium text-gray-900"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Payment Method *</label>
                <select
                  required
                  value={formData.payment_method}
                  onChange={(e) => setFormData({...formData, payment_method: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="cash">Cash</option>
                  <option value="card">Card</option>
                  <option value="upi">UPI</option>
                  <option value="online">Online</option>
                  <option value="cheque">Cheque</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Vendor</label>
                <input
                  type="text"
                  value={formData.vendor}
                  onChange={(e) => setFormData({...formData, vendor: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium text-gray-900"
                  placeholder="Vendor name"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Receipt Number</label>
                <input
                  type="text"
                  value={formData.receipt_number}
                  onChange={(e) => setFormData({...formData, receipt_number: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium text-gray-900"
                  placeholder="Receipt number"
                />
              </div>
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Description *</label>
              <textarea
                required
                value={formData.description}
                onChange={(e) => setFormData({...formData, description: e.target.value})}
                rows={3}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium text-gray-900"
                placeholder="Expense description..."
              />
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Notes</label>
              <textarea
                value={formData.notes}
                onChange={(e) => setFormData({...formData, notes: e.target.value})}
                rows={2}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium text-gray-900"
                placeholder="Additional notes..."
              />
            </div>
            <div className="flex flex-col sm:flex-row gap-3 sm:gap-4 pt-3 sm:pt-4">
              <button type="submit" className="btn-glass-primary font-bold w-full sm:w-auto px-4 sm:px-6 py-2 sm:py-3 text-sm sm:text-base">
                Record Expense
              </button>
              <button
                type="button"
                onClick={() => setShowForm(false)}
                className="btn-glass-secondary font-bold w-full sm:w-auto px-4 sm:px-6 py-2 sm:py-3 text-sm sm:text-base"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Expenses List */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : expenses.length === 0 ? (
            <div className="text-center py-12">
              <DollarSign className="mx-auto h-12 w-12 text-gray-400" />
              <h3 className="mt-2 text-sm font-bold text-gray-900">No expenses</h3>
              <p className="mt-1 text-sm font-semibold text-gray-600">
                No expenses recorded {filter === 'this_month' ? 'this month' : filter === 'last_month' ? 'last month' : 'yet'}
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {expenses.map((expense: any) => (
                <div key={expense.id || expense._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                  <div className="flex items-start justify-between">
                    <div className="flex-1">
                      <div className="flex items-center gap-3 mb-2">
                        <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #EF444430 0%, #EF444420 100%)', border: '1px solid #EF444430' }}>
                          <DollarSign size={24} className="text-[#EF4444]" />
                        </div>
                        <div>
                          <h3 className="font-black text-lg text-gray-900">{expense.description}</h3>
                          <p className="text-sm text-gray-600 font-semibold">
                            {format(new Date(expense.expense_date || expense.created_at), 'MMM dd, yyyy')}
                            {expense.vendor && ` • ${expense.vendor}`}
                          </p>
                        </div>
                      </div>
                      <div className="mt-3 flex items-center gap-4 text-sm flex-wrap">
                        <span className="text-gray-900 font-black text-lg">₹{parseFloat(expense.amount || 0).toLocaleString()}</span>
                        <span className="glass-badge bg-blue-500/20 text-blue-400 border-blue-500/30">
                          {expense.category}
                        </span>
                        <span className="text-gray-600 font-semibold">• {expense.payment_method}</span>
                        {expense.receipt_number && (
                          <span className="text-gray-600 font-semibold">• Receipt: {expense.receipt_number}</span>
                        )}
                      </div>
                      {expense.notes && (
                        <p className="mt-2 text-sm text-gray-600 font-semibold">{expense.notes}</p>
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

