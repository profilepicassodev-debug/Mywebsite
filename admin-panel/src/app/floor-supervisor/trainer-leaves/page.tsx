"use client"

import { useEffect, useMemo, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { trainerApi } from "@/lib/services/api.service"
import { Calendar, CheckCircle2, XCircle, RefreshCw, Search } from "lucide-react"

type Leave = Record<string, any>

export default function FloorSupervisorTrainerLeaves() {
  const router = useRouter()
  const { data: session, status } = useSession()

  const allowedRoles = ["floor_supervisor", "admin", "super_admin", "superadmin", "super-admin"]

  const [loading, setLoading] = useState(true)
  const [items, setItems] = useState<Leave[]>([])
  const [filter, setFilter] = useState<string>("pending")
  const [search, setSearch] = useState("")
  const [busyId, setBusyId] = useState<string | null>(null)

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || "")) {
      router.push("/login")
      return
    }
    fetchLeaves()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status, filter])

  const fetchLeaves = async () => {
    try {
      setLoading(true)
      const res = await trainerApi.getLeaveApplications(filter && filter !== "all" ? { status: filter } : undefined)
      const data = res?.data || res
      const list = Array.isArray(data) ? data : Array.isArray(data?.data) ? data.data : []
      setItems(list)
    } catch (e: any) {
      console.error(e)
      toast.error(e?.response?.data?.message || "Failed to load leaves")
      setItems([])
    } finally {
      setLoading(false)
    }
  }

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase()
    if (!q) return items
    return items.filter((l) => {
      const name = (l.trainer_name || l.name || l.trainer_id || "").toLowerCase()
      const reason = (l.reason || l.remarks || "").toLowerCase()
      const id = String(l.id || "").toLowerCase()
      return name.includes(q) || reason.includes(q) || id.includes(q)
    })
  }, [items, search])

  const act = async (leaveId: string, approved: boolean) => {
    const remarks = prompt(approved ? "Approval remarks (optional)" : "Rejection reason (required)") || ""
    if (!approved && !remarks.trim()) return
    try {
      setBusyId(leaveId)
      await trainerApi.updateLeaveApplicationStatus(leaveId, approved ? { approved: true, remarks } : { approved: false, rejection_reason: remarks })
      toast.success(approved ? "Approved" : "Rejected")
      await fetchLeaves()
    } catch (e: any) {
      console.error(e)
      toast.error(e?.response?.data?.message || "Action failed")
    } finally {
      setBusyId(null)
    }
  }

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      <div className="flex flex-col sm:flex-row sm:items-start sm:justify-between gap-3">
        <div>
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight">
            Trainer Leave Applications
          </h1>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Approve / reject trainer leave applications (Floor Supervisor flow)
          </p>
        </div>
        <button
          type="button"
          onClick={fetchLeaves}
          className="inline-flex items-center gap-2 px-3 py-2 rounded-2xl bg-white/70 border border-white/30 hover:bg-white transition-colors text-xs font-black"
        >
          <RefreshCw className="h-4 w-4" />
          Refresh
        </button>
      </div>

      <div className="glass-card-premium p-4 sm:p-6">
        <div className="flex flex-col md:flex-row md:items-center md:justify-between gap-3 mb-4">
          <div className="flex items-center gap-2">
            <Calendar className="h-5 w-5 text-brand-light-blue" />
            <p className="font-black text-gray-900">Leaves</p>
            <select
              value={filter}
              onChange={(e) => setFilter(e.target.value)}
              className="glass-input px-3 py-2 rounded-xl font-medium"
            >
              <option value="pending">Pending</option>
              <option value="approved">Approved</option>
              <option value="rejected">Rejected</option>
              <option value="all">All</option>
            </select>
          </div>

          <div className="relative w-full sm:w-[280px] md:w-[360px]">
            <Search className="h-4 w-4 text-gray-500 absolute left-3 top-1/2 -translate-y-1/2" />
            <input
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder="Search trainer / reason..."
              className="glass-input w-full pl-10 pr-4 py-2.5 rounded-xl font-medium"
            />
          </div>
        </div>

        {loading ? (
          <div className="flex justify-center py-12">
            <div className="animate-spin rounded-full h-10 w-10 border-t-2 border-b-2 border-brand-light-blue" />
          </div>
        ) : filtered.length === 0 ? (
          <div className="text-center py-12 text-sm text-gray-600 font-semibold">No leave applications found</div>
        ) : (
          <div className="overflow-x-auto">
            <table className="min-w-full text-sm">
              <thead>
                <tr className="text-left text-xs uppercase tracking-wider text-gray-600">
                  <th className="py-3 pr-3">Trainer</th>
                  <th className="py-3 pr-3">From</th>
                  <th className="py-3 pr-3">To</th>
                  <th className="py-3 pr-3">Reason</th>
                  <th className="py-3 pr-3">Status</th>
                  <th className="py-3 text-right">Action</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-200/50">
                {filtered.map((l, idx) => {
                  const id = String(l.id || l._id || idx)
                  const trainer = l.trainer_name || l.name || l.trainer_id || "Trainer"
                  const from = l.start_date || l.from || l.date_from || "-"
                  const to = l.end_date || l.to || l.date_to || "-"
                  const reason = l.reason || l.remarks || l.rejection_reason || "-"
                  const st = (l.status || "pending").toLowerCase()
                  const isPending = st === "pending"

                  return (
                    <tr key={id} className="hover:bg-white/40">
                      <td className="py-3 pr-3">
                        <p className="font-black text-gray-900 truncate">{String(trainer)}</p>
                        <p className="text-xs text-gray-600 font-semibold truncate">{String(l.trainer_id || "")}</p>
                      </td>
                      <td className="py-3 pr-3 text-gray-700 font-semibold">{String(from)}</td>
                      <td className="py-3 pr-3 text-gray-700 font-semibold">{String(to)}</td>
                      <td className="py-3 pr-3 text-gray-700 font-semibold max-w-[360px] truncate">{String(reason)}</td>
                      <td className="py-3 pr-3">
                        <span
                          className={`inline-flex px-2.5 py-1 rounded-full text-xs font-black border ${
                            st === "approved"
                              ? "bg-green-500/10 text-green-700 border-green-500/25"
                              : st === "rejected"
                                ? "bg-red-500/10 text-red-700 border-red-500/25"
                                : "bg-amber-500/10 text-amber-700 border-amber-500/25"
                          }`}
                        >
                          {st}
                        </span>
                      </td>
                      <td className="py-3 text-right">
                        {isPending ? (
                          <div className="inline-flex items-center gap-2">
                            <button
                              type="button"
                              disabled={busyId === id}
                              onClick={() => act(id, true)}
                              className="inline-flex items-center gap-1 px-3 py-2 rounded-2xl bg-green-500/10 border border-green-500/25 text-green-700 font-black text-xs hover:bg-green-500/15 disabled:opacity-50"
                            >
                              <CheckCircle2 className="h-4 w-4" />
                              Approve
                            </button>
                            <button
                              type="button"
                              disabled={busyId === id}
                              onClick={() => act(id, false)}
                              className="inline-flex items-center gap-1 px-3 py-2 rounded-2xl bg-red-500/10 border border-red-500/25 text-red-700 font-black text-xs hover:bg-red-500/15 disabled:opacity-50"
                            >
                              <XCircle className="h-4 w-4" />
                              Reject
                            </button>
                          </div>
                        ) : (
                          <span className="text-xs text-gray-600 font-semibold">—</span>
                        )}
                      </td>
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

