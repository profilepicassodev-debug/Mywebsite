"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { frontDeskApi } from "@/lib/services/api.service"
import { FileText, Link, Plus, Settings, CheckCircle } from "lucide-react"

export default function GoogleFormIntegrationPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [formConfig, setFormConfig] = useState<any>(null)
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [formData, setFormData] = useState({
    form_url: "",
    form_id: "",
    enabled: true,
    auto_sync: true,
    sync_interval: "30", // minutes
    webhook_url: ""
  })

  const fetchConfig = async () => {
    try {
      setLoading(true)
      const response = await frontDeskApi.getGoogleFormConfig()
      const config = response?.data || response
      if (config) {
        setFormConfig(config)
        setFormData({
          form_url: config.form_url || "",
          form_id: config.form_id || "",
          enabled: config.enabled !== false,
          auto_sync: config.auto_sync !== false,
          sync_interval: config.sync_interval || "30",
          webhook_url: config.webhook_url || ""
        })
      }
    } catch (error: any) {
      console.error("Error:", error)
      // If config doesn't exist, that's okay - we'll create it
      setFormConfig(null)
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['front_desk', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    fetchConfig()
  }, [session, status, router])

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    try {
      // Extract form ID from URL if not provided
      let formId = formData.form_id
      if (!formId && formData.form_url) {
        const urlMatch = formData.form_url.match(/\/d\/([a-zA-Z0-9-_]+)/)
        if (urlMatch) {
          formId = urlMatch[1]
        }
      }

      await frontDeskApi.updateGoogleFormConfig({
        ...formData,
        form_id: formId
      })
      toast.success("Google Form configuration saved successfully")
      setShowForm(false)
      fetchConfig()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to save configuration")
    }
  }

  const handleTestConnection = async () => {
    try {
      await frontDeskApi.testGoogleFormConnection()
      toast.success("Connection test successful!")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Connection test failed")
    }
  }

  const handleSyncNow = async () => {
    try {
      await frontDeskApi.syncGoogleForm()
      toast.success("Form data synced successfully")
      fetchConfig()
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to sync form data")
    }
  }

  return (
    <div className="glass-container-premium p-8">
      <div className="flex justify-between items-center mb-8">
        <div>
          <h1 className="text-3xl font-bold text-white">Google Form Integration</h1>
          <p className="text-base text-white/70 mt-2">
            Integrate Google Forms for enquiry submissions
          </p>
        </div>
        <div className="flex gap-3">
          {formConfig?.enabled && (
            <>
              <button
                onClick={handleTestConnection}
                className="btn-glass-secondary font-bold flex items-center"
              >
                <CheckCircle size={18} className="mr-2" />
                Test Connection
              </button>
              <button
                onClick={handleSyncNow}
                className="btn-glass-primary font-bold flex items-center"
              >
                <Link size={18} className="mr-2" />
                Sync Now
              </button>
            </>
          )}
          <button
            onClick={() => setShowForm(!showForm)}
            className="btn-glass-primary font-bold flex items-center"
          >
            <Settings size={18} className="mr-2" />
            {formConfig ? 'Update Config' : 'Setup Integration'}
          </button>
        </div>
      </div>

      {/* Configuration Form */}
      {showForm && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-bold text-white mb-4">
            {formConfig ? 'Update' : 'Setup'} Google Form Integration
          </h2>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div className="col-span-2">
                <label className="block text-sm font-bold text-white mb-2">Google Form URL *</label>
                <input
                  type="url"
                  required
                  value={formData.form_url}
                  onChange={(e) => setFormData({...formData, form_url: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="https://docs.google.com/forms/d/..."
                />
                <p className="text-xs text-white/70 font-semibold mt-1">
                  Paste your Google Form URL here
                </p>
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Form ID</label>
                <input
                  type="text"
                  value={formData.form_id}
                  onChange={(e) => setFormData({...formData, form_id: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Auto-extracted from URL"
                />
                <p className="text-xs text-white/70 font-semibold mt-1">
                  Will be extracted automatically from URL
                </p>
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Sync Interval (minutes)</label>
                <input
                  type="number"
                  value={formData.sync_interval}
                  onChange={(e) => setFormData({...formData, sync_interval: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="30"
                  min="1"
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Webhook URL</label>
                <input
                  type="url"
                  value={formData.webhook_url}
                  onChange={(e) => setFormData({...formData, webhook_url: e.target.value})}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Optional webhook URL"
                />
              </div>
            </div>
            <div className="space-y-3">
              <div className="flex items-start gap-3">
                <input
                  type="checkbox"
                  checked={formData.enabled}
                  onChange={(e) => setFormData({...formData, enabled: e.target.checked})}
                  className="mt-1 w-4 h-4 rounded border-white/30 bg-white/20 text-[#87CEEB] focus:ring-[#87CEEB]"
                />
                <label className="text-sm font-semibold text-white">
                  Enable Google Form Integration
                </label>
              </div>
              <div className="flex items-start gap-3">
                <input
                  type="checkbox"
                  checked={formData.auto_sync}
                  onChange={(e) => setFormData({...formData, auto_sync: e.target.checked})}
                  className="mt-1 w-4 h-4 rounded border-white/30 bg-white/20 text-[#87CEEB] focus:ring-[#87CEEB]"
                />
                <label className="text-sm font-semibold text-white">
                  Auto-sync form submissions
                </label>
              </div>
            </div>
            <div className="flex gap-4 pt-4">
              <button type="submit" className="btn-glass-primary font-bold">
                Save Configuration
              </button>
              <button
                type="button"
                onClick={() => setShowForm(false)}
                className="btn-glass-secondary font-bold"
              >
                Cancel
              </button>
            </div>
          </form>
        </div>
      )}

      {/* Current Configuration Status */}
      {formConfig && (
        <div className="glass-card-premium p-6 mb-6">
          <h2 className="text-xl font-bold text-white mb-4">Integration Status</h2>
          <div className="space-y-3">
            <div className="flex items-center justify-between p-3 glass-list-item rounded-xl">
              <span className="text-sm font-semibold text-white">Status</span>
              <span className={`glass-badge ${
                formConfig.enabled 
                  ? 'bg-green-500/20 text-green-400 border-green-500/30' 
                  : 'bg-gray-500/20 text-gray-400 border-gray-500/30'
              }`}>
                {formConfig.enabled ? 'Enabled' : 'Disabled'}
              </span>
            </div>
            {formConfig.form_url && (
              <div className="flex items-center justify-between p-3 glass-list-item rounded-xl">
                <span className="text-sm font-semibold text-white">Form URL</span>
                <a
                  href={formConfig.form_url}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="text-sm text-[#87CEEB] font-semibold hover:underline flex items-center gap-1"
                >
                  <Link size={14} />
                  Open Form
                </a>
              </div>
            )}
            {formConfig.form_id && (
              <div className="flex items-center justify-between p-3 glass-list-item rounded-xl">
                <span className="text-sm font-semibold text-white">Form ID</span>
                <span className="text-sm text-white/70 font-semibold">{formConfig.form_id}</span>
              </div>
            )}
            <div className="flex items-center justify-between p-3 glass-list-item rounded-xl">
              <span className="text-sm font-semibold text-white">Auto-sync</span>
              <span className={`glass-badge ${
                formConfig.auto_sync 
                  ? 'bg-green-500/20 text-green-400 border-green-500/30' 
                  : 'bg-gray-500/20 text-gray-400 border-gray-500/30'
              }`}>
                {formConfig.auto_sync ? 'Enabled' : 'Disabled'}
              </span>
            </div>
            {formConfig.auto_sync && formConfig.sync_interval && (
              <div className="flex items-center justify-between p-3 glass-list-item rounded-xl">
                <span className="text-sm font-semibold text-white">Sync Interval</span>
                <span className="text-sm text-white/70 font-semibold">Every {formConfig.sync_interval} minutes</span>
              </div>
            )}
            {formConfig.last_sync && (
              <div className="flex items-center justify-between p-3 glass-list-item rounded-xl">
                <span className="text-sm font-semibold text-white">Last Sync</span>
                <span className="text-sm text-white/70 font-semibold">
                  {new Date(formConfig.last_sync).toLocaleString()}
                </span>
              </div>
            )}
            {formConfig.total_synced && (
              <div className="flex items-center justify-between p-3 glass-list-item rounded-xl">
                <span className="text-sm font-semibold text-white">Total Synced</span>
                <span className="text-sm text-white font-bold">{formConfig.total_synced} submissions</span>
              </div>
            )}
          </div>
        </div>
      )}

      {/* Instructions */}
      <div className="glass-card-premium p-6">
        <h2 className="text-xl font-bold text-white mb-4 flex items-center gap-2">
          <FileText className="text-[#87CEEB]" />
          Setup Instructions
        </h2>
        <div className="space-y-3 text-sm text-white/90 font-semibold">
          <div className="glass-list-item p-4 rounded-xl">
            <p className="font-bold text-white mb-2">1. Create a Google Form</p>
            <p className="text-white/70">Create a Google Form with fields for: Name, Phone, Email, Enquiry Type, Preferred Time, etc.</p>
          </div>
          <div className="glass-list-item p-4 rounded-xl">
            <p className="font-bold text-white mb-2">2. Get Form URL</p>
            <p className="text-white/70">Copy the Google Form URL from the "Send" button or form settings.</p>
          </div>
          <div className="glass-list-item p-4 rounded-xl">
            <p className="font-bold text-white mb-2">3. Configure API Access</p>
            <p className="text-white/70">Ensure your backend has Google Forms API access configured with proper credentials.</p>
          </div>
          <div className="glass-list-item p-4 rounded-xl">
            <p className="font-bold text-white mb-2">4. Enable Integration</p>
            <p className="text-white/70">Paste the form URL above and enable the integration. The system will automatically sync new submissions.</p>
          </div>
        </div>
      </div>
    </div>
  )
}

