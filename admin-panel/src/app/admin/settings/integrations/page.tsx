"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { Plug2, CheckCircle, XCircle, Settings } from "lucide-react"

export default function IntegrationsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [integrations, setIntegrations] = useState([
    { id: 'whatsapp', name: 'WhatsApp Business', enabled: false, description: 'Send messages and notifications via WhatsApp' },
    { id: 'sms', name: 'SMS Gateway', enabled: false, description: 'Send SMS notifications to members' },
    { id: 'email', name: 'Email Service', enabled: true, description: 'Send emails via SMTP' },
    { id: 'payment', name: 'Payment Gateway', enabled: false, description: 'Process online payments' },
    { id: 'biometric', name: 'Biometric System', enabled: false, description: 'Thumb attendance system integration' },
    { id: 'analytics', name: 'Analytics', enabled: false, description: 'Google Analytics integration' }
  ])

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    // TODO: Fetch integration status from API
  }, [session, status, router])

  const toggleIntegration = async (id: string) => {
    try {
      setIntegrations(integrations.map(integration =>
        integration.id === id ? { ...integration, enabled: !integration.enabled } : integration
      ))
      toast.success("Integration status updated")
    } catch (error: any) {
      console.error("Error:", error)
      toast.error(error?.response?.data?.message || "Failed to update integration")
    }
  }

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Integrations</h1>
        <p className="text-base text-gray-600 font-semibold">
          Manage third-party integrations and services
        </p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        {integrations.map((integration) => (
          <div key={integration.id} className="glass-card-premium p-6">
            <div className="flex items-center justify-between mb-4">
              <div className="flex items-center space-x-3">
                <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #87CEEB30 0%, #87CEEB20 100%)', border: '1px solid #87CEEB30' }}>
                  <Plug2 className="h-6 w-6 text-[#87CEEB]" />
                </div>
                <h3 className="text-lg font-black text-gray-900">{integration.name}</h3>
              </div>
              <button
                onClick={() => toggleIntegration(integration.id)}
                className={`p-2 rounded-xl transition-all ${
                  integration.enabled
                    ? "bg-green-100 text-green-600 border-2 border-green-200"
                    : "bg-gray-100 text-gray-400 border-2 border-gray-200"
                }`}
              >
                {integration.enabled ? (
                  <CheckCircle className="h-5 w-5" />
                ) : (
                  <XCircle className="h-5 w-5" />
                )}
              </button>
            </div>
            <p className="text-sm text-gray-600 font-semibold mb-4">{integration.description}</p>
            <button className="btn-glass-premium w-full text-gray-700 font-bold flex items-center justify-center">
              <Settings className="h-4 w-4 mr-2" />
              <span>Configure</span>
            </button>
          </div>
        ))}
      </div>
    </div>
  )
}

