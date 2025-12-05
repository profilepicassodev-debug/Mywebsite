"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { paymentsApi, membersApi } from "@/lib/services/api.service"
import { CreditCard, Plus, DollarSign } from "lucide-react"

export default function NewPaymentPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [members, setMembers] = useState<any[]>([])
  const [formData, setFormData] = useState({
    member_id: "",
    amount: "",
    payment_method: "cash",
    payment_date: new Date().toISOString().split('T')[0],
    description: "",
    status: "completed"
  })

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'accountant', 'front_desk']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchMembers()
  }, [session, status, router])

  const fetchMembers = async () => {
    try {
      const response = await membersApi.getAll()
      const membersData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setMembers(membersData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch members")
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      await paymentsApi.create(formData)
      toast.success("Payment recorded successfully")
      router.push("/admin/payments")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to record payment")
    }
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Record New Payment</h1>
        <p className="text-base text-gray-600 font-semibold">
          Record a new payment transaction
        </p>
      </div>

      <div className="glass-card-premium p-8">
        <form onSubmit={handleSubmit} className="space-y-6">
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Member</label>
            <select
              required
              value={formData.member_id}
              onChange={(e) => setFormData({...formData, member_id: e.target.value})}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
            >
              <option value="">Select Member</option>
              {members.map((member) => (
                <option key={member.id} value={member.id}>
                  {member.name || member.full_name} - {member.email}
                </option>
              ))}
            </select>
          </div>

          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Amount</label>
            <div className="relative">
              <DollarSign className="absolute left-4 top-3.5 h-5 w-5 text-gray-400" />
              <input
                type="number"
                required
                step="0.01"
                value={formData.amount}
                onChange={(e) => setFormData({...formData, amount: e.target.value})}
                className="glass-input w-full pl-12 pr-4 py-2.5 rounded-xl font-medium"
                placeholder="0.00"
              />
            </div>
          </div>

          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Payment Method</label>
            <select
              required
              value={formData.payment_method}
              onChange={(e) => setFormData({...formData, payment_method: e.target.value})}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
            >
              <option value="cash">Cash</option>
              <option value="card">Card</option>
              <option value="online">Online</option>
              <option value="cheque">Cheque</option>
            </select>
          </div>

          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Payment Date</label>
            <input
              type="date"
              required
              value={formData.payment_date}
              onChange={(e) => setFormData({...formData, payment_date: e.target.value})}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
            />
          </div>

          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Description</label>
            <textarea
              value={formData.description}
              onChange={(e) => setFormData({...formData, description: e.target.value})}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              rows={3}
              placeholder="Payment description or notes"
            />
          </div>

          <div className="flex space-x-4 pt-4">
            <button
              type="submit"
              className="btn-glass-primary flex-1 font-bold flex items-center justify-center"
            >
              <CreditCard className="h-4 w-4 mr-2" />
              <span>Record Payment</span>
            </button>
            <button
              type="button"
              onClick={() => router.push("/admin/payments")}
              className="btn-glass-premium text-gray-700 font-bold px-6"
            >
              Cancel
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}

