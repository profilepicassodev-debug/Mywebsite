"use client"

import { useEffect, useState, useRef } from "react"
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
      // TODO: Fetch integration status from API
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status])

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
    <div className="w-full max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 sm:py-6 glass-container-premium">
      {/* Header */}
      <div className="mb-4 sm:mb-8">
        <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 mb-2 tracking-tight leading-tight truncate">Integrations</h1>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">Manage third-party integrations and services</p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        {integrations.map((integration) => (
          <div key={integration.id} className="glass-card-premium p-6 rounded-2xl border-2 border-white/60">
            <div className="flex items-center justify-between mb-4">
              <div className="flex items-center space-x-3">
                <div className="h-10 w-10 rounded-xl glass-card-subtle flex items-center justify-center border border-[#87CEEB]/30">
                  <Plug2 className="h-5 w-5 text-[#87CEEB]" />
                </div>
                <h3 className="text-lg font-black text-gray-900">{integration.name}</h3>
              </div>
              <button
                onClick={() => toggleIntegration(integration.id)}
                className={`p-2 rounded-xl transition-all border-2 ${
                  integration.enabled
                    ? "bg-green-100 text-green-600 border-green-200"
                    : "bg-gray-100 text-gray-400 border-gray-200"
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
            <button className="btn-glass-premium w-full text-gray-700 font-bold flex items-center justify-center px-4 py-2.5 h-12">
              <Settings className="h-4 w-4 mr-2" />
              <span>Configure</span>
            </button>
          </div>
        ))}
      </div>
    </div>
  )
}
