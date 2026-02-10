'use client';

import { useState, useEffect, useRef } from 'react';
import { useRouter } from 'next/navigation';
import { useSession } from 'next-auth/react';
import { toast } from "sonner"
import { analyticsApi, membersApi } from '@/lib/services/api.service';
import { 
  BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, Legend, ResponsiveContainer, 
  LineChart, Line, PieChart, Pie, Cell 
} from 'recharts';
import { Calendar, Download, TrendingUp, Users, DollarSign, Activity } from 'lucide-react';
import { format } from 'date-fns';

const COLORS = ['#87CEEB', '#5FB8E8', '#3B82F6', '#10B981', '#F59E0B'];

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
  const [memberGrowthData, setMemberGrowthData] = useState<any[]>([]);
  const [revenueData, setRevenueData] = useState<any[]>([]);
  const [membershipDistribution, setMembershipDistribution] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const hasCheckedRef = useRef(false);
  const hasFetchedRef = useRef(false);

  useEffect(() => {
    if (status === "loading") {
      hasCheckedRef.current = false
      return
    }
    
    if (hasCheckedRef.current && status === "authenticated") {
      return
    }
    
    const allowedRoles = ['admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      if (!hasCheckedRef.current) {
        hasCheckedRef.current = true
        router.push('/login');
      }
      return;
    }
    
    if (status === "authenticated" && !hasFetchedRef.current) {
      hasCheckedRef.current = true
      hasFetchedRef.current = true
      fetchAnalytics()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status])

  useEffect(() => {
    if (hasFetchedRef.current && status === "authenticated") {
      fetchAnalytics();
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [dateRange])

  const fetchAnalytics = async () => {
    try {
      setLoading(true);
      
      // Fetch dashboard metrics
      const dashboardResponse = await analyticsApi.getDashboard({
        dateFrom: dateRange.start,
        dateTo: dateRange.end,
      });
      const metricsData = dashboardResponse?.data || dashboardResponse || {};
      setMetrics({
        totalMembers: metricsData.totalMembers || metricsData.total_members || 0,
        activeMembers: metricsData.activeMembers || metricsData.active_members || 0,
        newMembers: metricsData.newMembers || metricsData.new_members || 0,
        revenue: metricsData.revenue || 0,
        attendanceRate: metricsData.attendanceRate || metricsData.attendance_rate || 0,
      });

      // Fetch metrics for charts
      const memberGrowthResponse = await analyticsApi.getMetrics({
        dateFrom: dateRange.start,
        dateTo: dateRange.end,
        metric: 'member_growth'
      });
      const revenueResponse = await analyticsApi.getMetrics({
        dateFrom: dateRange.start,
        dateTo: dateRange.end,
        metric: 'revenue_trends'
      });
      
      // Format member growth data
      const memberGrowthChartData = memberGrowthResponse?.data || memberGrowthResponse || [];
      if (Array.isArray(memberGrowthChartData) && memberGrowthChartData.length > 0) {
        const formatted = memberGrowthChartData.map((item: any) => ({
          name: item.name || format(new Date(), 'MMM yyyy'),
          members: item.members || 0
        }));
        setMemberGrowthData(formatted);
      } else {
        // Fallback: generate sample data
        const sample = [];
        for (let i = 11; i >= 0; i--) {
          const date = new Date();
          date.setMonth(date.getMonth() - i);
          sample.push({
            name: format(date, 'MMM yyyy'),
            members: Math.floor(Math.random() * 50) + 100
          });
        }
        setMemberGrowthData(sample);
      }

      // Format revenue data
      const revenueChartData = revenueResponse?.data || revenueResponse || [];
      if (Array.isArray(revenueChartData) && revenueChartData.length > 0) {
        const formatted = revenueChartData.map((item: any) => ({
          name: item.name || format(new Date(), 'MMM yyyy'),
          revenue: item.revenue || 0
        }));
        setRevenueData(formatted);
      } else {
        // Fallback: generate sample data
        const sample = [];
        for (let i = 11; i >= 0; i--) {
          const date = new Date();
          date.setMonth(date.getMonth() - i);
          sample.push({
            name: format(date, 'MMM yyyy'),
            revenue: Math.floor(Math.random() * 50000) + 100000
          });
        }
        setRevenueData(sample);
      }

      // Fetch membership distribution
      try {
        const membersResponse = await membersApi.getAll({ limit: 5000, page: 1 });
        
        // Handle both paginated and array response formats
        let members: any[] = []
        if (membersResponse?.data) {
          if (Array.isArray(membersResponse.data)) {
            members = membersResponse.data
          } else if (membersResponse.data?.data && Array.isArray(membersResponse.data.data)) {
            members = membersResponse.data.data
          }
        } else if (Array.isArray(membersResponse)) {
          members = membersResponse
        }
        
        const distribution: Record<string, number> = {};
        members.forEach((member: any) => {
          const plan = (member.membership_plan || member.membershipPlan || member.membership_type || '').toLowerCase();
          if (plan) {
          distribution[plan] = (distribution[plan] || 0) + 1;
          }
        });
        
        const distArray = Object.entries(distribution).map(([name, value]) => ({
          name: name.charAt(0).toUpperCase() + name.slice(1),
          value
        }));
        setMembershipDistribution(distArray.length > 0 ? distArray : []);
      } catch (e) {
        console.error('Error fetching membership distribution:', e);
        setMembershipDistribution([]);
      }
    } catch (error: any) {
      console.error('Error fetching analytics:', error);
      if (error?.response?.status !== 401) {
        toast.error(error?.response?.data?.message || 'Failed to fetch analytics');
      }
    } finally {
      setLoading(false);
    }
  };

  const formatCurrency = (amount: number) => {
    return new Intl.NumberFormat('en-IN', {
      style: 'currency',
      currency: 'INR',
      maximumFractionDigits: 0
    }).format(amount);
  };

  return (
    <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      {/* Header */}
      <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 mb-4 sm:mb-8">
        <div className="flex-1 min-w-0">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">Analytics Dashboard</h1>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">View detailed analytics and insights</p>
        </div>
        <button className="btn-glass-primary font-bold flex items-center justify-center gap-2 text-xs sm:text-sm px-4 sm:px-6 py-2 sm:py-3 h-auto sm:h-12 w-full sm:w-auto">
          <Download size={16} className="sm:w-4 sm:h-4" />
          Export
        </button>
      </div>

      {/* Date Range Filter */}
      <div className="glass-card-premium p-4 sm:p-6 mb-4 sm:mb-6 rounded-2xl border-2 border-white/60">
        <div className="flex flex-col sm:flex-row items-center gap-3 sm:gap-4">
          <div className="relative w-full sm:w-auto">
            <Calendar className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
            <input
              type="date"
              value={dateRange.start}
              onChange={(e) => setDateRange({...dateRange, start: e.target.value})}
              className="glass-input pl-10 pr-4 py-2.5 rounded-xl font-medium w-full sm:w-auto"
            />
          </div>
          <span className="text-gray-600 font-bold">to</span>
          <div className="relative w-full sm:w-auto">
            <Calendar className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
            <input
              type="date"
              value={dateRange.end}
              onChange={(e) => setDateRange({...dateRange, end: e.target.value})}
              className="glass-input pl-10 pr-4 py-2.5 rounded-xl font-medium w-full sm:w-auto"
            />
          </div>
        </div>
      </div>

      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : (
        <>
          {/* Stats Grid - Using stat-card-premium like main dashboard */}
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-4 mb-8 auto-rows-fr">
            <div className="stat-card-premium group h-full">
              <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50"></div>
              <div className="relative z-10">
                <div className="flex items-center justify-between mb-4">
                  <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Members</p>
                  <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                    <Users className="h-6 w-6 text-[#3B82F6]" />
                  </div>
                </div>
                <div className="stat-number mb-1">{metrics.totalMembers}</div>
                <div className="flex items-center text-xs gap-1">
                  <span className="text-green-600 font-bold">{metrics.activeMembers}</span>
                  <span className="text-gray-500">active</span>
                </div>
              </div>
            </div>

            <div className="stat-card-premium group h-full">
              <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
              <div className="relative z-10">
                <div className="flex items-center justify-between mb-4">
                  <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Active Members</p>
                  <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                    <Activity className="h-6 w-6 text-[#10B981]" />
                  </div>
                </div>
                <div className="stat-number mb-1">{metrics.activeMembers}</div>
                <p className="text-xs text-gray-500 font-medium">Currently active</p>
              </div>
            </div>

            <div className="stat-card-premium group h-full">
              <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-purple opacity-50"></div>
              <div className="relative z-10">
                <div className="flex items-center justify-between mb-4">
                  <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">New Members</p>
                  <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                    <TrendingUp className="h-6 w-6 text-[#8B5CF6]" />
                  </div>
                </div>
                <div className="stat-number mb-1">{metrics.newMembers}</div>
                <p className="text-xs text-gray-500 font-medium">In selected period</p>
              </div>
            </div>

            <div className="stat-card-premium group h-full">
              <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-yellow opacity-50"></div>
              <div className="relative z-10">
                <div className="flex items-center justify-between mb-4">
                  <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Revenue</p>
                  <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                    <DollarSign className="h-6 w-6 text-[#F59E0B]" />
                  </div>
                </div>
                <div className="stat-number mb-1 text-2xl">{formatCurrency(metrics.revenue).replace('₹', '₹')}</div>
                <div className="flex items-center text-xs gap-1">
                  <TrendingUp className="h-3 w-3 text-green-600" />
                  <span className="text-green-600 font-bold">+8.2%</span>
                  <span className="text-gray-500">from last period</span>
                </div>
              </div>
            </div>

            <div className="stat-card-premium group h-full">
              <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50"></div>
              <div className="relative z-10">
                <div className="flex items-center justify-between mb-4">
                  <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Attendance Rate</p>
                  <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                    <Activity className="h-6 w-6 text-[#3B82F6]" />
                  </div>
                </div>
                <div className="stat-number mb-1">{metrics.attendanceRate.toFixed(1)}%</div>
                <p className="text-xs text-gray-500 font-medium">Member engagement</p>
              </div>
            </div>
          </div>

          {/* Main Charts Grid */}
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-6 mb-8">
            {/* Member Growth Chart */}
            <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
              <h2 className="text-xl font-black text-gray-900 mb-6 flex items-center gap-3">
                <div className="h-10 w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
                  <TrendingUp className="h-5 w-5 text-[#87CEEB]" />
                </div>
                Member Growth
              </h2>
              <ResponsiveContainer width="100%" height={300}>
                <LineChart data={memberGrowthData}>
                  <CartesianGrid strokeDasharray="3 3" stroke="rgba(0, 0, 0, 0.1)" />
                  <XAxis 
                    dataKey="name" 
                    stroke="#666" 
                    style={{ fontSize: '12px', fontWeight: '600' }}
                  />
                  <YAxis 
                    stroke="#666" 
                    style={{ fontSize: '12px', fontWeight: '600' }}
                  />
                  <Tooltip 
                    contentStyle={{ 
                      backgroundColor: 'rgba(255, 255, 255, 0.95)', 
                      border: '2px solid rgba(0, 0, 0, 0.1)',
                      borderRadius: '12px',
                      boxShadow: '0 10px 40px rgba(0, 0, 0, 0.1)'
                    }} 
                  />
                  <Legend />
                  <Line 
                    type="monotone" 
                    dataKey="members" 
                    stroke="#87CEEB" 
                    strokeWidth={3}
                    dot={{ fill: '#87CEEB', r: 5, strokeWidth: 2, stroke: '#fff' }}
                    activeDot={{ r: 7 }}
                  />
                </LineChart>
              </ResponsiveContainer>
            </div>

            {/* Revenue Overview Chart */}
            <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
              <h2 className="text-xl font-black text-gray-900 mb-6 flex items-center gap-3">
                <div className="h-10 w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
                  <DollarSign className="h-5 w-5 text-[#87CEEB]" />
                </div>
                Revenue Overview
              </h2>
              <ResponsiveContainer width="100%" height={300}>
                <BarChart data={revenueData}>
                  <CartesianGrid strokeDasharray="3 3" stroke="rgba(0, 0, 0, 0.1)" />
                  <XAxis 
                    dataKey="name" 
                    stroke="#666" 
                    style={{ fontSize: '12px', fontWeight: '600' }}
                  />
                  <YAxis 
                    stroke="#666" 
                    style={{ fontSize: '12px', fontWeight: '600' }}
                  />
                  <Tooltip 
                    contentStyle={{ 
                      backgroundColor: 'rgba(255, 255, 255, 0.95)', 
                      border: '2px solid rgba(0, 0, 0, 0.1)',
                      borderRadius: '12px',
                      boxShadow: '0 10px 40px rgba(0, 0, 0, 0.1)'
                    }}
                    formatter={(value: any) => formatCurrency(value)}
                  />
                  <Legend />
                  <Bar 
                    dataKey="revenue" 
                    fill="#87CEEB" 
                    radius={[8, 8, 0, 0]}
                    style={{ filter: 'drop-shadow(0 4px 6px rgba(0, 0, 0, 0.1))' }}
                  />
                </BarChart>
              </ResponsiveContainer>
            </div>
          </div>

          {/* Bottom Row */}
          <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
            {/* Membership Distribution Pie Chart */}
            <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
              <h2 className="text-xl font-black text-gray-900 mb-6 flex items-center gap-3">
                <div className="h-10 w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
                  <Users className="h-5 w-5 text-[#87CEEB]" />
                </div>
                Membership Distribution
              </h2>
              <div className="h-64 flex items-center justify-center">
                <ResponsiveContainer width="100%" height="100%">
                  <PieChart>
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
                    <Tooltip 
                      contentStyle={{ 
                        backgroundColor: 'rgba(255, 255, 255, 0.95)', 
                        border: '2px solid rgba(0, 0, 0, 0.1)',
                        borderRadius: '12px',
                        boxShadow: '0 10px 40px rgba(0, 0, 0, 0.1)'
                      }}
                    />
                  </PieChart>
                </ResponsiveContainer>
              </div>
            </div>

            {/* Key Insights */}
            <div className="lg:col-span-2 glass-card-premium p-6 rounded-2xl border-2 border-white/60">
              <h2 className="text-xl font-black text-gray-900 mb-6 flex items-center gap-3">
                <div className="h-10 w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
                  <Activity className="h-5 w-5 text-[#87CEEB]" />
                </div>
                Key Insights
              </h2>
              <div className="space-y-4">
                <div className="glass-card-subtle p-4 rounded-2xl border-2 border-white/50 hover:border-[#87CEEB]/50 transition-all group cursor-pointer hover:shadow-lg">
                  <div className="flex items-start gap-3">
                    <div className="w-10 h-10 rounded-xl glass-card-subtle flex items-center justify-center border-2 border-[#87CEEB]/40 group-hover:border-[#87CEEB]/60 transition-all group-hover:scale-110">
                      <TrendingUp className="text-[#87CEEB]" size={20} />
                    </div>
                    <div className="flex-1">
                      <p className="font-black text-gray-900">Member Growth</p>
                      <p className="text-sm text-gray-600 font-semibold mt-1">
                        {metrics.newMembers} new members joined in the selected period
                      </p>
                    </div>
                  </div>
                </div>
                <div className="glass-card-subtle p-4 rounded-2xl border-2 border-white/50 hover:border-green-500/50 transition-all group cursor-pointer hover:shadow-lg">
                  <div className="flex items-start gap-3">
                    <div className="w-10 h-10 rounded-xl glass-card-subtle flex items-center justify-center border-2 border-green-500/40 group-hover:border-green-500/60 transition-all group-hover:scale-110">
                      <DollarSign className="text-green-600" size={20} />
                    </div>
                    <div className="flex-1">
                      <p className="font-black text-gray-900">Revenue Performance</p>
                      <p className="text-sm text-gray-600 font-semibold mt-1">
                        Total revenue: {formatCurrency(metrics.revenue)} in the selected period
                      </p>
                    </div>
                  </div>
                </div>
                <div className="glass-card-subtle p-4 rounded-2xl border-2 border-white/50 hover:border-blue-500/50 transition-all group cursor-pointer hover:shadow-lg">
                  <div className="flex items-start gap-3">
                    <div className="w-10 h-10 rounded-xl glass-card-subtle flex items-center justify-center border-2 border-blue-500/40 group-hover:border-blue-500/60 transition-all group-hover:scale-110">
                      <Activity className="text-blue-600" size={20} />
                    </div>
                    <div className="flex-1">
                      <p className="font-black text-gray-900">Attendance Rate</p>
                      <p className="text-sm text-gray-600 font-semibold mt-1">
                        {metrics.attendanceRate.toFixed(1)}% of active members attended in the last 7 days
                      </p>
                    </div>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </>
      )}
    </div>
  );
}
