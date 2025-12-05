'use client';

import { useState, useEffect } from 'react';
import { useRouter } from 'next/navigation';
import { useSession } from 'next-auth/react';
import { toast } from "sonner"
import { analyticsApi } from '@/lib/services/api.service';
import { 
  BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, Legend, ResponsiveContainer, 
  LineChart, Line, PieChart, Pie, Cell 
} from 'recharts';
import { Calendar, Filter, Download } from 'lucide-react';

const COLORS = ['#0088FE', '#00C49F', '#FFBB28', '#FF8042', '#8884d8'];

export default function AnalyticsPage() {
  const router = useRouter();
  const { data: session, status } = useSession();
  const [dateRange, setDateRange] = useState({
    start: new Date(new Date().setMonth(new Date().getMonth() - 1)).toISOString().split('T')[0],
    end: new Date().toISOString().split('T')[0]
  });
  const [metrics, setMetrics] = useState({
    totalMembers: 0,
    activeMembers: 0,
    newMembers: 0,
    revenue: 0,
    attendanceRate: 0
  });
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push('/login');
      return;
    }
    fetchAnalytics();
  }, [session, status, router, dateRange]);

  const fetchAnalytics = async () => {
    try {
      setLoading(true);
      const response = await analyticsApi.getDashboard({
        dateFrom: dateRange.start,
        dateTo: dateRange.end,
      });
      const metricsData = response.data || response;
      setMetrics({
        totalMembers: metricsData.totalMembers || metricsData.total_members || 0,
        activeMembers: metricsData.activeMembers || metricsData.active_members || 0,
        newMembers: metricsData.newMembers || metricsData.new_members || 0,
        revenue: metricsData.revenue || 0,
        attendanceRate: metricsData.attendanceRate || metricsData.attendance_rate || 0,
      });
    } catch (error: any) {
      console.error('Error fetching analytics:', error);
      toast.error(error?.response?.data?.message || 'Failed to fetch analytics');
    } finally {
      setLoading(false);
    }
  };

  // Sample data for charts (replace with actual data from API)
  const memberGrowthData = [
    { name: 'Jan', members: 120 },
    { name: 'Feb', members: 150 },
    { name: 'Mar', members: 180 },
    { name: 'Apr', members: 200 },
    { name: 'May', members: 240 },
    { name: 'Jun', members: 280 },
  ];

  const revenueData = [
    { name: 'Jan', revenue: 4000 },
    { name: 'Feb', revenue: 3000 },
    { name: 'Mar', revenue: 5000 },
    { name: 'Apr', revenue: 2780 },
    { name: 'May', revenue: 1890 },
    { name: 'Jun', revenue: 4390 },
  ];

  const membershipDistribution = [
    { name: 'Premium', value: 45 },
    { name: 'Standard', value: 30 },
    { name: 'Basic', value: 20 },
    { name: 'Trial', value: 5 },
  ];

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex justify-between items-center mb-8">
        <div>
          <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Analytics Dashboard</h1>
          <p className="text-base text-gray-600 font-semibold">View detailed analytics and insights</p>
        </div>
        <div className="flex gap-3">
          <div className="glass-card-premium flex items-center gap-3 px-4 py-2">
            <Calendar className="text-gray-600" size={18} />
            <input
              type="date"
              value={dateRange.start}
              onChange={(e) => setDateRange({...dateRange, start: e.target.value})}
              className="glass-input bg-transparent border-none text-sm font-medium focus:outline-none focus:ring-0"
            />
            <span className="text-gray-600 font-semibold">to</span>
            <input
              type="date"
              value={dateRange.end}
              onChange={(e) => setDateRange({...dateRange, end: e.target.value})}
              className="glass-input bg-transparent border-none text-sm font-medium focus:outline-none focus:ring-0"
            />
          </div>
          <button className="btn-glass-primary font-bold flex items-center gap-2">
            <Download size={18} />
            Export
          </button>
        </div>
      </div>

      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : (
        <>
          {/* Metrics Grid */}
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
            <div className="stat-card-premium group">
              <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50"></div>
              <div className="relative z-10">
                <div className="flex items-center justify-between mb-4">
                  <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Members</p>
                  <div className="text-2xl">👥</div>
                </div>
                <div className="stat-number mb-3">{metrics.totalMembers}</div>
                <div className="text-xs text-green-600 font-bold">+12.5%</div>
              </div>
            </div>
            <div className="stat-card-premium group">
              <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
              <div className="relative z-10">
                <div className="flex items-center justify-between mb-4">
                  <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Active Members</p>
                  <div className="text-2xl">✅</div>
                </div>
                <div className="stat-number mb-3">{metrics.activeMembers}</div>
                <div className="text-xs text-green-600 font-bold">+8.2%</div>
              </div>
            </div>
            <div className="stat-card-premium group">
              <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-purple opacity-50"></div>
              <div className="relative z-10">
                <div className="flex items-center justify-between mb-4">
                  <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">New Members</p>
                  <div className="text-2xl">🆕</div>
                </div>
                <div className="stat-number mb-3">{metrics.newMembers}</div>
                <div className="text-xs text-red-600 font-bold">-3.1%</div>
              </div>
            </div>
            <div className="stat-card-premium group">
              <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-yellow opacity-50"></div>
              <div className="relative z-10">
                <div className="flex items-center justify-between mb-4">
                  <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Revenue</p>
                  <div className="text-2xl">💰</div>
                </div>
                <div className="stat-number mb-3">${metrics.revenue.toLocaleString()}</div>
                <div className="text-xs text-green-600 font-bold">+18.7%</div>
              </div>
            </div>
          </div>

          {/* Main Charts */}
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-6 mb-8">
            <ChartCard title="Member Growth">
              <ResponsiveContainer width="100%" height={300}>
                <LineChart data={memberGrowthData}>
                  <CartesianGrid strokeDasharray="3 3" />
                  <XAxis dataKey="name" />
                  <YAxis />
                  <Tooltip />
                  <Legend />
                  <Line type="monotone" dataKey="members" stroke="#3b82f6" strokeWidth={2} />
                </LineChart>
              </ResponsiveContainer>
            </ChartCard>

            <ChartCard title="Revenue Overview">
              <ResponsiveContainer width="100%" height={300}>
                <BarChart data={revenueData}>
                  <CartesianGrid strokeDasharray="3 3" />
                  <XAxis dataKey="name" />
                  <YAxis />
                  <Tooltip />
                  <Legend />
                  <Bar dataKey="revenue" fill="#10b981" />
                </BarChart>
              </ResponsiveContainer>
            </ChartCard>
          </div>

          {/* Bottom Row */}
          <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
            <ChartCard title="Membership Distribution">
                <div className="h-64 flex items-center justify-center">
                  <PieChart width={300} height={250}>
                    <Pie
                      data={membershipDistribution}
                      cx="50%"
                      cy="50%"
                      labelLine={false}
                      outerRadius={80}
                      fill="#8884d8"
                      dataKey="value"
                      label={({ name, percent }) => `${name}: ${(percent * 100).toFixed(0)}%`}
                    >
                      {membershipDistribution.map((entry, index) => (
                        <Cell key={`cell-${index}`} fill={COLORS[index % COLORS.length]} />
                      ))}
                    </Pie>
                    <Tooltip />
                  </PieChart>
                </div>
              </ChartCard>

            <div className="lg:col-span-2">
              <ChartCard title="Recent Activities">
                <div className="space-y-4">
                  {[1, 2, 3, 4, 5].map((item) => (
                    <div key={item} className="glass-card-premium p-4 flex items-start gap-3">
                      <div className="w-10 h-10 rounded-xl bg-gradient-to-br from-[#87CEEB]/20 to-[#5FB8E8]/20 flex items-center justify-center border-2 border-[#87CEEB]/30">
                        <span className="text-lg">👤</span>
                      </div>
                      <div className="flex-1">
                        <p className="font-black text-gray-900">New member registered</p>
                        <p className="text-sm text-gray-600 font-semibold mt-1">John Doe signed up for a premium membership</p>
                        <p className="text-xs text-gray-600 font-semibold mt-1">2 hours ago</p>
                      </div>
                    </div>
                  ))}
                </div>
              </ChartCard>
            </div>
          </div>
        </>
      )}
    </div>
  );
}

const ChartCard = ({ title, children }: { title: string; children: React.ReactNode }) => (
  <div className="glass-card-premium p-6">
    <h3 className="text-lg font-black text-gray-900 mb-4">{title}</h3>
    {children}
  </div>
);
