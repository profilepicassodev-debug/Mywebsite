"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { floorSupervisorApi, staffApi } from "@/lib/services/api.service"
import { Calendar, User, Clock, CheckCircle, XCircle, AlertCircle, Plus } from "lucide-react"
import { format } from "date-fns"

export default function LeaveApprovalsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [leaveRequests, setLeaveRequests] = useState<any[]>([])
  const [trainers, setTrainers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    trainer_id: "",
    leave_type: "sick", // sick, casual, annual, emergency
    start_date: "",
    end_date: "",
    reason: "",
    days: 0
  })

  const fetchData = async () => {
    try {
      setLoading(true)
      const [leavesResponse, staffResponse] = await Promise.all([
        floorSupervisorApi.getLeaveRequests(),
        staffApi.getAll()
      ])
      const leavesData = Array.isArray(leavesResponse?.data) ? leavesResponse.data : (Array.isArray(leavesResponse) ? leavesResponse : [])
      const staffData = Array.isArray(staffResponse?.data) ? staffResponse.data : (Array.isArray(staffResponse) ? staffResponse : [])
      const trainerData = staffData.filter((s: any) => 
        s.role?.toLowerCase().includes('trainer') || 
        s.department?.toLowerCase() === 'fitness'
      )
      setLeaveRequests(leavesData)
      setTrainers(trainerData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
      setLeaveRequests([])
      setTrainers([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['operations', 'floor_supervisor', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchData()
  }, [session, status, router])

  useEffect(() => {
    if (formData.start_date && formData.end_date) {
      const start = new Date(formData.start_date)
      const end = new Date(formData.end_date)
      const diffTime = Math.abs(end.getTime() - start.getTime())
      const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24)) + 1
      setFormData({...formData, days: diffDays})
    }
  }, [formData.start_date, formData.end_date])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      await floorSupervisorApi.createLeaveRequest({
        ...formData,
        status: 'pending',
        first_approval_by: null,
        second_approval_by: null
      })
      toast.success("Leave request submitted successfully")
      setShowForm(false)
      setFormData({
        trainer_id: "",
        leave_type: "sick",
        start_date: "",
        end_date: "",
        reason: "",
        days: 0
      })
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to submit leave request")
    }
  }

  const handleFirstApproval = async (leaveId: string, approved: boolean, reason?: string) => {
    try {
      if (approved) {
        await floorSupervisorApi.approveLeave(leaveId, {
          approval_level: 'floor_supervisor',
          approval_reason: reason || '',
          floor_supervisor_approved: true,
          floor_supervisor_approval_reason: reason || '',
          floor_supervisor_approved_by: session?.user?.email,
          status: 'floor_supervisor_approved'
        })
        toast.success("Leave approved by Floor Supervisor. Awaiting Manager approval.")
      } else {
        if (!reason) {
          toast.error("Please enter rejection reason")
          return
        }
        await floorSupervisorApi.rejectLeave(leaveId, {
          rejection_reason: reason,
          rejected_by: 'floor_supervisor',
          status: 'rejected'
        })
        toast.success("Leave rejected")
      }
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to update leave request")
    }
  }

  const getTrainerName = (trainerId: string) => {
    const trainer = trainers.find(t => (t.id || t._id) === trainerId)
    return trainer ? `${trainer.first_name || trainer.firstName} ${trainer.last_name || trainer.lastName}` : 'Unknown'
  }

  const pendingFirstApproval = leaveRequests.filter((l: any) => 
    l.status === 'pending' || (l.first_approval === null && l.status !== 'rejected')
  )
  const pendingSecondApproval = leaveRequests.filter((l: any) => 
    l.first_approval === true && l.second_approval === null && l.status !== 'rejected'
  )
  const approved = leaveRequests.filter((l: any) => l.status === 'approved' || l.second_approval === true)
  const rejected = leaveRequests.filter((l: any) => l.status === 'rejected' || l.first_approval === false)

  return (
    <div className="glass-container-premium p-8">
      <div className="flex justify-between items-center mb-8">
        <div>
          <h1 className="text-3xl font-bold text-white">Leave Approvals</h1>
          <p className="text-base text-white/70 mt-2">
            First approval by Floor Supervisor, Second approval by Manager
          </p>
        </div>
            <button
          onClick={() => setShowForm(!showForm)}
          className="btn-glass-primary font-bold flex items-center"
        >
          <Plus size={18} className="mr-2" />
          Request Leave
            </button>
        </div>

      {/* Request Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-bold text-white mb-4">Submit Leave Request</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-white mb-2">Trainer *</label>
                <select
                  required
                  value={formData.trainer_id}
                  onChange={(e) => setFormData({...formData, trainer_id: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="">Select trainer</option>
                  {trainers.map((trainer: any) => (
                    <option key={trainer.id || trainer._id} value={trainer.id || trainer._id}>
                      {trainer.first_name || trainer.firstName} {trainer.last_name || trainer.lastName}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Leave Type *</label>
                <select
                  required
                  value={formData.leave_type}
                  onChange={(e) => setFormData({...formData, leave_type: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="sick">Sick Leave</option>
                  <option value="casual">Casual Leave</option>
                  <option value="annual">Annual Leave</option>
                  <option value="emergency">Emergency Leave</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Start Date *</label>
                <input
                  type="date"
                  required
                  value={formData.start_date}
                  onChange={(e) => setFormData({...formData, start_date: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">End Date *</label>
                <input
                  type="date"
                  required
                  value={formData.end_date}
                  onChange={(e) => setFormData({...formData, end_date: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
            </div>
            <div>
              <label className="block text-sm font-bold text-white mb-2">Days: {formData.days}</label>
            </div>
            <div>
              <label className="block text-sm font-bold text-white mb-2">Reason *</label>
            <textarea
                required
                value={formData.reason}
                onChange={(e) => setFormData({...formData, reason: e.target.value})}
              rows={4}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Leave reason..."
              />
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Submit Request
              </button>
              <button
                type="button"
                onClick={() => setShowForm(false)}
                className="btn-glass-secondary font-bold"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Leave Requests */}
      <div className="space-y-6">
        {/* Pending First Approval */}
        {pendingFirstApproval.length > 0 && (
          <div className="glass-card-premium overflow-hidden">
            <div className="p-6">
              <h2 className="text-xl font-bold text-white mb-4 flex items-center gap-2">
                <AlertCircle className="text-yellow-400" />
                Pending First Approval ({pendingFirstApproval.length})
              </h2>
              <div className="space-y-4">
                {pendingFirstApproval.map((leave: any) => (
                  <div key={leave.id || leave._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                    <div className="flex items-start justify-between">
                      <div className="flex-1">
                        <div className="flex items-center gap-3 mb-2">
                          <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                            <Calendar size={24} className="text-[#F59E0B]" />
                          </div>
                          <div>
                            <h3 className="font-bold text-lg text-white">{getTrainerName(leave.trainer_id)}</h3>
                            <p className="text-sm text-white/70 font-semibold">
                              {format(new Date(leave.start_date), 'MMM dd')} - {format(new Date(leave.end_date), 'MMM dd, yyyy')} • {leave.days} days
                            </p>
                          </div>
                        </div>
                        <div className="mt-3">
                          <span className="glass-badge bg-yellow-500/20 text-yellow-400 border-yellow-500/30">
                            {leave.leave_type}
                          </span>
                        </div>
                        <p className="mt-3 text-sm text-white/90 font-semibold">{leave.reason}</p>
                      </div>
                      <div className="ml-4 flex-shrink-0 flex gap-2">
              <button
                          onClick={() => handleFirstApproval(leave.id || leave._id, true)}
                          className="btn-glass-success text-xs font-bold px-4 py-2"
                        >
                          <CheckCircle size={14} className="mr-1" />
                          Approve
              </button>
              <button
                onClick={() => {
                            const reason = prompt("Rejection reason:")
                            if (reason) handleFirstApproval(leave.id || leave._id, false, reason)
                }}
                          className="btn-glass-danger text-xs font-bold px-4 py-2"
              >
                          <XCircle size={14} className="mr-1" />
                          Reject
              </button>
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          </div>
        )}

        {/* Pending Second Approval */}
        {pendingSecondApproval.length > 0 && (
          <div className="glass-card-premium overflow-hidden">
            <div className="p-6">
              <h2 className="text-xl font-bold text-white mb-4 flex items-center gap-2">
                <Clock className="text-blue-400" />
                Pending Manager Approval ({pendingSecondApproval.length})
              </h2>
              <div className="space-y-4">
                {pendingSecondApproval.map((leave: any) => (
                  <div key={leave.id || leave._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                    <div className="flex items-start justify-between">
                      <div className="flex-1">
                        <div className="flex items-center gap-3 mb-2">
                          <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                            <Calendar size={24} className="text-[#3B82F6]" />
                          </div>
                          <div>
                            <h3 className="font-bold text-lg text-white">{getTrainerName(leave.trainer_id)}</h3>
                            <p className="text-sm text-white/70 font-semibold">
                              {format(new Date(leave.start_date), 'MMM dd')} - {format(new Date(leave.end_date), 'MMM dd, yyyy')} • {leave.days} days
                            </p>
                            <p className="text-xs text-green-400 font-semibold mt-1">
                              ✓ Approved by Floor Supervisor
                            </p>
                          </div>
                        </div>
                        <p className="mt-3 text-sm text-white/90 font-semibold">{leave.reason}</p>
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          </div>
        )}

        {/* Approved */}
        {approved.length > 0 && (
          <div className="glass-card-premium overflow-hidden">
            <div className="p-6">
              <h2 className="text-xl font-bold text-white mb-4 flex items-center gap-2">
                <CheckCircle className="text-green-400" />
                Approved ({approved.length})
              </h2>
              <div className="space-y-4">
                {approved.map((leave: any) => (
                  <div key={leave.id || leave._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                    <div className="flex items-center gap-3">
                      <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                        <CheckCircle size={24} className="text-[#10B981]" />
                      </div>
                      <div className="flex-1">
                        <h3 className="font-bold text-white">{getTrainerName(leave.trainer_id)}</h3>
                        <p className="text-sm text-white/70 font-semibold">
                          {format(new Date(leave.start_date), 'MMM dd')} - {format(new Date(leave.end_date), 'MMM dd, yyyy')}
                        </p>
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          </div>
        )}

        {/* Rejected */}
        {rejected.length > 0 && (
          <div className="glass-card-premium overflow-hidden">
            <div className="p-6">
              <h2 className="text-xl font-bold text-white mb-4 flex items-center gap-2">
                <XCircle className="text-red-400" />
                Rejected ({rejected.length})
              </h2>
              <div className="space-y-4">
                {rejected.map((leave: any) => (
                  <div key={leave.id || leave._id} className="glass-card-premium p-4 hover:bg-white/30 transition-all">
                    <div className="flex items-center gap-3">
                      <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #EF444430 0%, #EF444420 100%)', border: '1px solid #EF444430' }}>
                        <XCircle size={24} className="text-[#EF4444]" />
                      </div>
                      <div className="flex-1">
                        <h3 className="font-bold text-white">{getTrainerName(leave.trainer_id)}</h3>
                        <p className="text-sm text-white/70 font-semibold">
                          {format(new Date(leave.start_date), 'MMM dd')} - {format(new Date(leave.end_date), 'MMM dd, yyyy')}
                        </p>
                        {leave.first_approval_reason && (
                          <p className="text-xs text-red-400 font-semibold mt-1">
                            Reason: {leave.first_approval_reason}
                          </p>
                        )}
                      </div>
                    </div>
                  </div>
                ))}
            </div>
          </div>
        </div>
      )}
      </div>
    </div>
  )
}
