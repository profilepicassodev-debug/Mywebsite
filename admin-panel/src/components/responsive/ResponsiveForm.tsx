"use client"

import * as React from "react"
import { cn } from "@/lib/utils"
import { form } from "@/lib/responsive-utils"

interface ResponsiveFormProps {
  children: React.ReactNode
  className?: string
  columns?: 1 | 2 | 3
}

/**
 * Responsive Form Container
 * Stacks fields on mobile, side-by-side on desktop
 */
export function ResponsiveForm({ 
  children, 
  className,
  columns = 1 
}: ResponsiveFormProps) {
  const gridClass = columns === 1 
    ? "space-y-4 sm:space-y-6"
    : columns === 2
    ? form.grid.two
    : form.grid.three

  return (
    <div className={cn(gridClass, className)}>
      {children}
    </div>
  )
}

/**
 * Responsive Form Field
 * Full width on mobile, respects grid on desktop
 */
export function ResponsiveFormField({ 
  children, 
  className,
  fullWidth = true 
}: { 
  children: React.ReactNode
  className?: string
  fullWidth?: boolean
}) {
  return (
    <div className={cn(
      fullWidth ? "w-full" : "",
      className
    )}>
      {children}
    </div>
  )
}
