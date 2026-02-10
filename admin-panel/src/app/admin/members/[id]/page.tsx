"use client"

import { useEffect, useState } from "react"
import { useRouter, useParams, useSearchParams } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { membersApi, inbodyApi } from "@/lib/services/api.service"
import { ArrowLeft, User, Mail, Phone, Calendar, Activity, Download, Share2, Edit, BarChart3, FileText, CreditCard, Dumbbell, Waves, ClipboardCheck, Snowflake, TrendingUp, Receipt, RotateCcw, Heart, Target, Stethoscope, Users, UserPlus, Award, FileCheck, Clock, MapPin, AlertCircle, Star } from "lucide-react"
import { format } from 'date-fns'
import Link from "next/link"

export default function MemberDetailPage() {
  const router = useRouter()
  const params = useParams()
  const searchParams = useSearchParams()
  const { data: session, status } = useSession()
  const [member, setMember] = useState<any>(null)
  const [inbodyMeasurements, setInbodyMeasurements] = useState<any[]>([])
  const [loading, setLoading] = useState(true)
  const [activitySummary, setActivitySummary] = useState<any | null>(null)
  const [showJourneyView, setShowJourneyView] = useState(false)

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
    // Check if journey view is requested via query param
    const view = searchParams?.get('view')
    setShowJourneyView(view === 'journey')
  }, [session, status, router, params.id, searchParams])

  const fetchData = async () => {
    try {
      setLoading(true)
      const memberResponse = await membersApi.getById(params.id as string)
      setMember(memberResponse)
      
      // Fetch InBody measurements for this member
      try {
        const measurementsResponse = await inbodyApi.getMemberMeasurements(params.id as string, { limit: 100 })
        let measurementsData: any[] = []
        if (measurementsResponse?.data) {
          if (Array.isArray(measurementsResponse.data)) {
            measurementsData = measurementsResponse.data
          } else if (measurementsResponse.data?.data && Array.isArray(measurementsResponse.data.data)) {
            measurementsData = measurementsResponse.data.data
          }
        } else if (Array.isArray(measurementsResponse)) {
          measurementsData = measurementsResponse
        }
        setInbodyMeasurements(measurementsData)
      } catch (e) {
        console.warn("Failed to load InBody measurements", e)
        setInbodyMeasurements([])
      }
      
      try {
        const summary = await membersApi.getActivitySummary(params.id as string)
        setActivitySummary(summary || {})
      } catch (e) {
        console.warn("Failed to load member activity summary", e)
        // Set empty object so sections still render with empty state
        setActivitySummary({})
      }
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
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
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
      <div className="glass-card-premium p-4 sm:p-6 mb-4 sm:mb-6">
        <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 gap-4 sm:gap-6">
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

      {/* Toggle Journey View Button */}
      {!showJourneyView && (
        <div className="flex justify-end mb-4">
          <button
            onClick={() => setShowJourneyView(true)}
            className="flex items-center gap-2 px-4 py-2 bg-gradient-to-r from-purple-500 to-purple-600 text-white rounded-xl font-bold hover:shadow-lg transition-all"
          >
            <BarChart3 className="h-4 w-4" />
            View Member Journey
          </button>
        </div>
      )}

      {/* Member Journey / Activity Summary - Always visible when showJourneyView is true */}
      {showJourneyView && (
        <div className="glass-card-premium p-4 sm:p-6 mb-4 sm:mb-6 border-2 border-purple-100">
          <div className="flex items-center justify-between mb-6">
            <div className="flex items-center gap-3">
              <div className="p-3 rounded-xl bg-gradient-to-br from-purple-50 to-purple-100 border border-purple-200">
                <BarChart3 className="h-6 w-6 text-purple-600" />
              </div>
              <div>
                <h2 className="text-2xl font-black text-gray-900">Member Journey Overview</h2>
                <p className="text-sm text-gray-600 font-semibold">
                  Complete member activity history and details
                </p>
              </div>
            </div>
            <button
              onClick={() => setShowJourneyView(false)}
              className="px-4 py-2 bg-gray-100 hover:bg-gray-200 text-gray-700 rounded-lg font-semibold transition-all"
            >
              Close
            </button>
          </div>

          {/* Section 1: Registration Form Details */}
          <div className="mb-4 sm:mb-6 pb-4 sm:pb-6 border-b border-gray-200">
            <div className="flex items-center gap-2 mb-3 sm:mb-4">
              <FileText className="h-4 w-4 sm:h-5 sm:w-5 text-[#87CEEB]" />
              <h3 className="text-base sm:text-lg font-black text-gray-900">Registration Form Details</h3>
            </div>
            <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-2 lg:grid-cols-3 gap-3 sm:gap-4">
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Member Code</p>
                <p className="text-sm font-bold text-gray-900">{member.memberCode || member.member_code || "N/A"}</p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Full Name</p>
                <p className="text-sm font-bold text-gray-900">
                  {member.first_name || member.firstName} {member.last_name || member.lastName}
                </p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Email</p>
                <p className="text-sm font-bold text-gray-900">{member.email || "N/A"}</p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Phone</p>
                <p className="text-sm font-bold text-gray-900">{member.phone || member.phone_number || "N/A"}</p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Date of Birth</p>
                <p className="text-sm font-bold text-gray-900">
                  {member.date_of_birth || member.dateOfBirth
                    ? format(new Date(member.date_of_birth || member.dateOfBirth), "MMM dd, yyyy")
                    : "N/A"}
                </p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Gender</p>
                <p className="text-sm font-bold text-gray-900">{member.gender || "N/A"}</p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Address</p>
                <p className="text-sm font-bold text-gray-900">{member.address || "N/A"}</p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Registration Date</p>
                <p className="text-sm font-bold text-gray-900">
                  {member.join_date || member.joinDate || member.created_at
                    ? format(new Date(member.join_date || member.joinDate || member.created_at), "MMM dd, yyyy")
                    : "N/A"}
                </p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Registration Source</p>
                <p className="text-sm font-bold text-gray-900">{member.registration_source || "N/A"}</p>
              </div>
            </div>
          </div>

          {/* Section 2: Membership Details & Renewals */}
          <div className="mb-4 sm:mb-6 pb-4 sm:pb-6 border-b border-gray-200">
            <div className="flex items-center gap-2 mb-3 sm:mb-4">
              <RotateCcw className="h-4 w-4 sm:h-5 sm:w-5 text-[#87CEEB]" />
              <h3 className="text-base sm:text-lg font-black text-gray-900">Membership Details & Renewals</h3>
            </div>
            <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4">
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Membership Plan</p>
                <p className="text-lg font-black text-gray-900">
                  {activitySummary?.member?.membership_plan || member.membership_plan || member.membership_plan || "N/A"}
                </p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Membership Status</p>
                <p className="text-lg font-black text-gray-900">
                  {activitySummary?.member?.membership_status || member.membership_status || "active"}
                </p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Membership Start</p>
                <p className="text-sm font-bold text-gray-900">
                  {activitySummary?.member?.membership_start
                    ? format(new Date(activitySummary.member.membership_start), "MMM dd, yyyy")
                    : member.start_date || member.membership_start
                    ? format(new Date(member.start_date || member.membership_start), "MMM dd, yyyy")
                    : "N/A"}
                </p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Membership Expiry</p>
                <p className="text-sm font-bold text-gray-900">
                  {activitySummary?.member?.membership_end
                    ? format(new Date(activitySummary.member.membership_end), "MMM dd, yyyy")
                    : member.end_date || member.membership_end
                    ? format(new Date(member.end_date || member.membership_end), "MMM dd, yyyy")
                    : "N/A"}
                </p>
              </div>
            </div>
            <div className="mt-4 bg-gradient-to-r from-blue-50 to-purple-50 rounded-xl p-4 border border-blue-100">
              <p className="text-xs font-semibold text-gray-500 mb-1">Total Renewals</p>
              <p className="text-3xl font-black text-blue-700">
                {activitySummary?.payments?.renewals_count ?? 0}
              </p>
              <p className="text-xs text-gray-600 font-semibold mt-1">Number of times membership has been renewed</p>
            </div>
          </div>

          {/* Section 3: Payments History */}
          <div className="mb-4 sm:mb-6 pb-4 sm:pb-6 border-b border-gray-200">
            <div className="flex items-center gap-2 mb-3 sm:mb-4">
              <Receipt className="h-4 w-4 sm:h-5 sm:w-5 text-[#87CEEB]" />
              <h3 className="text-base sm:text-lg font-black text-gray-900">Payments History</h3>
            </div>
            <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 gap-3 sm:gap-4">
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Total Payments</p>
                <p className="text-3xl font-black text-gray-900">
                  {activitySummary?.payments?.total_count ?? 0}
                </p>
                <p className="text-xs text-gray-600 font-semibold mt-1">All payment transactions</p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Total Amount Paid</p>
                <p className="text-3xl font-black text-emerald-700">
                  ₹{(activitySummary?.payments?.total_amount ?? 0).toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}
                </p>
                <p className="text-xs text-gray-600 font-semibold mt-1">Cumulative payment amount</p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Payment Status</p>
                <p className="text-lg font-black text-gray-900">
                  {activitySummary?.payments?.total_count > 0 ? "Active Payments" : "No Payments"}
                </p>
                <p className="text-xs text-gray-600 font-semibold mt-1">
                  {activitySummary?.payments?.renewals_count ?? 0} renewal payments included
                </p>
              </div>
            </div>
          </div>

          {/* Section 4: Membership Expiry Status */}
          <div className="mb-4 sm:mb-6 pb-4 sm:pb-6 border-b border-gray-200">
            <div className="flex items-center gap-2 mb-3 sm:mb-4">
              <Calendar className="h-4 w-4 sm:h-5 sm:w-5 text-[#87CEEB]" />
              <h3 className="text-base sm:text-lg font-black text-gray-900">Membership Expiry Status</h3>
            </div>
            <div className="bg-gradient-to-r from-orange-50 to-red-50 rounded-xl p-4 border border-orange-200">
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
                <div>
                  <p className="text-xs font-semibold text-gray-500 mb-1">Current Status</p>
                  <p className="text-lg font-black text-gray-900">
                    {(() => {
                      const expiry = activitySummary?.member?.membership_end || member.end_date || member.membership_end;
                      if (!expiry) return "No Expiry Set";
                      const expiryDate = new Date(expiry);
                      const today = new Date();
                      const diffTime = expiryDate.getTime() - today.getTime();
                      const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
                      if (diffDays < 0) return `Expired ${Math.abs(diffDays)} days ago`;
                      if (diffDays <= 7) return `Expiring in ${diffDays} days`;
                      return `Active (${diffDays} days remaining)`;
                    })()}
                  </p>
                </div>
                <div>
                  <p className="text-xs font-semibold text-gray-500 mb-1">Expiry Date</p>
                  <p className="text-lg font-black text-gray-900">
                    {activitySummary?.member?.membership_end
                      ? format(new Date(activitySummary.member.membership_end), "MMM dd, yyyy")
                      : member.end_date || member.membership_end
                      ? format(new Date(member.end_date || member.membership_end), "MMM dd, yyyy")
                      : "N/A"}
                  </p>
                </div>
              </div>
            </div>
          </div>

          {/* Section 5: PT Sessions Booked */}
          <div className="mb-4 sm:mb-6 pb-4 sm:pb-6 border-b border-gray-200">
            <div className="flex items-center gap-2 mb-3 sm:mb-4">
              <Dumbbell className="h-4 w-4 sm:h-5 sm:w-5 text-[#87CEEB]" />
              <h3 className="text-base sm:text-lg font-black text-gray-900">Personal Training Sessions</h3>
            </div>
            <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
              <p className="text-3xl font-black text-gray-900 mb-1">
                {activitySummary?.pt_sessions?.count ?? 0}
              </p>
              <p className="text-sm text-gray-600 font-semibold">Total PT sessions booked</p>
            </div>
          </div>

          {/* Section 6: Swimming Sessions Booked */}
          <div className="mb-4 sm:mb-6 pb-4 sm:pb-6 border-b border-gray-200">
            <div className="flex items-center gap-2 mb-3 sm:mb-4">
              <Waves className="h-4 w-4 sm:h-5 sm:w-5 text-[#87CEEB]" />
              <h3 className="text-base sm:text-lg font-black text-gray-900">Swimming Sessions</h3>
            </div>
            <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
              <p className="text-3xl font-black text-gray-900 mb-1">
                {activitySummary?.swimming_sessions?.count ?? 0}
              </p>
              <p className="text-sm text-gray-600 font-semibold">Total swimming sessions booked</p>
            </div>
          </div>

          {/* Section 7: BC Report Booking & Last BC Done */}
          <div className="mb-4 sm:mb-6 pb-4 sm:pb-6 border-b border-gray-200">
            <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3 sm:gap-0 mb-3 sm:mb-4">
              <div className="flex items-center gap-2">
                <ClipboardCheck className="h-4 w-4 sm:h-5 sm:w-5 text-[#87CEEB]" />
                <h3 className="text-base sm:text-lg font-black text-gray-900">Body Composition (BC) Reports</h3>
              </div>
              {inbodyMeasurements.length > 0 && (
                <Link
                  href={`/nutritionist/bc-reports?member=${params.id}`}
                  className="text-sm font-bold text-[#87CEEB] hover:underline flex items-center gap-1"
                >
                  View All Measurements
                  <Activity className="h-4 w-4" />
                </Link>
              )}
            </div>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Total InBody Measurements</p>
                <p className="text-3xl font-black text-gray-900">
                  {inbodyMeasurements.length > 0 ? inbodyMeasurements.length : (activitySummary?.bc_reports?.count ?? 0)}
                </p>
                <p className="text-sm text-gray-600 font-semibold mt-1">
                  {inbodyMeasurements.length > 0 ? "InBody measurements recorded" : "Number of BC reports completed"}
                </p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Last BC Date</p>
                <p className="text-lg font-black text-gray-900">
                  {inbodyMeasurements.length > 0 && inbodyMeasurements[0]?.measurement_date
                    ? format(new Date(inbodyMeasurements[0].measurement_date), "MMM dd, yyyy")
                    : activitySummary?.bc_reports?.last_bc_date
                    ? format(new Date(activitySummary.bc_reports.last_bc_date), "MMM dd, yyyy")
                    : "N/A"}
                </p>
                <p className="text-sm text-gray-600 font-semibold mt-1">Most recent BC report date</p>
              </div>
            </div>
          </div>

          {/* Section 8: Membership Freezes */}
          <div className="mb-4 sm:mb-6 pb-4 sm:pb-6 border-b border-gray-200">
            <div className="flex items-center gap-2 mb-3 sm:mb-4">
              <Snowflake className="h-4 w-4 sm:h-5 sm:w-5 text-[#87CEEB]" />
              <h3 className="text-base sm:text-lg font-black text-gray-900">Membership Freezes</h3>
            </div>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Active Freezes</p>
                <p className="text-3xl font-black text-blue-700">
                  {activitySummary?.freezes?.active ?? 0}
                </p>
                <p className="text-sm text-gray-600 font-semibold mt-1">Currently active membership freezes</p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Total Freezes</p>
                <p className="text-3xl font-black text-gray-900">
                  {activitySummary?.freezes?.total ?? 0}
                </p>
                <p className="text-sm text-gray-600 font-semibold mt-1">All-time freeze count</p>
              </div>
            </div>
          </div>

          {/* Section 9: Attendance Stats (Month-wise) */}
          <div className="mb-6">
            <div className="flex items-center gap-2 mb-3 sm:mb-4">
              <TrendingUp className="h-4 w-4 sm:h-5 sm:w-5 text-[#87CEEB]" />
              <h3 className="text-base sm:text-lg font-black text-gray-900">Monthly Attendance Statistics</h3>
            </div>
            <div className="bg-white/50 rounded-xl p-4 border border-gray-100 mb-4">
              <p className="text-xs font-semibold text-gray-500 mb-1">Total Attendance</p>
              <p className="text-3xl font-black text-gray-900">
                {activitySummary?.attendance?.total ?? 0}
              </p>
              <p className="text-sm text-gray-600 font-semibold mt-1">All-time gym visits</p>
            </div>
            {activitySummary?.attendance?.monthly && Object.keys(activitySummary.attendance.monthly).length > 0 ? (
              <div>
                <p className="text-xs font-semibold text-gray-500 mb-3">Month-wise Breakdown</p>
                <div className="flex items-end gap-2 overflow-x-auto pb-2">
                  {Object.entries(activitySummary.attendance.monthly).map(
                    ([month, count]: [string, any]) => (
                      <div key={month} className="flex flex-col items-center min-w-[50px]">
                        <div
                          className="w-8 rounded-t-lg bg-gradient-to-t from-[#87CEEB] to-[#5FB8E8] transition-all hover:opacity-80"
                          style={{
                            height: `${Math.min(150, Math.max(20, 10 * Number(count || 0)))}px`,
                          }}
                          title={`${month}: ${count} visits`}
                        />
                        <span className="mt-2 text-[10px] font-bold text-gray-700 text-center">
                          {new Date(month).toLocaleDateString('en-US', { month: 'short', year: '2-digit' })}
                        </span>
                        <span className="mt-1 text-xs font-black text-[#87CEEB]">{count || 0}</span>
                      </div>
                    )
                  )}
                </div>
              </div>
            ) : (
              <div className="bg-gray-50 rounded-xl p-6 border border-gray-200 text-center">
                <p className="text-sm text-gray-500 font-semibold">No attendance data available yet</p>
              </div>
            )}
          </div>

          {/* Section 10: Emergency Contact Information */}
          <div className="mb-4 sm:mb-6 pb-4 sm:pb-6 border-b border-gray-200">
            <div className="flex items-center gap-2 mb-3 sm:mb-4">
              <AlertCircle className="h-4 w-4 sm:h-5 sm:w-5 text-[#87CEEB]" />
              <h3 className="text-base sm:text-lg font-black text-gray-900">Emergency Contact</h3>
            </div>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Emergency Contact Name</p>
                <p className="text-lg font-black text-gray-900">{member.emergency_contact || member.emergencyContactName || "N/A"}</p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Emergency Contact Phone</p>
                <p className="text-lg font-black text-gray-900">{member.emergency_phone || member.emergencyContactPhone || "N/A"}</p>
              </div>
            </div>
          </div>

          {/* Section 11: Fitness Goals & Health Information */}
          <div className="mb-4 sm:mb-6 pb-4 sm:pb-6 border-b border-gray-200">
            <div className="flex items-center gap-2 mb-3 sm:mb-4">
              <Target className="h-4 w-4 sm:h-5 sm:w-5 text-[#87CEEB]" />
              <h3 className="text-base sm:text-lg font-black text-gray-900">Fitness Goals & Health Information</h3>
            </div>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-2">Fitness Goals</p>
                {member.documents?.fitness_goals || member.registration_form_data?.fitness_goals ? (
                  <div className="flex flex-wrap gap-2">
                    {(Array.isArray(member.documents?.fitness_goals) ? member.documents.fitness_goals : 
                      Array.isArray(member.registration_form_data?.fitness_goals) ? member.registration_form_data.fitness_goals :
                      typeof member.documents?.fitness_goals === 'object' ? Object.values(member.documents.fitness_goals) :
                      typeof member.registration_form_data?.fitness_goals === 'object' ? Object.values(member.registration_form_data.fitness_goals) :
                      []).map((goal: any, idx: number) => (
                      <span key={idx} className="px-3 py-1 bg-blue-100 text-blue-700 rounded-full text-xs font-bold">
                        {goal}
                      </span>
                    ))}
                  </div>
                ) : (
                  <p className="text-sm text-gray-500 font-semibold">No fitness goals recorded</p>
                )}
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-2">Workout Frequency</p>
                <p className="text-lg font-black text-gray-900">
                  {member.documents?.workout_frequency || member.registration_form_data?.workout_frequency || "N/A"}
                </p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-2">Medical Conditions</p>
                <p className="text-sm font-bold text-gray-900">
                  {member.documents?.medical_conditions || member.documents?.ailments || member.registration_form_data?.medical_conditions || member.registration_form_data?.ailments || "None recorded"}
                </p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-2">Medications</p>
                <p className="text-sm font-bold text-gray-900">
                  {member.documents?.medications || member.registration_form_data?.medications || "None recorded"}
                </p>
              </div>
              {member.fitness_journey_5_year && (
                <div className="md:col-span-2 bg-gradient-to-r from-purple-50 to-pink-50 rounded-xl p-4 border border-purple-200">
                  <div className="flex items-center gap-2 mb-2">
                    <Star className="h-5 w-5 text-purple-600" />
                    <p className="text-sm font-black text-purple-900">5-Year Fitness Journey Plan</p>
                  </div>
                  <p className="text-xs text-gray-600 font-semibold mb-2">Member has enrolled in the 5-Year Fitness Journey Plan</p>
                  {member.fitness_journey_includes && member.fitness_journey_includes.length > 0 && (
                    <div className="mb-2">
                      <p className="text-xs font-semibold text-gray-700 mb-1">Includes:</p>
                      <div className="flex flex-wrap gap-2">
                        {member.fitness_journey_includes.map((item: string, idx: number) => (
                          <span key={idx} className="px-2 py-1 bg-purple-100 text-purple-700 rounded-full text-xs font-bold">
                            {item}
                          </span>
                        ))}
                      </div>
                    </div>
                  )}
                  {member.fitness_journey_excludes && member.fitness_journey_excludes.length > 0 && (
                    <div>
                      <p className="text-xs font-semibold text-gray-700 mb-1">Excludes:</p>
                      <div className="flex flex-wrap gap-2">
                        {member.fitness_journey_excludes.map((item: string, idx: number) => (
                          <span key={idx} className="px-2 py-1 bg-gray-100 text-gray-700 rounded-full text-xs font-bold">
                            {item}
                          </span>
                        ))}
                      </div>
                    </div>
                  )}
                </div>
              )}
            </div>
          </div>

          {/* Section 12: Assigned Trainers & Nutritionists */}
          <div className="mb-4 sm:mb-6 pb-4 sm:pb-6 border-b border-gray-200">
            <div className="flex items-center gap-2 mb-3 sm:mb-4">
              <Users className="h-4 w-4 sm:h-5 sm:w-5 text-[#87CEEB]" />
              <h3 className="text-base sm:text-lg font-black text-gray-900">Assigned Trainers & Nutritionists</h3>
            </div>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Personal Trainer</p>
                <p className="text-lg font-black text-gray-900">
                  {member.trainer_id ? "Assigned (ID: " + member.trainer_id.slice(0, 8) + "...)" : "Not Assigned"}
                </p>
                <p className="text-xs text-gray-600 font-semibold mt-1">
                  {member.trainer_id ? "Trainer assigned to member" : "No trainer currently assigned"}
                </p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Nutritionist</p>
                <p className="text-lg font-black text-gray-900">Check Assignments</p>
                <p className="text-xs text-gray-600 font-semibold mt-1">Nutritionist assignments can be viewed in member management</p>
              </div>
            </div>
          </div>

          {/* Section 13: Enquiry History */}
          {member.enquiry_id && (
            <div className="mb-4 sm:mb-6 pb-4 sm:pb-6 border-b border-gray-200">
              <div className="flex items-center gap-2 mb-3 sm:mb-4">
                <UserPlus className="h-4 w-4 sm:h-5 sm:w-5 text-[#87CEEB]" />
                <h3 className="text-base sm:text-lg font-black text-gray-900">Enquiry History</h3>
              </div>
              <div className="bg-gradient-to-r from-green-50 to-emerald-50 rounded-xl p-4 border border-green-200">
                <p className="text-xs font-semibold text-gray-500 mb-1">Source</p>
                <p className="text-lg font-black text-gray-900">
                  Member was converted from an enquiry
                </p>
                <p className="text-xs text-gray-600 font-semibold mt-1">
                  Enquiry ID: {member.enquiry_id}
                </p>
                <p className="text-xs text-gray-600 font-semibold">
                  Registration Source: {member.registration_source || "Enquiry"}
                </p>
              </div>
            </div>
          )}

          {/* Section 14: Progress Tracking */}
          <div className="mb-4 sm:mb-6 pb-4 sm:pb-6 border-b border-gray-200">
            <div className="flex items-center gap-2 mb-3 sm:mb-4">
              <FileCheck className="h-4 w-4 sm:h-5 sm:w-5 text-[#87CEEB]" />
              <h3 className="text-base sm:text-lg font-black text-gray-900">Progress Tracking</h3>
            </div>
            <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 gap-3 sm:gap-4">
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Progress Cards</p>
                <p className="text-2xl font-black text-gray-900">View Cards</p>
                <p className="text-xs text-gray-600 font-semibold mt-1">Body measurements & progress history</p>
                <button
                  onClick={() => router.push(`/pt-manager/progress-card?member_id=${member.id || member._id}`)}
                  className="mt-2 text-xs text-[#87CEEB] font-bold hover:underline"
                >
                  View Progress Cards →
                </button>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Fitness Schedules</p>
                <p className="text-2xl font-black text-gray-900">View Schedules</p>
                <p className="text-xs text-gray-600 font-semibold mt-1">Workout routines & schedules</p>
                <button
                  onClick={() => router.push(`/pt-manager/fitness-scheduler?member_id=${member.id || member._id}`)}
                  className="mt-2 text-xs text-[#87CEEB] font-bold hover:underline"
                >
                  View Schedules →
                </button>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">PT Record Cards</p>
                <p className="text-2xl font-black text-gray-900">View Records</p>
                <p className="text-xs text-gray-600 font-semibold mt-1">Personal training records</p>
                <button
                  onClick={() => router.push(`/front-desk/pt-record-card?member_id=${member.id || member._id}`)}
                  className="mt-2 text-xs text-[#87CEEB] font-bold hover:underline"
                >
                  View PT Records →
                </button>
              </div>
            </div>
          </div>

          {/* Section 15: Member Notes */}
          {member.notes && (
            <div className="mb-4 sm:mb-6 pb-4 sm:pb-6 border-b border-gray-200">
              <div className="flex items-center gap-2 mb-3 sm:mb-4">
                <FileText className="h-4 w-4 sm:h-5 sm:w-5 text-[#87CEEB]" />
                <h3 className="text-base sm:text-lg font-black text-gray-900">Member Notes</h3>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-sm text-gray-900 font-semibold whitespace-pre-wrap">{member.notes}</p>
              </div>
            </div>
          )}

          {/* Section 16: Additional Information */}
          <div className="mb-6">
            <div className="flex items-center gap-2 mb-4">
              <Award className="h-5 w-5 text-[#87CEEB]" />
              <h3 className="text-lg font-black text-gray-900">Additional Information</h3>
            </div>
            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Member Code</p>
                <p className="text-lg font-black text-gray-900">{member.memberCode || member.member_code || "N/A"}</p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Serial Number</p>
                <p className="text-lg font-black text-gray-900">{member.sr_no || "N/A"}</p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Membership ID</p>
                <p className="text-lg font-black text-gray-900">{member.membership_id || "N/A"}</p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Payment Plan</p>
                <p className="text-lg font-black text-gray-900">{member.payment_plan || "N/A"}</p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Last Payment Date</p>
                <p className="text-sm font-bold text-gray-900">
                  {member.last_payment_date
                    ? format(new Date(member.last_payment_date), "MMM dd, yyyy")
                    : activitySummary?.payments?.total_count > 0
                    ? "See payments section"
                    : "N/A"}
                </p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Next Payment Date</p>
                <p className="text-sm font-bold text-gray-900">
                  {member.next_payment_date
                    ? format(new Date(member.next_payment_date), "MMM dd, yyyy")
                    : "N/A"}
                </p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Profile Picture</p>
                <p className="text-sm font-bold text-gray-900">{member.profile_picture ? "Uploaded" : "Not Uploaded"}</p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">ID Proof</p>
                <p className="text-sm font-bold text-gray-900">{member.id_proof ? "Uploaded" : "Not Uploaded"}</p>
              </div>
              <div className="bg-white/50 rounded-xl p-4 border border-gray-100">
                <p className="text-xs font-semibold text-gray-500 mb-1">Tags</p>
                <div className="flex flex-wrap gap-2">
                  {member.tags && member.tags.length > 0 ? (
                    member.tags.map((tag: string, idx: number) => (
                      <span key={idx} className="px-2 py-1 bg-blue-100 text-blue-700 rounded-full text-xs font-bold">
                        {tag}
                      </span>
                    ))
                  ) : (
                    <p className="text-sm text-gray-500 font-semibold">No tags</p>
                  )}
                </div>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* InBody Measurements Section */}
      {inbodyMeasurements.length > 0 && (
            <div className="mb-4 sm:mb-6 pb-4 sm:pb-6 border-b border-gray-200">
          <div className="flex items-center justify-between mb-4">
            <div className="flex items-center gap-2">
              <Activity className="h-5 w-5 text-[#87CEEB]" />
              <h3 className="text-lg font-black text-gray-900">InBody Measurements</h3>
            </div>
            <Link
              href={`/nutritionist/bc-reports?member=${params.id}`}
              className="text-sm font-bold text-[#87CEEB] hover:underline flex items-center gap-1"
            >
              View All
              <Activity className="h-4 w-4" />
            </Link>
          </div>
          <div className="space-y-3">
            {inbodyMeasurements.slice(0, 5).map((measurement: any) => (
              <div key={measurement.id} className="glass-card-subtle p-4 border border-gray-200/50">
                <div className="flex items-center justify-between">
                  <div className="flex-1">
                    <div className="flex items-center gap-3 mb-2">
                      <div className="w-10 h-10 rounded-lg bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center">
                        <Activity className="h-5 w-5 text-white" />
                      </div>
                      <div>
                        <p className="font-black text-gray-900">
                          {format(new Date(measurement.measurement_date), "MMM dd, yyyy HH:mm")}
                        </p>
                        <div className="flex flex-wrap items-center gap-x-4 gap-y-1 mt-1 text-xs text-gray-600 font-semibold">
                          {measurement.weight && <span>Weight: {parseFloat(String(measurement.weight)).toFixed(1)} kg</span>}
                          {measurement.bmi && <span>BMI: {parseFloat(String(measurement.bmi)).toFixed(1)}</span>}
                          {measurement.body_fat_percentage && <span>Body Fat: {parseFloat(String(measurement.body_fat_percentage)).toFixed(1)}%</span>}
                          {measurement.muscle_mass && <span>Muscle: {parseFloat(String(measurement.muscle_mass)).toFixed(1)} kg</span>}
                        </div>
                      </div>
                    </div>
                    {measurement.needs_review && (
                      <span className="inline-block px-2 py-0.5 bg-yellow-100 text-yellow-800 text-xs font-bold rounded">Needs Review</span>
                    )}
                    {measurement.is_temp_data && (
                      <span className="inline-block ml-2 px-2 py-0.5 bg-orange-100 text-orange-800 text-xs font-bold rounded">Temp Data</span>
                    )}
                  </div>
                  <Link
                    href={`/nutritionist/bc-reports/${measurement.id}`}
                    className="px-3 py-1.5 bg-gray-100 hover:bg-gray-200 text-gray-700 rounded-lg font-bold text-xs transition-colors whitespace-nowrap"
                  >
                    View Details
                  </Link>
                </div>
              </div>
            ))}
          </div>
          {inbodyMeasurements.length > 5 && (
            <div className="mt-4 text-center">
              <Link
                href={`/nutritionist/bc-reports?member=${params.id}`}
                className="text-sm font-bold text-[#87CEEB] hover:underline"
              >
                View all {inbodyMeasurements.length} measurements →
              </Link>
            </div>
          )}
        </div>
      )}
    </div>
  )
}
