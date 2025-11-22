"use client"

import { useRouter } from "next/navigation"
import { useEffect } from "react"
import { useSession } from "next-auth/react"

export default function FloorSupervisorPage() {
  const router = useRouter()
  const { data: session, status } = useSession()

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "floor_supervisor") {
      router.push("/login")
      return
    }
    // Redirect to dashboard
    router.push("/floor-supervisor/dashboard")
  }, [session, status, router])

  return <div className="p-6">Redirecting...</div>
}

