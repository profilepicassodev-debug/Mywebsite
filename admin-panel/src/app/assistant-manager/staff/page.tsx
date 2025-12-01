"use client"

import { useEffect, useState } from "react"
import { useSession } from "next-auth/react"
import { useRouter } from "next/navigation"
import { toast } from "sonner"
import { staffApi } from "@/lib/services/api.service"
import { Briefcase, UserPlus, Search } from "lucide-react"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"

export default function AssistantManagerStaffPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [staff, setStaff] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [searchTerm, setSearchTerm] = useState("")

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "assistant_manager") {
      router.push("/login")
      return
    }
    fetchStaff()
  }, [session, status, router])

  const fetchStaff = async () => {
    try {
      const response = await staffApi.getAll()
      const staffData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      setStaff(staffData.map((s: any) => ({
        id: s.id || s._id,
        name: s.name || `${s.first_name || s.firstName} ${s.last_name || s.lastName}`,
        email: s.email,
        role: s.role,
        department: s.department,
        status: s.status || 'active',
      })))
    } catch (error: any) {
      console.error("Error fetching staff:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch staff")
      setStaff([])
    } finally {
      setLoading(false)
    }
  }

  const filteredStaff = staff.filter((member) =>
    member.name?.toLowerCase().includes(searchTerm.toLowerCase()) ||
    member.email?.toLowerCase().includes(searchTerm.toLowerCase())
  )

  if (loading) {
    return <div className="p-6">Loading...</div>
  }

  return (
    <div className="space-y-6 relative">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-white tracking-tight">Staff</h1>
          <p className="text-base text-muted-foreground">
            View and manage all staff members
          </p>
        </div>
        <Button>
          <UserPlus className="h-4 w-4 mr-2" />
          Add Staff
        </Button>
      </div>

      <div className="flex items-center space-x-2">
        <div className="relative flex-1">
          <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 h-4 w-4 text-muted-foreground" />
          <Input
            placeholder="Search staff..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="pl-10"
          />
        </div>
      </div>

      <Card>
        <CardHeader>
          <CardTitle>All Staff ({filteredStaff.length})</CardTitle>
        </CardHeader>
        <CardContent>
          <div className="space-y-4 relative">
            {filteredStaff.map((member) => (
              <div
                key={member.id}
                className="flex items-center justify-between p-4 border rounded-lg"
              >
                <div className="flex items-center space-x-4">
                  <div className="h-10 w-10 rounded-full bg-primary/10 flex items-center justify-center">
                    <Briefcase className="h-5 w-5 text-primary" />
                  </div>
                  <div>
                    <p className="font-medium">{member.name}</p>
                    <p className="text-sm text-muted-foreground">{member.email}</p>
                    <p className="text-xs text-muted-foreground capitalize">
                      {member.role?.replace('_', ' ')} • {member.department || "General"}
                    </p>
                  </div>
                </div>
                <div className="flex items-center space-x-2">
                  <span className={`text-xs px-2 py-1 rounded-full ${
                    member.status === "active" ? "bg-green-100 text-green-800" :
                    "bg-gray-100 text-gray-800"
                  }`}>
                    {member.status || "unknown"}
                  </span>
                  <Button variant="outline" size="sm">
                    View
                  </Button>
                </div>
              </div>
            ))}
          </div>
        </CardContent>
      </Card>
    </div>
  )
}


