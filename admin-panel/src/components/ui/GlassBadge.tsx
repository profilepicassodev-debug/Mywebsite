import React from 'react';
import { cn } from '@/lib/utils';

interface GlassBadgeProps {
  children: React.ReactNode;
  variant?: 'success' | 'warning' | 'error' | 'info' | 'default';
  size?: 'sm' | 'md' | 'lg';
  icon?: React.ReactNode;
  className?: string;
}

export const GlassBadge: React.FC<GlassBadgeProps> = ({
  children,
  variant = 'default',
  size = 'md',
  icon,
  className,
}) => {
  const variantClasses = {
    success: 'badge-success',
    warning: 'badge-warning',
    error: 'badge-error',
    info: 'badge-info',
    default: 'badge-glass bg-gray-100 dark:bg-gray-800 text-gray-700 dark:text-gray-300 border-gray-200 dark:border-gray-700',
  };

  const sizeClasses = {
    sm: 'text-xs px-2 py-0.5',
    md: 'text-xs px-3 py-1',
    lg: 'text-sm px-4 py-1.5',
  };

  return (
    <span
      className={cn(
        'badge-glass',
        variantClasses[variant],
        sizeClasses[size],
        className
      )}
    >
      {icon && <span className="mr-1">{icon}</span>}
      {children}
    </span>
  );
};

interface StatusBadgeProps {
  status: 'active' | 'inactive' | 'pending' | 'completed' | 'cancelled' | 'expired';
  className?: string;
}

export const StatusBadge: React.FC<StatusBadgeProps> = ({ status, className }) => {
  const statusConfig = {
    active: { variant: 'success' as const, label: 'Active', icon: '●' },
    inactive: { variant: 'default' as const, label: 'Inactive', icon: '○' },
    pending: { variant: 'warning' as const, label: 'Pending', icon: '◐' },
    completed: { variant: 'success' as const, label: 'Completed', icon: '✓' },
    cancelled: { variant: 'error' as const, label: 'Cancelled', icon: '✕' },
    expired: { variant: 'error' as const, label: 'Expired', icon: '⊗' },
  };

  const config = statusConfig[status];

  return (
    <GlassBadge variant={config.variant} className={className}>
      <span className="mr-1">{config.icon}</span>
      {config.label}
    </GlassBadge>
  );
};

