"use client"

import { useRouter } from "next/navigation"
import { useEffect } from "react"
import { useSession } from "next-auth/react"

export default function TrainerPage() {
  const router = useRouter()
  const { data: session, status } = useSession()

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || session?.user?.role !== "trainer") {
      router.push("/login")
      return
    }
    // Trainers use mobile app only - redirect to unauthorized
    router.push("/unauthorized")
  }, [session, status, router])

  return <div className="p-6">Redirecting...</div>
}

