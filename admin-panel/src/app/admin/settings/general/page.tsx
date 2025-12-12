"use client"

import { useEffect, useState, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { settingsApi } from "@/lib/services/api.service"
import { Settings, Save } from "lucide-react"

export default function GeneralSettingsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [settings, setSettings] = useState({
    gym_name: "",
    address: "",
    phone: "",
    email: "",
    timezone: "Asia/Kolkata",
    currency: "INR",
    tax_rate: "",
    working_hours_start: "06:00",
    working_hours_end: "22:00"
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
      setTimeout(() => {
        fetchSettings()
      }, 100)
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status])

  const fetchSettings = async () => {
    try {
      setLoading(true)
      const response = await settingsApi.get()
      const settingsData = response?.data || response
      if (settingsData) {
        setSettings({
          gym_name: settingsData.gym_name || settingsData.gymName || "",
          address: settingsData.address || "",
          phone: settingsData.phone || "",
          email: settingsData.email || "",
          timezone: settingsData.timezone || "Asia/Kolkata",
          currency: settingsData.currency || "INR",
          tax_rate: settingsData.tax_rate || settingsData.taxRate || "",
          working_hours_start: settingsData.working_hours_start || settingsData.workingHoursStart || "06:00",
          working_hours_end: settingsData.working_hours_end || settingsData.workingHoursEnd || "22:00"
        })
      }
    } catch (error: any) {
      console.error("Error:", error)
      if (error?.response?.status !== 404 && error?.response?.status !== 401) {
        toast.error(error?.response?.data?.message || "Failed to fetch settings")
      }
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      await settingsApi.update(settings)
      toast.success("Settings saved successfully")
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
    <div className="glass-container-premium p-8">
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">General Settings</h1>
        <p className="text-base text-gray-600 font-semibold">Manage general gym settings and preferences</p>
      </div>

      <div className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
        <form onSubmit={handleSubmit} className="space-y-6">
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Gym Name</label>
            <input
              type="text"
              required
              value={settings.gym_name}
              onChange={(e) => setSettings({...settings, gym_name: e.target.value})}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium border-2 border-black h-12"
              placeholder="TheXL Gym"
            />
          </div>

          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Address</label>
            <textarea
              value={settings.address}
              onChange={(e) => setSettings({...settings, address: e.target.value})}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium border-2 border-black"
              rows={3}
              placeholder="123 Main Street, City, State, ZIP"
            />
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Phone</label>
              <input
                type="tel"
                value={settings.phone}
                onChange={(e) => setSettings({...settings, phone: e.target.value})}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium border-2 border-black h-12"
                placeholder="+91 1234567890"
              />
            </div>

            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Email</label>
              <input
                type="email"
                value={settings.email}
                onChange={(e) => setSettings({...settings, email: e.target.value})}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium border-2 border-black h-12"
                placeholder="info@thexlgym.com"
              />
            </div>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Timezone</label>
              <select
                value={settings.timezone}
                onChange={(e) => setSettings({...settings, timezone: e.target.value})}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium border-2 border-black h-12 appearance-none"
              >
                <option value="Asia/Kolkata">Asia/Kolkata (IST)</option>
                <option value="UTC">UTC</option>
                <option value="America/New_York">Eastern Time</option>
                <option value="America/Chicago">Central Time</option>
                <option value="America/Denver">Mountain Time</option>
                <option value="America/Los_Angeles">Pacific Time</option>
              </select>
            </div>

            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Currency</label>
              <select
                value={settings.currency}
                onChange={(e) => setSettings({...settings, currency: e.target.value})}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium border-2 border-black h-12 appearance-none"
              >
                <option value="INR">INR (₹)</option>
                <option value="USD">USD ($)</option>
                <option value="EUR">EUR (€)</option>
                <option value="GBP">GBP (£)</option>
              </select>
            </div>
          </div>

          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Tax Rate (%)</label>
            <input
              type="number"
              step="0.01"
              value={settings.tax_rate}
              onChange={(e) => setSettings({...settings, tax_rate: e.target.value})}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium border-2 border-black h-12"
              placeholder="0.00"
            />
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Working Hours Start</label>
              <input
                type="time"
                value={settings.working_hours_start}
                onChange={(e) => setSettings({...settings, working_hours_start: e.target.value})}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium border-2 border-black h-12"
              />
            </div>

            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Working Hours End</label>
              <input
                type="time"
                value={settings.working_hours_end}
                onChange={(e) => setSettings({...settings, working_hours_end: e.target.value})}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium border-2 border-black h-12"
              />
            </div>
          </div>

          <div className="flex space-x-4 pt-4">
            <button
              type="submit"
              className="btn-glass-primary font-bold flex items-center justify-center px-6 py-3 h-12"
            >
              <Save className="h-4 w-4 mr-2" />
              <span>Save Settings</span>
            </button>
            <button
              type="button"
              onClick={() => router.push("/admin/settings")}
              className="btn-glass-premium text-gray-700 font-bold px-6 py-3 h-12"
            >
              Cancel
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}
