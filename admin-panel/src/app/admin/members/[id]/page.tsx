"use client"

import { useEffect, useState } from "react"
import { useRouter, useParams } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi, inbodyApi } from "@/lib/services/api.service"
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
      const [memberResponse, measurementsResponse] = await Promise.all([
        membersApi.getById(params.id as string),
        inbodyApi.getMemberMeasurements(params.id as string, 5)
      ])
      setMember(memberResponse)
      setInbodyMeasurements(Array.isArray(measurementsResponse?.data) ? measurementsResponse.data : (Array.isArray(measurementsResponse) ? measurementsResponse : []))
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
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="flex items-center justify-between mb-8">
        <div className="flex items-center gap-4">
          <button
            onClick={() => router.push("/admin/members")}
            className="p-2 rounded-xl bg-white/50 border border-gray-200 hover:bg-white transition-all"
          >
            <ArrowLeft className="h-5 w-5 text-gray-700" />
          </button>
          <div>
            <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">
              {member.first_name || member.firstName} {member.last_name || member.lastName}
            </h1>
            <p className="text-base text-gray-600 font-semibold">Member Details</p>
          </div>
        </div>
        <button
          onClick={() => router.push(`/admin/members/new?id=${member.id || member._id}&edit=true&return=/admin/members/${member.id || member._id}`)}
          className="flex items-center gap-2 px-4 py-2 bg-gradient-to-r from-[#87CEEB] to-[#5FB8E8] text-white rounded-xl font-bold hover:shadow-lg transition-all"
        >
          <Edit className="h-4 w-4" />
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

      {/* InBody Measurements Section */}
      <div className="glass-card-premium p-6">
        <div className="flex items-center justify-between mb-6">
          <div className="flex items-center gap-3">
            <Activity className="h-6 w-6 text-[#87CEEB]" />
            <h2 className="text-xl font-black text-gray-900">InBody BC Measurements</h2>
          </div>
          <Link
            href="/admin/inbody"
            className="px-4 py-2 bg-gradient-to-r from-[#87CEEB] to-[#5FB8E8] text-white rounded-xl font-bold text-sm hover:shadow-lg transition-all"
          >
            View All Measurements
          </Link>
        </div>

        {inbodyMeasurements.length === 0 ? (
          <div className="text-center py-12">
            <Activity className="h-12 w-12 text-gray-400 mx-auto mb-4" />
            <p className="text-gray-600 font-semibold">No InBody measurements found</p>
            <p className="text-sm text-gray-500 mt-1">Measurements will appear here once taken</p>
          </div>
        ) : (
          <div className="space-y-3">
            {inbodyMeasurements.map((measurement: any) => (
              <div key={measurement.id} className="glass-card-subtle p-4">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-4 flex-1">
                    <div className="w-12 h-12 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-lg">
                      <Activity className="h-6 w-6 text-white" />
                    </div>
                    <div className="flex-1 min-w-0">
                      <div className="flex items-center gap-4 text-sm font-semibold text-gray-900">
                        <span>{format(new Date(measurement.measurement_date), 'MMM dd, yyyy HH:mm')}</span>
                        {measurement.weight && <span>Weight: {measurement.weight} kg</span>}
                        {measurement.body_fat_percentage && <span>Body Fat: {measurement.body_fat_percentage}%</span>}
                        {measurement.bmi && <span>BMI: {measurement.bmi}</span>}
                      </div>
                    </div>
                  </div>
                  <div className="flex items-center gap-2">
                    <Link
                      href={`/admin/inbody/${measurement.id}`}
                      className="px-3 py-2 bg-white/50 rounded-lg border border-gray-200 hover:bg-white transition-all text-sm font-bold text-gray-900"
                    >
                      View Details
                    </Link>
                    {measurement.inbody_reports && measurement.inbody_reports.length > 0 && (
                      <>
                        <button
                          onClick={() => window.open(measurement.inbody_reports[0].file_url, '_blank')}
                          className="p-2 bg-blue-50 rounded-lg border border-blue-200 hover:bg-blue-100 transition-all"
                          title="Download Report"
                        >
                          <Download className="h-4 w-4 text-blue-600" />
                        </button>
                      </>
                    )}
                  </div>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  )
}
