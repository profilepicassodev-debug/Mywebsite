"use client"

import { useEffect, useMemo, useState } from "react"
import { useRouter } from "next/navigation"
import { useSession } from "next-auth/react"
import { toast } from "sonner"
import { stockApi } from "@/lib/services/api.service"
import { Package, AlertTriangle, RefreshCw } from "lucide-react"

type StockItem = Record<string, any>

export default function StockOverviewPage() {
  const router = useRouter()
  const { data: session, status } = useSession()

  const allowedRoles = ["accountant", "manager", "admin", "super_admin", "superadmin", "super-admin"]
  const userLocationId = (session?.user as any)?.location_id || undefined

  const [loading, setLoading] = useState(true)
  const [lowStockOnly, setLowStockOnly] = useState(false)
  const [stockByType, setStockByType] = useState<Record<string, StockItem[]>>({})
  const [activeType, setActiveType] = useState<string>("")

  useEffect(() => {
    if (status === "loading") return
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || "")) {
      router.push("/login")
      return
    }
    fetchStock()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [status, lowStockOnly])

  const fetchStock = async () => {
    try {
      setLoading(true)
      const res = await stockApi.getAll({ ...(userLocationId ? { location_id: userLocationId } : {}), low_stock_only: lowStockOnly })
      const byType = (res?.data?.stock_by_type as Record<string, StockItem[]>) || {}
      setStockByType(byType)
      const types = Object.keys(byType)
      if (!activeType && types.length) setActiveType(types[0])
      if (activeType && !types.includes(activeType) && types.length) setActiveType(types[0])
    } catch (e: any) {
      console.error(e)
      toast.error(e?.response?.data?.message || "Failed to load stock overview")
      setStockByType({})
      setActiveType("")
    } finally {
      setLoading(false)
    }
  }

  const types = useMemo(() => Object.keys(stockByType).sort(), [stockByType])
  const activeItems = stockByType[activeType] || []
  const totalItems = useMemo(() => types.reduce((sum, t) => sum + (stockByType[t]?.length || 0), 0), [types, stockByType])

  const renderCell = (item: StockItem, key: string) => {
    const v = item?.[key]
    if (v === null || v === undefined) return "-"
    if (typeof v === "number") return v.toLocaleString()
    return String(v)
  }

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-4 sm:space-y-6 animate-fade-in-up">
      <div className="flex flex-col sm:flex-row sm:items-start sm:justify-between gap-3">
        <div>
          <h1 className="text-2xl sm:text-3xl lg:text-4xl font-black text-gray-900 tracking-tight leading-tight">
            Stock Overview
          </h1>
          <p className="text-sm sm:text-base text-gray-600 font-semibold">
            Consolidated stock across categories (gym / cafe / nutricare / housekeeping / supplements / machines)
          </p>
        </div>

        <div className="flex items-center gap-2">
          <button
            type="button"
            onClick={() => fetchStock()}
            className="inline-flex items-center gap-2 px-3 py-2 rounded-2xl bg-white/70 border border-white/30 hover:bg-white transition-colors text-xs font-black"
          >
            <RefreshCw className="h-4 w-4" />
            Refresh
          </button>
          <button
            type="button"
            onClick={() => setLowStockOnly((v) => !v)}
            className={`inline-flex items-center gap-2 px-3 py-2 rounded-2xl border transition-colors text-xs font-black ${
              lowStockOnly ? "bg-red-500/10 border-red-500/25 text-red-700" : "bg-white/70 border-white/30 text-gray-800 hover:bg-white"
            }`}
          >
            <AlertTriangle className="h-4 w-4" />
            Low stock only
          </button>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-4 gap-4 sm:gap-6">
        <div className="glass-card-premium p-4 sm:p-6">
          <div className="flex items-center gap-3 mb-4">
            <div className="stat-icon flex-shrink-0" style={{ background: "linear-gradient(135deg, #87CEEB30 0%, #87CEEB20 100%)", border: "1px solid #87CEEB30" }}>
              <Package className="h-5 w-5 text-brand-light-blue" />
            </div>
            <div>
              <p className="text-xs text-gray-600 font-bold uppercase tracking-wider">Total Items</p>
              <p className="text-2xl font-black text-gray-900">{totalItems.toLocaleString()}</p>
            </div>
          </div>

          {loading ? (
            <div className="flex justify-center py-8">
              <div className="animate-spin rounded-full h-8 w-8 border-t-2 border-b-2 border-brand-light-blue" />
            </div>
          ) : types.length === 0 ? (
            <div className="text-center py-6 text-sm text-gray-600 font-semibold">No stock data found</div>
          ) : (
            <div className="space-y-2 max-h-[520px] overflow-y-auto pr-1">
              {types.map((t) => {
                const isActive = t === activeType
                const count = stockByType[t]?.length || 0
                return (
                  <button
                    key={t}
                    type="button"
                    onClick={() => setActiveType(t)}
                    className={`w-full text-left p-3 rounded-2xl border transition-all ${
                      isActive
                        ? "bg-brand-light-blue/15 border-brand-light-blue/40"
                        : "bg-white/60 border-white/30 hover:bg-white"
                    }`}
                  >
                    <div className="flex items-center justify-between gap-2">
                      <p className="font-black text-sm text-gray-900 capitalize">{t.replaceAll("_", " ")}</p>
                      <span className="text-xs font-black text-gray-700 bg-white/70 border border-white/30 rounded-full px-2 py-1">
                        {count}
                      </span>
                    </div>
                  </button>
                )
              })}
            </div>
          )}
        </div>

        <div className="lg:col-span-3 glass-card-premium p-4 sm:p-6">
          <div className="flex items-center justify-between gap-3 mb-4">
            <div className="min-w-0">
              <h2 className="text-lg sm:text-xl font-black text-gray-900 truncate capitalize">
                {activeType ? activeType.replaceAll("_", " ") : "Stock"}
              </h2>
              <p className="text-xs sm:text-sm text-gray-600 font-semibold">
                {activeItems.length.toLocaleString()} item(s)
              </p>
            </div>
          </div>

          {loading ? (
            <div className="flex justify-center py-14">
              <div className="animate-spin rounded-full h-10 w-10 border-t-2 border-b-2 border-brand-light-blue" />
            </div>
          ) : !activeType ? (
            <div className="text-center py-14 text-sm text-gray-600 font-semibold">Select a category</div>
          ) : activeItems.length === 0 ? (
            <div className="text-center py-14 text-sm text-gray-600 font-semibold">No items found</div>
          ) : (
            <div className="overflow-x-auto">
              <table className="min-w-full text-sm">
                <thead>
                  <tr className="text-left text-xs uppercase tracking-wider text-gray-600">
                    <th className="py-3 pr-3">Item</th>
                    <th className="py-3 pr-3">Qty</th>
                    <th className="py-3 pr-3">Unit</th>
                    <th className="py-3 pr-3">Min</th>
                    <th className="py-3 pr-3">Price</th>
                    <th className="py-3 pr-3">Supplier/Brand</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-gray-200/50">
                  {activeItems.map((it, idx) => {
                    const name =
                      it.item_name ||
                      it.equipment_name ||
                      it.name ||
                      it.product_name ||
                      it.title ||
                      "-"
                    const qty = it.current_quantity ?? it.quantity ?? it.stock_quantity ?? it.current_stock
                    const unit = it.unit || it.uom || "-"
                    const min = it.minimum_quantity ?? it.min_quantity ?? it.reorder_level
                    const price = it.unit_price ?? it.price ?? it.selling_price
                    const supplier = it.supplier || it.brand || it.vendor || "-"
                    const isLow = typeof qty === "number" && typeof min === "number" && qty <= min
                    return (
                      <tr key={it.id || `${activeType}-${idx}`} className={isLow ? "bg-red-500/5" : "hover:bg-white/40"}>
                        <td className="py-3 pr-3">
                          <p className="font-black text-gray-900 truncate">{String(name)}</p>
                          {it.item_code || it.equipment_code ? (
                            <p className="text-xs text-gray-600 font-semibold truncate">
                              {String(it.item_code || it.equipment_code)}
                            </p>
                          ) : null}
                        </td>
                        <td className="py-3 pr-3 font-black text-gray-900">{qty !== undefined ? renderCell({ v: qty }, "v") : "-"}</td>
                        <td className="py-3 pr-3 text-gray-700 font-semibold">{renderCell({ v: unit }, "v")}</td>
                        <td className="py-3 pr-3 text-gray-700 font-semibold">{min !== undefined ? renderCell({ v: min }, "v") : "-"}</td>
                        <td className="py-3 pr-3 text-gray-700 font-semibold">{price !== undefined ? renderCell({ v: price }, "v") : "-"}</td>
                        <td className="py-3 pr-3 text-gray-700 font-semibold truncate max-w-[240px]">{renderCell({ v: supplier }, "v")}</td>
                      </tr>
                    )
                  })}
                </tbody>
              </table>
            </div>
          )}
        </div>
      </div>
    </div>
  )
}

