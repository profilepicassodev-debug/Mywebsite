'use client';

import { useEffect, useState } from 'react';
import { useRouter } from 'next/navigation';
import { useSession } from 'next-auth/react';
import { toast } from "sonner"
import { frontDeskApi } from '@/lib/services/api.service';
import { User, Mail, Phone, Calendar, Clock, TrendingUp, Users, MessageSquare, FileText, Settings } from 'lucide-react';

export default function CounsellorProfilePage() {
  const router = useRouter();
  const { data: session, status } = useSession();
  const [profile, setProfile] = useState({
    name: 'Alex Johnson',
    email: 'alex.johnson@thexlgym.com',
    phone: '+91 9876543210',
    joinDate: '2023-01-15',
    totalEnquiries: 124,
    successfulConversions: 89,
    conversionRate: 72,
    averageRating: 4.8,
    recentActivities: [
      { id: 1, type: 'call', member: 'Rahul Sharma', time: '2 hours ago', status: 'completed' },
      { id: 2, type: 'whatsapp', member: 'Priya Patel', time: '4 hours ago', status: 'pending' },
      { id: 3, type: 'meeting', member: 'Amit Kumar', time: '1 day ago', status: 'scheduled' },
    ],
    upcomingTasks: [
      { id: 1, task: 'Follow up with Priya', due: 'Today, 5:00 PM', priority: 'high' },
      { id: 2, task: 'Send membership details to Rahul', due: 'Tomorrow, 11:00 AM', priority: 'medium' },
    ]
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
      const response = await frontDeskApi.getCounsellorProfile(session?.user?.id)
      const profileData = response?.data || response
      if (profileData) {
        setProfile({
          ...profile,
          name: profileData.name || profile.name,
          email: profileData.email || profile.email,
          phone: profileData.phone || profile.phone,
          joinDate: profileData.joinDate || profileData.join_date || profile.joinDate,
          totalEnquiries: profileData.totalEnquiries || profileData.total_enquiries || profile.totalEnquiries,
          successfulConversions: profileData.successfulConversions || profileData.successful_conversions || profile.successfulConversions,
          conversionRate: profileData.conversionRate || profileData.conversion_rate || profile.conversionRate,
          averageRating: profileData.averageRating || profileData.average_rating || profile.averageRating,
        })
      }
    } catch (error: any) {
      console.error('Error fetching counsellor profile:', error);
      toast.error(error?.response?.data?.message || 'Failed to fetch counsellor profile');
    }
  };

  return (
    <div className="glass-container-premium p-8">
      {/* Header */}
      <div className="flex justify-between items-center mb-8">
        <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Counsellor Profile</h1>
        <div className="flex gap-4">
          <button className="btn-glass-primary font-bold flex items-center">
            <Settings size={18} className="mr-2" />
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
