"use client"

import { useEffect } from "react"
import { useRouter } from "next/navigation"

export default function BCCounsellingRedirect() {
  const router = useRouter()
  
  useEffect(() => {
    router.replace("/nutritionist/bc-checklist")
  }, [router])
  
  return null
}
