"use client"

import { useState, useEffect } from "react"
import { Clock, AlertTriangle } from "lucide-react"
import { differenceInMilliseconds, formatDistanceStrict } from "date-fns"

interface FirstContactTimerProps {
  deadline: string
  firstContactMadeAt?: string
  className?: string
}

export function FirstContactTimer({ deadline, firstContactMadeAt, className = "" }: FirstContactTimerProps) {
  const [timeRemaining, setTimeRemaining] = useState<string>("")
  const [isOverdue, setIsOverdue] = useState(false)
  const [millisecondsRemaining, setMillisecondsRemaining] = useState<number>(0)

  useEffect(() => {
    if (firstContactMadeAt) {
      setTimeRemaining("Contact Made")
      setIsOverdue(false)
      return
    }

    const updateTimer = () => {
      const now = new Date()
      const deadlineDate = new Date(deadline)
      const diff = differenceInMilliseconds(deadlineDate, now)

      setMillisecondsRemaining(diff)

      if (diff <= 0) {
        setIsOverdue(true)
        const overdue = Math.abs(diff)
        const overdueHours = Math.floor(overdue / (1000 * 60 * 60))
        const overdueMinutes = Math.floor((overdue % (1000 * 60 * 60)) / (1000 * 60))
        const overdueSeconds = Math.floor((overdue % (1000 * 60)) / 1000)
        
        setTimeRemaining(`${overdueHours.toString().padStart(2, '0')}:${overdueMinutes.toString().padStart(2, '0')}:${overdueSeconds.toString().padStart(2, '0')} overdue`)
        return
      }

      setIsOverdue(false)
      const hours = Math.floor(diff / (1000 * 60 * 60))
      const minutes = Math.floor((diff % (1000 * 60 * 60)) / (1000 * 60))
      const seconds = Math.floor((diff % (1000 * 60)) / 1000)
      
      setTimeRemaining(`${hours.toString().padStart(2, '0')}:${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`)
    }

    updateTimer()
    const interval = setInterval(updateTimer, 1000)

    return () => clearInterval(interval)
  }, [deadline, firstContactMadeAt])

  if (firstContactMadeAt) {
    return (
      <div className={`inline-flex items-center gap-1.5 px-2 py-1 rounded-lg bg-green-100 text-green-700 text-xs font-bold ${className}`}>
        <Clock className="h-3 w-3" />
        <span>Contact Made</span>
      </div>
    )
  }

  if (isOverdue) {
    return (
      <div className={`inline-flex items-center gap-1.5 px-2 py-1 rounded-lg bg-red-100 text-red-700 text-xs font-bold animate-pulse ${className}`}>
        <AlertTriangle className="h-3 w-3" />
        <span>{timeRemaining}</span>
      </div>
    )
  }

  // Show warning if less than 2 hours remaining
  const isUrgent = millisecondsRemaining < 2 * 60 * 60 * 1000

  return (
    <div className={`inline-flex items-center gap-1.5 px-2 py-1 rounded-lg text-xs font-bold ${
      isUrgent 
        ? 'bg-yellow-100 text-yellow-700 animate-pulse' 
        : 'bg-blue-100 text-blue-700'
    } ${className}`}>
      <Clock className="h-3 w-3" />
      <span>{timeRemaining}</span>
    </div>
  )
}
