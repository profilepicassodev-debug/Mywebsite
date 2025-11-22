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
    if (status === "unauthenticated" || (session?.user?.role !== "admin" && session?.user?.role !== "super_admin")) {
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
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-6">
      <div className="max-w-7xl mx-auto">
        <div className="flex justify-between items-center mb-8">
          <h1 className="text-3xl font-bold">Analytics Dashboard</h1>
          <div className="flex gap-4">
            <div className="flex items-center gap-2 bg-white dark:bg-gray-800 p-2 rounded-lg">
              <Calendar className="text-gray-500" size={18} />
              <input
                type="date"
                value={dateRange.start}
                onChange={(e) => setDateRange({...dateRange, start: e.target.value})}
                className="bg-transparent text-sm border-none focus:outline-none"
              />
              <span>to</span>
              <input
                type="date"
                value={dateRange.end}
                onChange={(e) => setDateRange({...dateRange, end: e.target.value})}
                className="bg-transparent text-sm border-none focus:outline-none"
              />
            </div>
            <button className="flex items-center gap-2 px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700">
              <Download size={18} />
              Export
            </button>
          </div>
        </div>

        {loading ? (
          <div className="flex justify-center items-center h-64">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-blue-500"></div>
          </div>
        ) : (
          <>
            {/* Metrics Grid */}
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
              <MetricCard 
                title="Total Members" 
                value={metrics.totalMembers} 
                change={12.5} 
                icon="👥"
                color="bg-blue-100 dark:bg-blue-900/50"
              />
              <MetricCard 
                title="Active Members" 
                value={metrics.activeMembers} 
                change={8.2} 
                icon="✅"
                color="bg-green-100 dark:bg-green-900/50"
              />
              <MetricCard 
                title="New Members" 
                value={metrics.newMembers} 
                change={-3.1} 
                icon="🆕"
                color="bg-purple-100 dark:bg-purple-900/50"
              />
              <MetricCard 
                title="Revenue" 
                value={`$${metrics.revenue.toLocaleString()}`} 
                change={18.7} 
                icon="💰"
                color="bg-yellow-100 dark:bg-yellow-900/50"
              />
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
                      <div key={item} className="flex items-start gap-3 p-3 hover:bg-gray-100 dark:hover:bg-gray-800 rounded-lg transition-colors">
                        <div className="w-8 h-8 rounded-full bg-blue-100 dark:bg-blue-900 flex items-center justify-center">
                          <span className="text-sm">👤</span>
                        </div>
                        <div className="flex-1">
                          <p className="font-medium">New member registered</p>
                          <p className="text-sm text-gray-500 dark:text-gray-400">John Doe signed up for a premium membership</p>
                          <p className="text-xs text-gray-400">2 hours ago</p>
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
    </div>
  );
}

const MetricCard = ({ title, value, change, icon, color }: { title: string; value: number | string; change: number; icon: string; color: string }) => (
  <div className={`p-6 rounded-xl ${color}`}>
    <div className="flex justify-between items-start">
      <div>
        <p className="text-sm font-medium text-gray-500 dark:text-gray-400">{title}</p>
        <h3 className="text-2xl font-bold mt-1">{value}</h3>
      </div>
      <div className={`px-2 py-1 rounded-md text-xs font-medium ${change >= 0 ? 'bg-green-100 text-green-800' : 'bg-red-100 text-red-800'}`}>
        {change >= 0 ? '↑' : '↓'} {Math.abs(change)}%
      </div>
    </div>
    <div className="mt-4 text-2xl">{icon}</div>
  </div>
);

const ChartCard = ({ title, children }: { title: string; children: React.ReactNode }) => (
  <div className="bg-white dark:bg-gray-800 rounded-xl p-6 shadow-sm">
    <h3 className="text-lg font-semibold mb-4">{title}</h3>
    {children}
  </div>
);
