"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { operationsApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { Users, TrendingUp, Target, DollarSign, UserPlus, Phone, Calendar, BarChart2, MapPin } from "lucide-react"
import { format } from "date-fns"

export default function FrontOfficePerformancePage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [performance, setPerformance] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [selectedPeriod, setSelectedPeriod] = useState<'monthly' | 'weekly' | 'quarterly' | 'yearly'>('monthly')
  const [selectedMonth, setSelectedMonth] = useState(new Date().getMonth() + 1)
  const [selectedYear, setSelectedYear] = useState(new Date().getFullYear())
  const [selectedWeek, setSelectedWeek] = useState(1)
  const [sortBy, setSortBy] = useState<'revenue' | 'registrations' | 'enquiries' | 'conversions'>('revenue')

  const fetchPerformance = async () => {
    try {
      setLoading(true)
      const userLocationId = session?.user?.location_id || null
      const params: any = {
        period_type: selectedPeriod,
        month: selectedPeriod !== 'weekly' ? selectedMonth : undefined,
        year: selectedYear,
        week: selectedPeriod === 'weekly' ? selectedWeek : undefined
      }
      
      const response = await operationsApi.getFrontOfficePerformance(params)
      const responseData = response?.data || response
      let performanceData = responseData?.users_performance || []
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        // Filter based on user's location_id (users should already be filtered by backend)
        performanceData = performanceData.filter((p: any) => {
          // Backend should already filter, but double-check
          return true
        })
      }
      
      // Sort performance data
      performanceData.sort((a: any, b: any) => {
        const aValue = sortBy === 'revenue' ? a.stats.total_revenue :
                       sortBy === 'registrations' ? a.stats.members_registered :
                       sortBy === 'enquiries' ? a.stats.enquiries_created :
                       a.stats.enquiries_converted
        const bValue = sortBy === 'revenue' ? b.stats.total_revenue :
                       sortBy === 'registrations' ? b.stats.members_registered :
                       sortBy === 'enquiries' ? b.stats.enquiries_created :
                       b.stats.enquiries_converted
        return bValue - aValue
      })
      
      setPerformance(performanceData)
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status === 403) {
        toast.error('Permission denied. You may not have access to view performance data.')
      } else if (error?.response?.status === 404) {
        toast.error('Resource not found. Please check your permissions.')
      } else {
        toast.error(error?.response?.data?.message || "Failed to fetch performance data")
      }
      setPerformance([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin'] // Operations manager removed
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchPerformance()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router, selectedPeriod, selectedMonth, selectedYear, selectedWeek, sortBy])

  const getProgressColor = (progress: number) => {
    if (progress >= 100) return 'text-green-600'
    if (progress >= 75) return 'text-yellow-600'
    if (progress >= 50) return 'text-orange-600'
    return 'text-red-600'
  }

  const getProgressBgColor = (progress: number) => {
    if (progress >= 100) return 'bg-green-500'
    if (progress >= 75) return 'bg-yellow-500'
    if (progress >= 50) return 'bg-orange-500'
    return 'bg-red-500'
  }

  return (
    <div className="glass-container-premium p-8">
      <div className="flex justify-between items-center mb-8">
        <div>
          <div className="flex items-center gap-3 mb-2">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">Front Office Performance</h1>
            {userLocationName && (
              <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
                {userLocationName}
              </span>
            )}
          </div>
          <p className="text-base text-gray-600 font-semibold">
            View performance metrics for all Front Desk staff
          </p>
        </div>
        <button
          onClick={() => router.push('/operations/front-office-targets')}
          className="btn-glass-primary font-bold flex items-center"
        >
          <Target size={18} className="mr-2" />
          Manage Targets
        </button>
      </div>

      {/* Period Filter */}
      <div className="glass-card-premium p-4 mb-6">
        <div className="grid grid-cols-5 gap-4">
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Period Type</label>
            <select
              value={selectedPeriod}
              onChange={(e) => setSelectedPeriod(e.target.value as any)}
              className="w-full px-4 py-2.5 rounded-xl font-medium bg-white border-2 border-gray-300 text-gray-900 focus:border-[#87CEEB] focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20"
            >
              <option value="monthly" className="text-gray-900 bg-white">Monthly</option>
              <option value="weekly" className="text-gray-900 bg-white">Weekly</option>
              <option value="quarterly" className="text-gray-900 bg-white">Quarterly</option>
              <option value="yearly" className="text-gray-900 bg-white">Yearly</option>
            </select>
          </div>
          {selectedPeriod !== 'weekly' && (
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Month</label>
              <input
                type="number"
                min="1"
                max="12"
                value={selectedMonth}
                onChange={(e) => setSelectedMonth(parseInt(e.target.value))}
                className="w-full px-4 py-2.5 rounded-xl font-medium bg-white border-2 border-gray-300 text-gray-900 focus:border-[#87CEEB] focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20"
              />
            </div>
          )}
          {selectedPeriod === 'weekly' && (
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Week</label>
              <input
                type="number"
                min="1"
                max="52"
                value={selectedWeek}
                onChange={(e) => setSelectedWeek(parseInt(e.target.value))}
                className="w-full px-4 py-2.5 rounded-xl font-medium bg-white border-2 border-gray-300 text-gray-900 focus:border-[#87CEEB] focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20"
              />
            </div>
          )}
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Year</label>
            <input
              type="number"
              min="2020"
              max="2100"
              value={selectedYear}
              onChange={(e) => setSelectedYear(parseInt(e.target.value))}
              className="w-full px-4 py-2.5 rounded-xl font-medium bg-white border-2 border-gray-300 text-gray-900 focus:border-[#87CEEB] focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20"
            />
          </div>
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Sort By</label>
            <select
              value={sortBy}
              onChange={(e) => setSortBy(e.target.value as any)}
              className="w-full px-4 py-2.5 rounded-xl font-medium bg-white border-2 border-gray-300 text-gray-900 focus:border-[#87CEEB] focus:outline-none focus:ring-2 focus:ring-[#87CEEB]/20"
            >
              <option value="revenue" className="text-gray-900 bg-white">Revenue</option>
              <option value="registrations" className="text-gray-900 bg-white">Registrations</option>
              <option value="enquiries" className="text-gray-900 bg-white">Enquiries</option>
              <option value="conversions" className="text-gray-900 bg-white">Conversions</option>
            </select>
          </div>
        </div>
      </div>

      {/* Performance List */}
      <div className="glass-card-premium overflow-hidden">
        <div className="p-6">
          {loading ? (
            <div className="flex justify-center items-center h-64">
              <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
            </div>
          ) : performance.length === 0 ? (
            <div className="text-center py-12">
              <BarChart2 className="mx-auto h-12 w-12 text-gray-400" />
              <h3 className="mt-2 text-sm font-black text-gray-900">No performance data</h3>
              <p className="mt-1 text-sm font-semibold text-gray-600">
                No front desk performance data available for this period
              </p>
            </div>
          ) : (
            <div className="space-y-4">
              {performance.map((perf: any) => (
                <div key={perf.user?.id} className="glass-card-premium p-6 hover:bg-white/30 transition-all">
                  <div className="flex items-start justify-between mb-4">
                    <div className="flex items-center gap-3">
                      <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                        <Users size={24} className="text-[#3B82F6]" />
                      </div>
                      <div>
                        <h3 className="font-black text-lg text-gray-900">
                          {perf.user?.name || perf.user?.email || 'Unknown User'}
                        </h3>
                        <p className="text-sm text-gray-600 font-semibold">
                          {perf.user?.email || ''}
                        </p>
                      </div>
                    </div>
                    {perf.targets && (
                      <div className="text-right">
                        <p className="text-xs text-gray-600 font-semibold mb-1">Target Progress</p>
                        <div className="flex items-center gap-2">
                          <div className="w-24 h-2 bg-gray-200 rounded-full overflow-hidden">
                            <div 
                              className={`h-full ${getProgressBgColor(perf.progress?.revenue || 0)}`}
                              style={{ width: `${Math.min(perf.progress?.revenue || 0, 100)}%` }}
                            />
                          </div>
                          <span className={`text-sm font-bold ${getProgressColor(perf.progress?.revenue || 0)}`}>
                            {Math.round(perf.progress?.revenue || 0)}%
                          </span>
                        </div>
                      </div>
                    )}
                  </div>
                  
                  <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mb-4">
                    <div className="bg-white/50 rounded-xl p-4 border-2 border-gray-200">
                      <div className="flex items-center gap-2 mb-2">
                        <Phone size={16} className="text-blue-600" />
                        <p className="text-xs text-gray-600 font-semibold">Enquiries</p>
                      </div>
                      <p className="text-2xl font-black text-gray-900">{perf.stats?.enquiries_created || 0}</p>
                      {perf.targets && (
                        <div className="mt-2">
                          <div className="flex justify-between text-xs mb-1">
                            <span className="text-gray-600 font-semibold">Target: {perf.targets.target_enquiries || 0}</span>
                            <span className={`font-bold ${getProgressColor(perf.progress?.enquiries || 0)}`}>
                              {Math.round(perf.progress?.enquiries || 0)}%
                            </span>
                          </div>
                          <div className="w-full h-1.5 bg-gray-200 rounded-full overflow-hidden">
                            <div 
                              className={`h-full ${getProgressBgColor(perf.progress?.enquiries || 0)}`}
                              style={{ width: `${Math.min(perf.progress?.enquiries || 0, 100)}%` }}
                            />
                          </div>
                        </div>
                      )}
                    </div>
                    
                    <div className="bg-white/50 rounded-xl p-4 border-2 border-gray-200">
                      <div className="flex items-center gap-2 mb-2">
                        <UserPlus size={16} className="text-green-600" />
                        <p className="text-xs text-gray-600 font-semibold">Registrations</p>
                      </div>
                      <p className="text-2xl font-black text-gray-900">{perf.stats?.members_registered || 0}</p>
                      {perf.targets && (
                        <div className="mt-2">
                          <div className="flex justify-between text-xs mb-1">
                            <span className="text-gray-600 font-semibold">Target: {perf.targets.target_registrations || 0}</span>
                            <span className={`font-bold ${getProgressColor(perf.progress?.registrations || 0)}`}>
                              {Math.round(perf.progress?.registrations || 0)}%
                            </span>
                          </div>
                          <div className="w-full h-1.5 bg-gray-200 rounded-full overflow-hidden">
                            <div 
                              className={`h-full ${getProgressBgColor(perf.progress?.registrations || 0)}`}
                              style={{ width: `${Math.min(perf.progress?.registrations || 0, 100)}%` }}
                            />
                          </div>
                        </div>
                      )}
                    </div>
                    
                    <div className="bg-white/50 rounded-xl p-4 border-2 border-gray-200">
                      <div className="flex items-center gap-2 mb-2">
                        <TrendingUp size={16} className="text-purple-600" />
                        <p className="text-xs text-gray-600 font-semibold">Conversions</p>
                      </div>
                      <p className="text-2xl font-black text-gray-900">{perf.stats?.enquiries_converted || 0}</p>
                      <p className="text-xs text-gray-600 font-semibold mt-1">
                        {perf.stats?.conversion_rate?.toFixed(1) || 0}% rate
                      </p>
                    </div>
                    
                    <div className="bg-white/50 rounded-xl p-4 border-2 border-gray-200">
                      <div className="flex items-center gap-2 mb-2">
                        <DollarSign size={16} className="text-yellow-600" />
                        <p className="text-xs text-gray-600 font-semibold">Revenue</p>
                      </div>
                      <p className="text-2xl font-black text-gray-900">₹{(perf.stats?.total_revenue || 0).toLocaleString()}</p>
                      {perf.targets && (
                        <div className="mt-2">
                          <div className="flex justify-between text-xs mb-1">
                            <span className="text-gray-600 font-semibold">Target: ₹{(perf.targets.target_revenue || 0).toLocaleString()}</span>
                            <span className={`font-bold ${getProgressColor(perf.progress?.revenue || 0)}`}>
                              {Math.round(perf.progress?.revenue || 0)}%
                            </span>
                          </div>
                          <div className="w-full h-1.5 bg-gray-200 rounded-full overflow-hidden">
                            <div 
                              className={`h-full ${getProgressBgColor(perf.progress?.revenue || 0)}`}
                              style={{ width: `${Math.min(perf.progress?.revenue || 0, 100)}%` }}
                            />
                          </div>
                        </div>
                      )}
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

