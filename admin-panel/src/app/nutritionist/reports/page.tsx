"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi } from "@/lib/services/api.service"
import { FileText, Download, Users, Activity } from "lucide-react"

export default function NutritionReportsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [reports, setReports] = useState({
    newMembers: 0,
    nonMemberBC: 0,
    totalPlans: 0,
    pendingApprovals: 0
  })
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "nutritionist") {
      router.push("/login")
      return
    }
    fetchReports()
  }, [session, status, router])

  const fetchReports = async () => {
    try {
      setLoading(true)
      const [newMembersResponse, plansResponse, pendingPlansResponse] = await Promise.all([
        nutritionistApi.getReports(),
        nutritionistApi.getNutritionPlansForFollowUp(),
        nutritionistApi.getPendingMembers()
      ])
      const newMembers = Array.isArray(newMembersResponse?.data) ? newMembersResponse.data : (Array.isArray(newMembersResponse) ? newMembersResponse : [])
      const plans = Array.isArray(plansResponse?.data) ? plansResponse.data : (Array.isArray(plansResponse) ? plansResponse : [])
      const pendingPlans = Array.isArray(pendingPlansResponse?.data) ? pendingPlansResponse.data : (Array.isArray(pendingPlansResponse) ? pendingPlansResponse : [])
      
      setReports({
        newMembers: newMembers.length,
        nonMemberBC: 0, // TODO: Would need separate endpoint
        totalPlans: plans.length,
        pendingApprovals: pendingPlans.length
      })
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch reports")
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="mb-8">
          <h1 className="text-3xl font-bold">Nutrition Department Reports</h1>
          <p className="text-gray-600 dark:text-gray-400 mt-2">
            View nutrition department statistics and reports
          </p>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
          <StatCard title="New Members" value={reports.newMembers} icon={<Users />} color="blue" />
          <StatCard title="Non-Member BC" value={reports.nonMemberBC} icon={<Activity />} color="orange" />
          <StatCard title="Total Plans" value={reports.totalPlans} icon={<FileText />} color="green" />
          <StatCard title="Pending Approvals" value={reports.pendingApprovals} icon={<FileText />} color="red" />
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
          <h2 className="text-xl font-semibold mb-4">Report Actions</h2>
          <div className="space-y-3">
            <button className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg flex items-center justify-between">
              <span>New Members Report</span>
              <Download className="h-4 w-4" />
            </button>
            <button className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg flex items-center justify-between">
              <span>Non-Member BC Report</span>
              <Download className="h-4 w-4" />
            </button>
            <button className="w-full text-left px-4 py-3 bg-gray-50 dark:bg-gray-700 hover:bg-gray-100 dark:hover:bg-gray-600 rounded-lg flex items-center justify-between">
              <span>Nutrition Plans Report</span>
              <Download className="h-4 w-4" />
            </button>
          </div>
        </div>
      </div>
    </div>
  )
}

function StatCard({ title, value, icon, color }: any) {
  const colors = {
    blue: "bg-blue-500",
    orange: "bg-orange-500",
    green: "bg-green-500",
    red: "bg-red-500"
  }
  return (
    <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
      <div className="flex items-center justify-between">
        <div>
          <p className="text-sm text-gray-600 dark:text-gray-400">{title}</p>
          <p className="text-2xl font-bold mt-2">{value}</p>
        </div>
        <div className={`${colors[color as keyof typeof colors]} text-white p-3 rounded-lg`}>
          {icon}
        </div>
      </div>
    </div>
  )
}

