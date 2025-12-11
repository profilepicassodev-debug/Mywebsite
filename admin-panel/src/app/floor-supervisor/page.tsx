"use client"

import { useRouter } from "next/navigation"
import { useEffect } from "react"
import { useSession } from "next-auth/react"

export default function FloorSupervisorPage() {
  const router = useRouter()
  const { data: session, status } = useSession()

  useEffect(() => {
    if (status === "loading") return
    const allowedRoles = ['operations', 'floor_supervisor', 'admin', 'super_admin', 'superadmin']
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login")
      return
    }
    // Redirect to operations dashboard (floor supervisor merged into operations)
    if (session?.user?.role === 'operations') {
      router.push("/operations")
    } else {
      router.push("/floor-supervisor/dashboard")
    }
  }, [session, status, router])

  return <div className="p-6">Redirecting...</div>
}

