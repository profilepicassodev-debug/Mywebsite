"use client"

import { useEffect, useState } from "react"
import { useSession } from "next-auth/react"
import { useRouter } from "next/navigation"
import { toast } from "sonner"
import { usersApi } from "@/lib/services/api.service"
import { Users, UserPlus, Shield, Mail, Calendar } from "lucide-react"

export default function AdminUsersPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [users, setUsers] = useState<any[]>([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchUsers()
  }, [session, status, router])

  const fetchUsers = async () => {
    try {
      const response = await usersApi.getAll()
      // Ensure we always have an array
      let usersData: any[] = []
      if (Array.isArray(response.data)) {
        usersData = response.data
      } else if (Array.isArray(response)) {
        usersData = response
      } else if (response?.data && Array.isArray(response.data)) {
        usersData = response.data
      }
      setUsers(usersData.map((u: any) => ({
        id: u.id || u._id,
        name: u.name || `${u.first_name || u.firstName} ${u.last_name || u.lastName}`,
        email: u.email,
        role: u.role,
        status: u.status || 'active',
      })))
    } catch (error: any) {
      console.error("Error fetching users:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch users")
      setUsers([])
    } finally {
      setLoading(false)
    }
  }

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-[400px]">
        <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
      </div>
    )
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex items-center justify-between mb-8">
        <div>
          <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">User Management</h1>
          <p className="text-base text-gray-600 font-semibold">
            Manage system users and their roles
          </p>
        </div>
        <button className="btn-glass-primary font-bold inline-flex items-center">
          <UserPlus className="mr-2 h-5 w-5" />
          Add User
        </button>
      </div>

      {/* Stats Cards */}
      <div className="grid gap-6 md:grid-cols-3">
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-blue opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Total Users</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #3B82F630 0%, #3B82F620 100%)', border: '1px solid #3B82F630' }}>
                <Users className="h-6 w-6 text-[#3B82F6]" />
              </div>
            </div>
            <div className="stat-number mb-3">{users.length}</div>
          </div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-green opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Active Users</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #10B98130 0%, #10B98120 100%)', border: '1px solid #10B98130' }}>
                <Shield className="h-6 w-6 text-[#10B981]" />
              </div>
            </div>
            <div className="stat-number mb-3">
              {users.filter((u) => u.status === "active").length}
            </div>
          </div>
        </div>
        <div className="stat-card-premium group">
          <div className="absolute top-0 right-0 w-32 h-32 gradient-orb-purple opacity-50"></div>
          <div className="relative z-10">
            <div className="flex items-center justify-between mb-4">
              <p className="text-sm font-bold text-gray-600 uppercase tracking-wider">Admins</p>
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #8B5CF630 0%, #8B5CF620 100%)', border: '1px solid #8B5CF630' }}>
                <Shield className="h-6 w-6 text-[#8B5CF6]" />
              </div>
            </div>
            <div className="stat-number mb-3">
              {users.filter((u) => u.role === "admin" || u.role === "super_admin").length}
            </div>
          </div>
        </div>
      </div>

      {/* Users List */}
      <div className="glass-card-premium p-6">
        <h2 className="text-xl font-black text-gray-900 mb-6">All Users</h2>
        <div className="space-y-4">
          {users.map((user) => (
            <div
              key={user.id}
              className="glass-card-premium p-4 flex items-center justify-between"
            >
              <div className="flex items-center space-x-4">
                <div className="h-12 w-12 rounded-xl bg-gradient-to-br from-[#87CEEB]/20 to-[#5FB8E8]/20 flex items-center justify-center border-2 border-[#87CEEB]/30">
                  <Users className="h-6 w-6 text-[#87CEEB]" />
                </div>
                <div>
                  <p className="font-black text-gray-900">{user.name}</p>
                  <div className="flex items-center space-x-2 text-sm text-gray-600 font-semibold mt-1">
                    <Mail className="h-4 w-4" />
                    <span>{user.email}</span>
                  </div>
                  <div className="flex items-center space-x-2 text-xs text-gray-600 font-semibold mt-1">
                    <Shield className="h-3 w-3" />
                    <span className="capitalize">{user.role?.replace('_', ' ')}</span>
                  </div>
                </div>
              </div>
              <div className="flex items-center space-x-2">
                <button className="btn-glass-premium text-gray-700 font-bold text-sm">
                  Edit
                </button>
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  )
}


