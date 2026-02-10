"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { notificationsApi } from "@/lib/services/api.service"
import { Bell, Search, Filter, CheckCircle2, Circle, Trash2 } from "lucide-react"
import { format } from "date-fns"
import { StatusBadge } from "@/components/ui/status-badge"
import Link from "next/link"

export default function AllNotificationsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [notifications, setNotifications] = useState<any[]>([])
  const [filteredNotifications, setFilteredNotifications] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [searchTerm, setSearchTerm] = useState("")
  const [filterRead, setFilterRead] = useState<'all' | 'read' | 'unread'>('all')

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['back_office', 'front_desk', 'admin', 'super_admin', 'superadmin', 'backoffice']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchNotifications()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status])

  const fetchNotifications = async () => {
    try {
      setLoading(true)
      const response = await notificationsApi.getAll({})
      const notificationsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setNotifications(notificationsData)
      setFilteredNotifications(notificationsData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch notifications")
      setNotifications([])
      setFilteredNotifications([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    let filtered = notifications

    // Filter by read status
    if (filterRead === 'read') {
      filtered = filtered.filter((n: any) => n.read === true)
    } else if (filterRead === 'unread') {
      filtered = filtered.filter((n: any) => !n.read)
    }

    // Filter by search term
    if (searchTerm) {
      const search = searchTerm.toLowerCase()
      filtered = filtered.filter((n: any) => 
        (n.title || '').toLowerCase().includes(search) ||
        (n.body || n.message || '').toLowerCase().includes(search) ||
        (n.type || n.notification_type || '').toLowerCase().includes(search)
      )
    }

    setFilteredNotifications(filtered)
  }, [notifications, searchTerm, filterRead])

  const handleMarkAsRead = async (notificationId: string) => {
    try {
      await notificationsApi.markAsRead(notificationId)
      setNotifications(prev => prev.map((n: any) => 
        (n.id || n._id) === notificationId ? { ...n, read: true } : n
      ))
      toast.success("Notification marked as read")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to mark notification as read")
    }
  }

  const handleMarkAllAsRead = async () => {
    try {
      await notificationsApi.markAllAsRead()
      setNotifications(prev => prev.map((n: any) => ({ ...n, read: true })))
      toast.success("All notifications marked as read")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to mark all notifications as read")
    }
  }

  // Note: Per-notification delete is not supported by the current API.
  // We keep this handler for UI completeness but just inform the user.
  const handleDelete = async () => {
    toast.error("Deleting individual notifications is not supported yet. Use Clear All instead.")
  }

  const unreadCount = notifications.filter((n: any) => !n.read).length

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl sm:text-3xl font-black text-gray-900">All Notifications</h1>
          <p className="text-sm sm:text-base text-gray-600 font-semibold mt-1">
            View and manage all system notifications
          </p>
        </div>
        {unreadCount > 0 && (
          <button
            onClick={handleMarkAllAsRead}
            className="btn-glass-primary flex items-center gap-2"
          >
            <CheckCircle2 className="h-4 w-4" />
            <span>Mark All Read</span>
          </button>
        )}
      </div>

      {/* Filters */}
      <div className="glass-card-premium p-4 flex flex-col sm:flex-row gap-4">
        <div className="flex-1 relative">
          <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 h-5 w-5 text-gray-400" />
          <input
            type="text"
            placeholder="Search notifications..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="glass-input w-full pl-10 pr-4 py-2.5 rounded-xl font-medium"
          />
        </div>
        <div className="flex gap-2">
          <select
            value={filterRead}
            onChange={(e) => setFilterRead(e.target.value as 'all' | 'read' | 'unread')}
            className="glass-input px-4 py-2.5 rounded-xl font-medium"
          >
            <option value="all">All Notifications</option>
            <option value="unread">Unread Only</option>
            <option value="read">Read Only</option>
          </select>
        </div>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3 sm:gap-4">
        <div className="glass-card-premium p-4">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total</p>
              <p className="text-2xl font-black text-gray-900 mt-1">{notifications.length}</p>
            </div>
            <Bell className="h-8 w-8 text-brand-light-blue opacity-50" />
          </div>
        </div>
        <div className="glass-card-premium p-4">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Unread</p>
              <p className="text-2xl font-black text-gray-900 mt-1">{unreadCount}</p>
            </div>
            <Circle className="h-8 w-8 text-yellow-500 opacity-50" />
          </div>
        </div>
        <div className="glass-card-premium p-4">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Read</p>
              <p className="text-2xl font-black text-gray-900 mt-1">{notifications.length - unreadCount}</p>
            </div>
            <CheckCircle2 className="h-8 w-8 text-green-500 opacity-50" />
          </div>
        </div>
      </div>

      {/* Notifications List */}
      {loading ? (
        <div className="text-center py-12">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-brand-light-blue mx-auto"></div>
        </div>
      ) : (
        <div className="space-y-3">
          {filteredNotifications.map((notification: any) => {
            const notificationId = notification.id || notification._id
            const isRead = notification.read
            return (
              <div
                key={notificationId}
                className={`glass-card-premium p-4 transition-all ${
                  !isRead ? 'border-l-4 border-brand-light-blue' : ''
                }`}
              >
                <div className="flex items-start justify-between gap-4">
                  <div className="flex-1">
                    <div className="flex items-center gap-3 mb-2">
                      {!isRead && <Circle className="h-3 w-3 text-brand-light-blue fill-current" />}
                      <h3 className={`text-lg font-black ${!isRead ? 'text-gray-900' : 'text-gray-700'}`}>
                        {notification.title || notification.notification_title || 'Notification'}
                      </h3>
                      <StatusBadge 
                        value={notification.type || notification.notification_type || 'info'} 
                        map={{ 
                          birthday_reminder: 'yellow',
                          anniversary: 'blue',
                          absence: 'red',
                          renewal: 'purple',
                          appointment: 'green',
                          info: 'gray'
                        }} 
                      />
                    </div>
                    <p className="text-sm text-gray-600 font-semibold mb-2">
                      {notification.body || notification.message || notification.notification_body || ''}
                    </p>
                    <div className="flex items-center gap-4 text-xs text-gray-500">
                      <span>{format(new Date(notification.created_at || notification.createdAt || new Date()), 'MMM dd, yyyy HH:mm')}</span>
                      {notification.action_url && (
                        <Link 
                          href={notification.action_url} 
                          className="text-brand-light-blue hover:underline font-semibold"
                        >
                          View Details →
                        </Link>
                      )}
                    </div>
                  </div>
                  <div className="flex gap-2">
                    {!isRead && (
                      <button
                        onClick={() => handleMarkAsRead(notificationId)}
                        className="p-2 hover:bg-white/20 rounded-lg transition-colors"
                        title="Mark as read"
                      >
                        <CheckCircle2 className="h-4 w-4 text-green-500" />
                      </button>
                    )}
                    <button
                      onClick={handleDelete}
                      className="p-2 hover:bg-white/20 rounded-lg transition-colors"
                      title="Delete"
                    >
                      <Trash2 className="h-4 w-4 text-red-500" />
                    </button>
                  </div>
                </div>
              </div>
            )
          })}
          {filteredNotifications.length === 0 && (
            <div className="text-center py-12 text-gray-500">
              {searchTerm || filterRead !== 'all' 
                ? 'No notifications match your filters'
                : 'No notifications found'
              }
            </div>
          )}
        </div>
      )}
    </div>
  )
}
