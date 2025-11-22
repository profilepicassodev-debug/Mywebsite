"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { accountantApi } from "@/lib/services/api.service"
import { Calendar, CheckCircle, XCircle, Clock } from "lucide-react"
import { format } from 'date-fns'

export default function LeavesPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [leaves, setLeaves] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [filter, setFilter] = useState<'all' | 'pending' | 'approved' | 'rejected'>('all')

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "accountant") {
      router.push("/login")
      return
    }
    fetchLeaves()
  }, [session, status, router, filter])

  const fetchLeaves = async () => {
    try {
      setLoading(true)
      const response = await accountantApi.getLeaves({ status: filter !== 'all' ? filter : undefined })
      let filtered = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])

      if (filter === 'pending') {
        filtered = filtered.filter((l: any) => l.status === "pending")
      } else if (filter === 'approved') {
        filtered = filtered.filter((l: any) => l.status === "approved")
      } else if (filter === 'rejected') {
        filtered = filtered.filter((l: any) => l.status === "rejected")
      }

      setLeaves(filtered)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch leaves")
      setLeaves([])
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="mb-8">
          <h1 className="text-3xl font-bold">Leave Management</h1>
          <p className="text-gray-600 dark:text-gray-400 mt-2">
            View and track employee leave applications
          </p>
        </div>

        <div className="mb-6 flex space-x-4">
          {(['all', 'pending', 'approved', 'rejected'] as const).map((f) => (
            <button
              key={f}
              onClick={() => setFilter(f)}
              className={`px-4 py-2 rounded-lg transition-colors ${
                filter === f
                  ? 'bg-blue-600 text-white'
                  : 'bg-white dark:bg-gray-800 text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'
              }`}
            >
              {f.charAt(0).toUpperCase() + f.slice(1)}
            </button>
          ))}
        </div>

        {loading ? (
          <div className="text-center py-12">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-blue-500 mx-auto"></div>
          </div>
        ) : (
          <div className="bg-white dark:bg-gray-800 rounded-lg shadow overflow-hidden">
            <table className="w-full">
              <thead className="bg-gray-50 dark:bg-gray-700">
                <tr>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">Employee</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">Leave Type</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">Start Date</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">End Date</th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 dark:text-gray-300 uppercase">Status</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-200 dark:divide-gray-700">
                {leaves.map((leave) => (
                  <tr key={leave.id}>
                    <td className="px-6 py-4 whitespace-nowrap">{leave.trainer_id}</td>
                    <td className="px-6 py-4 whitespace-nowrap">{leave.leave_type || "N/A"}</td>
                    <td className="px-6 py-4 whitespace-nowrap">
                      {leave.start_date && format(new Date(leave.start_date), "MMM dd, yyyy")}
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap">
                      {leave.end_date && format(new Date(leave.end_date), "MMM dd, yyyy")}
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap">
                      <span className={`px-2 py-1 rounded text-xs ${
                        leave.status === "approved" ? "bg-green-100 text-green-800" :
                        leave.status === "rejected" ? "bg-red-100 text-red-800" :
                        "bg-yellow-100 text-yellow-800"
                      }`}>
                        {leave.status}
                      </span>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  )
}

