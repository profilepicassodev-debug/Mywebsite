"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { floorSupervisorApi, staffApi } from "@/lib/services/api.service"
import { CheckCircle, XCircle, Clock, Calendar, User } from "lucide-react"
import { format } from 'date-fns'

interface LeaveApplication {
  id: string
  trainer_id: string
  trainer_name?: string
  leave_type: string
  start_date: string
  end_date: string
  reason: string
  status: string
  first_approval?: boolean
  first_approved_by?: string
  first_approved_at?: string
  second_approval?: boolean
  created_at: string
}

export default function LeaveApprovalsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [leaves, setLeaves] = useState<LeaveApplication[]>([])
  const [loading, setLoading] = useState(true)
  const [filter, setFilter] = useState<'all' | 'pending' | 'approved' | 'rejected'>('pending')

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "floor_supervisor") {
      router.push("/login")
      return
    }
    fetchLeaves()
  }, [session, status, router, filter])

  const fetchLeaves = async () => {
    try {
      setLoading(true)
      const [leavesResponse, trainersResponse] = await Promise.all([
        floorSupervisorApi.getLeaveApplications(),
        staffApi.getAll({ role: 'trainer' })
      ])
      
      const leavesData = Array.isArray(leavesResponse?.data) ? leavesResponse.data : (Array.isArray(leavesResponse) ? leavesResponse : [])
      const trainersData = Array.isArray(trainersResponse?.data) ? trainersResponse.data : (Array.isArray(trainersResponse) ? trainersResponse : [])

      let filtered: LeaveApplication[] = leavesData

      // Filter based on status
      if (filter === 'pending') {
        filtered = filtered.filter((leave: LeaveApplication) => 
          leave.status === "pending" && !leave.first_approval
        )
      } else if (filter === 'approved') {
        filtered = filtered.filter((leave: LeaveApplication) => 
          leave.first_approval === true
        )
      } else if (filter === 'rejected') {
        filtered = filtered.filter((leave: LeaveApplication) => 
          leave.status === "rejected"
        )
      }

      filtered = filtered.map((leave: LeaveApplication) => {
        const trainer = trainersData.find((t: any) => (t.id || t._id) === leave.trainer_id)
        return {
          ...leave,
          trainer_name: trainer?.name || `${trainer?.first_name || ''} ${trainer?.last_name || ''}`.trim() || "Unknown Trainer"
        }
      })

      setLeaves(filtered)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch leave applications")
      setLeaves([])
    } finally {
      setLoading(false)
    }
  }

  const handleApprove = async (leaveId: string, approvalReason: string) => {
    try {
      await floorSupervisorApi.approveLeave(leaveId, {
        first_approval: true,
        first_approved_by: session?.user?.email || session?.user?.id,
        approval_reason: approvalReason,
        status: "pending" // Still needs second approval
      })
      fetchLeaves()
      toast.success("Leave application approved (first level). Waiting for club manager approval.")
    } catch (error: any) {
      console.error("Error approving leave:", error)
      toast.error(error?.response?.data?.message || "Failed to approve leave application")
    }
  }

  const handleReject = async (leaveId: string, rejectionReason: string) => {
    try {
      await floorSupervisorApi.rejectLeave(leaveId, {
        status: "rejected",
        rejection_reason: rejectionReason,
        rejected_by: session?.user?.email || session?.user?.id,
      })
      fetchLeaves()
      toast.success("Leave application rejected")
    } catch (error: any) {
      console.error("Error rejecting leave:", error)
      toast.error(error?.response?.data?.message || "Failed to reject leave application")
    }
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="mb-8">
          <h1 className="text-3xl font-bold">Leave Approvals</h1>
          <p className="text-gray-600 dark:text-gray-400 mt-2">
            Review and approve trainer leave applications (First Level Approval)
          </p>
        </div>

        {/* Filter Tabs */}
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
            <p className="mt-4 text-gray-600">Loading leave applications...</p>
          </div>
        ) : leaves.length === 0 ? (
          <div className="text-center py-12 bg-white dark:bg-gray-800 rounded-lg">
            <Clock className="h-12 w-12 text-gray-400 mx-auto mb-4" />
            <p className="text-gray-600 dark:text-gray-400">No leave applications found</p>
          </div>
        ) : (
          <div className="space-y-4">
            {leaves.map((leave) => (
              <LeaveCard
                key={leave.id}
                leave={leave}
                onApprove={handleApprove}
                onReject={handleReject}
              />
            ))}
          </div>
        )}
      </div>
    </div>
  )
}

