"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi, membersApi } from "@/lib/services/api.service"
import { Users, Plus, Search } from "lucide-react"

export default function MemberAssignmentPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [members, setMembers] = useState<any[]>([])
  const [assignedMembers, setAssignedMembers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [searchTerm, setSearchTerm] = useState("")

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "nutritionist") {
      router.push("/login")
      return
    }
    fetchData()
  }, [session, status, router])

  const fetchData = async () => {
    try {
      setLoading(true)
      const [membersRes, plansRes] = await Promise.all([
        membersApi.getAll(),
        nutritionistApi.getMemberAssignments()
      ])
      const membersData = Array.isArray(membersRes.data) ? membersRes.data : membersRes
      const plansData = Array.isArray(plansRes.data) ? plansRes.data : plansRes
      
      setMembers(membersData.map((m: any) => ({
        id: m.id || m._id,
        name: `${m.first_name || m.firstName} ${m.last_name || m.lastName}`,
        phone: m.phone || m.phone_number,
      })))
      
      const assigned = plansData
        .filter((p: any) => p.nutritionist_id === session?.user?.email || p.nutritionist_id === session?.user?.id)
        .map((p: any) => p.member_id || p.memberId)
      setAssignedMembers(assigned)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch data")
    } finally {
      setLoading(false)
    }
  }

  const handleAssign = async (memberId: string) => {
    try {
      await nutritionistApi.assignMember(memberId, {
        nutritionist_id: session?.user?.email || session?.user?.id,
        plan_type: "basic",
        location: "gym",
        meals: [],
        start_date: new Date().toISOString().split('T')[0],
        end_date: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000).toISOString().split('T')[0],
        status: "pending"
      })
      setAssignedMembers([...assignedMembers, memberId])
      toast.success("Member assigned successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to assign member")
    }
  }

  const filteredMembers = members.filter(m => {
    if (!searchTerm) return true
    return m.name?.toLowerCase().includes(searchTerm.toLowerCase()) ||
           m.phone?.includes(searchTerm) ||
           m.id?.includes(searchTerm)
  })

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="mb-8">
          <h1 className="text-3xl font-bold">Member Assignment</h1>
          <p className="text-gray-600 dark:text-gray-400 mt-2">
            Assign members to your nutrition care
          </p>
        </div>

        <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6 mb-6">
          <div className="flex items-center space-x-2">
            <Search className="h-5 w-5 text-gray-400" />
            <input
              type="text"
              placeholder="Search members..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="flex-1 px-4 py-2 border rounded-lg dark:bg-gray-700"
            />
          </div>
        </div>

        {loading ? (
          <div className="text-center py-12">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-blue-500 mx-auto"></div>
          </div>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            {filteredMembers.map((member) => {
              const isAssigned = assignedMembers.includes(member.id)
              return (
                <div key={member.id} className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
                  <div className="flex items-center space-x-3 mb-4">
                    <Users className="h-8 w-8 text-blue-600" />
                    <div>
                      <h3 className="text-lg font-semibold">{member.name}</h3>
                      <p className="text-sm text-gray-500">{member.phone}</p>
                    </div>
                  </div>
                  {isAssigned ? (
                    <span className="px-3 py-1 bg-green-100 text-green-800 rounded text-sm">
                      Assigned
                    </span>
                  ) : (
                    <button
                      onClick={() => handleAssign(member.id)}
                      className="w-full px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700"
                    >
                      Assign to Me
                    </button>
                  )}
                </div>
              )
            })}
          </div>
        )}
      </div>
    </div>
  )
}

