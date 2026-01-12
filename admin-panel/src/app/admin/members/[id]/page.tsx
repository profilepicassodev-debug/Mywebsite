"use client"

import { useEffect, useState } from "react"
import { useRouter, useParams } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi } from "@/lib/services/api.service"
import { ArrowLeft, User, Mail, Phone, Calendar, Activity, Download, Share2, Edit } from "lucide-react"
import { format } from 'date-fns'
import Link from "next/link"

export default function MemberDetailPage() {
  const router = useRouter()
  const params = useParams()
  const { data: session, status } = useSession()
  const [member, setMember] = useState<any>(null)
  const [inbodyMeasurements, setInbodyMeasurements] = useState<any[]>([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin', 'front_desk', 'nutritionist']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    if (params.id) {
      fetchData()
    }
  }, [session, status, router, params.id])

  const fetchData = async () => {
    try {
      setLoading(true)
      const memberResponse = await membersApi.getById(params.id as string)
      setMember(memberResponse)
      setInbodyMeasurements([]) // InBody integration removed
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch member data")
      router.push("/admin/members")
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

  if (!member) {
    return (
      <div className="text-center py-12">
        <p className="text-gray-600 font-semibold">Member not found</p>
        <button
          onClick={() => router.push("/admin/members")}
          className="mt-4 px-4 py-2 bg-[#87CEEB] text-white rounded-xl font-bold"
        >
          Back to Members
        </button>
      </div>
    )
  }

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mb-4 sm:mb-8">
        <div className="flex items-center gap-2 sm:gap-4 flex-1 min-w-0">
          <button
            onClick={() => router.push("/admin/members")}
            className="p-2 sm:p-2 rounded-lg sm:rounded-xl bg-white/50 border border-gray-200 hover:bg-white transition-all flex-shrink-0"
          >
            <ArrowLeft className="h-4 w-4 sm:h-5 sm:w-5 text-gray-700" />
          </button>
          <div className="flex-1 min-w-0">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">
              {member.first_name || member.firstName} {member.last_name || member.lastName}
            </h1>
            <p className="text-sm sm:text-base text-gray-600 font-semibold">Member Details</p>
          </div>
        </div>
        <button
          onClick={() => router.push(`/admin/members/new?id=${member.id || member._id}&edit=true&return=/admin/members/${member.id || member._id}`)}
          className="flex items-center justify-center gap-2 px-3 sm:px-4 py-2 sm:py-2 bg-gradient-to-r from-[#87CEEB] to-[#5FB8E8] text-white rounded-lg sm:rounded-xl font-bold hover:shadow-lg transition-all text-xs sm:text-sm w-full sm:w-auto"
        >
          <Edit className="h-3 w-3 sm:h-4 sm:w-4" />
          Edit Member
        </button>
      </div>

      {/* Member Info */}
      <div className="glass-card-premium p-6 mb-6">
        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          <div className="flex items-center gap-3">
            <Mail className="h-5 w-5 text-[#87CEEB]" />
            <div>
              <p className="text-sm text-gray-600 font-semibold">Email</p>
              <p className="text-lg font-black text-gray-900">{member.email || 'N/A'}</p>
            </div>
          </div>
          <div className="flex items-center gap-3">
            <Phone className="h-5 w-5 text-[#87CEEB]" />
            <div>
              <p className="text-sm text-gray-600 font-semibold">Phone</p>
              <p className="text-lg font-black text-gray-900">{member.phone || member.phone_number || 'N/A'}</p>
            </div>
          </div>
          <div className="flex items-center gap-3">
            <Calendar className="h-5 w-5 text-[#87CEEB]" />
            <div>
              <p className="text-sm text-gray-600 font-semibold">Join Date</p>
              <p className="text-lg font-black text-gray-900">
                {member.join_date || member.joinDate ? format(new Date(member.join_date || member.joinDate), 'MMM dd, yyyy') : 'N/A'}
              </p>
            </div>
          </div>
        </div>
      </div>

      {/* InBody Measurements Section - Removed (integration disabled) */}
    </div>
  )
}
