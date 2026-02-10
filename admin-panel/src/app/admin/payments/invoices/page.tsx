"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { paymentsApi } from "@/lib/services/api.service"
import { FileText, Download, Search } from "lucide-react"
import { format } from 'date-fns'

export default function InvoicesPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [invoices, setInvoices] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [searchTerm, setSearchTerm] = useState("")

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'accountant', 'front_desk']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchInvoices()
  }, [session, status, router])

  const fetchInvoices = async () => {
    try {
      setLoading(true)
      const response = await paymentsApi.getAll()
      const paymentsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      // Filter payments that have invoice data or generate invoice list
      setInvoices(paymentsData.filter((p: any) => p.status === "completed" || p.status === "paid"))
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch invoices")
      setInvoices([])
    } finally {
      setLoading(false)
    }
  }

  const filteredInvoices = invoices.filter((invoice) =>
    invoice.member_name?.toLowerCase().includes(searchTerm.toLowerCase()) ||
    invoice.member_id?.toLowerCase().includes(searchTerm.toLowerCase()) ||
    invoice.id?.toLowerCase().includes(searchTerm.toLowerCase())
  )

  return (
    <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-4 sm:mb-8">
        <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">Invoices</h1>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
          View and manage payment invoices
        </p>
      </div>

      {/* Search */}
      <div className="glass-card-premium p-6 mb-6">
        <div className="flex items-center space-x-4">
          <Search className="h-5 w-5 text-gray-400" />
          <input
            type="text"
            placeholder="Search invoices..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="glass-input flex-1 px-4 py-2.5 rounded-xl font-medium"
          />
        </div>
      </div>

      {/* Invoices Table */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : (
        <div className="glass-card-premium overflow-hidden">
          <div className="overflow-x-auto">
            <table className="w-full min-w-[600px]">
              <thead className="bg-white/30 border-b-2 border-white/50">
                <tr>
                  <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Invoice #</th>
                  <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Member</th>
                  <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Amount</th>
                  <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Date</th>
                  <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Status</th>
                  <th className="px-3 sm:px-6 py-3 sm:py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y-2 divide-white/50">
              {filteredInvoices.length === 0 ? (
                <tr>
                  <td colSpan={6} className="px-6 py-12 text-center text-gray-600 font-semibold">
                    No invoices found
                  </td>
                </tr>
              ) : (
                filteredInvoices.map((invoice) => (
                  <tr key={invoice.id} className="hover:bg-white/20 transition-colors">
                    <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-black text-gray-900">#{invoice.id?.slice(-8) || 'N/A'}</td>
                    <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-semibold text-gray-900">{invoice.member_name || invoice.member_id || 'N/A'}</td>
                    <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-black text-gray-900">${invoice.amount || 0}</td>
                    <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm font-semibold text-gray-900">
                      {invoice.payment_date ? format(new Date(invoice.payment_date), 'MMM dd, yyyy') : 'N/A'}
                    </td>
                    <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap">
                      <span className={`px-2 sm:px-3 py-1 sm:py-1.5 text-xs font-bold rounded-xl border-2 ${
                        invoice.status === "completed" || invoice.status === "paid"
                          ? "bg-green-100 text-green-800 border-green-200"
                          : "bg-yellow-100 text-yellow-800 border-yellow-200"
                      }`}>
                        {invoice.status || 'pending'}
                      </span>
                    </td>
                    <td className="px-3 sm:px-6 py-3 sm:py-4 whitespace-nowrap text-xs sm:text-sm">
                      <button className="btn-glass-premium text-[#87CEEB] font-bold text-xs flex items-center px-2 sm:px-3 py-1 sm:py-1.5">
                        <Download className="h-3 w-3 sm:h-4 sm:w-4 mr-1" />
                        <span className="hidden sm:inline">Download</span>
                      </button>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
          </div>
        </div>
      )}
    </div>
  )
}

