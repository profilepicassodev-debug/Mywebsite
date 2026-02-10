"use client"

import { useEffect, useMemo, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { paymentsApi } from "@/lib/services/api.service"
import { Search, RefreshCw, FileText } from "lucide-react"

type Payment = Record<string, any>

export default function PendingAmountPage() {
  const router = useRouter()
  const { data: session, status } = useSession()

  const allowedRoles = ["accountant", "manager", "admin", "super_admin", "superadmin", "super-admin"]
  const userLocationId = (session?.user as any)?.location_id || undefined

  const [loading, setLoading] = useState(true)
  const [search, setSearch] = useState("")
  const [payments, setPayments] = useState<Payment[]>([])

  const now = new Date()
  const dateFrom = new Date(now.getFullYear(), now.getMonth(), 1).toISOString().split("T")[0]
  const dateTo = new Date().toISOString().split("T")[0]

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || "")) {
      router.push("/login")
      return
    }
    fetchPending()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status])

  const fetchPending = async () => {
    try {
      setLoading(true)
      const paramsBase = {
        ...(userLocationId ? { location_id: userLocationId } : {}),
        dateFrom,
        dateTo,
      }
      const [p1, p2] = await Promise.all([
        paymentsApi.getAll({ ...paramsBase, status: "pending" }).catch(() => ({ data: [] as any })),
        paymentsApi.getAll({ ...paramsBase, status: "pending_payment" as any }).catch(() => ({ data: [] as any })),
      ])

      const list1 = Array.isArray((p1 as any)?.data?.data) ? (p1 as any).data.data : Array.isArray((p1 as any)?.data) ? (p1 as any).data : []
      const list2 = Array.isArray((p2 as any)?.data?.data) ? (p2 as any).data.data : Array.isArray((p2 as any)?.data) ? (p2 as any).data : []

      const merged = [...list1, ...list2]
      setPayments(merged)
    } catch (e: any) {
      console.error(e)
      toast.error(e?.response?.data?.message || "Failed to load pending payments")
      setPayments([])
    } finally {
      setLoading(false)
    }
  }

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase()
    if (!q) return payments
    return payments.filter((p) => {
      const member = (p.member_name || p.member?.name || "").toLowerCase()
      const phone = (p.member_phone || p.member?.phone || "").toLowerCase()
      const id = String(p.id || "").toLowerCase()
      return member.includes(q) || phone.includes(q) || id.includes(q)
    })
  }, [payments, search])

  const totalPending = useMemo(() => {
    return filtered.reduce((sum, p) => sum + (parseFloat(p.amount) || 0), 0)
  }, [filtered])

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      <div className="flex flex-col sm:flex-row sm:items-start sm:justify-between gap-3">
        <div>
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight">
            Pending Amount (Current Month)
          </h1>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            {dateFrom} → {dateTo}
          </p>
        </div>

        <button
          type="button"
          onClick={fetchPending}
          className="inline-flex items-center gap-2 px-3 py-2 rounded-2xl bg-white/70 border border-white/30 hover:bg-white transition-colors text-xs font-black"
        >
          <RefreshCw className="h-4 w-4" />
          Refresh
        </button>
      </div>

      <div className="glass-card-premium p-4 sm:p-6">
        <div className="flex flex-col md:flex-row md:items-center md:justify-between gap-3 mb-4">
          <div className="flex items-center gap-3">
            <div className="stat-icon flex-shrink-0" style={{ background: "linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)", border: "1px solid #F59E0B30" }}>
              <FileText className="h-5 w-5 text-amber-600" />
            </div>
            <div>
              <p className="text-xs text-gray-600 font-bold uppercase tracking-wider">Total Pending Amount</p>
              <p className="text-2xl font-black text-gray-900">₹{totalPending.toLocaleString()}</p>
            </div>
          </div>

          <div className="relative w-full md:w-[360px]">
            <Search className="h-4 w-4 text-gray-500 absolute left-3 top-1/2 -translate-y-1/2" />
            <input
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder="Search member / phone / id..."
              className="glass-input w-full pl-10 pr-4 py-2.5 rounded-xl font-medium"
            />
          </div>
        </div>

        {loading ? (
          <div className="flex justify-center py-12">
            <div className="animate-spin rounded-full h-10 w-10 border-t-2 border-b-2 border-brand-light-blue" />
          </div>
        ) : filtered.length === 0 ? (
          <div className="text-center py-12 text-sm text-gray-600 font-semibold">No pending payments found</div>
        ) : (
          <div className="overflow-x-auto">
            <table className="min-w-full text-sm min-w-[640px]">
              <thead>
                <tr className="text-left text-xs uppercase tracking-wider text-gray-600">
                  <th className="px-3 sm:px-4 py-2 sm:py-3">Member</th>
                  <th className="px-3 sm:px-4 py-2 sm:py-3">Phone</th>
                  <th className="px-3 sm:px-4 py-2 sm:py-3">Status</th>
                  <th className="px-3 sm:px-4 py-2 sm:py-3">Date</th>
                  <th className="px-3 sm:px-4 py-2 sm:py-3 text-right">Amount</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-200/50">
                {filtered.map((p, idx) => {
                  const member = p.member_name || p.member?.name || "Member"
                  const phone = p.member_phone || p.member?.phone || "-"
                  const st = p.status || "pending"
                  const dt = p.payment_date || p.created_at
                  const amt = parseFloat(p.amount) || 0
                  return (
                    <tr key={p.id || `p-${idx}`} className="hover:bg-white/40">
                      <td className="px-3 sm:px-4 py-2 sm:py-3">
                        <p className="text-xs sm:text-sm font-black text-gray-900 truncate">{String(member)}</p>
                        {p.membership_plan ? (
                          <p className="text-xs text-gray-600 font-semibold truncate">{String(p.membership_plan)}</p>
                        ) : null}
                      </td>
                      <td className="px-3 sm:px-4 py-2 sm:py-3 text-xs sm:text-sm text-gray-700 font-semibold">{String(phone)}</td>
                      <td className="px-3 sm:px-4 py-2 sm:py-3">
                        <span className="inline-flex px-2 sm:px-2.5 py-0.5 sm:py-1 rounded-full text-xs font-black border bg-amber-500/10 text-amber-700 border-amber-500/25">
                          {String(st).replaceAll("_", " ")}
                        </span>
                      </td>
                      <td className="px-3 sm:px-4 py-2 sm:py-3 text-xs text-gray-600 font-semibold">
                        {dt ? new Date(dt).toLocaleString() : "-"}
                      </td>
                      <td className="px-3 sm:px-4 py-2 sm:py-3 text-right text-xs sm:text-sm font-black text-gray-900">₹{amt.toLocaleString()}</td>
                    </tr>
                  )
                })}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  )
}

