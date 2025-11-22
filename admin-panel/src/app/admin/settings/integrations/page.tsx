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
    if (status === "unauthenticated" || (session?.user?.role !== "admin" && session?.user?.role !== "super_admin")) {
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
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="mb-8">
          <h1 className="text-3xl font-bold">Integrations</h1>
          <p className="text-gray-600 dark:text-gray-400 mt-2">
            Manage third-party integrations and services
          </p>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {integrations.map((integration) => (
            <div key={integration.id} className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
              <div className="flex items-center justify-between mb-4">
                <div className="flex items-center space-x-3">
                  <Plug2 className="h-6 w-6 text-blue-500" />
                  <h3 className="text-lg font-semibold">{integration.name}</h3>
                </div>
                <button
                  onClick={() => toggleIntegration(integration.id)}
                  className={`p-2 rounded-lg ${
                    integration.enabled
                      ? "bg-green-100 dark:bg-green-900 text-green-600 dark:text-green-400"
                      : "bg-gray-100 dark:bg-gray-700 text-gray-600 dark:text-gray-400"
                  }`}
                >
                  {integration.enabled ? (
                    <CheckCircle className="h-5 w-5" />
                  ) : (
                    <XCircle className="h-5 w-5" />
                  )}
                </button>
              </div>
              <p className="text-sm text-gray-600 dark:text-gray-400 mb-4">{integration.description}</p>
              <button className="w-full px-4 py-2 bg-gray-100 dark:bg-gray-700 rounded-lg hover:bg-gray-200 dark:hover:bg-gray-600 flex items-center justify-center space-x-2">
                <Settings className="h-4 w-4" />
                <span>Configure</span>
              </button>
            </div>
          ))}
        </div>
      </div>
    </div>
  )
}

