"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { ptManagerApi } from "@/lib/services/api.service"
import { useLocation } from "@/contexts/LocationContext"
import { User, Award, Calendar, Target, Edit, MapPin } from "lucide-react"

export default function PTManagerProfilePage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const { userLocationName } = useLocation()
  const [profile, setProfile] = useState({
    name: "",
    email: "",
    phone: "",
    specialization: "",
    experience: "",
    certifications: "",
    bio: "",
  })
  const [editing, setEditing] = useState(false)
  const [saving, setSaving] = useState(false)

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['pt_manager', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchProfile()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [session, status, router])

  const fetchProfile = async () => {
    try {
      const userLocationId = session?.user?.location_id
      const locationParams = userLocationId ? { location_id: userLocationId } : {}
      const response = await ptManagerApi.getProfile(locationParams)
      const profileData = response?.data || response
      if (profileData) {
        setProfile({
          name: profileData.name || session?.user?.name || "",
          email: profileData.email || session?.user?.email || "",
          phone: profileData.phone || "",
          specialization: profileData.specialization || "",
          experience: profileData.experience || "",
          certifications: profileData.certifications || "",
          bio: profileData.bio || "",
        })
      }
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch profile")
    }
  }

  const handleSave = async () => {
    try {
      setSaving(true)
      await ptManagerApi.updateProfile(profile)
      toast.success("Profile updated successfully")
      setEditing(false)
      fetchProfile()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to update profile")
    } finally {
      setSaving(false)
    }
  }

  return (
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6">
      {/* Header */}
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-3 sm:gap-4 mb-2">
          <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 flex-1 min-w-0">
            <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">My Profile</h1>
            {userLocationName && (
              <span className="glass-badge flex items-center gap-1.5 px-2 sm:px-3 py-1 rounded-lg sm:rounded-full text-xs sm:text-sm font-bold w-fit">
                <MapPin size={12} className="sm:hidden text-gray-600" />
                <MapPin size={14} className="hidden sm:block text-gray-600" />
                <span className="text-gray-900 truncate">{userLocationName}</span>
              </span>
            )}
          </div>
          {!editing ? (
            <button
              onClick={() => setEditing(true)}
              className="btn-glass-premium flex items-center justify-center gap-1.5 sm:gap-2 px-4 sm:px-6 py-2 sm:py-3 rounded-lg sm:rounded-xl font-bold text-gray-900 hover:scale-105 transition-transform text-xs sm:text-sm w-full sm:w-auto"
            >
              <Edit size={16} className="sm:hidden" />
              <Edit size={18} className="hidden sm:block" />
              <span>Edit Profile</span>
            </button>
          ) : (
            <div className="flex flex-col sm:flex-row gap-2 sm:gap-3 w-full sm:w-auto">
              <button
                onClick={() => {
                  setEditing(false)
                  fetchProfile()
                }}
                className="px-4 sm:px-6 py-2 sm:py-3 rounded-lg sm:rounded-xl border-2 border-white/60 bg-white/20 text-gray-700 font-bold hover:bg-white/30 transition-colors text-xs sm:text-sm order-2 sm:order-1"
              >
                Cancel
              </button>
              <button
                onClick={handleSave}
                disabled={saving}
                className="px-4 sm:px-6 py-2 sm:py-3 rounded-lg sm:rounded-xl bg-[#87CEEB] text-gray-900 font-bold hover:bg-[#87CEEB]/80 transition-colors disabled:opacity-50 text-xs sm:text-sm order-1 sm:order-2"
              >
                {saving ? "Saving..." : "Save Changes"}
              </button>
            </div>
          )}
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">View and manage your PT Manager profile</p>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-4 sm:gap-6">
        {/* Profile Card */}
        <div className="lg:col-span-1">
          <div className="glass-card-premium p-4 sm:p-6 text-center">
            <div className="w-24 h-24 sm:w-32 sm:h-32 bg-gradient-to-br from-[#87CEEB]/20 to-[#5FB8E8]/20 rounded-full mx-auto mb-3 sm:mb-4 flex items-center justify-center border-2 border-[#87CEEB]/30">
              <User size={48} className="sm:hidden text-[#87CEEB]" />
              <User size={64} className="hidden sm:block text-[#87CEEB]" />
            </div>
            <h2 className="text-xl sm:text-2xl font-black text-gray-900 mb-1 sm:mb-2 truncate break-words">{profile.name || "PT Manager"}</h2>
            <p className="text-xs sm:text-sm text-gray-600 font-semibold mb-3 sm:mb-4 truncate break-words">{profile.specialization || "PT Manager"}</p>
          </div>
        </div>

        {/* Personal Information */}
        <div className="lg:col-span-2 space-y-4 sm:space-y-6">
          <div className="glass-card-premium p-4 sm:p-6">
            <h3 className="text-lg sm:text-xl font-black text-gray-900 mb-3 sm:mb-4">Personal Information</h3>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
              {editing ? (
                <>
                  <div>
                    <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Name</label>
                    <input
                      type="text"
                      value={profile.name}
                      onChange={(e) => setProfile({ ...profile, name: e.target.value })}
                      className="w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl border-2 border-white/60 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium text-gray-900 text-sm sm:text-base"
                    />
                  </div>
                  <div>
                    <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Email</label>
                    <input
                      type="email"
                      value={profile.email}
                      onChange={(e) => setProfile({ ...profile, email: e.target.value })}
                      className="w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl border-2 border-white/60 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium text-gray-900 text-sm sm:text-base"
                    />
                  </div>
                  <div>
                    <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Phone</label>
                    <input
                      type="tel"
                      value={profile.phone}
                      onChange={(e) => setProfile({ ...profile, phone: e.target.value })}
                      className="w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl border-2 border-white/60 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium text-gray-900 text-sm sm:text-base"
                    />
                  </div>
                  <div>
                    <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Specialization</label>
                    <input
                      type="text"
                      value={profile.specialization}
                      onChange={(e) => setProfile({ ...profile, specialization: e.target.value })}
                      className="w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl border-2 border-white/60 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium text-gray-900 text-sm sm:text-base"
                    />
                  </div>
                  <div>
                    <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Experience</label>
                    <input
                      type="text"
                      value={profile.experience}
                      onChange={(e) => setProfile({ ...profile, experience: e.target.value })}
                      className="w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl border-2 border-white/60 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium text-gray-900 text-sm sm:text-base"
                    />
                  </div>
                  <div>
                    <label className="block text-xs sm:text-sm font-bold text-gray-900 mb-1.5 sm:mb-2">Certifications</label>
                    <input
                      type="text"
                      value={profile.certifications}
                      onChange={(e) => setProfile({ ...profile, certifications: e.target.value })}
                      className="w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl border-2 border-white/60 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium text-gray-900 text-sm sm:text-base"
                    />
                  </div>
                </>
              ) : (
                <>
                  <InfoField label="Email" value={profile.email || "email@example.com"} />
                  <InfoField label="Phone" value={profile.phone || "+91 1234567890"} />
                  <InfoField label="Experience" value={profile.experience || "N/A"} />
                  <InfoField label="Certifications" value={profile.certifications || "N/A"} />
                </>
              )}
            </div>
          </div>

          <div className="glass-card-premium p-4 sm:p-6">
            <h3 className="text-lg sm:text-xl font-black text-gray-900 mb-3 sm:mb-4">Bio</h3>
            {editing ? (
              <textarea
                value={profile.bio}
                onChange={(e) => setProfile({ ...profile, bio: e.target.value })}
                rows={4}
                className="w-full px-3 sm:px-4 py-2 sm:py-2.5 rounded-lg sm:rounded-xl border-2 border-white/60 bg-white/50 focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium text-gray-900 text-sm sm:text-base"
                placeholder="Enter your bio..."
              />
            ) : (
              <p className="text-sm sm:text-base text-gray-600 font-semibold break-words">
                {profile.bio || "PT Manager dedicated to overseeing personal training operations and ensuring quality service delivery."}
              </p>
            )}
          </div>
        </div>
      </div>
    </div>
  )
}

function InfoField({ label, value }: any) {
  return (
    <div>
      <label className="block text-xs sm:text-sm font-bold text-gray-600 mb-1">{label}</label>
      <p className="font-black text-gray-900 text-sm sm:text-base break-words truncate">{value}</p>
    </div>
  )
}
