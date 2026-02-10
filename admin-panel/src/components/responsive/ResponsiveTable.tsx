"use client"

import * as React from "react"
import { cn } from "@/lib/utils"
import { tableWrapper } from "@/lib/responsive-utils"

interface ResponsiveTableProps {
  children: React.ReactNode
  className?: string
  wrapperClassName?: string
}

/**
 * Responsive Table Wrapper
 * Wraps tables to make them horizontally scrollable on mobile
 */
export function ResponsiveTable({ 
  children, 
  className,
  wrapperClassName 
}: ResponsiveTableProps) {
  return (
    <div className={cn(tableWrapper.base, wrapperClassName)}>
      <div className={cn(tableWrapper.container, className)}>
        {children}
      </div>
    </div>
  )
}

/**
 * Mobile-friendly table that stacks on small screens
 */
export function ResponsiveCardTable({ 
  children, 
  className 
}: { 
  children: React.ReactNode
  className?: string 
}) {
  return (
    <div className={cn("block sm:hidden", className)}>
      {children}
    </div>
  )
}
