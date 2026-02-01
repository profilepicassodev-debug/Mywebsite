"use client"

import { useEffect, useMemo, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { backOfficeApi } from "@/lib/services/api.service"
import { Phone, CalendarDays, User, RefreshCw, CheckCircle2, XCircle } from "lucide-react"

type AbsentMember = {
  id: string
  name?: string
  contact?: string
  email?: string
  birthday?: string | null
  anniversary?: string | null
  membership_start_date?: string | null
  membership_end_date?: string | null
  membership_expiry?: string | null
  membership_status?: string | null
  membership_type?: string | null
  days_absent?: number
}

type FollowUp = {
  id: string
  member_id: string
  member_name?: string
  call_done_by?: string | null
  call_done_by_name?: string | null
  remarks?: string | null
  next_followup_date?: string | null
  status?: string | null
  followup_type?: string | null
  created_at?: string | null
}

export default function AbsentFollowupPage() {
  const router = useRouter()
  const { data: session, status } = useSession()

  const [days, setDays] = useState(3)
  const [loading, setLoading] = useState(true)
  const [absentMembers, setAbsentMembers] = useState<AbsentMember[]>([])
  const [followUps, setFollowUps] = useState<FollowUp[]>([])
  const [submittingFor, setSubmittingFor] = useState<string | null>(null)
  const [showCompleted, setShowCompleted] = useState(false)

  const allowedRoles = ["back_office", "front_desk", "admin", "super_admin", "superadmin", "super-admin"]

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || "")) {
      router.push("/login")
      return
    }
    fetchData()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status, days])

  const fetchData = async () => {
    try {
      setLoading(true)
      const res = await backOfficeApi.getAbsentFollowup({ days })
      const data = res?.data || res
      setAbsentMembers(Array.isArray(data?.absent_members) ? data.absent_members : [])
      setFollowUps(Array.isArray(data?.follow_ups) ? data.follow_ups : [])
    } catch (e: any) {
      console.error(e)
      toast.error(e?.response?.data?.message || "Failed to load absent follow-up data")
      setAbsentMembers([])
      setFollowUps([])
    } finally {
      setLoading(false)
    }
  }

  const followupsByMember = useMemo(() => {
    const map: Record<string, FollowUp[]> = {}
    for (const f of followUps) {
      const id = f.member_id
      if (!id) continue
      if (!map[id]) map[id] = []
      map[id].push(f)
    }
    // sort newest first
    for (const k of Object.keys(map)) {
      map[k] = map[k].sort((a, b) => {
        const ta = new Date(a.created_at || 0).getTime()
        const tb = new Date(b.created_at || 0).getTime()
        return tb - ta
      })
    }
    return map
  }, [followUps])

  const visibleMembers = useMemo(() => {
    if (showCompleted) return absentMembers
    return absentMembers.filter((m) => {
      const list = followupsByMember[m.id] || []
      const latest = list[0]
      return !(latest && String(latest.status || "").toLowerCase() === "completed")
    })
  }, [absentMembers, followupsByMember, showCompleted])

  const createFollowup = async (memberId: string, payload: { remarks: string; call_date?: string; outcome?: string }) => {
    try {
      setSubmittingFor(memberId)
      await backOfficeApi.createAbsentFollowup({ member_id: memberId, ...payload })
      toast.success("Follow-up saved")
      await fetchData()
    } catch (e: any) {
      console.error(e)
      toast.error(e?.response?.data?.message || "Failed to save follow-up")
    } finally {
      setSubmittingFor(null)
    }
  }

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      <div className="flex flex-col sm:flex-row sm:items-start sm:justify-between gap-3">
        <div>
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight">
            Absent Members Follow-up
          </h1>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Call follow-up list + next follow-up date (as per your Back Office flow)
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          <select
            value={days}
            onChange={(e) => setDays(parseInt(e.target.value, 10))}
            className="glass-input px-4 py-2.5 rounded-xl font-medium"
          >
            <option value={3}>Absent 3+ days</option>
            <option value={7}>Absent 7+ days</option>
            <option value={15}>Absent 15+ days</option>
          </select>
          <button
            type="button"
            onClick={() => setShowCompleted((v) => !v)}
            className={`inline-flex items-center gap-2 px-3 py-2 rounded-2xl border transition-colors text-xs font-black ${
              showCompleted ? "bg-green-500/10 border-green-500/25 text-green-700" : "bg-white/70 border-white/30 text-gray-800 hover:bg-white"
            }`}
          >
            {showCompleted ? <CheckCircle2 className="h-4 w-4" /> : <XCircle className="h-4 w-4" />}
            Show completed
          </button>
          <button
            type="button"
            onClick={fetchData}
            className="inline-flex items-center gap-2 px-3 py-2 rounded-2xl bg-white/70 border border-white/30 hover:bg-white transition-colors text-xs font-black"
          >
            <RefreshCw className="h-4 w-4" />
            Refresh
          </button>
        </div>
      </div>

      {loading ? (
        <div className="flex justify-center py-16">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-brand-light-blue" />
        </div>
      ) : visibleMembers.length === 0 ? (
        <div className="glass-card-premium p-10 text-center text-sm text-gray-600 font-semibold">
          No absent members to follow up.
        </div>
      ) : (
        <div className="grid grid-cols-1 gap-4 sm:gap-6">
          {visibleMembers.map((m) => (
            <AbsentMemberCard
              key={m.id}
              member={m}
              followups={followupsByMember[m.id] || []}
              onSave={createFollowup}
              saving={submittingFor === m.id}
            />
          ))}
        </div>
      )}
    </div>
  )
}

