'use client';

import { useState, useEffect, useRef } from 'react';
import { Bell, X, Check } from 'lucide-react';
import { useRouter } from 'next/navigation';
import { useSession } from 'next-auth/react';
import { notificationsApi } from '@/lib/services/api.service';
import { cn } from '@/lib/utils';
import { formatDistanceToNow } from 'date-fns';

interface Notification {
  id: string;
  title: string;
  body: string;
  type: 'info' | 'success' | 'warning' | 'error';
  read: boolean;
  read_at: string | null;
  action_url: string | null;
  related_entity_type: string | null;
  related_entity_id: string | null;
  created_at: string;
}

export function NotificationBell() {
  const [notifications, setNotifications] = useState<Notification[]>([]);
  const [isOpen, setIsOpen] = useState(false);
  const [isLoading, setIsLoading] = useState(true);
  const [isMarkingRead, setIsMarkingRead] = useState<string | null>(null);
  const dropdownRef = useRef<HTMLDivElement>(null);
  const { data: session } = useSession();
  const router = useRouter();

  // Fetch notifications
  const fetchNotifications = async () => {
    try {
      setIsLoading(true);
      const response = await notificationsApi.getAll({ read: false });
      const notificationsData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : []);
      setNotifications(notificationsData);
    } catch (error) {
      console.error('Error fetching notifications:', error);
      setNotifications([]);
    } finally {
      setIsLoading(false);
    }
  };

  // Initial fetch and periodic refresh
  useEffect(() => {
    if (session) {
      fetchNotifications();
      // Refresh every 30 seconds
      const interval = setInterval(fetchNotifications, 30000);
      return () => clearInterval(interval);
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session]);

  // Close dropdown when clicking outside
  useEffect(() => {
    const handleClickOutside = (event: MouseEvent) => {
      if (dropdownRef.current && !dropdownRef.current.contains(event.target as Node)) {
        setIsOpen(false);
      }
    };

    if (isOpen) {
      document.addEventListener('mousedown', handleClickOutside);
    }

    return () => {
      document.removeEventListener('mousedown', handleClickOutside);
    };
  }, [isOpen]);

  const unreadCount = notifications.filter(n => !n.read).length;

  const handleNotificationClick = async (notification: Notification) => {
    // Mark as read
    if (!notification.read) {
      try {
        setIsMarkingRead(notification.id);
        await notificationsApi.markAsRead(notification.id);
        setNotifications(prev => 
          prev.map(n => n.id === notification.id ? { ...n, read: true, read_at: new Date().toISOString() } : n)
        );
      } catch (error) {
        console.error('Error marking notification as read:', error);
      } finally {
        setIsMarkingRead(null);
      }
    }

    // Navigate if action_url exists
    if (notification.action_url) {
      setIsOpen(false);
      router.push(notification.action_url);
    }
  };

  const handleMarkAllRead = async () => {
    try {
      await notificationsApi.markAllAsRead();
      setNotifications(prev => prev.map(n => ({ ...n, read: true, read_at: new Date().toISOString() })));
    } catch (error) {
      console.error('Error marking all as read:', error);
    }
  };

  const handleClearAll = async () => {
    if (!confirm('Are you sure you want to clear all notifications? This action cannot be undone.')) {
      return;
    }
    try {
      await notificationsApi.clearAll();
      setNotifications([]);
      setIsOpen(false);
    } catch (error) {
      console.error('Error clearing all notifications:', error);
    }
  };

  const getNotificationColor = (type: string) => {
    switch (type) {
      case 'error':
        return 'bg-red-500';
      case 'warning':
        return 'bg-yellow-500';
      case 'success':
        return 'bg-green-500';
      default:
        return 'bg-blue-500';
    }
  };

  return (
    <div className="relative" ref={dropdownRef}>
      {/* Bell Icon Button */}
      <button
        onClick={() => setIsOpen(!isOpen)}
        className="relative p-2.5 rounded-xl glass-card-premium hover:scale-105 transition-all duration-300 overflow-visible"
        aria-label="Notifications"
      >
        <Bell className="h-6 w-6 text-white" />
        {unreadCount > 0 && (
          <span 
            className="notification-badge absolute -top-0.5 -right-0.5 min-w-[20px] h-5 px-1.5 bg-red-500 rounded-full flex items-center justify-center text-[10px] font-black leading-none shadow-lg border-2 border-white/20 z-10"
          >
            {unreadCount > 99 ? '99+' : unreadCount > 9 ? '9+' : unreadCount}
          </span>
        )}
      </button>

      {/* Dropdown */}
      {isOpen && (
        <div className="absolute right-0 top-full mt-2 w-96 max-w-[calc(100vw-2rem)] glass-card-premium rounded-2xl shadow-2xl z-[10000] max-h-[600px] overflow-hidden flex flex-col backdrop-blur-xl bg-white/10 border border-white/20">
          {/* Header */}
          <div className="flex items-center justify-between p-4 border-b border-white/20 bg-white/5">
            <h3 className="text-lg font-black text-white flex-shrink-0">Notifications</h3>
            <div className="flex items-center gap-1.5 flex-wrap justify-end min-w-0">
              <button
                onClick={() => {
                  setIsOpen(false);
                  router.push('/notifications');
                }}
                className="text-xs text-white/90 hover:text-white font-semibold px-2 py-1 rounded-md hover:bg-white/15 transition-colors whitespace-nowrap"
                title="View all notifications"
              >
                View all
              </button>
              {unreadCount > 0 && (
                <button
                  onClick={handleMarkAllRead}
                  className="text-xs text-white/90 hover:text-white font-semibold px-2 py-1 rounded-md hover:bg-white/15 transition-colors whitespace-nowrap"
                >
                  Mark all read
                </button>
              )}
              {notifications.length > 0 && (
                <button
                  onClick={handleClearAll}
                  className="text-xs text-red-300 hover:text-red-200 font-semibold px-2 py-1 rounded-md hover:bg-red-500/20 transition-colors whitespace-nowrap"
                  title="Clear all notifications"
                >
                  Clear all
                </button>
              )}
              <button
                onClick={() => setIsOpen(false)}
                className="p-1.5 rounded-md hover:bg-white/15 transition-colors flex-shrink-0 ml-0.5"
                aria-label="Close notifications"
              >
                <X className="h-4 w-4 text-white" />
              </button>
            </div>
          </div>

          {/* Notifications List */}
          <div className="overflow-y-auto flex-1">
            {isLoading ? (
              <div className="p-8 text-center text-white/70 font-semibold">Loading...</div>
            ) : notifications.length === 0 ? (
              <div className="p-8 text-center text-white/70 font-semibold">No notifications</div>
            ) : (
              <div className="divide-y divide-white/10">
                {notifications.map((notification) => (
                  <div
                    key={notification.id}
                    onClick={() => handleNotificationClick(notification)}
                    className={cn(
                      "w-full text-left p-4 hover:bg-white/10 transition-all duration-200 relative cursor-pointer group",
                      !notification.read && "bg-white/8",
                      isMarkingRead === notification.id && "opacity-50 pointer-events-none"
                    )}
                  >
                    <div className="flex items-start gap-3">
                      {/* Type Indicator */}
                      <div className={cn(
                        "w-2.5 h-2.5 rounded-full mt-2 flex-shrink-0 shadow-sm ring-1 ring-white/20",
                        getNotificationColor(notification.type)
                      )} />

                      {/* Content */}
                      <div className="flex-1 min-w-0 space-y-1.5">
                        <div className="flex items-start justify-between gap-2">
                          <h4 className={cn(
                            "font-bold text-sm text-white leading-tight pr-2",
                            !notification.read && "font-black"
                          )}>
                            {notification.title}
                          </h4>
                          {!notification.read && (
                            <div className="w-2 h-2 bg-blue-400 rounded-full flex-shrink-0 mt-1.5 shadow-sm ring-1 ring-white/30" />
                          )}
                        </div>
                        <p className="text-xs text-white/75 leading-relaxed line-clamp-2">
                          {notification.body}
                        </p>
                        <div className="flex items-center justify-between gap-2 pt-0.5">
                          <p className="text-[11px] text-white/55 font-medium">
                            {formatDistanceToNow(new Date(notification.created_at), { addSuffix: true })}
                          </p>
                          {!notification.read && (
                            <button
                              onClick={(e) => {
                                e.stopPropagation();
                                handleNotificationClick(notification);
                              }}
                              className="p-1 rounded-md hover:bg-white/15 transition-colors flex-shrink-0 opacity-0 group-hover:opacity-100"
                              title="Mark as read"
                              type="button"
                            >
                              <Check className="h-3.5 w-3.5 text-white/70" />
                            </button>
                          )}
                        </div>
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>
        </div>
      )}
    </div>
  );
}

