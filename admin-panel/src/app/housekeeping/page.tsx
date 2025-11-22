"use client"

import { useRouter } from "next/navigation"
import { useEffect } from "react"
import { useSession } from "next-auth/react"

export default function HousekeepingPage() {
  const router = useRouter()
  const { data: session, status } = useSession()

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "housekeeping") {
      router.push("/login")
      return
    }
    router.push("/housekeeping/dashboard")
  }, [session, status, router])

  return <div className="p-6">Redirecting...</div>
}


