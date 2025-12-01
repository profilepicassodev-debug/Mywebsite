import React from 'react';
import { cn } from '@/lib/utils';

interface BentoGridProps {
  children: React.ReactNode;
  columns?: 4 | 8 | 12;
  gap?: 'sm' | 'md' | 'lg' | 'xl';
  className?: string;
}

export const BentoGrid: React.FC<BentoGridProps> = ({
  children,
  columns = 12,
  gap = 'lg',
  className,
}) => {
  const gapClasses = {
    sm: 'gap-3',
    md: 'gap-4',
    lg: 'gap-6',
    xl: 'gap-8',
  };

  return (
    <div
      className={cn(
        'bento-grid',
        gapClasses[gap],
        className
      )}
      style={{
        gridTemplateColumns: `repeat(${columns}, 1fr)`,
      }}
    >
      {children}
    </div>
  );
};

interface BentoCardProps {
  children: React.ReactNode;
  span?: number;
  variant?: 'primary' | 'secondary' | 'elevated' | 'glass';
  padding?: 'sm' | 'md' | 'lg' | 'xl';
  loading?: boolean;
  className?: string;
  onClick?: () => void;
  style?: React.CSSProperties;
}

export const BentoCard: React.FC<BentoCardProps> = ({
  children,
  span = 1,
  variant = 'primary',
  padding = 'lg',
  loading = false,
  className,
  onClick,
  style,
}) => {
  const paddingClasses = {
    sm: 'p-4',
    md: 'p-5',
    lg: 'p-6',
    xl: 'p-8',
  };

  const variantClasses = {
    primary: 'bento-card',
    secondary: 'bento-card bg-gradient-to-br from-blue-50/50 to-purple-50/50',
    elevated: 'bento-card shadow-xl',
    glass: 'glass-card-premium',
  };

  if (loading) {
    return (
      <div
        className={cn(
          'bento-card',
          paddingClasses[padding],
          'animate-pulse',
          className
        )}
        style={{
          gridColumn: `span ${span}`,
          ...style,
        }}
      >
        <div className="space-y-4">
          <div className="h-4 bg-gray-200 rounded w-3/4"></div>
          <div className="h-8 bg-gray-200 rounded"></div>
          <div className="h-4 bg-gray-200 rounded w-1/2"></div>
        </div>
      </div>
    );
  }

  return (
    <div
      className={cn(
        variantClasses[variant],
        paddingClasses[padding],
        onClick && 'cursor-pointer',
        className
      )}
      style={{
        gridColumn: `span ${span}`,
        ...style,
      }}
      onClick={onClick}
    >
      {children}
    </div>
  );
};