function AbsentMemberCard({
  member,
  followups,
  onSave,
  saving,
}: {
  member: AbsentMember
  followups: FollowUp[]
  onSave: (memberId: string, payload: { remarks: string; call_date?: string; outcome?: string }) => void
  saving: boolean
}) {
  const [remarks, setRemarks] = useState("")
  const [nextDate, setNextDate] = useState("")
  const [outcome, setOutcome] = useState("contacted")

  const latest = followups[0]

  return (
    <div className="glass-card-premium p-4 sm:p-6">
      <div className="flex flex-col md:flex-row md:items-start md:justify-between gap-4">
        <div className="min-w-0">
          <div className="flex items-center gap-2 mb-2">
            <div className="stat-icon flex-shrink-0" style={{ background: "linear-gradient(135deg, #87CEEB30 0%, #87CEEB20 100%)", border: "1px solid #87CEEB30" }}>
              <User className="h-5 w-5 text-brand-light-blue" />
            </div>
            <div className="min-w-0">
              <p className="font-black text-gray-900 text-lg truncate">{member.name || "Member"}</p>
              <p className="text-sm text-gray-600 font-semibold truncate">{member.contact || "-"}</p>
            </div>
            <span className="ml-auto inline-flex px-2.5 py-1 rounded-full text-xs font-black border bg-red-500/10 text-red-700 border-red-500/20">
              {member.days_absent ?? "-"} days absent
            </span>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-2 text-xs text-gray-700">
            <Info label="Membership" value={`${member.membership_start_date || "-"} → ${member.membership_end_date || member.membership_expiry || "-"}`} />
            <Info label="Status" value={member.membership_status || "-"} />
            <Info label="Birthday/Anniv" value={`${member.birthday || "-"} / ${member.anniversary || "-"}`} />
            <Info label="Type" value={member.membership_type || "-"} />
          </div>
        </div>

        <div className="w-full md:w-[360px]">
          <div className="bg-white/50 border border-white/30 rounded-2xl p-4">
            <div className="flex items-center gap-2 mb-3">
              <Phone className="h-4 w-4 text-brand-light-blue" />
              <p className="text-sm font-black text-gray-900">Call Follow-up</p>
            </div>

            <label className="block text-xs font-black text-gray-700 mb-2">Outcome</label>
            <select
              value={outcome}
              onChange={(e) => setOutcome(e.target.value)}
              className="glass-input w-full px-3 py-2 rounded-xl font-medium mb-3"
            >
              <option value="contacted">Contacted</option>
              <option value="not_contacted">Not contacted</option>
              <option value="not_interested">Not interested</option>
            </select>

            <label className="block text-xs font-black text-gray-700 mb-2">Remarks</label>
            <input
              value={remarks}
              onChange={(e) => setRemarks(e.target.value)}
              placeholder="Remark..."
              className="glass-input w-full px-3 py-2 rounded-xl font-medium mb-3"
            />

            <label className="block text-xs font-black text-gray-700 mb-2">Next follow-up date</label>
            <div className="relative mb-4">
              <CalendarDays className="h-4 w-4 text-gray-500 absolute left-3 top-1/2 -translate-y-1/2" />
              <input
                type="date"
                value={nextDate}
                onChange={(e) => setNextDate(e.target.value)}
                className="glass-input w-full pl-10 pr-3 py-2 rounded-xl font-medium"
              />
            </div>

            <button
              type="button"
              onClick={() => onSave(member.id, { remarks: remarks.trim(), call_date: nextDate || undefined, outcome })}
              disabled={saving || !remarks.trim()}
              className="w-full inline-flex items-center justify-center gap-2 px-4 py-2.5 rounded-2xl bg-gradient-to-r from-[#87CEEB] to-[#5FB8E8] text-white font-black text-sm shadow-lg disabled:opacity-50 disabled:cursor-not-allowed"
            >
              <Phone className="h-4 w-4" />
              {saving ? "Saving..." : "Save Follow-up"}
            </button>

            {latest ? (
              <div className="mt-4 text-xs text-gray-700">
                <p className="font-black text-gray-900 mb-1">Latest follow-up</p>
                <p className="font-semibold text-gray-700">
                  By: <span className="font-black">{latest.call_done_by_name || "Unknown"}</span>
                </p>
                <p className="font-semibold text-gray-700">
                  Status: <span className="font-black">{(latest.status || "pending").replaceAll("_", " ")}</span>
                </p>
                <p className="font-semibold text-gray-700 line-clamp-2">
                  Remark: <span className="font-black">{latest.remarks || "-"}</span>
                </p>
                <p className="font-semibold text-gray-700">
                  Next: <span className="font-black">{latest.next_followup_date || "-"}</span>
                </p>
              </div>
            ) : (
              <p className="mt-3 text-xs text-gray-600 font-semibold">No follow-ups recorded yet.</p>
            )}
          </div>
        </div>
      </div>

      {followups.length > 0 ? (
        <div className="mt-4">
          <p className="text-xs font-black text-gray-700 mb-2">History</p>
          <div className="overflow-x-auto">
            <table className="min-w-full text-xs">
              <thead>
                <tr className="text-left text-[10px] uppercase tracking-wider text-gray-600">
                  <th className="py-2 pr-3">Date</th>
                  <th className="py-2 pr-3">By</th>
                  <th className="py-2 pr-3">Remark</th>
                  <th className="py-2 pr-3">Next</th>
                  <th className="py-2">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-200/50">
                {followups.slice(0, 5).map((f) => (
                  <tr key={f.id} className="hover:bg-white/40">
                    <td className="py-2 pr-3 font-semibold text-gray-700">{f.created_at ? new Date(f.created_at).toLocaleString() : "-"}</td>
                    <td className="py-2 pr-3 font-black text-gray-900">{f.call_done_by_name || "Unknown"}</td>
                    <td className="py-2 pr-3 font-semibold text-gray-700">{f.remarks || "-"}</td>
                    <td className="py-2 pr-3 font-semibold text-gray-700">{f.next_followup_date || "-"}</td>
                    <td className="py-2 font-black text-gray-900">{(f.status || "pending").replaceAll("_", " ")}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
          {followups.length > 5 ? (
            <p className="mt-2 text-[11px] text-gray-600 font-semibold">Showing latest 5 follow-ups</p>
          ) : null}
        </div>
      ) : null}
    </div>
  )
}

function Info({ label, value }: { label: string; value: string }) {
  return (
    <div className="bg-white/50 border border-white/30 rounded-xl px-3 py-2">
      <p className="text-[10px] text-gray-600 font-bold uppercase tracking-wider">{label}</p>
      <p className="text-xs font-black text-gray-900 truncate">{value}</p>
    </div>
  )
}

