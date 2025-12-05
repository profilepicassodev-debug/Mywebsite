"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { usersApi } from "@/lib/services/api.service"
import { FileText, User, Calendar, Search } from "lucide-react"
import { format } from 'date-fns'

export default function AuditTrailPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [auditLogs, setAuditLogs] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [searchTerm, setSearchTerm] = useState("")
  const [filter, setFilter] = useState<'all' | 'user' | 'member' | 'payment'>('all')

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchAuditLogs()
  }, [session, status, router, filter])

  const fetchAuditLogs = async () => {
    try {
      setLoading(true)
      const response = await usersApi.getAuditTrail({ actionType: filter !== 'all' ? filter : undefined })
      let filtered = Array.isArray(response.data) ? response.data : (Array.isArray(response) ? response : [])

      if (filter !== 'all') {
        filtered = filtered.filter((log: any) => log.action_type === filter || log.actionType === filter)
      }

      if (searchTerm) {
        filtered = filtered.filter((log: any) =>
          log.user_name?.toLowerCase().includes(searchTerm.toLowerCase()) ||
          log.userName?.toLowerCase().includes(searchTerm.toLowerCase()) ||
          log.description?.toLowerCase().includes(searchTerm.toLowerCase())
        )
      }

      setAuditLogs(filtered)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch audit logs")
      setAuditLogs([])
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Audit Trail</h1>
        <p className="text-base text-gray-600 font-semibold">
          View system activity and user actions
        </p>
      </div>

      {/* Search and Filters */}
      <div className="glass-card-premium p-6 mb-6">
        <div className="flex items-center space-x-4 mb-4">
          <Search className="h-5 w-5 text-gray-400" />
          <input
            type="text"
            placeholder="Search audit logs..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="glass-input flex-1 px-4 py-2.5 rounded-xl font-medium"
          />
        </div>
        <div className="flex space-x-3">
          {(['all', 'user', 'member', 'payment'] as const).map((f) => (
            <button
              key={f}
              onClick={() => setFilter(f)}
              className={`px-4 py-2.5 rounded-xl font-bold text-sm transition-all ${
                filter === f
                  ? 'btn-glass-primary'
                  : 'btn-glass-premium text-gray-700'
              }`}
            >
              {f.charAt(0).toUpperCase() + f.slice(1)}
            </button>
          ))}
        </div>
      </div>

      {/* Audit Logs Table */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : (
        <div className="glass-card-premium overflow-hidden">
            <table className="w-full">
              <thead className="bg-white/30 border-b-2 border-white/50">
                <tr>
                  <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Timestamp</th>
                  <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">User</th>
                  <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Action</th>
                  <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">Description</th>
                  <th className="px-6 py-4 text-left text-xs font-black text-gray-900 uppercase tracking-wider">IP Address</th>
                </tr>
              </thead>
              <tbody className="divide-y-2 divide-white/50">
                {auditLogs.length === 0 ? (
                  <tr>
                    <td colSpan={5} className="px-6 py-12 text-center text-gray-600 font-semibold">
                      No audit logs found
                    </td>
                  </tr>
                ) : (
                  auditLogs.map((log) => (
                    <tr key={log.id} className="hover:bg-white/20 transition-colors">
                      <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900 font-semibold">
                        {log.timestamp && format(new Date(log.timestamp), "MMM dd, yyyy HH:mm:ss")}
                      </td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-900 font-semibold">{log.user_name || log.user_id}</td>
                      <td className="px-6 py-4 whitespace-nowrap">
                        <span className={`px-3 py-1.5 rounded-xl text-xs font-bold ${
                          log.action_type === "create" ? "bg-green-100 text-green-800 border-2 border-green-200" :
                          log.action_type === "update" ? "bg-[#87CEEB]/20 text-[#87CEEB] border-2 border-[#87CEEB]/30" :
                          log.action_type === "delete" ? "bg-red-100 text-red-800 border-2 border-red-200" :
                          "bg-gray-100 text-gray-800 border-2 border-gray-200"
                        }`}>
                          {log.action_type || "N/A"}
                        </span>
                      </td>
                      <td className="px-6 py-4 text-sm text-gray-900 font-semibold">{log.description || "N/A"}</td>
                      <td className="px-6 py-4 whitespace-nowrap text-sm text-gray-600 font-semibold">{log.ip_address || "N/A"}</td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>
        )}
    </div>
  )
}


