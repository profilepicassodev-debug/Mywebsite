"use client"

import { useEffect, useMemo, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { notificationsApi } from "@/lib/services/api.service"
import { Bell, Search, CheckCircle2, Trash2, RefreshCw } from "lucide-react"
import { formatDistanceToNow } from "date-fns"
import { StatusBadge } from "@/components/ui/status-badge"
import { cn } from "@/lib/utils"

type Notification = {
  id: string
  title: string
  body: string
  type?: string
  read?: boolean
  read_at?: string | null
  action_url?: string | null
  created_at: string
}

export default function NotificationsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()

  const [loading, setLoading] = useState(true)
  const [items, setItems] = useState<Notification[]>([])
  const [showUnreadOnly, setShowUnreadOnly] = useState(false)
  const [search, setSearch] = useState("")

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated") {
      router.push("/login")
      return
    }
    fetchAll()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status])

  const fetchAll = async () => {
    try {
      setLoading(true)
      const data = await notificationsApi.getAll({})
      setItems(Array.isArray(data) ? data : [])
    } catch (e: any) {
      console.error(e)
      toast.error(e?.response?.data?.message || "Failed to load notifications")
      setItems([])
    } finally {
      setLoading(false)
    }
  }

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase()
    return items.filter((n) => {
      if (showUnreadOnly && n.read) return false
      if (!q) return true
      return (
        (n.title || "").toLowerCase().includes(q) ||
        (n.body || "").toLowerCase().includes(q) ||
        String(n.type || "").toLowerCase().includes(q)
      )
    })
  }, [items, search, showUnreadOnly])

  const markAsRead = async (id: string) => {
    try {
      await notificationsApi.markAsRead(id)
      setItems((prev) => prev.map((n) => (n.id === id ? { ...n, read: true, read_at: new Date().toISOString() } : n)))
    } catch (e: any) {
      console.error(e)
      toast.error(e?.response?.data?.message || "Failed to mark as read")
    }
  }

  const markAll = async () => {
    try {
      await notificationsApi.markAllAsRead()
      setItems((prev) => prev.map((n) => ({ ...n, read: true, read_at: new Date().toISOString() })))
      toast.success("Marked all as read")
    } catch (e: any) {
      console.error(e)
      toast.error(e?.response?.data?.message || "Failed to mark all as read")
    }
  }

  const clearAll = async () => {
    if (!confirm("Clear all notifications?")) return
    try {
      await notificationsApi.clearAll()
      setItems([])
      toast.success("Cleared")
    } catch (e: any) {
      console.error(e)
      toast.error(e?.response?.data?.message || "Failed to clear")
    }
  }

  const unreadCount = items.filter((n) => !n.read).length

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      <div className="flex flex-col sm:flex-row sm:items-start sm:justify-between gap-3">
        <div>
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight">
            Notifications
          </h1>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            {unreadCount} unread • {items.length} total
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          <button
            type="button"
            onClick={fetchAll}
            className="inline-flex items-center gap-2 px-3 py-2 rounded-2xl bg-white/70 border border-white/30 hover:bg-white transition-colors text-xs font-black"
          >
            <RefreshCw className="h-4 w-4" />
            Refresh
          </button>
          <button
            type="button"
            onClick={markAll}
            className="inline-flex items-center gap-2 px-3 py-2 rounded-2xl bg-white/70 border border-white/30 hover:bg-white transition-colors text-xs font-black"
          >
            <CheckCircle2 className="h-4 w-4" />
            Mark all read
          </button>
          <button
            type="button"
            onClick={clearAll}
            className="inline-flex items-center gap-2 px-3 py-2 rounded-2xl bg-red-500/10 border border-red-500/20 hover:bg-red-500/15 transition-colors text-xs font-black text-red-700"
          >
            <Trash2 className="h-4 w-4" />
            Clear all
          </button>
        </div>
      </div>

      <div className="glass-card-premium p-4 sm:p-6">
        <div className="flex flex-col md:flex-row md:items-center md:justify-between gap-3">
          <div className="relative w-full md:w-[420px]">
            <Search className="h-4 w-4 text-gray-500 absolute left-3 top-1/2 -translate-y-1/2" />
            <input
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder="Search title/body/type..."
              className="glass-input w-full pl-10 pr-4 py-2.5 rounded-xl font-medium"
            />
          </div>

          <label className="inline-flex items-center gap-2 text-xs font-black text-gray-800">
            <input
              type="checkbox"
              checked={showUnreadOnly}
              onChange={(e) => setShowUnreadOnly(e.target.checked)}
              className="h-4 w-4"
            />
            Unread only
          </label>
        </div>
      </div>

      {loading ? (
        <div className="flex justify-center py-16">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-brand-light-blue" />
        </div>
      ) : filtered.length === 0 ? (
        <div className="glass-card-premium p-10 text-center text-sm text-gray-600 font-semibold">
          No notifications
        </div>
      ) : (
        <div className="space-y-3">
          {filtered.map((n) => (
            <button
              key={n.id}
              type="button"
              onClick={async () => {
                if (!n.read) await markAsRead(n.id)
                if (n.action_url) router.push(n.action_url)
              }}
              className={cn(
                "w-full glass-card-premium p-4 sm:p-6 text-left hover:scale-[1.01] transition-transform",
                !n.read && "border-2 border-[#87CEEB]/30"
              )}
            >
              <div className="flex items-start gap-3">
                <div className="stat-icon flex-shrink-0" style={{ background: "linear-gradient(135deg, #87CEEB30 0%, #87CEEB20 100%)", border: "1px solid #87CEEB30" }}>
                  <Bell className="h-5 w-5 text-brand-light-blue" />
                </div>

                <div className="flex-1 min-w-0">
                  <div className="flex items-start justify-between gap-3">
                    <div className="min-w-0">
                      <p className="font-black text-gray-900 truncate">{n.title}</p>
                      <p className="text-xs text-gray-600 font-semibold mt-1 line-clamp-2">{n.body}</p>
                    </div>
                    <div className="flex flex-col items-end gap-2">
                      <StatusBadge value={n.type || "info"} map={{ info: "blue", success: "green", warning: "yellow", error: "red" }} />
                      <span className="text-[11px] text-gray-600 font-semibold">
                        {formatDistanceToNow(new Date(n.created_at), { addSuffix: true })}
                      </span>
                    </div>
                  </div>
                  {!n.read ? (
                    <div className="mt-3 inline-flex items-center gap-2 text-xs font-black text-[#87CEEB]">
                      Unread • click to open
                    </div>
                  ) : (
                    <div className="mt-3 text-xs font-semibold text-gray-600">Read</div>
                  )}
                </div>
              </div>
            </button>
          ))}
        </div>
      )}
    </div>
  )
}
