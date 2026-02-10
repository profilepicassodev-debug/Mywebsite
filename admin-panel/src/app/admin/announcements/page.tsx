"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { announcementsApi } from "@/lib/services/api.service"
import { Bell, Plus, Edit, Trash2, Send, Calendar, X, Search, Filter } from "lucide-react"
import { format } from "date-fns"

export default function AnnouncementsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [announcements, setAnnouncements] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [editingId, setEditingId] = useState<string | null>(null)
  const [filterStatus, setFilterStatus] = useState<'all' | 'draft' | 'scheduled' | 'sent'>('all')
  const [searchTerm, setSearchTerm] = useState("")
  const [formData, setFormData] = useState({
    title: "",
    message: "",
    type: "info",
    target_audience: "all",
    location_specific: false,
    scheduled_at: "",
    status: "draft"
  })

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchAnnouncements()
  }, [session, status, router])

  const fetchAnnouncements = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id
      const params: any = {}
      if (filterStatus !== 'all') {
        params.status = filterStatus
      }
      if (userLocationId) {
        params.location_id = userLocationId
      }
      
      const response = await announcementsApi.getAll(params)
      const data = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setAnnouncements(data)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || error?.message || "Failed to fetch announcements")
      setAnnouncements([])
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      const userLocationId = session?.user?.location_id
      const payload: any = {
        ...formData,
        location_id: formData.location_specific ? userLocationId : null
      }
      
      if (editingId) {
        await announcementsApi.update(editingId, payload)
        toast.success("Announcement updated successfully")
      } else {
        await announcementsApi.create(payload)
        toast.success("Announcement created successfully")
      }
      
      setShowForm(false)
      setEditingId(null)
      setFormData({
        title: "",
        message: "",
        type: "info",
        target_audience: "all",
        location_specific: false,
        scheduled_at: "",
        status: "draft"
      })
      await fetchAnnouncements()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.message || "Failed to save announcement")
    }
  }

  const handleDelete = async (id: string) => {
    if (!confirm("Are you sure you want to delete this announcement?")) return
    
    try {
      await announcementsApi.delete(id)
      toast.success("Announcement deleted successfully")
      await fetchAnnouncements()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || error?.message || "Failed to delete announcement")
    }
  }

  const handleSend = async (id: string) => {
    if (!confirm("Send this announcement as in-app notification to all target users?")) return
    
    try {
      const result: any = await announcementsApi.send(id)
      // Handle both AxiosResponse and direct response formats
      const responseData = (result?.data !== undefined) ? result.data : result
      toast.success(responseData?.message || `Announcement sent to ${responseData?.notification_count || 0} users`)
      await fetchAnnouncements()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || error?.message || "Failed to send announcement")
    }
  }

  const handleEdit = (announcement: any) => {
    setEditingId(announcement.id)
    setFormData({
      title: announcement.title || "",
      message: announcement.message || "",
      type: announcement.type || "info",
      target_audience: announcement.target_audience || "all",
      location_specific: !!announcement.location_id,
      scheduled_at: announcement.scheduled_at ? format(new Date(announcement.scheduled_at), "yyyy-MM-dd'T'HH:mm") : "",
      status: announcement.status || "draft"
    })
    setShowForm(true)
  }

  const filteredAnnouncements = announcements.filter((announcement) => {
    const matchesStatus = filterStatus === 'all' || announcement.status === filterStatus
    const matchesSearch = !searchTerm || 
      (announcement.title || '').toLowerCase().includes(searchTerm.toLowerCase()) ||
      (announcement.message || '').toLowerCase().includes(searchTerm.toLowerCase())
    return matchesStatus && matchesSearch
  })

  const getTypeColor = (type: string) => {
    switch (type) {
      case 'success': return 'bg-green-100 text-green-800'
      case 'warning': return 'bg-yellow-100 text-yellow-800'
      case 'error': return 'bg-red-100 text-red-800'
      case 'promotion': return 'bg-purple-100 text-purple-800'
      default: return 'bg-blue-100 text-blue-800'
    }
  }

  const getStatusColor = (status: string) => {
    switch (status) {
      case 'sent': return 'bg-green-100 text-green-800'
      case 'scheduled': return 'bg-yellow-100 text-yellow-800'
      case 'cancelled': return 'bg-red-100 text-red-800'
      default: return 'bg-gray-100 text-gray-800'
    }
  }

  return (
    <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mb-2">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 flex-1 min-w-0">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Announcements</h1>
            {(session?.user as any)?.location_name && (
              <span className="glass-badge flex items-center gap-1.5 px-2 sm:px-3 py-1 rounded-lg sm:rounded-full text-xs sm:text-sm font-bold w-fit">
                <span className="text-gray-900 truncate">{(session?.user as any)?.location_name}</span>
              </span>
            )}
          </div>
          <button
            onClick={() => {
              setShowForm(true)
              setEditingId(null)
              setFormData({
                title: "",
                message: "",
                type: "info",
                target_audience: "all",
                location_specific: false,
                scheduled_at: "",
                status: "draft"
              })
            }}
            className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto"
          >
            <Plus size={16} className="sm:w-5 sm:h-5 mr-2" />
            New Announcement
          </button>
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
          Create and send in-app notifications to members and staff (for Android/iOS apps)
        </p>
      </div>

      {/* Filters */}
      <div className="flex items-center gap-4">
        <div className="relative flex-1 max-w-md">
          <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
          <input
            type="text"
            placeholder="Search announcements..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="glass-input w-full pl-10 pr-4 py-2.5 rounded-xl font-medium"
          />
        </div>
        
        <div className="flex gap-2">
          {(['all', 'draft', 'scheduled', 'sent'] as const).map((status) => (
            <button
              key={status}
              onClick={() => setFilterStatus(status)}
              className={`px-4 py-2 rounded-xl font-bold text-sm transition-all capitalize ${
                filterStatus === status
                  ? 'glass-card-strong text-white'
                  : 'glass-card text-gray-700 hover:text-gray-900'
              }`}
            >
              {status}
            </button>
          ))}
        </div>
      </div>

      {/* Announcement Form */}
      {showForm && (
        <div className="glass-card-premium p-4 sm:p-6">
          <div className="flex items-center justify-between mb-4 sm:mb-6">
            <h2 className="text-lg sm:text-2xl font-black text-gray-900">
              {editingId ? 'Edit Announcement' : 'Create New Announcement'}
            </h2>
            <button
              onClick={() => {
                setShowForm(false)
                setEditingId(null)
              }}
              className="p-2 hover:bg-gray-100 rounded-full transition-colors"
            >
              <X size={20} className="text-gray-600" />
            </button>
          </div>

          <form onSubmit={handleSubmit} className="space-y-3 sm:space-y-4">
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Title *</label>
              <input
                type="text"
                required
                value={formData.title}
                onChange={(e) => setFormData({...formData, title: e.target.value})}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Announcement title..."
              />
            </div>

            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Message *</label>
              <textarea
                required
                value={formData.message}
                onChange={(e) => setFormData({...formData, message: e.target.value})}
                rows={5}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Announcement message..."
              />
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Type *</label>
                <select
                  required
                  value={formData.type}
                  onChange={(e) => setFormData({...formData, type: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="info">Info</option>
                  <option value="success">Success</option>
                  <option value="warning">Warning</option>
                  <option value="error">Error</option>
                  <option value="promotion">Promotion</option>
                </select>
              </div>

              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Target Audience *</label>
                <select
                  required
                  value={formData.target_audience}
                  onChange={(e) => setFormData({...formData, target_audience: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                >
                  <option value="all">All (Members + Staff)</option>
                  <option value="members">Members Only</option>
                  <option value="staff">Staff Only</option>
                </select>
              </div>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Schedule (Optional)</label>
                <input
                  type="datetime-local"
                  value={formData.scheduled_at}
                  onChange={(e) => setFormData({...formData, scheduled_at: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>

              <div className="flex items-center gap-3 pt-8">
                <input
                  type="checkbox"
                  checked={formData.location_specific}
                  onChange={(e) => setFormData({...formData, location_specific: e.target.checked})}
                  className="w-4 h-4 rounded border-gray-300 text-[#87CEEB] focus:ring-[#87CEEB]"
                />
                <label className="text-sm font-bold text-gray-900">
                  Location-specific (only for this location)
                </label>
              </div>
            </div>

            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary flex-1 font-bold">
                {editingId ? 'Update' : 'Create'} Announcement
              </button>
              <button
                type="button"
                onClick={() => {
                  setShowForm(false)
                  setEditingId(null)
                }}
                className="btn-glass-premium text-gray-700 font-bold px-6"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Announcements List */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : filteredAnnouncements.length === 0 ? (
        <div className="text-center py-12 glass-card-premium">
          <Bell className="h-12 w-12 text-gray-400 mx-auto mb-4" />
          <p className="text-gray-600 font-semibold">No announcements found</p>
        </div>
      ) : (
        <div className="space-y-4">
          {filteredAnnouncements.map((announcement) => (
            <div key={announcement.id} className="glass-card-premium p-6 rounded-xl border-2 border-white/60 hover:border-[#87CEEB]/50 transition-all">
              <div className="flex items-start justify-between">
                <div className="flex-1">
                  <div className="flex items-center gap-3 mb-3">
                    <div className={`stat-icon ${getTypeColor(announcement.type)}`}>
                      <Bell size={20} />
                    </div>
                    <div className="flex-1">
                      <h3 className="font-black text-lg text-gray-900">{announcement.title}</h3>
                      <div className="flex items-center gap-2 mt-1">
                        <span className={`px-2 py-1 rounded text-xs font-bold ${getTypeColor(announcement.type)}`}>
                          {announcement.type}
                        </span>
                        <span className={`px-2 py-1 rounded text-xs font-bold ${getStatusColor(announcement.status)}`}>
                          {announcement.status}
                        </span>
                        <span className="text-xs text-gray-600 font-semibold">
                          {announcement.target_audience}
                        </span>
                      </div>
                    </div>
                  </div>
                  
                  <p className="text-sm text-gray-900 font-semibold mb-3">{announcement.message}</p>
                  
                  <div className="flex items-center gap-4 text-xs text-gray-600 font-semibold">
                    {announcement.scheduled_at && (
                      <div className="flex items-center gap-1">
                        <Calendar size={12} />
                        <span>Scheduled: {format(new Date(announcement.scheduled_at), 'MMM dd, yyyy HH:mm')}</span>
                      </div>
                    )}
                    {announcement.sent_at && (
                      <div className="flex items-center gap-1">
                        <Send size={12} />
                        <span>Sent: {format(new Date(announcement.sent_at), 'MMM dd, yyyy HH:mm')}</span>
                      </div>
                    )}
                    <span>Created: {format(new Date(announcement.created_at), 'MMM dd, yyyy')}</span>
                  </div>
                </div>
                
                <div className="flex items-center gap-2 ml-4">
                  {announcement.status !== 'sent' && (
                    <button
                      onClick={() => handleSend(announcement.id)}
                      className="px-3 py-1.5 bg-green-100 text-green-700 rounded-lg font-bold hover:bg-green-200 transition-colors text-xs flex items-center gap-1"
                    >
                      <Send size={14} />
                      Send
                    </button>
                  )}
                  {announcement.status === 'draft' && (
                    <button
                      onClick={() => handleEdit(announcement)}
                      className="px-3 py-1.5 bg-blue-100 text-blue-700 rounded-lg font-bold hover:bg-blue-200 transition-colors text-xs flex items-center gap-1"
                    >
                      <Edit size={14} />
                      Edit
                    </button>
                  )}
                  <button
                    onClick={() => handleDelete(announcement.id)}
                    className="px-3 py-1.5 bg-red-100 text-red-700 rounded-lg font-bold hover:bg-red-200 transition-colors text-xs flex items-center gap-1"
                  >
                    <Trash2 size={14} />
                    Delete
                  </button>
                </div>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  )
}

