"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi } from "@/lib/services/api.service"
import { UserPlus, Phone, Mail, Calendar, Plus, User, CreditCard, CheckCircle } from "lucide-react"
import { format } from "date-fns"

export default function RegistrationsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [registrations, setRegistrations] = useState<any[]>([])
  const [loading, setLoading] = useState(true)

  const fetchRegistrations = async () => {
    try {
      setLoading(true)
      // Get user's location_id for filtering (front desk users are assigned to a location)
      const userLocationId = session?.user?.location_id || null
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      
      const response = await membersApi.getAll(locationParams)
      let membersData = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      // Filter by location on client side as fallback
      if (userLocationId) {
        membersData = membersData.filter((m: any) => m.location_id === userLocationId)
      }
      
      // Sort by created_at (most recent first) and limit to recent 50
      const sortedRegistrations = membersData
        .sort((a: any, b: any) => {
          const dateA = new Date(a.created_at || a.createdAt || 0).getTime()
          const dateB = new Date(b.created_at || b.createdAt || 0).getTime()
          return dateB - dateA
        })
        .slice(0, 50)
      
      setRegistrations(sortedRegistrations)
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch registrations")
      setRegistrations([])
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['front_desk', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchRegistrations()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const getStatusBadge = (status: string) => {
    const statusMap: Record<string, { bg: string; text: string }> = {
      active: { bg: 'bg-green-100', text: 'text-green-800' },
      inactive: { bg: 'bg-gray-100', text: 'text-gray-800' },
      frozen: { bg: 'bg-yellow-100', text: 'text-yellow-800' },
      expired: { bg: 'bg-red-100', text: 'text-red-800' },
    }
    const colors = statusMap[status?.toLowerCase()] || statusMap.inactive
    return (
      <span className={`px-2 py-1 rounded text-xs font-bold ${colors.bg} ${colors.text}`}>
        {status?.toUpperCase() || 'ACTIVE'}
      </span>
    )
  }

  const getMembershipBadge = (type: string) => {
    const typeMap: Record<string, { bg: string; text: string }> = {
      monthly: { bg: 'bg-blue-100', text: 'text-blue-800' },
      quarterly: { bg: 'bg-purple-100', text: 'text-purple-800' },
      'half-yearly': { bg: 'bg-indigo-100', text: 'text-indigo-800' },
      yearly: { bg: 'bg-green-100', text: 'text-green-800' },
    }
    const colors = typeMap[type?.toLowerCase()] || { bg: 'bg-gray-100', text: 'text-gray-800' }
    return (
      <span className={`px-2 py-1 rounded text-xs font-bold ${colors.bg} ${colors.text}`}>
        {type?.toUpperCase() || 'N/A'}
      </span>
    )
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <div className="flex items-center justify-between mb-2">
          <div className="flex items-center gap-3">
            <h1 className="text-3xl font-black text-gray-900 tracking-tight">Registrations</h1>
            {(session?.user as any)?.location_name && (
              <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
                {(session?.user as any)?.location_name}
              </span>
            )}
          </div>
          <button
            onClick={() => router.push('/admin/members/new?return=/front-desk/registrations')}
            className="btn-glass-primary font-bold flex items-center"
          >
            <Plus size={20} className="mr-2" />
            New Registration
          </button>
        </div>
        <p className="text-base text-gray-600 font-semibold">View and manage member registrations</p>
      </div>

      {/* Registrations List */}
      <div className="glass-card-premium rounded-2xl border-2 border-white/60 p-6">
        <h2 className="text-xl font-black text-gray-900 mb-6">Recent Registrations</h2>
        {loading ? (
          <div className="text-center py-12">
            <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB] mx-auto mb-3"></div>
            <p className="text-gray-600 font-semibold">Loading registrations...</p>
          </div>
        ) : registrations.length === 0 ? (
          <p className="text-center py-12 text-gray-600 font-semibold">No registrations found</p>
        ) : (
          <div className="space-y-4">
            {registrations.map((registration: any) => {
              const memberName = `${registration.first_name || registration.firstName || ''} ${registration.last_name || registration.lastName || ''}`.trim() || 'N/A'
              const createdDate = registration.created_at || registration.createdAt || registration.join_date || registration.joinDate
              
              return (
                <div key={registration.id || registration._id} className="glass-card-premium p-4 rounded-xl border-2 border-white/50 hover:border-[#87CEEB]/50 transition-all">
                  <div className="flex justify-between items-start">
                    <div className="flex-1">
                      <div className="flex items-center gap-3 mb-2">
                        <h3 className="font-black text-lg text-gray-900">{memberName}</h3>
                        {getStatusBadge(registration.status)}
                        {registration.membership_type && getMembershipBadge(registration.membership_type)}
                      </div>
                      <div className="flex flex-wrap gap-4 mt-2 text-sm">
                        {registration.phone && (
                          <span className="flex items-center gap-1 text-gray-600 font-semibold">
                            <Phone size={14} />
                            {registration.phone}
                          </span>
                        )}
                        {registration.email && (
                          <span className="flex items-center gap-1 text-gray-600 font-semibold">
                            <Mail size={14} />
                            {registration.email}
                          </span>
                        )}
                        {createdDate && (
                          <span className="flex items-center gap-1 text-gray-600 font-semibold">
                            <Calendar size={14} />
                            {format(new Date(createdDate), 'MMM d, yyyy')}
                          </span>
                        )}
                        {registration.membership_id && (
                          <span className="flex items-center gap-1 text-gray-600 font-semibold">
                            <CreditCard size={14} />
                            ID: {registration.membership_id}
                          </span>
                        )}
                        {registration.sr_no && (
                          <span className="flex items-center gap-1 text-gray-600 font-semibold">
                            <User size={14} />
                            Sr. No: {registration.sr_no}
                          </span>
                        )}
                      </div>
                      {registration.membership_start && (
                        <p className="mt-2 text-sm text-gray-600 font-semibold">
                          Membership Start: {format(new Date(registration.membership_start), 'MMM d, yyyy')}
                        </p>
                      )}
                    </div>
                    <div className="flex gap-2 ml-4">
                      <button
                        onClick={() => router.push(`/admin/members/${registration.id || registration._id}`)}
                        className="btn-glass-premium text-blue-700 font-bold text-xs"
                      >
                        View
                      </button>
                      <button
                        onClick={() => router.push(`/admin/members/${registration.id || registration._id}?edit=true`)}
                        className="btn-glass-primary font-bold text-xs"
                      >
                        Edit
                      </button>
                    </div>
                  </div>
                </div>
              )
            })}
          </div>
        )}
      </div>
    </div>
  )
}
