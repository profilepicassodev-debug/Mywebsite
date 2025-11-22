"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { nutritionistApi } from "@/lib/services/api.service"
import { User, Calendar, CheckCircle } from "lucide-react"

export default function PendingMembersPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [pendingMembers, setPendingMembers] = useState([])

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "nutritionist") {
      router.push("/login")
      return
    }
    fetchPendingMembers()
  }, [session, status, router])

  const fetchPendingMembers = async () => {
    try {
      const response = await nutritionistApi.getPendingMembers()
      const membersData = Array.isArray(response.data) ? response.data : response
      setPendingMembers(membersData)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch pending members")
      setPendingMembers([])
    }
  }

  const handleAssign = async (memberId: string) => {
    try {
      await nutritionistApi.assignPendingMember(memberId)
      fetchPendingMembers()
      toast.success("Member assigned successfully")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to assign member")
    }
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <h1 className="text-3xl font-bold mb-8">Pending Members</h1>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {pendingMembers.map((member: any) => (
            <div key={member.id} className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
              <div className="flex items-center gap-4 mb-4">
                <div className="w-12 h-12 bg-blue-100 rounded-full flex items-center justify-center">
                  <User size={24} className="text-blue-600" />
                </div>
                <div>
                  <h3 className="font-semibold text-lg">{member.name}</h3>
                  <p className="text-sm text-gray-600">{member.member_id}</p>
                </div>
              </div>

              <div className="space-y-2 mb-4">
                <div className="flex items-center gap-2 text-sm">
                  <Calendar size={16} className="text-gray-400" />
                  <span>Joined: {new Date(member.join_date).toLocaleDateString()}</span>
                </div>
                <div className="text-sm">
                  <span className="font-medium">Membership:</span> {member.membership_type}
                </div>
                <div className="text-sm">
                  <span className="font-medium">Goal:</span> {member.fitness_goal || "Not specified"}
                </div>
              </div>

              <button
                onClick={() => handleAssign(member.id)}
                className="w-full flex items-center justify-center gap-2 px-4 py-2 bg-green-600 text-white rounded-lg hover:bg-green-700"
              >
                <CheckCircle size={20} />
                Assign to Me
              </button>
            </div>
          ))}
        </div>

        {pendingMembers.length === 0 && (
          <div className="text-center py-12">
            <p className="text-gray-500 text-lg">No pending members at the moment</p>
          </div>
        )}
      </div>
    </div>
  )
}
