"use client"

import { useEffect, useState } from "react"
import { useSession } from "next-auth/react"
import { useRouter } from "next/navigation"
import api from "@/lib/api"
import { paymentsApi } from "@/lib/services/api.service"
import { CreditCard, DollarSign, Calendar, Plus, Download } from "lucide-react"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import { format } from "date-fns"
import { toast } from "sonner"

export default function AccountingPaymentsPage() {
  const router = useRouter()
  const { data: session, status } = useSession()
  const [payments, setPayments] = useState<any[]>([])
  const [stats, setStats] = useState({
    totalRevenue: 0,
    monthlyRevenue: 0,
    pendingPayments: 0,
    completedPayments: 0
  })
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated") {
      router.push("/login")
      return
    }
    fetchData()
  }, [session, status, router])

  const fetchData = async () => {
    try {
      const response = await paymentsApi.getAll()
      const data = Array.isArray(response?.data) ? response.data : (Array.isArray(response) ? response : [])
      
      setPayments(data)
      
      const now = new Date()
      const thisMonth = data.filter((p: any) => {
        const paymentDate = new Date(p.payment_date || p.paymentDate || p.created_at || p.createdAt)
        return paymentDate.getMonth() === now.getMonth() && 
               paymentDate.getFullYear() === now.getFullYear()
      })
      
      setStats({
        totalRevenue: data.reduce((sum: number, p: any) => sum + (p.amount || 0), 0),
        monthlyRevenue: thisMonth.reduce((sum: number, p: any) => sum + (p.amount || 0), 0),
        pendingPayments: data.filter((p: any) => p.status === "pending").length,
        completedPayments: data.filter((p: any) => p.status === "completed" || p.status === "paid").length
      })
    } catch (error: any) {
      console.error("Error fetching payments:", error)
      toast.error(error?.response?.data?.message || "Failed to fetch payments")
      setPayments([])
    } finally {
      setLoading(false)
    }
  }

  if (loading) {
    return <div className="p-6">Loading...</div>
  }

  return (
    <div className="space-y-6 relative">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-white tracking-tight">Payments</h1>
          <p className="text-base text-muted-foreground">
            View and manage all payment transactions
          </p>
        </div>
        <Button>
          <Plus className="h-4 w-4 mr-2" />
          Record Payment
        </Button>
      </div>

      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Total Revenue</CardTitle>
            <DollarSign className="h-4 w-4 text-muted-foreground" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold text-white">₹{stats.totalRevenue.toLocaleString()}</div>
          </CardContent>
        </Card>
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Monthly Revenue</CardTitle>
            <Calendar className="h-4 w-4 text-muted-foreground" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold text-white">₹{stats.monthlyRevenue.toLocaleString()}</div>
          </CardContent>
        </Card>
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Pending</CardTitle>
            <CreditCard className="h-4 w-4 text-muted-foreground" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold text-white">{stats.pendingPayments}</div>
          </CardContent>
        </Card>
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">Completed</CardTitle>
            <CreditCard className="h-4 w-4 text-muted-foreground" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold text-white">{stats.completedPayments}</div>
          </CardContent>
        </Card>
      </div>

      <Card>
        <CardHeader>
          <CardTitle>Payment History</CardTitle>
        </CardHeader>
        <CardContent>
          <div className="space-y-4 relative">
            {payments.length === 0 ? (
              <div className="text-center py-8 text-muted-foreground">
                No payments found
              </div>
            ) : (
              payments.map((payment) => (
                <div key={payment.id} className="flex items-center justify-between p-4 border rounded-lg">
                  <div>
                    <p className="font-medium">Payment #{payment.id}</p>
                    <p className="text-sm text-muted-foreground">
                      {payment.member_name || payment.member_id} • {payment.payment_type || "Membership"}
                    </p>
                    <p className="text-xs text-muted-foreground mt-1">
                      {payment.payment_date ? format(new Date(payment.payment_date), "PPp") : "N/A"}
                    </p>
                  </div>
                  <div className="text-right">
                    <p className="font-semibold text-lg">₹{payment.amount?.toLocaleString() || 0}</p>
                    <span className={`text-xs px-2 py-1 rounded-full ${
                      payment.status === "completed" ? "bg-green-100 text-green-800" :
                      payment.status === "pending" ? "bg-yellow-100 text-yellow-800" :
                      "bg-gray-100 text-gray-800"
                    }`}>
                      {payment.status || "unknown"}
                    </span>
                  </div>
                </div>
              ))
            )}
          </div>
        </CardContent>
      </Card>
    </div>
  )
}


