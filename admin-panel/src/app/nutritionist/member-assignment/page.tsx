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
      
      let membersData: any[] = []
      if (Array.isArray(membersRes.data)) {
        membersData = membersRes.data
      } else if (Array.isArray(membersRes)) {
        membersData = membersRes
      }
      
      let plansData: any[] = []
      if (Array.isArray(plansRes.data)) {
        plansData = plansRes.data
      } else if (Array.isArray(plansRes)) {
        plansData = plansRes
      }
      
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
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex justify-between items-center mb-8">
        <div>
          <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Member Assignment</h1>
          <p className="text-base text-gray-600 font-semibold">Assign members to nutrition plans</p>
        </div>
      </div>

      {/* Search */}
      <div className="glass-card-premium p-6 mb-6">
        <div className="flex items-center space-x-4">
          <Search className="h-5 w-5 text-gray-400" />
          <input
            type="text"
            placeholder="Search members..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="glass-input flex-1 px-4 py-2.5 rounded-xl font-medium"
          />
        </div>
      </div>

      {/* Members List */}
      {loading ? (
        <div className="flex justify-center items-center min-h-[400px]">
          <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
        </div>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {filteredMembers.length === 0 ? (
            <div className="col-span-full text-center py-12">
              <p className="text-gray-600 font-semibold">No members found</p>
            </div>
          ) : (
            filteredMembers.map((member) => (
              <div key={member.id} className="glass-card-premium p-6">
                <div className="flex items-center justify-between mb-4">
                  <div className="flex items-center gap-3">
                    <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                      <Users size={24} className="text-[#3B82F6]" />
                    </div>
                    <div>
                      <h3 className="font-black text-lg text-gray-900">{member.name}</h3>
                      <p className="text-sm text-gray-600 font-semibold">{member.phone}</p>
                    </div>
                  </div>
                </div>
                {assignedMembers.includes(member.id) ? (
                  <span className="inline-block px-3 py-1.5 text-xs font-bold bg-green-100 text-green-800 border-2 border-green-200 rounded-xl">
                    Assigned
                  </span>
                ) : (
                  <button
                    onClick={() => handleAssign(member.id)}
                    className="btn-glass-primary w-full font-bold"
                  >
                    Assign Member
                  </button>
                )}
              </div>
            ))
          )}
        </div>
      )}
    </div>
  )
}

