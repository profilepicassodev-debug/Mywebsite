"use client"

import { useEffect, useRef } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { DollarSign, FileText, Package, Users, TrendingUp } from "lucide-react"

export default function ManagerDashboard() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const hasCheckedRef = useRef(false)

  useEffect(() => {
    if (status === "loading") {
      hasCheckedRef.current = false
      return
    }
    const allowedRoles = ["manager", "admin", "super_admin", "superadmin", "super-admin"]
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || "")) {
      if (!hasCheckedRef.current) {
        hasCheckedRef.current = true
        router.push("/login")
      }
      return
    }
  }, [status, session, router])

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      <div className="mb-4 sm:mb-8">
        <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3 mb-2">
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight truncate">
            Manager Dashboard
          </h1>
          {(session?.user as any)?.location_name && (
            <span className="inline-block px-2 sm:px-3 py-1 rounded-lg sm:rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-xs sm:text-sm font-bold text-[#87CEEB] w-fit">
              {(session?.user as any)?.location_name}
            </span>
          )}
        </div>
        <p className="text-sm sm:text-base text-gray-600 font-semibold">
          Same working screens as Accountant (per your flow), with quick shortcuts.
        </p>
      </div>

      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-6">
        <ActionCard
          title="Staff + Leaves"
          subtitle="All staff & leave applications"
          icon={Users}
          onClick={() => router.push("/accountant/leaves")}
        />
        <ActionCard
          title="Staff Documents"
          subtitle="All uploaded staff documents"
          icon={FileText}
          onClick={() => router.push("/accountant/staff-documents")}
        />
        <ActionCard
          title="All Stocks"
          subtitle="Gym / Cafe / Nutricare / Housekeeping / Supplements / Machines"
          icon={Package}
          onClick={() => router.push("/accountant/stock-overview")}
        />
        <ActionCard
          title="Sales (Daily / Monthly / Annual)"
          subtitle="Sales sheets and reports"
          icon={TrendingUp}
          onClick={() => router.push("/accountant/monthly-sales-sheet")}
        />
        <ActionCard
          title="Pending Amount"
          subtitle="Pending amount of current month"
          icon={DollarSign}
          onClick={() => router.push("/accountant/pending-amount")}
        />
        <ActionCard
          title="Expenses"
          subtitle="Gym expenses"
          icon={DollarSign}
          onClick={() => router.push("/accountant/gym-expenses")}
        />
      </div>
    </div>
  )
}

function ActionCard({ title, subtitle, icon: Icon, onClick }: any) {
  return (
    <button
      type="button"
      onClick={onClick}
      className="glass-card-premium p-4 sm:p-6 text-left hover:scale-[1.01] transition-transform"
    >
      <div className="flex items-start justify-between gap-3 mb-3">
        <div className="min-w-0">
          <p className="text-lg font-black text-gray-900 truncate">{title}</p>
          <p className="text-sm text-gray-600 font-semibold mt-1 line-clamp-2">{subtitle}</p>
        </div>
        <div className="stat-icon flex-shrink-0" style={{ background: "linear-gradient(135deg, #87CEEB30 0%, #87CEEB20 100%)", border: "1px solid #87CEEB30" }}>
          <Icon className="h-5 w-5 text-brand-light-blue" />
        </div>
      </div>
      <div className="text-xs font-black text-brand-light-blue">Open →</div>
    </button>
  )
}

