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
    if (status === "unauthenticated" || session?.user?.role !== "front_desk") {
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
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-6">
      <div className="max-w-7xl mx-auto">
        {/* Header */}
        <div className="flex justify-between items-center mb-8">
          <h1 className="text-2xl font-bold">Counsellor Profile</h1>
          <div className="flex gap-4">
            <button className="flex items-center gap-2 px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700">
              <Settings size={18} />
              Settings
            </button>
          </div>
        </div>

        {/* Profile Overview */}
        <div className="grid grid-cols-1 lg:grid-cols-4 gap-6 mb-8">
          <div className="lg:col-span-1">
            <div className="bg-white dark:bg-gray-800 rounded-xl p-6 shadow-sm">
              <div className="flex flex-col items-center">
                <div className="w-32 h-32 rounded-full bg-blue-100 dark:bg-blue-900 flex items-center justify-center mb-4">
                  <User size={48} className="text-blue-600 dark:text-blue-400" />
                </div>
                <h2 className="text-xl font-semibold">{profile.name}</h2>
                <p className="text-gray-500 dark:text-gray-400 mb-4">Senior Counsellor</p>
                
                <div className="w-full space-y-3 mt-4">
                  <div className="flex items-center gap-2 text-sm">
                    <Mail size={16} className="text-gray-400" />
                    <span>{profile.email}</span>
                  </div>
                  <div className="flex items-center gap-2 text-sm">
                    <Phone size={16} className="text-gray-400" />
                    <span>{profile.phone}</span>
                  </div>
                  <div className="flex items-center gap-2 text-sm">
                    <Calendar size={16} className="text-gray-400" />
                    <span>Joined on {new Date(profile.joinDate).toLocaleDateString()}</span>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <div className="lg:col-span-3 space-y-6">
            {/* Stats */}
            <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
              <StatCard 
                icon={<Users size={24} />} 
                title="Total Enquiries" 
                value={profile.totalEnquiries} 
                color="bg-blue-100 text-blue-600 dark:bg-blue-900/50 dark:text-blue-400"
              />
              <StatCard 
                icon={<TrendingUp size={24} />} 
                title="Conversions" 
                value={`${profile.conversionRate}%`} 
                description={`${profile.successfulConversions} successful`}
                color="bg-green-100 text-green-600 dark:bg-green-900/50 dark:text-green-400"
              />
              <StatCard 
                icon={<Clock size={24} />} 
                title="Avg. Response Time" 
                value="12 min" 
                description="Last 30 days"
                color="bg-purple-100 text-purple-600 dark:bg-purple-900/50 dark:text-purple-400"
              />
            </div>

            {/* Recent Activities */}
            <div className="bg-white dark:bg-gray-800 rounded-xl p-6 shadow-sm">
              <h3 className="text-lg font-semibold mb-4 flex items-center gap-2">
                <MessageSquare size={20} />
                Recent Activities
              </h3>
              <div className="space-y-4">
                {profile.recentActivities.map((activity) => (
                  <div key={activity.id} className="flex items-start gap-3 p-3 hover:bg-gray-50 dark:hover:bg-gray-700/50 rounded-lg transition-colors">
                    <div className={`p-2 rounded-full ${getActivityIcon(activity.type).bg} ${getActivityIcon(activity.type).text}`}>
                      {getActivityIcon(activity.type).icon}
                    </div>
                    <div className="flex-1">
                      <div className="flex justify-between">
                        <p className="font-medium">{activity.member}</p>
                        <span className="text-xs px-2 py-1 rounded-full bg-gray-100 dark:bg-gray-700">
                          {activity.time}
                        </span>
                      </div>
                      <p className="text-sm text-gray-500 dark:text-gray-400">
                        {activity.type.charAt(0).toUpperCase() + activity.type.slice(1)} {activity.status}
                      </p>
                    </div>
                  </div>
                ))}
              </div>
            </div>

            {/* Upcoming Tasks */}
            <div className="bg-white dark:bg-gray-800 rounded-xl p-6 shadow-sm">
              <h3 className="text-lg font-semibold mb-4 flex items-center gap-2">
                <FileText size={20} />
                Upcoming Tasks
              </h3>
              <div className="space-y-3">
                {profile.upcomingTasks.map((task) => (
                  <div key={task.id} className="flex items-center justify-between p-3 hover:bg-gray-50 dark:hover:bg-gray-700/50 rounded-lg transition-colors">
                    <div className="flex items-center gap-3">
                      <div className={`w-2 h-2 rounded-full ${
                        task.priority === 'high' ? 'bg-red-500' : 
                        task.priority === 'medium' ? 'bg-yellow-500' : 'bg-green-500'
                      }`}></div>
                      <span>{task.task}</span>
                    </div>
                    <span className="text-sm text-gray-500 dark:text-gray-400">{task.due}</span>
                  </div>
                ))}
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

const StatCard = ({ icon, title, value, description, color }: { 
  icon: React.ReactNode; 
  title: string; 
  value: string | number;
  description?: string;
  color: string;
}) => (
  <div className="bg-white dark:bg-gray-800 rounded-xl p-4 shadow-sm">
    <div className="flex items-center justify-between">
      <div>
        <p className="text-sm text-gray-500 dark:text-gray-400">{title}</p>
        <h3 className="text-2xl font-bold">{value}</h3>
        {description && <p className="text-xs text-gray-400">{description}</p>}
      </div>
      <div className={`p-3 rounded-full ${color}`}>
        {icon}
      </div>
    </div>
  </div>
);

const getActivityIcon = (type: string) => {
  switch (type) {
    case 'call':
      return { 
        icon: <Phone size={16} />, 
        bg: 'bg-blue-100 dark:bg-blue-900/30', 
        text: 'text-blue-600 dark:text-blue-400' 
      };
    case 'whatsapp':
      return { 
        icon: <MessageSquare size={16} />, 
        bg: 'bg-green-100 dark:bg-green-900/30', 
        text: 'text-green-600 dark:text-green-400' 
      };
    case 'meeting':
      return { 
        icon: <Users size={16} />, 
        bg: 'bg-purple-100 dark:bg-purple-900/30', 
        text: 'text-purple-600 dark:text-purple-400' 
      };
    default:
      return { 
        icon: <FileText size={16} />, 
        bg: 'bg-gray-100 dark:bg-gray-700', 
        text: 'text-gray-600 dark:text-gray-300' 
      };
  }
};
