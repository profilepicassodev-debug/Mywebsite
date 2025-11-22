"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { backOfficeApi } from "@/lib/services/api.service"
import { FileText, Calendar, AlertCircle } from "lucide-react"
import { format } from 'date-fns'

export default function DailyFollowupReportPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [followups, setFollowups] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [selectedDate, setSelectedDate] = useState(new Date().toISOString().split('T')[0])

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "back_office") {
      router.push("/login")
      return
    }
    fetchFollowups()
  }, [session, status, router, selectedDate])

  const fetchFollowups = async () => {
    try {
      setLoading(true)
      const response = await backOfficeApi.getDailyFollowUpReport({ date: selectedDate })
      const followupsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      const filtered = followupsData.filter((f: any) => {
        if (!f.due_date && !f.dueDate) return false
        const followupDate = format(new Date(f.due_date || f.dueDate), "yyyy-MM-dd")
        return followupDate === selectedDate
      })
      setFollowups(filtered)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch follow-ups")
      setFollowups([])
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="mb-8">
          <h1 className="text-3xl font-bold">Daily Follow-up Report</h1>
          <p className="text-gray-600 dark:text-gray-400 mt-2">
            View daily follow-up tasks and member status
          </p>
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6 mb-6">
          <div className="flex items-center space-x-4">
            <Calendar className="h-5 w-5 text-gray-400" />
            <div>
              <label className="block text-sm font-medium mb-2">Select Date</label>
              <input
                type="date"
                value={selectedDate}
                onChange={(e) => setSelectedDate(e.target.value)}
                className="px-4 py-2 border rounded-lg dark:bg-gray-700"
              />
            </div>
          </div>
        </div>

        {loading ? (
          <div className="text-center py-12">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-blue-500 mx-auto"></div>
          </div>
        ) : (
          <div className="space-y-4">
            {followups.map((followup) => (
              <div key={followup.id} className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
                <div className="flex justify-between items-start mb-4">
                  <div>
                    <h3 className="text-lg font-semibold">Member: {followup.member_id}</h3>
                    <p className="text-sm text-gray-500">Counselor: {followup.counselor_id}</p>
                  </div>
                  <span className={`px-2 py-1 rounded text-xs ${
                    followup.status === "completed" ? "bg-green-100 text-green-800" :
                    followup.status === "pending" ? "bg-yellow-100 text-yellow-800" :
                    "bg-red-100 text-red-800"
                  }`}>
                    {followup.status}
                  </span>
                </div>
                <div className="mb-2">
                  <p className="text-sm font-medium">Reason:</p>
                  <p className="text-gray-600">{followup.reason}</p>
                </div>
                {followup.remarks && (
                  <div className="mt-2 p-3 bg-gray-50 dark:bg-gray-700 rounded">
                    <p className="text-sm font-medium">Remarks:</p>
                    <p className="text-sm text-gray-600">{followup.remarks}</p>
                  </div>
                )}
                <div className="mt-4 text-sm text-gray-500">
                  Due Date: {followup.due_date && format(new Date(followup.due_date), "MMM dd, yyyy")}
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  )
}

