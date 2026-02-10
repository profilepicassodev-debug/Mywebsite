"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { settingsApi } from "@/lib/services/api.service"
import { Save, Building, Bell, Shield, Palette } from "lucide-react"

export default function SettingsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [settings, setSettings] = useState({
    gymName: "TheXL Gym",
    email: "info@thexlgym.com",
    phone: "+91 1234567890",
    address: "123 Fitness Street, City",
    currency: "INR",
    timezone: "Asia/Kolkata",
    emailNotifications: true,
    smsNotifications: true,
    membershipReminders: true,
    birthdayWishes: true
  })
  const [loading, setLoading] = useState(true)
  const hasCheckedRef = useRef(false)
  const hasFetchedRef = useRef(false)

  useEffect(() => {
    if (status === "loading") {
      hasCheckedRef.current = false
      return
    }
    
    if (hasCheckedRef.current && status === "authenticated") {
      return
    }
    
    const allowedRoles = ['admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      if (!hasCheckedRef.current) {
        hasCheckedRef.current = true
        router.push("/login")
      }
      return
    }
    
    if (status === "authenticated" && !hasFetchedRef.current) {
      hasCheckedRef.current = true
      hasFetchedRef.current = true
      fetchSettings()
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status])

  const fetchSettings = async () => {
    try {
      setLoading(true)
      const response = await settingsApi.get()
      const settingsData = response.data || response
      if (settingsData) {
        setSettings({
          gymName: settingsData.gymName || settingsData.gym_name || "TheXL Gym",
          email: settingsData.email || "info@thexlgym.com",
          phone: settingsData.phone || "+91 1234567890",
          address: settingsData.address || "123 Fitness Street, City",
          currency: settingsData.currency || "INR",
          timezone: settingsData.timezone || "Asia/Kolkata",
          emailNotifications: settingsData.emailNotifications !== undefined ? settingsData.emailNotifications : settingsData.email_notifications !== undefined ? settingsData.email_notifications : (settingsData.notifications?.email_enabled !== undefined ? settingsData.notifications.email_enabled : true),
          smsNotifications: settingsData.smsNotifications !== undefined ? settingsData.smsNotifications : settingsData.sms_notifications !== undefined ? settingsData.sms_notifications : (settingsData.notifications?.sms_enabled !== undefined ? settingsData.notifications.sms_enabled : false),
          membershipReminders: settingsData.membershipReminders !== undefined ? settingsData.membershipReminders : settingsData.membership_reminders !== undefined ? settingsData.membership_reminders : true,
          birthdayWishes: settingsData.birthdayWishes !== undefined ? settingsData.birthdayWishes : settingsData.birthday_wishes !== undefined ? settingsData.birthday_wishes : true,
        })
      }
    } catch (error: any) {
      console.error("Error fetching settings:", error)
      if (error?.response?.status !== 404 && error?.response?.status !== 401) {
        toast.error(error?.response?.data?.message || "Failed to fetch settings")
      }
    } finally {
      setLoading(false)
    }
  }

  const handleSave = async () => {
    try {
      await settingsApi.update(settings)
      toast.success("Settings saved successfully!")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to save settings")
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
    <div className="w-full  px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      {/* Header */}
      <div className="mb-4 sm:mb-8">
        <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">System Settings</h1>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">Configure your gym management system</p>
      </div>

      <div className="space-y-6">
        <SettingsSection icon={<Building />} title="Gym Information">
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <InputField label="Gym Name" value={settings.gymName} onChange={(v: string) => setSettings({...settings, gymName: v})} />
            <InputField label="Email" type="email" value={settings.email} onChange={(v: string) => setSettings({...settings, email: v})} />
            <InputField label="Phone" type="tel" value={settings.phone} onChange={(v: string) => setSettings({...settings, phone: v})} />
            <InputField label="Currency" value={settings.currency} onChange={(v: string) => setSettings({...settings, currency: v})} />
          </div>
          <InputField label="Address" value={settings.address} onChange={(v: string) => setSettings({...settings, address: v})} />
        </SettingsSection>

        <SettingsSection icon={<Bell />} title="Notifications">
          <div className="space-y-4">
            <SwitchField label="Email Notifications" checked={settings.emailNotifications} onChange={(v: boolean) => setSettings({...settings, emailNotifications: v})} />
            <SwitchField label="SMS Notifications" checked={settings.smsNotifications} onChange={(v: boolean) => setSettings({...settings, smsNotifications: v})} />
            <SwitchField label="Membership Reminders" checked={settings.membershipReminders} onChange={(v: boolean) => setSettings({...settings, membershipReminders: v})} />
            <SwitchField label="Birthday Wishes" checked={settings.birthdayWishes} onChange={(v: boolean) => setSettings({...settings, birthdayWishes: v})} />
          </div>
        </SettingsSection>

        <SettingsSection icon={<Shield />} title="Security">
          <div className="space-y-4">
            <button className="btn-glass-primary font-bold px-4 sm:px-6 py-2.5 sm:py-3 h-10 sm:h-12 w-full sm:w-auto text-sm sm:text-base">
              Change Password
            </button>
            <button className="btn-glass-premium font-bold px-4 sm:px-6 py-2.5 sm:py-3 h-10 sm:h-12 w-full sm:w-auto text-sm sm:text-base">
              Two-Factor Authentication
            </button>
          </div>
        </SettingsSection>

        <div className="flex justify-end">
          <button onClick={handleSave} className="btn-glass-primary font-bold flex items-center justify-center px-4 sm:px-6 py-2.5 sm:py-3 h-10 sm:h-12 w-full sm:w-auto text-sm sm:text-base">
            <Save size={18} className="mr-2 h-4 w-4 sm:h-5 sm:w-5" />
            Save Settings
          </button>
        </div>
      </div>
    </div>
  )
}

function SettingsSection({ icon, title, children }: any) {
  return (
    <div className="glass-card-premium p-4 sm:p-6 rounded-2xl border-2 border-white/60">
      <div className="flex items-center gap-3 sm:gap-4 mb-4 sm:mb-6 pb-4 sm:pb-6 border-b-2 border-white/50">
        <div className="h-8 w-8 sm:h-10 sm:w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
          {icon}
        </div>
        <h2 className="text-lg sm:text-xl font-black text-gray-900">{title}</h2>
      </div>
      {children}
    </div>
  )
}

function InputField({ label, value, onChange, type = "text" }: any) {
  return (
    <div>
      <label className="block text-sm font-bold text-gray-900 mb-2">{label}</label>
      <input
        type={type}
        value={value}
        onChange={(e) => onChange(e.target.value)}
        className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
      />
    </div>
  )
}

function SwitchField({ label, checked, onChange }: any) {
  return (
    <div className="flex items-center justify-between p-4 glass-card-subtle rounded-xl border-2 border-white/50 hover:border-[#87CEEB]/50 transition-all">
      <span className="font-bold text-gray-900">{label}</span>
      <label className="relative inline-flex items-center cursor-pointer">
        <input
          type="checkbox"
          checked={checked}
          onChange={(e) => onChange(e.target.checked)}
          className="sr-only peer"
        />
        <div className="w-11 h-6 bg-gray-200 peer-focus:outline-none peer-focus:ring-4 peer-focus:ring-[#87CEEB]/20 rounded-full peer peer-checked:after:translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:left-[2px] after:bg-white after:border-gray-300 after:border after:rounded-full after:h-5 after:w-5 after:transition-all peer-checked:bg-[#87CEEB]"></div>
      </label>
    </div>
  )
}
