"use client"

import * as React from "react"
import { cn } from "@/lib/utils"
import { gridCols } from "@/lib/responsive-utils"

interface ResponsiveGridProps {
  children: React.ReactNode
  cols?: 1 | 2 | 3 | 4 | 6
  gap?: "sm" | "md" | "lg"
  className?: string
}

const gapClasses = {
  sm: "gap-2 sm:gap-3",
  md: "gap-4 sm:gap-6",
  lg: "gap-6 sm:gap-8",
}

/**
 * Responsive Grid Component
 * Automatically adjusts columns based on screen size
 */
export function ResponsiveGrid({ 
  children, 
  cols = 3,
  gap = "md",
  className 
}: ResponsiveGridProps) {
  return (
    <div className={cn(
      "grid",
      gridCols[cols],
      gapClasses[gap],
      className
    )}>
      {children}
    </div>
  )
}
