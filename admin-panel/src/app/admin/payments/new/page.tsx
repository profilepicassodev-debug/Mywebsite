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
      // Get location_id from session for location admins
      const locationId = session?.user?.location_id || null
      const params: any = {}
      if (locationId) {
        params.location_id = locationId
      }
      
      const response = await membersApi.getAll({ ...params, limit: 5000, page: 1 })
      
      // Handle both paginated and array response formats
      let membersData: any[] = []
      if (response?.data) {
        if (Array.isArray(response.data)) {
          membersData = response.data
        } else if (response.data?.data && Array.isArray(response.data.data)) {
          // Paginated format: { data: [...], pagination: {...} }
          membersData = response.data.data
        }
      } else if (Array.isArray(response)) {
        membersData = response
      }
      
      // Filter by location on client side as fallback (backend should already filter)
      const filteredMembers = locationId 
        ? membersData.filter((m: any) => !m.location_id || m.location_id === locationId)
        : membersData
      
      setMembers(filteredMembers)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch members")
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Prepare payment data with proper formatting
      const paymentData = {
        member_id: formData.member_id,
        amount: parseFloat(formData.amount), // Ensure amount is a number
        payment_method: formData.payment_method,
        payment_type: "membership", // Default payment type
        payment_date: formData.payment_date ? `${formData.payment_date}T00:00:00Z` : new Date().toISOString(),
        description: formData.description || "",
        status: formData.status || "completed",
        // location_id will be set automatically by backend from user context
      }
      
      console.log("📝 [PAYMENT] Submitting payment data:", paymentData)
      const response = await paymentsApi.create(paymentData)
      console.log("✅ [PAYMENT] Payment created successfully:", response)
      toast.success("Payment recorded successfully")
      router.push("/admin/payments")
    } catch (error: any) {
      console.error("❌ [PAYMENT] Error creating payment:", error)
      console.error("❌ [PAYMENT] Error response:", error?.response?.data)
      toast.error(error?.response?.data?.message || error?.response?.data?.detail || "Failed to record payment")
    }
  }

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-4 sm:mb-8">
        <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">Record New Payment</h1>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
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
              {members.map((member) => {
                const memberId = member.id || member._id
                const firstName = member.firstName || member.first_name || ""
                const lastName = member.lastName || member.last_name || ""
                const fullName = `${firstName} ${lastName}`.trim() || member.name || member.full_name || "Unknown"
                return (
                  <option key={memberId} value={memberId}>
                    {fullName} - {member.email || "No email"}
                  </option>
                )
              })}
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

