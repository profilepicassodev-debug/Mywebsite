"use client"

import { useEffect, useState, useRef } from "react"
import { useSession } from "next-auth/react"
import { useRouter } from "next/navigation"
import { toast } from "sonner"
import { assistantManagerApi } from "@/lib/services/api.service"
import { Users, Briefcase, FileText, TrendingUp } from "lucide-react"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"

export default function AssistantManagerDashboard() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [stats, setStats] = useState({
    totalMembers: 0,
    totalStaff: 0,
    activeMembers: 0,
    reportsGenerated: 0
  })
  const [loading, setLoading] = useState(true)
  const hasCheckedRef = useRef(false)
  const hasFetchedRef = useRef(false)

  useEffect(() => {
    if (status === "loading") {
      hasCheckedRef.current = false
      return
    }
    
    if (hasCheckedRef.current && status === "authenticated") {
      return
    }
    
    const allowedRoles = ['assistant_manager', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      if (!hasCheckedRef.current) {
        hasCheckedRef.current = true
      router.push("/login")
      }
      return
    }
    
    if (status === "authenticated" && !hasFetchedRef.current) {
      hasCheckedRef.current = true
      hasFetchedRef.current = true
    fetchStats()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status]) // Only depend on status

  const fetchStats = async () => {
    try {
      const [membersResponse, staffResponse] = await Promise.all([
        assistantManagerApi.getMembers(),
        assistantManagerApi.getStaff()
      ])
      const members = Array.isArray(membersResponse?.data) ? membersResponse.data : (Array.isArray(membersResponse) ? membersResponse : [])
      const staff = Array.isArray(staffResponse?.data) ? staffResponse.data : (Array.isArray(staffResponse) ? staffResponse : [])
      
      setStats({
        totalMembers: members.length,
        totalStaff: staff.length,
        activeMembers: members.filter((m: any) => m.status === "active").length,
        reportsGenerated: 0 // TODO: Get from reports API
      })
    } catch (error: any) {
      console.error("Error fetching stats:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch dashboard stats")
    } finally {
      setLoading(false)
    }
  }

  if (loading) {
    return <div className="p-6">Loading...</div>
  }

  return (
    <div className="glass-container-premium p-8">
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Assistant Manager Dashboard</h1>
        <p className="text-base text-gray-600 font-semibold">
          Overview of members, staff, and operations
        </p>
      </div>

      {/* Stats Grid */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Members</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                <Users className="h-6 w-6 text-[#3B82F6]" />
              </div>
            </div>
            <div className="stat-number mb-3">{stats.totalMembers}</div>
          </div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Active Members</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                <TrendingUp className="h-6 w-6 text-[#10B981]" />
              </div>
            </div>
            <div className="stat-number mb-3">{stats.activeMembers}</div>
          </div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-orange opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Staff</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #F59E0B30 0%, #F59E0B20 100%)', border: '1px solid #F59E0B30' }}>
                <Briefcase className="h-6 w-6 text-[#F59E0B]" />
              </div>
            </div>
            <div className="stat-number mb-3">{stats.totalStaff}</div>
          </div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-purple opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Reports</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #A855F730 0%, #A855F720 100%)', border: '1px solid #A855F730' }}>
                <FileText className="h-6 w-6 text-[#A855F7]" />
              </div>
            </div>
            <div className="stat-number mb-3">{stats.reportsGenerated}</div>
          </div>
        </div>
      </div>
    </div>
  )
}


