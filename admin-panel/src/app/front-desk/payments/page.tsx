"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { paymentsApi, membersApi } from "@/lib/services/api.service"
import { CreditCard, DollarSign, Search } from "lucide-react"
import { format } from 'date-fns'

export default function FrontDeskPaymentsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [payments, setPayments] = useState<any[]>([])
  const [members, setMembers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [searchTerm, setSearchTerm] = useState("")

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['front_desk', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchData()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const fetchData = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (front desk users are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const [paymentsResponse, membersResponse] = await Promise.all([
        paymentsApi.getAll(locationParams),
        membersApi.getAll({ ...locationParams, limit: 5000, page: 1 }) // Fetch all members (current: ~1834)
      ])
      
      // Handle payments response (array format)
      let paymentsData = Array.isArray(paymentsResponse?.data) ? paymentsResponse.data : (Array.isArray(paymentsResponse) ? paymentsResponse : [])
      
      // Handle members response - both paginated and array formats
      let membersData: any[] = []
      if (membersResponse?.data) {
        if (Array.isArray(membersResponse.data)) {
          membersData = membersResponse.data
        } else if (membersResponse.data?.data && Array.isArray(membersResponse.data.data)) {
          // Paginated format: { data: [...], pagination: {...} }
          membersData = membersResponse.data.data
        }
      } else if (Array.isArray(membersResponse)) {
        membersData = membersResponse
      }
      
      // Filter by location on client side as fallback (backend should already filter, but ensure consistency)
      if (userLocationId) {
        paymentsData = paymentsData.filter((p: any) => !p.location_id || p.location_id === userLocationId)
        membersData = membersData.filter((m: any) => !m.location_id || m.location_id === userLocationId)
      }
      
      setPayments(paymentsData)
      setMembers(membersData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
      setPayments([])
      setMembers([])
    } finally {
      setLoading(false)
    }
  }

  const filteredPayments = payments.filter((payment) => {
    const member = members.find(m => m.id === payment.member_id)
    return (
      member?.name?.toLowerCase().includes(searchTerm.toLowerCase()) ||
      member?.email?.toLowerCase().includes(searchTerm.toLowerCase()) ||
      payment.id?.toLowerCase().includes(searchTerm.toLowerCase())
    )
  })

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <div className="flex items-center gap-3 mb-2">
          <h1 className="text-3xl font-black text-gray-900 tracking-tight">Payments</h1>
          {(session?.user as any)?.location_name && (
            <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
              {(session?.user as any)?.location_name}
            </span>
          )}
        </div>
        <p className="text-base text-gray-600 font-semibold">
          View and manage member payments
        </p>
      </div>

      {/* Search */}
      <div className="glass-card-premium p-6 mb-6">
        <div className="flex items-center space-x-4">
          <Search className="h-5 w-5 text-gray-400" />
          <input
            type="text"
            placeholder="Search payments..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="glass-input flex-1 px-4 py-2.5 rounded-xl font-medium"
          />
        </div>
      </div>

      {/* Payments Table */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : (
        <div className="glass-card-premium overflow-hidden">
          <table className="w-full">
            <thead className="bg-white/30 border-b-2 border-white/50">
              <tr>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Member</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Amount</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Method</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Date</th>
                <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Status</th>
              </tr>
            </thead>
            <tbody className="divide-y-2 divide-white/50">
              {filteredPayments.length === 0 ? (
                <tr>
                  <td colSpan={5} className="px-6 py-12 text-center text-gray-600 font-semibold">No payments found</td>
                </tr>
              ) : (
                filteredPayments.map((payment) => {
                  const member = members.find(m => m.id === payment.member_id)
                  return (
                    <tr key={payment.id} className="hover:bg-white/20 transition-colors">
                      <td className="px-6 py-4 whitespace-nowrap text-sm font-black text-gray-900">
                        {member?.full_name || `${member?.first_name || ''} ${member?.last_name || ''}`.trim() || member?.name || payment.member_id}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm font-black text-gray-900">${payment.amount || 0}</td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">{payment.payment_method || payment.paymentMethod || 'N/A'}</td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm font-semibold text-gray-900">
                        {payment.payment_date ? format(new Date(payment.payment_date), 'MMM dd, yyyy') : 'N/A'}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <span className={`px-3 py-1.5 rounded-xl text-xs font-bold border-2 ${
                          payment.status === "completed" || payment.status === "paid"
                            ? "bg-green-100 text-green-800 border-green-200"
                            : "bg-yellow-100 text-yellow-800 border-yellow-200"
                        }`}>
                          {payment.status || 'pending'}
                        </span>
                      </td>
                    </tr>
                  )
                })
              )}
            </tbody>
          </table>
        </div>
      )}
    </div>
  )
}

