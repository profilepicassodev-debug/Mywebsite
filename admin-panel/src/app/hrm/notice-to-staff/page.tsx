"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { hrmApi, staffApi } from "@/lib/services/api.service"
import { Bell, Plus, FileText, Users, Download } from "lucide-react"
import { format } from "date-fns"

export default function NoticeToStaffPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [notices, setNotices] = useState<any[]>([])
  const [staff, setStaff] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const hasCheckedRef = useRef(false)
  const hasFetchedRef = useRef(false)
  const [formData, setFormData] = useState({
    title: "",
    notice_type: "general", // general, announcement, policy, warning
    target_audience: "all", // all, department, individual
    target_department: "",
    target_staff_id: "",
    content: "",
    effective_date: format(new Date(), 'yyyy-MM-dd'),
    expiry_date: "",
    priority: "normal", // normal, high, urgent
    location_id: ""
  })

  const fetchData = async () => {
    try {
      setLoading(true)
      const [noticesResponse, staffResponse] = await Promise.all([
        hrmApi.getNotices().catch(() => ({ data: [] })),
        staffApi.getAll().catch(() => ({ data: [] }))
      ])
      const noticesData = Array.isArray(noticesResponse?.data) ? noticesResponse.data : (Array.isArray(noticesResponse) ? noticesResponse : [])
      const staffData = Array.isArray(staffResponse?.data) ? staffResponse.data : (Array.isArray(staffResponse) ? staffResponse : [])
      setNotices(noticesData)
      setStaff(staffData)
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status !== 401) {
        toast.error(error?.response?.data?.message || "Failed to fetch data")
      }
      setNotices([])
      setStaff([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") {
      hasCheckedRef.current = false
      return
    }
    
    if (hasCheckedRef.current && status === "authenticated") {
      return
    }
    
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'hrm']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      if (!hasCheckedRef.current) {
        hasCheckedRef.current = true
        router.push("/login")
      }
      return
    }
    
    if (status === "authenticated" && !hasFetchedRef.current) {
      hasCheckedRef.current = true
      hasFetchedRef.current = true
      setTimeout(() => {
        fetchData()
      }, 100)
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status]) // Only depend on status

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Add location_id to payload
      const userLocationId = session?.user?.location_id
      const payload: any = { ...formData }
      if (userLocationId) {
        payload.location_id = userLocationId
      }
      
      await hrmApi.createNotice(payload)
      toast.success("Notice created successfully")
      setShowForm(false)
      setFormData({
        title: "",
        notice_type: "general",
        target_audience: "all",
        target_department: "",
        target_staff_id: "",
        content: "",
        effective_date: format(new Date(), 'yyyy-MM-dd'),
        expiry_date: "",
        priority: "normal",
        location_id: ""
      })
      fetchData()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to create notice")
    }
  }

  const handleDownload = async (noticeId: string) => {
    try {
      const response = await hrmApi.downloadNotice(noticeId)
      const blob = new Blob([response.data], { type: 'application/pdf' })
      const url = window.URL.createObjectURL(blob)
      const a = document.createElement('a')
      a.href = url
      a.download = `notice-${noticeId}.pdf`
      a.click()
      window.URL.revokeObjectURL(url)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to download notice")
    }
  }

  const getTargetLabel = (notice: any) => {
    if (notice.target_audience === 'all') return 'All Staff'
    if (notice.target_audience === 'department') return notice.target_department || 'Department'
    if (notice.target_audience === 'individual') {
      const staffMember = staff.find(s => (s.id || s._id) === notice.target_staff_id)
      return staffMember ? `${staffMember.name || staffMember.first_name} ${staffMember.last_name || ''}` : 'Individual'
    }
    return 'Unknown'
  }

  const activeNotices = notices.filter((n: any) => {
    if (!n.expiry_date) return true
    return new Date(n.expiry_date) >= new Date()
  })

  return (
    <div className="glass-container-premium p-8">
      <div className="flex justify-between items-center mb-8">
        <div>
          <h1 className="text-3xl font-bold text-white">Notice to Staff</h1>
          <p className="text-base text-white/70 mt-2">
            Create and manage notices, announcements, and policy updates for staff
          </p>
        </div>
        <button
          onClick={() => setShowForm(!showForm)}
          className="btn-glass-primary font-bold flex items-center"
        >
          <Plus size={18} className="mr-2" />
          Create Notice
        </button>
      </div>

      {/* Create Notice Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-bold text-white mb-4">Create Notice</h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div>
                <label className="block text-sm font-bold text-white mb-2">Title *</label>
                <input
                  type="text"
                  required
                  value={formData.title}
                  onChange={(e) => setFormData({...formData, title: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Notice title"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Notice Type *</label>
                <select
                  required
                  value={formData.notice_type}
                  onChange={(e) => setFormData({...formData, notice_type: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="general">General Notice</option>
                  <option value="announcement">Announcement</option>
                  <option value="policy">Policy Update</option>
                  <option value="warning">Warning</option>
                </select>
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Target Audience *</label>
                <select
                  required
                  value={formData.target_audience}
                  onChange={(e) => setFormData({...formData, target_audience: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="all">All Staff</option>
                  <option value="department">Department</option>
                  <option value="individual">Individual</option>
                </select>
              </div>
              {formData.target_audience === 'department' && (
                <div>
                  <label className="block text-sm font-bold text-white mb-2">Department *</label>
                  <input
                    type="text"
                    required
                    value={formData.target_department}
                    onChange={(e) => setFormData({...formData, target_department: e.target.value})}
                    className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                    placeholder="Enter department"
                  />
                </div>
              )}
              {formData.target_audience === 'individual' && (
                <div>
                  <label className="block text-sm font-bold text-white mb-2">Staff Member *</label>
                  <select
                    required
                    value={formData.target_staff_id}
                    onChange={(e) => setFormData({...formData, target_staff_id: e.target.value})}
                    className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                  >
                    <option value="">Select staff</option>
                    {staff.map((s: any) => (
                      <option key={s.id || s._id} value={s.id || s._id}>
                        {s.name || `${s.first_name} ${s.last_name}`}
                      </option>
                    ))}
                  </select>
                </div>
              )}
              <div>
                <label className="block text-sm font-bold text-white mb-2">Effective Date *</label>
                <input
                  type="date"
                  required
                  value={formData.effective_date}
                  onChange={(e) => setFormData({...formData, effective_date: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Expiry Date</label>
                <input
                  type="date"
                  value={formData.expiry_date}
                  onChange={(e) => setFormData({...formData, expiry_date: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Priority</label>
                <select
                  value={formData.priority}
                  onChange={(e) => setFormData({...formData, priority: e.target.value})}
                  className="glass-select w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="normal">Normal</option>
                  <option value="high">High</option>
                  <option value="urgent">Urgent</option>
                </select>
              </div>
            </div>
            <div>
              <label className="block text-sm font-bold text-white mb-2">Content *</label>
              <textarea
                required
                value={formData.content}
                onChange={(e) => setFormData({...formData, content: e.target.value})}
                rows={6}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Notice content..."
              />
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Create Notice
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

      {/* Notices List */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : notices.length === 0 ? (
            <div className="text-center py-12">
              <Bell className="mx-auto h-12 w-12 text-white/40" />
              <h3 className="mt-2 text-sm font-bold text-white">No notices</h3>
              <p className="mt-1 text-sm font-semibold text-white/70">
                No notices created yet
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {notices.map((notice: any) => {
                const isExpired = notice.expiry_date && new Date(notice.expiry_date) < new Date()
                return (
                  <div key={notice.id || notice._id} className={`glass-card-premium p-4 hover:bg-white/30 transition-all ${
                    isExpired ? 'opacity-60' : ''
                  }`}>
                    <div className="flex items-start justify-between">
                      <div className="flex-1">
                        <div className="flex items-center gap-3 mb-2">
                          <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                            <Bell size={24} className="text-[#F59E0B]" />
                          </div>
                          <div>
                            <h3 className="font-bold text-lg text-white">{notice.title}</h3>
                            <p className="text-sm text-white/70 font-semibold">
                              {getTargetLabel(notice)} • {format(new Date(notice.effective_date || notice.created_at), 'MMM dd, yyyy')}
                            </p>
                          </div>
                        </div>
                        <div className="mt-3 flex items-center gap-4 text-sm flex-wrap">
                          <span className={`glass-badge ${
                            notice.notice_type === 'warning' ? 'bg-red-500/20 text-red-400 border-red-500/30' :
                            notice.notice_type === 'announcement' ? 'bg-blue-500/20 text-blue-400 border-blue-500/30' :
                            notice.notice_type === 'policy' ? 'bg-purple-500/20 text-purple-400 border-purple-500/30' :
                            'bg-gray-500/20 text-gray-400 border-gray-500/30'
                          }`}>
                            {notice.notice_type}
                          </span>
                          <span className={`glass-badge ${
                            notice.priority === 'urgent' ? 'bg-red-500/20 text-red-400 border-red-500/30' :
                            notice.priority === 'high' ? 'bg-yellow-500/20 text-yellow-400 border-yellow-500/30' :
                            'bg-gray-500/20 text-gray-400 border-gray-500/30'
                          }`}>
                            {notice.priority}
                          </span>
                          {isExpired && (
                            <span className="glass-badge bg-gray-500/20 text-gray-400 border-gray-500/30">
                              Expired
                            </span>
                          )}
                        </div>
                        <div className="mt-3 p-3 glass-list-item rounded-xl">
                          <p className="text-sm text-white/90 font-semibold whitespace-pre-wrap">{notice.content}</p>
                        </div>
                      </div>
                      <div className="ml-4 flex-shrink-0">
                        <button
                          onClick={() => handleDownload(notice.id || notice._id)}
                          className="btn-glass-secondary text-xs font-bold px-4 py-2"
                        >
                          <Download size={14} className="mr-1" />
                          Download
                        </button>
                      </div>
                    </div>
                  </div>
                )
              })}
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

