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
    if (status === "unauthenticated" || (session?.user?.role !== "admin" && session?.user?.role !== "super_admin")) {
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
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-4xl mx-auto">
        <h1 className="text-3xl font-bold mb-8">System Settings</h1>

        <div className="space-y-6">
          <SettingsSection icon={<Building />} title="Gym Information">
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <InputField label="Gym Name" value={settings.gymName} onChange={(v) => setSettings({...settings, gymName: v})} />
              <InputField label="Email" value={settings.email} onChange={(v) => setSettings({...settings, email: v})} />
              <InputField label="Phone" value={settings.phone} onChange={(v) => setSettings({...settings, phone: v})} />
              <InputField label="Currency" value={settings.currency} onChange={(v) => setSettings({...settings, currency: v})} />
            </div>
            <InputField label="Address" value={settings.address} onChange={(v) => setSettings({...settings, address: v})} />
          </SettingsSection>

          <SettingsSection icon={<Bell />} title="Notifications">
            <div className="space-y-4">
              <SwitchField label="Email Notifications" checked={settings.emailNotifications} onChange={(v) => setSettings({...settings, emailNotifications: v})} />
              <SwitchField label="SMS Notifications" checked={settings.smsNotifications} onChange={(v) => setSettings({...settings, smsNotifications: v})} />
              <SwitchField label="Membership Reminders" checked={settings.membershipReminders} onChange={(v) => setSettings({...settings, membershipReminders: v})} />
              <SwitchField label="Birthday Wishes" checked={settings.birthdayWishes} onChange={(v) => setSettings({...settings, birthdayWishes: v})} />
            </div>
          </SettingsSection>

          <SettingsSection icon={<Shield />} title="Security">
            <div className="space-y-4">
              <button className="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700">
                Change Password
              </button>
              <button className="px-4 py-2 bg-gray-200 rounded-lg hover:bg-gray-300">
                Two-Factor Authentication
              </button>
            </div>
          </SettingsSection>

          <div className="flex justify-end">
            <button onClick={handleSave} className="flex items-center gap-2 px-6 py-3 bg-green-600 text-white rounded-lg hover:bg-green-700">
              <Save size={20} />
              Save Settings
            </button>
          </div>
        </div>
      </div>
    </div>
  )
}

function SettingsSection({ icon, title, children }: any) {
  return (
    <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
      <div className="flex items-center gap-3 mb-4">
        <div className="text-blue-600">{icon}</div>
        <h2 className="text-xl font-semibold">{title}</h2>
      </div>
      {children}
    </div>
  )
}

function InputField({ label, value, onChange }: any) {
  return (
    <div>
      <label className="block text-sm font-medium mb-2">{label}</label>
      <input
        type="text"
        value={value}
        onChange={(e) => onChange(e.target.value)}
        className="w-full px-4 py-2 border rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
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
