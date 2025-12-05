"use client"

import { useEffect, useState } from "react"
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

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchSettings()
  }, [session, status, router])

  const fetchSettings = async () => {
    try {
      const response = await settingsApi.get()
      const settingsData = response.data || response
      setSettings({
        gymName: settingsData.gymName || settingsData.gym_name || "TheXL Gym",
        email: settingsData.email || "info@thexlgym.com",
        phone: settingsData.phone || "+91 1234567890",
        address: settingsData.address || "123 Fitness Street, City",
        currency: settingsData.currency || "INR",
        timezone: settingsData.timezone || "Asia/Kolkata",
        emailNotifications: settingsData.emailNotifications !== undefined ? settingsData.emailNotifications : settingsData.email_notifications !== undefined ? settingsData.email_notifications : true,
        smsNotifications: settingsData.smsNotifications !== undefined ? settingsData.smsNotifications : settingsData.sms_notifications !== undefined ? settingsData.sms_notifications : true,
        membershipReminders: settingsData.membershipReminders !== undefined ? settingsData.membershipReminders : settingsData.membership_reminders !== undefined ? settingsData.membership_reminders : true,
        birthdayWishes: settingsData.birthdayWishes !== undefined ? settingsData.birthdayWishes : settingsData.birthday_wishes !== undefined ? settingsData.birthday_wishes : true,
      })
    } catch (error: any) {
      console.error("Error fetching settings:", error)
      // Don't show error toast on initial load - settings might not exist yet
    }
  }

  const handleSave = async () => {
    try {
      await settingsApi.update(settings)
      toast.success("Settings saved successfully!")
    } catch (error: any) {
      toast.error(error?.response?.data?.message || "Failed to save settings")
    }
  }

  return (
    <div className="glass-container-premium p-8">
      {/* Header */}
      <div>
        <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">
          System Settings
        </h1>
        <p className="text-base text-gray-600 font-medium">
          Configure your gym management system
        </p>
      </div>

      <div className="space-y-6">
          <SettingsSection icon={<Building />} title="Gym Information">
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <InputField label="Gym Name" value={settings.gymName} onChange={(v: string) => setSettings({...settings, gymName: v})} />
              <InputField label="Email" value={settings.email} onChange={(v: string) => setSettings({...settings, email: v})} />
              <InputField label="Phone" value={settings.phone} onChange={(v: string) => setSettings({...settings, phone: v})} />
              <InputField label="Currency" value={settings.currency} onChange={(v: string) => setSettings({...settings, currency: v})} />
            </div>
            <InputField label="Address" value={settings.address} onChange={(v: string) => setSettings({...settings, address: v})} />
          </SettingsSection>

          <SettingsSection icon={<Bell />} title="Notifications">
            <div className="space-y-4 relative">
              <SwitchField label="Email Notifications" checked={settings.emailNotifications} onChange={(v: boolean) => setSettings({...settings, emailNotifications: v})} />
              <SwitchField label="SMS Notifications" checked={settings.smsNotifications} onChange={(v: boolean) => setSettings({...settings, smsNotifications: v})} />
              <SwitchField label="Membership Reminders" checked={settings.membershipReminders} onChange={(v: boolean) => setSettings({...settings, membershipReminders: v})} />
              <SwitchField label="Birthday Wishes" checked={settings.birthdayWishes} onChange={(v: boolean) => setSettings({...settings, birthdayWishes: v})} />
            </div>
          </SettingsSection>

          <SettingsSection icon={<Shield />} title="Security">
            <div className="space-y-4 relative">
              <button className="btn-glass-primary">
                Change Password
              </button>
              <button className="btn-glass-premium">
                Two-Factor Authentication
              </button>
            </div>
          </SettingsSection>

          <div className="flex justify-end">
            <button onClick={handleSave} className="btn-glass-primary font-bold flex items-center">
              <Save size={20} className="mr-2" />
              Save Settings
            </button>
          </div>
        </div>
    </div>
  )
}

function SettingsSection({ icon, title, children }: any) {
  return (
    <div className="glass-card-premium p-8">
      <div className="flex items-center gap-4 mb-6 pb-6 border-b-2 border-gray-200/50">
        <div className="p-3 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] text-white shadow-lg">
          {icon}
        </div>
        <h2 className="text-2xl font-black text-gray-900">{title}</h2>
      </div>
      {children}
    </div>
  )
}

function InputField({ label, value, onChange }: any) {
  return (
    <div>
      <label className="block text-sm font-bold text-gray-900 mb-2">{label}</label>
      <input
        type="text"
        value={value}
        onChange={(e) => onChange(e.target.value)}
        className="w-full h-12 px-4 rounded-xl border-2 border-gray-200 bg-white/50 backdrop-blur-sm focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB] font-medium transition-all"
      />
    </div>
  )
}

function SwitchField({ label, checked, onChange }: any) {
  return (
    <div className="flex items-center justify-between p-3 bg-gray-50 dark:bg-gray-700 rounded-lg">
      <span className="font-medium">{label}</span>
      <input
        type="checkbox"
        checked={checked}
        onChange={(e) => onChange(e.target.checked)}
        className="w-5 h-5"
      />
    </div>
  )
}
