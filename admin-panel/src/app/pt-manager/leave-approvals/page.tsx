"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { operationsApi, staffApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { PageContainer, PageHeader, Section } from "@/components/layout/PageContainer"
import { GlassButton } from "@/components/ui/GlassButton"
import { Calendar, User, CheckCircle, XCircle, AlertCircle, MapPin } from "lucide-react"
import { format } from "date-fns"

export default function ManagerLeaveApprovalPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [leaveRequests, setLeaveRequests] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [approvalReason, setApprovalReason] = useState("")
  const [rejectionReason, setRejectionReason] = useState("")
  const [selectedLeave, setSelectedLeave] = useState<string | null>(null)
  const [showApprovalDialog, setShowApprovalDialog] = useState(false)
  const [showRejectionDialog, setShowRejectionDialog] = useState(false)

  const fetchLeaves = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      const response = await operationsApi.getPendingLeaves()
      let leavesData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Client-side filtering as fallback
      if (userLocationId) {
        leavesData = leavesData.filter((l: any) => l.location_id === userLocationId)
      }
      
      setLeaveRequests(leavesData.filter((leave: any) => leave.floor_supervisor_approved === true && leave.manager_approved !== true))
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch leave applications")
      setLeaveRequests([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['pt_manager', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchLeaves()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const handleFinalApproval = async (leaveId: string) => {
    try {
      const userLocationId = session?.user?.location_id
      const payload: any = {
        manager_approval: true,
        manager_approval_reason: approvalReason,
        manager_approved_by: session?.user?.email,
        status: 'manager_approved'
      }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await operationsApi.approveLeave(leaveId, payload)
      toast.success("Leave finally approved by Manager")
      setShowApprovalDialog(false)
      setApprovalReason("")
      setSelectedLeave(null)
      fetchLeaves()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to approve leave")
    }
  }

  const handleRejection = async (leaveId: string) => {
    if (!rejectionReason.trim()) {
      toast.error("Please enter rejection reason")
      return
    }
    try {
      const userLocationId = session?.user?.location_id
      const payload: any = {
        manager_rejection: true,
        manager_rejection_reason: rejectionReason,
        manager_rejected_by: session?.user?.email,
        status: 'rejected'
      }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await operationsApi.approveLeave(leaveId, { ...payload, approved: false })
      toast.success("Leave rejected by Manager")
      setShowRejectionDialog(false)
      setRejectionReason("")
      setSelectedLeave(null)
      fetchLeaves()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to reject leave")
    }
  }

  return (
    <PageContainer
      title="Manager Leave Approval"
      subtitle="Final approval for trainer leave applications"
    >
      <Section title="Pending Manager Approval">
        {loading ? (
          <div className="text-center py-12">
            <div className="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-white"></div>
          </div>
        ) : leaveRequests.length === 0 ? (
          <div className="glass-card-strong p-12 text-center">
            <CheckCircle className="h-16 w-16 mx-auto mb-4 text-white/50" />
            <p className="text-white/70">No leave applications pending manager approval</p>
          </div>
        ) : (
          <div className="grid gap-4">
            {leaveRequests.map((leave: any) => (
              <div key={leave.id || leave._id} className="glass-card-strong p-6">
                <div className="flex items-start justify-between">
                  <div className="flex items-start space-x-4">
                    <div className="p-3 bg-yellow-400/20 rounded-xl">
                      <Calendar className="h-6 w-6 text-yellow-400" />
                    </div>
                    <div>
                      <h3 className="text-lg font-bold text-white mb-1">
                        {leave.trainer_name || leave.name || 'Unknown Trainer'}
                      </h3>
                      <p className="text-sm text-white/70 mb-2">
                        {format(new Date(leave.start_date), 'dd MMM yyyy')} to {format(new Date(leave.end_date), 'dd MMM yyyy')}
                      </p>
                      <p className="text-sm text-white/70 mb-2">Reason: {leave.reason}</p>
                      <div className="mt-3 p-3 bg-green-400/10 rounded-lg border border-green-400/20">
                        <div className="flex items-center space-x-2 text-sm text-green-400 mb-1">
                          <CheckCircle className="h-4 w-4" />
                          <span className="font-semibold">Approved by Floor Supervisor</span>
                        </div>
                        {leave.floor_supervisor_approval_reason && (
                          <p className="text-xs text-white/70 mt-1">
                            Reason: {leave.floor_supervisor_approval_reason}
                          </p>
                        )}
                      </div>
                    </div>
                  </div>
                  <div className="flex flex-col gap-2">
                    <GlassButton
                      variant="secondary"
                      size="sm"
                      onClick={() => {
                        setSelectedLeave(leave.id || leave._id)
                        setShowApprovalDialog(true)
                      }}
                    >
                      <CheckCircle className="h-4 w-4 mr-1" />
                      Final Approve
                    </GlassButton>
                    <GlassButton
                      variant="secondary"
                      size="sm"
                      onClick={() => {
                        setSelectedLeave(leave.id || leave._id)
                        setShowRejectionDialog(true)
                      }}
                    >
                      <XCircle className="h-4 w-4 mr-1" />
                      Reject
                    </GlassButton>
                  </div>
                </div>
              </div>
            ))}
          </div>
        )}
      </Section>

      {/* Approval Dialog */}
      {showApprovalDialog && (
        <div className="fixed inset-0 bg-black/50 flex items-center justify-center z-50">
          <div className="glass-card-strong p-6 max-w-md w-full mx-4">
            <h2 className="text-xl font-bold text-white mb-4">Final Approval</h2>
            <div className="space-y-4">
              <div>
                <label className="block text-sm font-medium text-white/90 mb-2">Approval Reason (Optional)</label>
                <textarea
                  value={approvalReason}
                  onChange={(e) => setApprovalReason(e.target.value)}
                  className="w-full px-4 py-2 glass-input rounded-lg text-white"
                  rows={3}
                  placeholder="Enter reason for approval"
                />
              </div>
              <div className="flex flex-col sm:flex-row gap-2 sm:gap-3">
                <GlassButton
                  onClick={() => {
                    if (selectedLeave) handleFinalApproval(selectedLeave)
                  }}
                >
                  Approve
                </GlassButton>
                <GlassButton
                  variant="secondary"
                  onClick={() => {
                    setShowApprovalDialog(false)
                    setApprovalReason("")
                    setSelectedLeave(null)
                  }}
                >
                  Cancel
                </GlassButton>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Rejection Dialog */}
      {showRejectionDialog && (
        <div className="fixed inset-0 bg-black/50 flex items-center justify-center z-50">
          <div className="glass-card-strong p-6 max-w-md w-full mx-4">
            <h2 className="text-xl font-bold text-white mb-4">Reject Leave</h2>
            <div className="space-y-4">
              <div>
                <label className="block text-sm font-medium text-white/90 mb-2">Rejection Reason *</label>
                <textarea
                  required
                  value={rejectionReason}
                  onChange={(e) => setRejectionReason(e.target.value)}
                  className="w-full px-4 py-2 glass-input rounded-lg text-white"
                  rows={3}
                  placeholder="Enter reason for rejection"
                />
              </div>
              <div className="flex flex-col sm:flex-row gap-2 sm:gap-3">
                <GlassButton
                  onClick={() => {
                    if (selectedLeave) handleRejection(selectedLeave)
                  }}
                >
                  Reject
                </GlassButton>
                <GlassButton
                  variant="secondary"
                  onClick={() => {
                    setShowRejectionDialog(false)
                    setRejectionReason("")
                    setSelectedLeave(null)
                  }}
                >
                  Cancel
                </GlassButton>
              </div>
            </div>
          </div>
        </div>
      )}
    </PageContainer>
  )
}

