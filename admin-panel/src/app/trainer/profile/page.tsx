"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { trainerApi } from "@/lib/services/api.service"
import { User, Award, Calendar, Target, Edit } from "lucide-react"

export default function TrainerProfilePage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [profile, setProfile] = useState({
    name: "",
    email: "",
    phone: "",
    specialization: "",
    experience: "",
    certifications: "",
    bio: "",
    activePT: 0,
    monthlyTarget: 0,
    achieved: 0
  })

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "trainer") {
      router.push("/login")
      return
    }
    fetchProfile()
  }, [session, status, router])

  const fetchProfile = async () => {
    try {
      const response = await trainerApi.getProfile()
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
          activePT: profileData.activePT || profileData.active_pt || 0,
          monthlyTarget: profileData.monthlyTarget || profileData.monthly_target || 0,
          achieved: profileData.achieved || 0,
        })
      }
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch profile")
    }
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">My Profile</h1>
        <p className="text-base text-gray-600 font-semibold">View and manage your trainer profile</p>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Profile Card */}
        <div className="lg:col-span-1">
          <div className="glass-card-premium p-6 text-center">
            <div className="w-32 h-32 bg-gradient-to-br from-[#87CEEB]/20 to-[#5FB8E8]/20 rounded-full mx-auto mb-4 flex items-center justify-center border-2 border-[#87CEEB]/30">
              <User size={64} className="text-[#87CEEB]" />
            </div>
            <h2 className="text-2xl font-black text-gray-900 mb-2">{profile.name || "Trainer Name"}</h2>
            <p className="text-gray-600 font-semibold mb-4">{profile.specialization || "Specialization"}</p>
            <button className="btn-glass-primary w-full font-bold flex items-center justify-center">
              <Edit size={16} className="mr-2" />
              Edit Profile
            </button>
          </div>

          {/* Quick Stats */}
          <div className="glass-card-premium p-6 mt-6">
            <h3 className="font-black text-gray-900 mb-4">Quick Stats</h3>
            <div className="space-y-3">
              <StatItem icon={Target} label="Active PT" value={profile.activePT} />
              <StatItem icon={Award} label="Monthly Target" value={profile.monthlyTarget} />
              <StatItem icon={Calendar} label="Achieved" value={profile.achieved} />
            </div>
          </div>
        </div>

        {/* Personal Information & Bio */}
        <div className="lg:col-span-2 space-y-6">
          <div className="glass-card-premium p-6">
            <h3 className="text-xl font-black text-gray-900 mb-4">Personal Information</h3>
            <div className="grid grid-cols-2 gap-4">
              <InfoField label="Email" value={profile.email || "email@example.com"} />
              <InfoField label="Phone" value={profile.phone || "+91 1234567890"} />
              <InfoField label="Experience" value={profile.experience || "5 years"} />
              <InfoField label="Certifications" value={profile.certifications || "ACE, NASM"} />
            </div>
          </div>

          <div className="glass-card-premium p-6">
            <h3 className="text-xl font-black text-gray-900 mb-4">Bio</h3>
            <p className="text-gray-600 font-semibold">
              {profile.bio || "Passionate fitness trainer dedicated to helping clients achieve their fitness goals through personalized training programs and nutritional guidance."}
            </p>
          </div>

          <div className="glass-card-premium p-6">
            <h3 className="text-xl font-black text-gray-900 mb-4">Performance</h3>
            <div>
              <div className="flex justify-between items-center mb-2">
                <span className="text-sm font-bold text-gray-600">Monthly Target Progress</span>
                <span className="text-sm font-black text-gray-900">{profile.achieved}/{profile.monthlyTarget}</span>
              </div>
              <div className="glass-card-premium p-1">
                <div className="h-4 rounded-xl bg-gradient-to-r from-[#10B981] to-[#059669] transition-all" style={{ width: `${Math.min((profile.achieved / profile.monthlyTarget) * 100, 100)}%` }}></div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}

function StatItem({ icon: Icon, label, value }: any) {
  return (
    <div className="glass-card-premium p-3 flex items-center justify-between">
      <div className="flex items-center gap-2">
        <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #87CEEB30 0%, #87CEEB20 100%)', border: '1px solid #87CEEB30' }}>
          <Icon className="h-4 w-4 text-[#87CEEB]" />
        </div>
        <span className="text-sm font-bold text-gray-900">{label}</span>
      </div>
      <span className="font-black text-gray-900">{value}</span>
    </div>
  )
}

function InfoField({ label, value }: any) {
  return (
    <div>
      <label className="block text-sm font-bold text-gray-600 mb-1">{label}</label>
      <p className="font-black text-gray-900">{value}</p>
    </div>
  )
}
