"use client"

import { useEffect, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { Shield, Users, CheckCircle, XCircle } from "lucide-react"
import { UserRole, ROLE_PERMISSIONS } from "@/types/user"

export default function RolesPermissionsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [selectedRole, setSelectedRole] = useState<UserRole>("admin")

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || (session?.user?.role !== "admin" && session?.user?.role !== "super_admin")) {
      router.push("/login")
      return
    }
  }, [session, status, router])

  const roles: UserRole[] = [
    'super_admin', 'admin', 'operations', 'accountant', 'front_desk',
    'back_office', 'floor_supervisor', 'pt_manager', 'trainer', 'nutritionist',
    'cafe', 'maintenance', 'housekeeping', 'assistant_manager'
  ]

  const permissions = [
    'user:create', 'user:read', 'user:update', 'user:delete',
    'member:create', 'member:read', 'member:update', 'member:delete',
    'staff:create', 'staff:read', 'staff:update', 'staff:delete',
    'payment:create', 'payment:read', 'payment:update',
    'report:view', 'settings:manage'
  ]

  const hasPermission = (role: UserRole, permission: string) => {
    return ROLE_PERMISSIONS[role]?.includes(permission as any) || false
  }

  return (
    <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-8">
      <div className="max-w-7xl mx-auto">
        <div className="mb-8">
          <h1 className="text-3xl font-bold">Roles & Permissions</h1>
          <p className="text-gray-600 dark:text-gray-400 mt-2">
            Manage roles and their associated permissions
          </p>
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-4 gap-6">
          <div className="lg:col-span-1">
            <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
              <h2 className="text-lg font-semibold mb-4">Roles</h2>
              <div className="space-y-2">
                {roles.map((role) => (
                  <button
                    key={role}
                    onClick={() => setSelectedRole(role)}
                    className={`w-full text-left px-4 py-2 rounded-lg transition-colors ${
                      selectedRole === role
                        ? "bg-blue-100 dark:bg-blue-900 text-blue-900 dark:text-blue-100"
                        : "hover:bg-gray-100 dark:hover:bg-gray-700"
                    }`}
                  >
                    {role.replace('_', ' ').replace(/\b\w/g, l => l.toUpperCase())}
                  </button>
                ))}
              </div>
            </div>
          </div>

          <div className="lg:col-span-3">
            <div className="bg-white dark:bg-gray-800 rounded-lg shadow p-6">
              <div className="flex items-center space-x-3 mb-6">
                <Shield className="h-6 w-6" />
                <h2 className="text-xl font-semibold">
                  {selectedRole.replace('_', ' ').replace(/\b\w/g, l => l.toUpperCase())} Permissions
                </h2>
              </div>

              <div className="space-y-4">
                <div>
                  <h3 className="font-semibold mb-2">User Management</h3>
                  <div className="grid grid-cols-2 gap-2">
                    {permissions.filter(p => p.startsWith('user:')).map((permission) => (
                      <div key={permission} className="flex items-center space-x-2 p-2 rounded">
                        {hasPermission(selectedRole, permission) ? (
                          <CheckCircle className="h-5 w-5 text-green-500" />
                        ) : (
                          <XCircle className="h-5 w-5 text-gray-400" />
                        )}
                        <span className="text-sm">{permission}</span>
                      </div>
                    ))}
                  </div>
                </div>

                <div>
                  <h3 className="font-semibold mb-2">Member Management</h3>
                  <div className="grid grid-cols-2 gap-2">
                    {permissions.filter(p => p.startsWith('member:')).map((permission) => (
                      <div key={permission} className="flex items-center space-x-2 p-2 rounded">
                        {hasPermission(selectedRole, permission) ? (
                          <CheckCircle className="h-5 w-5 text-green-500" />
                        ) : (
                          <XCircle className="h-5 w-5 text-gray-400" />
                        )}
                        <span className="text-sm">{permission}</span>
                      </div>
                    ))}
                  </div>
                </div>

                <div>
                  <h3 className="font-semibold mb-2">Staff Management</h3>
                  <div className="grid grid-cols-2 gap-2">
                    {permissions.filter(p => p.startsWith('staff:')).map((permission) => (
                      <div key={permission} className="flex items-center space-x-2 p-2 rounded">
                        {hasPermission(selectedRole, permission) ? (
                          <CheckCircle className="h-5 w-5 text-green-500" />
                        ) : (
                          <XCircle className="h-5 w-5 text-gray-400" />
                        )}
                        <span className="text-sm">{permission}</span>
                      </div>
                    ))}
                  </div>
                </div>

                <div>
                  <h3 className="font-semibold mb-2">Financial</h3>
                  <div className="grid grid-cols-2 gap-2">
                    {permissions.filter(p => p.startsWith('payment:')).map((permission) => (
                      <div key={permission} className="flex items-center space-x-2 p-2 rounded">
                        {hasPermission(selectedRole, permission) ? (
                          <CheckCircle className="h-5 w-5 text-green-500" />
                        ) : (
                          <XCircle className="h-5 w-5 text-gray-400" />
                        )}
                        <span className="text-sm">{permission}</span>
                      </div>
                    ))}
                  </div>
                </div>

                <div>
                  <h3 className="font-semibold mb-2">Other</h3>
                  <div className="grid grid-cols-2 gap-2">
                    {permissions.filter(p => !p.includes(':') || p === 'report:view' || p === 'settings:manage').map((permission) => (
                      <div key={permission} className="flex items-center space-x-2 p-2 rounded">
                        {hasPermission(selectedRole, permission) ? (
                          <CheckCircle className="h-5 w-5 text-green-500" />
                        ) : (
                          <XCircle className="h-5 w-5 text-gray-400" />
                        )}
                        <span className="text-sm">{permission}</span>
                      </div>
                    ))}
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

