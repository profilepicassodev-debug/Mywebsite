"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { frontDeskApi } from "@/lib/services/api.service"
import { PageTemplate, DataTable } from "@/components/PageTemplate"
import { Phone, Search, Filter, Plus, Calendar, User, Clock } from "lucide-react"

export default function FollowUpPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [followUps, setFollowUps] = useState([])
  const [isLoading, setIsLoading] = useState(true)

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "front_desk") {
      router.push("/login")
      return
    }
    fetchFollowUps()
  }, [session, status, router])

  const fetchFollowUps = async () => {
    try {
      setIsLoading(true)
      const response = await frontDeskApi.getFollowUps()
      const followUpsData = Array.isArray(response.data) ? response.data : response
      setFollowUps(followUpsData.map((f: any) => ({
        id: f.id || f._id,
        name: f.name || `${f.member?.first_name || ''} ${f.member?.last_name || ''}`.trim(),
        phone: f.phone || f.phone_number,
        lastCall: f.last_call || f.lastCall,
        nextCall: f.next_call || f.nextCall,
        status: f.status,
        notes: f.notes,
      })))
    } catch (error: any) {
      console.error("Error fetching follow-ups:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch follow-ups")
      setFollowUps([])
    } finally {
      setIsLoading(false)
    }
  }

  const handleCall = (phone: string) => {
    window.open(`tel:${phone}`)
  }

  const columns = [
    { key: 'name', label: 'Name' },
    { key: 'phone', label: 'Phone' },
    { key: 'lastCall', label: 'Last Call' },
    { key: 'nextCall', label: 'Next Call' },
    { 
      key: 'status', 
      label: 'Status',
      render: (value: string) => (
        <span className={`px-2 py-1 rounded-full text-xs ${
          value === 'completed' ? 'bg-green-100 text-green-800' : 'bg-yellow-100 text-yellow-800'
        }`}>
          {value.charAt(0).toUpperCase() + value.slice(1)}
        </span>
      )
    },
    {
      key: 'actions',
      label: 'Actions',
      render: (_: any, row: any) => (
        <div className="flex gap-2">
          <button 
            onClick={() => handleCall(row.phone)}
            className="p-2 text-blue-600 hover:bg-blue-50 rounded-full"
            title="Call"
          >
            <Phone size={16} />
          </button>
          <button 
            onClick={() => {}}
            className="p-2 text-gray-600 hover:bg-gray-50 rounded-full"
            title="View Details"
          >
            <User size={16} />
          </button>
        </div>
      )
    }
  ]

  return (
    <PageTemplate 
      title="Follow-up Calls"
      actions={
        <div className="flex gap-3">
          <div className="relative">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
            <input 
              type="text" 
              placeholder="Search..." 
              className="pl-10 pr-4 py-2 border rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
            />
          </div>
          <button className="flex items-center gap-2 px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700">
            <Plus size={18} />
            New Follow-up
          </button>
        </div>
      }
    >
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mb-6">
        <div className="bg-white p-6 rounded-lg shadow">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm text-gray-500">Total Follow-ups</p>
              <p className="text-2xl font-bold">{followUps.length}</p>
            </div>
            <div className="p-3 bg-blue-100 rounded-full">
              <Phone className="text-blue-600" size={24} />
            </div>
          </div>
        </div>
        <div className="bg-white p-6 rounded-lg shadow">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm text-gray-500">Pending</p>
              <p className="text-2xl font-bold">
                {followUps.filter((f: any) => f.status === 'pending').length}
              </p>
            </div>
            <div className="p-3 bg-yellow-100 rounded-full">
              <Clock className="text-yellow-600" size={24} />
            </div>
          </div>
        </div>
        <div className="bg-white p-6 rounded-lg shadow">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm text-gray-500">Completed</p>
              <p className="text-2xl font-bold">
                {followUps.filter((f: any) => f.status === 'completed').length}
              </p>
            </div>
            <div className="p-3 bg-green-100 rounded-full">
              <Calendar className="text-green-600" size={24} />
            </div>
          </div>
        </div>
      </div>

      <div className="bg-white rounded-lg shadow overflow-hidden">
        <div className="p-4 border-b flex justify-between items-center">
          <h3 className="font-semibold text-lg">Upcoming Follow-ups</h3>
          <div className="flex items-center gap-2">
            <button className="p-2 text-gray-600 hover:bg-gray-100 rounded-lg">
              <Filter size={18} />
            </button>
            <button className="p-2 text-gray-600 hover:bg-gray-100 rounded-lg">
              <Download size={18} />
            </button>
          </div>
        </div>
        <DataTable 
          columns={columns} 
          data={followUps}
          isLoading={isLoading}
          emptyText="No follow-ups found"
        />
      </div>
    </PageTemplate>
  )
}
