/**
 * Glass Card Component
 * Reusable glassmorphism card for consistent UI
 */
import { cn } from '@/lib/utils';
import { ReactNode } from 'react';

interface GlassCardProps {
  children: ReactNode;
  className?: string;
  hover?: boolean;
  glow?: boolean;
}

export function GlassCard({ children, className, hover = false, glow = false }: GlassCardProps) {
  return (
    <div
      className={cn(
        'glass-card rounded-2xl p-6 transition-all duration-300',
        hover && 'hover:scale-105 hover:shadow-2xl',
        glow && 'neon-glow',
        className
      )}
    >
      {children}
    </div>
  );
}

export function GlassStatCard({ 
  title, 
  value, 
  icon, 
  trend, 
  className 
}: { 
  title: string; 
  value: string | number; 
  icon?: ReactNode;
  trend?: { value: number; isPositive: boolean };
  className?: string;
}) {
  return (
    <GlassCard className={cn('glass-stat-card', className)} hover glow>
      <div className="flex items-start justify-between">
        <div className="flex-1">
          <p className="text-sm font-medium text-white/70 mb-1">{title}</p>
          <p className="text-3xl font-bold text-white mb-2">{value}</p>
          {trend && (
            <p className={cn(
              'text-sm font-medium',
              trend.isPositive ? 'text-green-400' : 'text-red-400'
            )}>
              {trend.isPositive ? '↑' : '↓'} {Math.abs(trend.value)}%
            </p>
          )}
        </div>
        {icon && (
          <div className="h-12 w-12 rounded-xl bg-white/10 backdrop-blur-md flex items-center justify-center border border-white/20">
            {icon}
          </div>
        )}
      </div>
    </GlassCard>
  );
}