function LeaveCard({ leave, onApprove, onReject }: any) {
  const [showApproveModal, setShowApproveModal] = useState(false)
  const [showRejectModal, setShowRejectModal] = useState(false)
  const [reason, setReason] = useState("")

  const getStatusColor = (status: string, firstApproval?: boolean) => {
    if (status === "rejected") return "bg-red-100 text-red-800 dark:bg-red-900 dark:text-red-200"
    if (firstApproval) return "bg-green-100 text-green-800 dark:bg-green-900 dark:text-green-200"
    return "bg-yellow-100 text-yellow-800 dark:bg-yellow-900 dark:text-yellow-200"
  }

  const getStatusText = (status: string, firstApproval?: boolean) => {
    if (status === "rejected") return "Rejected"
    if (firstApproval) return "First Approved (Pending Second Approval)"
    return "Pending First Approval"
  }

  return (
    <>
      <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
        <div className="flex items-start justify-between">
          <div className="flex-1">
            <div className="flex items-center space-x-3 mb-4">
              <User className="h-5 w-5 text-gray-400" />
              <div>
                <h3 className="text-lg font-semibold">{leave.trainer_name || "Unknown Trainer"}</h3>
                <p className="text-sm text-gray-500">Trainer ID: {leave.trainer_id}</p>
              </div>
            </div>

            <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mb-4">
              <div>
                <p className="text-sm text-gray-600 dark:text-gray-400">Leave Type</p>
                <p className="font-medium">{leave.leave_type || "N/A"}</p>
              </div>
              <div>
                <p className="text-sm text-gray-600 dark:text-gray-400">Start Date</p>
                <p className="font-medium">{format(new Date(leave.start_date), "MMM dd, yyyy")}</p>
              </div>
              <div>
                <p className="text-sm text-gray-600 dark:text-gray-400">End Date</p>
                <p className="font-medium">{format(new Date(leave.end_date), "MMM dd, yyyy")}</p>
              </div>
              <div>
                <p className="text-sm text-gray-600 dark:text-gray-400">Status</p>
                <span className={`inline-block px-2 py-1 rounded text-xs font-medium ${getStatusColor(leave.status, leave.first_approval)}`}>
                  {getStatusText(leave.status, leave.first_approval)}
                </span>
              </div>
            </div>

            <div className="mb-4">
              <p className="text-sm text-gray-600 dark:text-gray-400 mb-1">Reason</p>
              <p className="text-gray-900 dark:text-gray-100">{leave.reason || "No reason provided"}</p>
            </div>

            {leave.first_approved_at && (
              <div className="text-sm text-gray-500">
                First approved on {format(new Date(leave.first_approved_at), "MMM dd, yyyy 'at' hh:mm a")}
              </div>
            )}
          </div>

          {!leave.first_approval && leave.status === "pending" && (
            <div className="flex space-x-2 ml-4">
              <button
                onClick={() => setShowApproveModal(true)}
                className="px-4 py-2 bg-green-600 text-white rounded-lg hover:bg-green-700 transition-colors flex items-center space-x-2"
              >
                <CheckCircle className="h-4 w-4" />
                <span>Approve</span>
              </button>
              <button
                onClick={() => setShowRejectModal(true)}
                className="px-4 py-2 bg-red-600 text-white rounded-lg hover:bg-red-700 transition-colors flex items-center space-x-2"
              >
                <XCircle className="h-4 w-4" />
                <span>Reject</span>
              </button>
            </div>
          )}
        </div>
      </div>

      {/* Approve Modal */}
      {showApproveModal && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
          <div className="bg-white dark:bg-gray-800 rounded-lg p-6 max-w-md w-full mx-4">
            <h3 className="text-xl font-semibold mb-4">Approve Leave Application</h3>
            <p className="text-gray-600 dark:text-gray-400 mb-4">
              Please provide a reason for approval (this will be visible to the club manager):
            </p>
            <textarea
              value={reason}
              onChange={(e) => setReason(e.target.value)}
              placeholder="Enter approval reason..."
              className="w-full px-4 py-2 border rounded-lg mb-4 dark:bg-gray-700 dark:border-gray-600"
              rows={4}
            />
            <div className="flex space-x-2">
              <button
                onClick={() => {
                  onApprove(leave.id, reason)
                  setShowApproveModal(false)
                  setReason("")
                }}
                className="flex-1 px-4 py-2 bg-green-600 text-white rounded-lg hover:bg-green-700"
                disabled={!reason.trim()}
              >
                Confirm Approval
              </button>
              <button
                onClick={() => {
                  setShowApproveModal(false)
                  setReason("")
                }}
                className="flex-1 px-4 py-2 bg-gray-300 dark:bg-gray-600 text-gray-800 dark:text-gray-200 rounded-lg hover:bg-gray-400"
              >
                Cancel
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Reject Modal */}
      {showRejectModal && (
        <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
          <div className="bg-white dark:bg-gray-800 rounded-lg p-6 max-w-md w-full mx-4">
            <h3 className="text-xl font-semibold mb-4">Reject Leave Application</h3>
            <p className="text-gray-600 dark:text-gray-400 mb-4">
              Please provide a reason for rejection:
            </p>
            <textarea
              value={reason}
              onChange={(e) => setReason(e.target.value)}
              placeholder="Enter rejection reason..."
              className="w-full px-4 py-2 border rounded-lg mb-4 dark:bg-gray-700 dark:border-gray-600"
              rows={4}
            />
            <div className="flex space-x-2">
              <button
                onClick={() => {
                  onReject(leave.id, reason)
                  setShowRejectModal(false)
                  setReason("")
                }}
                className="flex-1 px-4 py-2 bg-red-600 text-white rounded-lg hover:bg-red-700"
                disabled={!reason.trim()}
              >
                Confirm Rejection
              </button>
              <button
                onClick={() => {
                  setShowRejectModal(false)
                  setReason("")
                }}
                className="flex-1 px-4 py-2 bg-gray-300 dark:bg-gray-600 text-gray-800 dark:text-gray-200 rounded-lg hover:bg-gray-400"
              >
                Cancel
              </button>
            </div>
          </div>
        </div>
      )}
    </>
  )
}

