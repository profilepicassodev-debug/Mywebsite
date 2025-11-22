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
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-4xl mx-auto">
        <h1 className="text-3xl font-bold mb-8">My Profile</h1>

        <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
          <div className="lg:col-span-1">
            <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6 text-center">
              <div className="w-32 h-32 bg-blue-100 rounded-full mx-auto mb-4 flex items-center justify-center">
                <User size={64} className="text-blue-600" />
              </div>
              <h2 className="text-2xl font-bold mb-2">{profile.name || "Trainer Name"}</h2>
              <p className="text-gray-600 mb-4">{profile.specialization || "Specialization"}</p>
              <button className="w-full px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 flex items-center justify-center gap-2">
                <Edit size={16} />
                Edit Profile
              </button>
            </div>

            <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6 mt-6">
              <h3 className="font-semibold mb-4">Quick Stats</h3>
              <div className="space-y-3">
                <StatItem icon={<Target />} label="Active PT" value={profile.activePT} />
                <StatItem icon={<Award />} label="Monthly Target" value={profile.monthlyTarget} />
                <StatItem icon={<Calendar />} label="Achieved" value={profile.achieved} />
              </div>
            </div>
          </div>

          <div className="lg:col-span-2 space-y-6">
            <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
              <h3 className="text-xl font-semibold mb-4">Personal Information</h3>
              <div className="grid grid-cols-2 gap-4">
                <InfoField label="Email" value={profile.email || "email@example.com"} />
                <InfoField label="Phone" value={profile.phone || "+91 1234567890"} />
                <InfoField label="Experience" value={profile.experience || "5 years"} />
                <InfoField label="Certifications" value={profile.certifications || "ACE, NASM"} />
              </div>
            </div>

            <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
              <h3 className="text-xl font-semibold mb-4">Bio</h3>
              <p className="text-gray-600">
                {profile.bio || "Passionate fitness trainer dedicated to helping clients achieve their fitness goals through personalized training programs and nutritional guidance."}
              </p>
            </div>

            <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
              <h3 className="text-xl font-semibold mb-4">Performance</h3>
              <div className="space-y-4">
                <div>
                  <div className="flex justify-between mb-2">
                    <span>Monthly Target Progress</span>
                    <span className="font-semibold">{profile.achieved}/{profile.monthlyTarget}</span>
                  </div>
                  <div className="w-full bg-gray-200 rounded-full h-4">
                    <div className="bg-green-500 h-4 rounded-full" style={{ width: `${(profile.achieved / profile.monthlyTarget) * 100}%` }}></div>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}

function StatItem({ icon, label, value }: any) {
  return (
    <div className="flex items-center justify-between p-3 bg-gray-50 dark:bg-gray-700 rounded-lg">
      <div className="flex items-center gap-2">
        <div className="text-blue-600">{icon}</div>
        <span className="text-sm">{label}</span>
      </div>
      <span className="font-bold">{value}</span>
    </div>
  )
}

function InfoField({ label, value }: any) {
  return (
    <div>
      <label className="block text-sm font-medium text-gray-600 mb-1">{label}</label>
      <p className="font-semibold">{value}</p>
    </div>
  )
}
