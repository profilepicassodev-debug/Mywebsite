'use client';

import { useEffect, useState } from 'react';
import { useRouter } from 'next/navigation';
import { useSession } from 'next-auth/react';
import { toast } from "sonner"
import { frontDeskApi } from '@/lib/services/api.service';
import { useLocation } from '@/contexts/LocationContext';
import { User, Mail, Phone, Calendar, Clock, TrendingUp, Users, MessageSquare, FileText, Settings, MapPin } from 'lucide-react';

export default function CounsellorProfilePage() {
  const router = useRouter();
  const { data: session, status } = useSession();
  const { userLocationName } = useLocation();
  const [profile, setProfile] = useState({
    name: session?.user?.name || '',
    email: session?.user?.email || '',
    phone: '',
    joinDate: '',
    totalEnquiries: 0,
    successfulConversions: 0,
    conversionRate: 0,
    averageRating: 0,
    recentActivities: [] as any[],
    upcomingTasks: [] as any[]
  });

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['front_desk', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push('/login');
      return;
    }
    fetchCounsellorProfile();
  }, [session, status, router]);

  const fetchCounsellorProfile = async () => {
    try {
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await frontDeskApi.getCounsellorProfile(session?.user?.id || session?.user?.email)
      const profileData = response?.data || response || {}
      
      // Fetch recent activities and tasks dynamically
      const [enquiriesResponse, followupsResponse] = await Promise.all([
        frontDeskApi.getEnquiries(locationParams).catch(() => ({ data: [] })),
        frontDeskApi.getFollowUps(locationParams).catch(() => ({ data: [] }))
      ])
      
      let enquiries = Array.isArray(enquiriesResponse?.data) ? enquiriesResponse.data : (Array.isArray(enquiriesResponse) ? enquiriesResponse : [])
      let followups = Array.isArray(followupsResponse?.data) ? followupsResponse.data : (Array.isArray(followupsResponse) ? followupsResponse : [])
      
      // Filter by location and assigned counsellor
      if (userLocationId) {
        enquiries = enquiries.filter((e: any) => e.location_id === userLocationId && (e.assigned_counsellor === session?.user?.email || e.assigned_to === session?.user?.id))
        followups = followups.filter((f: any) => f.location_id === userLocationId && (f.assigned_to === session?.user?.email || f.assigned_to === session?.user?.id))
      }
      
      // Build recent activities from enquiries
      const recentActivities = enquiries
        .slice(0, 5)
        .map((e: any, idx: number) => ({
          id: idx + 1,
          type: e.enquiry_type || 'call',
          member: e.name || 'Unknown',
          time: e.created_at ? new Date(e.created_at).toLocaleString() : 'N/A',
          status: e.status || 'pending'
        }))
      
      // Build upcoming tasks from followups
      const upcomingTasks = followups
        .filter((f: any) => f.status === 'pending' || f.status === 'scheduled')
        .slice(0, 5)
        .map((f: any, idx: number) => ({
          id: idx + 1,
          task: f.notes || `Follow up with ${f.member_name || 'member'}`,
          due: f.follow_up_date || f.preferred_call_time || 'N/A',
          priority: f.priority || 'medium'
        }))
      
      setProfile({
        name: profileData.name || session?.user?.name || '',
        email: profileData.email || session?.user?.email || '',
        phone: profileData.phone || '',
        joinDate: profileData.joinDate || profileData.join_date || '',
        totalEnquiries: profileData.totalEnquiries || profileData.total_enquiries || enquiries.length,
        successfulConversions: profileData.successfulConversions || profileData.successful_conversions || 0,
        conversionRate: profileData.conversionRate || profileData.conversion_rate || (enquiries.length > 0 ? Math.round((profileData.successfulConversions || 0) / enquiries.length * 100) : 0),
        averageRating: profileData.averageRating || profileData.average_rating || 0,
        recentActivities,
        upcomingTasks
      })
    } catch (error: any) {
      console.error('Error fetching counsellor profile:', error);
      toast.error(error?.response?.data?.message || 'Failed to fetch counsellor profile');
    }
  };

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      {/* Header */}
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">Counsellor Profile</h1>
            {userLocationName && (
              <span className="glass-badge flex items-center gap-1.5 px-2 sm:px-3 py-1 rounded-lg sm:rounded-full text-xs sm:text-sm font-bold w-fit">
                <MapPin size={12} className="sm:w-3.5 sm:h-3.5 text-gray-600" />
                <span className="text-gray-900 truncate">{userLocationName}</span>
              </span>
            )}
          </div>
        </div>
        <div className="flex gap-2 sm:gap-4 w-full sm:w-auto">
          <button className="btn-glass-primary font-bold flex items-center justify-center text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 w-full sm:w-auto">
            <Settings size={16} className="sm:w-4 sm:h-4 mr-2" />
            Settings
          </button>
        </div>
      </div>

      {/* Profile Overview */}
      <div className="grid grid-cols-1 lg:grid-cols-4 gap-6 mb-8">
        <div className="lg:col-span-1">
          <div className="glass-card-premium p-6">
            <div className="flex flex-col items-center">
              <div className="stat-icon mb-4" style={{ width: '128px', height: '128px', background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                <User size={48} className="text-[#3B82F6]" />
              </div>
              <h2 className="text-xl font-black text-gray-900">{profile.name}</h2>
              <p className="text-gray-600 font-semibold mb-4">Senior Counsellor</p>
              
              <div className="w-full space-y-3 mt-4">
                <div className="flex items-center gap-2 text-sm glass-list-item p-2 rounded-xl">
                  <Mail size={16} className="text-gray-400" />
                  <span className="text-gray-900 font-semibold">{profile.email}</span>
                </div>
                <div className="flex items-center gap-2 text-sm glass-list-item p-2 rounded-xl">
                  <Phone size={16} className="text-gray-400" />
                  <span className="text-gray-900 font-semibold">{profile.phone}</span>
                </div>
                <div className="flex items-center gap-2 text-sm glass-list-item p-2 rounded-xl">
                  <Calendar size={16} className="text-gray-400" />
                  <span className="text-gray-900 font-semibold">Joined on {new Date(profile.joinDate).toLocaleDateString()}</span>
                </div>
              </div>
            </div>
          </div>
        </div>

        <div className="lg:col-span-3 space-y-6">
          {/* Stats */}
          <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
            <StatCard 
              icon={Users} 
              title="Total Enquiries" 
              value={profile.totalEnquiries} 
              color="blue"
            />
            <StatCard 
              icon={TrendingUp} 
              title="Conversions" 
              value={`${profile.conversionRate}%`} 
              description={`${profile.successfulConversions} successful`}
              color="green"
            />
            <StatCard 
              icon={Clock} 
              title="Avg. Response Time" 
              value="12 min" 
              description="Last 30 days"
              color="purple"
            />
          </div>

          {/* Recent Activities */}
          <div className="glass-card-premium p-6">
            <h3 className="text-lg font-black text-gray-900 mb-4 flex items-center gap-2">
              <MessageSquare size={20} />
              Recent Activities
            </h3>
            <div className="space-y-4">
              {profile.recentActivities.map((activity) => {
                const iconStyle = getActivityIcon(activity.type)
                return (
                <div key={activity.id} className="glass-list-item p-3 rounded-xl">
                  <div className="flex items-start gap-3">
                    <div className="stat-icon" style={iconStyle.style}>
                      {iconStyle.icon}
                    </div>
                    <div className="flex-1">
                      <div className="flex justify-between">
                        <p className="font-black text-gray-900">{activity.member}</p>
                        <span className="text-xs px-2 py-1 rounded-full glass-badge">
                          {activity.time}
                        </span>
                      </div>
                      <p className="text-sm text-gray-600 font-semibold mt-1">
                        {activity.type.charAt(0).toUpperCase() + activity.type.slice(1)} {activity.status}
                      </p>
                    </div>
                  </div>
                </div>
                )
              })}
            </div>
          </div>

          {/* Upcoming Tasks */}
          <div className="glass-card-premium p-6">
            <h3 className="text-lg font-black text-gray-900 mb-4 flex items-center gap-2">
              <FileText size={20} />
              Upcoming Tasks
            </h3>
            <div className="space-y-3">
              {profile.upcomingTasks.map((task) => (
                <div key={task.id} className="glass-list-item p-3 rounded-xl flex items-center justify-between">
                  <div className="flex items-center gap-3">
                    <div className={`w-2 h-2 rounded-full ${
                      task.priority === 'high' ? 'bg-red-500' : 
                      task.priority === 'medium' ? 'bg-yellow-500' : 'bg-green-500'
                    }`}></div>
                    <span className="text-gray-900 font-semibold">{task.task}</span>
                  </div>
                  <span className="text-sm text-gray-600 font-semibold">{task.due}</span>
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

const StatCard = ({ icon: Icon, title, value, description, color }: { 
  icon: any; 
  title: string; 
  value: string | number;
  description?: string;
  color: string;
}) => {
  const colorMap: Record<string, { iconColor: string; orb: string }> = {
    blue: { iconColor: '#3B82F6', orb: 'gradient-orb-blue' },
    green: { iconColor: '#10B981', orb: 'gradient-orb-green' },
    purple: { iconColor: '#8B5CF6', orb: 'gradient-orb-purple' },
    orange: { iconColor: '#F59E0B', orb: 'gradient-orb-yellow' },
    red: { iconColor: '#EF4444', orb: 'gradient-orb-red' }
  }
  const colors = colorMap[color] || colorMap.blue

  return (
    <div className="stat-card-premium group">
      <div className={`absolute top-0 right-0 w-32 h-32 ${colors.orb} opacity-50`}></div>
      <div className="relative z-10">
        <div className="flex items-center justify-between mb-4">
          <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">{title}</p>
          <div className="stat-icon" style={{ background: `linear-gradient(135deg, ${colors.iconColor}30 0%, ${colors.iconColor}20 100%)`, border: `1px solid ${colors.iconColor}30` }}>
            <Icon className={`h-6 w-6`} style={{ color: colors.iconColor }} />
          </div>
        </div>
        <div className="stat-number mb-3">{value}</div>
        {description && <p className="text-xs text-gray-600 font-semibold">{description}</p>}
      </div>
    </div>
  )
};

const getActivityIcon = (type: string) => {
  switch (type) {
    case 'call':
      return { 
        icon: <Phone size={16} />, 
        bg: 'stat-icon', 
        text: 'text-[#3B82F6]',
        style: { background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }
      };
    case 'whatsapp':
      return { 
        icon: <MessageSquare size={16} />, 
        bg: 'stat-icon', 
        text: 'text-[#10B981]',
        style: { background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }
      };
    case 'meeting':
      return { 
        icon: <Users size={16} />, 
        bg: 'stat-icon', 
        text: 'text-[#8B5CF6]',
        style: { background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }
      };
    default:
      return { 
        icon: <FileText size={16} />, 
        bg: 'stat-icon', 
        text: 'text-gray-600',
        style: { background: 'linear-gradient(135deg, rgba(107, 114, 128, 0.3) 0%, rgba(107, 114, 128, 0.2) 100%)', border: '1px solid rgba(107, 114, 128, 0.3)' }
      };
  }
};
