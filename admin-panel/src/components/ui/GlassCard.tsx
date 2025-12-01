import React from 'react';
import { cn } from '@/lib/utils';

interface GlassCardProps {
  children: React.ReactNode;
  className?: string;
  variant?: 'default' | 'strong' | 'subtle';
  hover?: boolean;
  onClick?: () => void;
}

export const GlassCard: React.FC<GlassCardProps> = ({
  children,
  className,
  variant = 'default',
  hover = false,
  onClick,
}) => {
  const variantClasses = {
    default: 'glass-card',
    strong: 'glass-card-strong',
    subtle: 'glass-card-subtle',
  };

  return (
    <div
      className={cn(
        variantClasses[variant],
        'rounded-2xl p-6 transition-all duration-300',
        hover && 'hover:shadow-xl hover:scale-[1.02] cursor-pointer',
        onClick && 'cursor-pointer',
        className
      )}
      onClick={onClick}
    >
      {children}
    </div>
  );
};

interface StatCardProps {
  title: string;
  value: string | number;
  icon: React.ReactNode;
  trend?: {
    value: string;
    isPositive: boolean;
    label?: string;
  };
  color?: string;
  onClick?: () => void;
}

export const StatCard: React.FC<StatCardProps> = ({
  title,
  value,
  icon,
  trend,
  color = 'blue',
  onClick,
}) => {
  const colorClasses = {
    blue: 'bg-blue-100 dark:bg-blue-900/30 text-blue-600 dark:text-blue-400',
    green: 'bg-green-100 dark:bg-green-900/30 text-green-600 dark:text-green-400',
    purple: 'bg-purple-100 dark:bg-purple-900/30 text-purple-600 dark:text-purple-400',
    yellow: 'bg-yellow-100 dark:bg-yellow-900/30 text-yellow-600 dark:text-yellow-400',
    red: 'bg-red-100 dark:bg-red-900/30 text-red-600 dark:text-red-400',
    orange: 'bg-orange-100 dark:bg-orange-900/30 text-orange-600 dark:text-orange-400',
  };

  return (
    <GlassCard
      variant="strong"
      hover={!!onClick}
      onClick={onClick}
      className="stat-card"
    >
      <div className="flex items-center justify-between mb-4">
        <p className="text-sm font-medium text-gray-600 dark:text-gray-400">
          {title}
        </p>
        <div className={cn('p-3 rounded-xl stat-card-icon', colorClasses[color as keyof typeof colorClasses] || colorClasses.blue)}>
          {icon}
        </div>
      </div>
      <p className="text-3xl font-bold text-gray-900 dark:text-white mb-2">
        {value}
      </p>
      {trend && (
        <div className="flex items-center text-sm">
          <span
            className={cn(
              'font-semibold',
              trend.isPositive
                ? 'text-green-600 dark:text-green-400'
                : 'text-red-600 dark:text-red-400'
            )}
          >
            {trend.value}
          </span>
          {trend.label && (
            <span className="text-gray-500 dark:text-gray-400 ml-2">
              {trend.label}
            </span>
          )}
        </div>
      )}
    </GlassCard>
  );
};

interface ActionCardProps {
  title: string;
  icon: React.ReactNode;
  onClick: () => void;
  color?: string;
}

export const ActionCard: React.FC<ActionCardProps> = ({
  title,
  icon,
  onClick,
  color = 'blue',
}) => {
  const colorClasses = {
    blue: 'bg-brand-light-blue/10 dark:bg-brand-light-blue/20 text-brand-light-blue',
    green: 'bg-green-500/10 dark:bg-green-500/20 text-green-600 dark:text-green-400',
    purple: 'bg-purple-500/10 dark:bg-purple-500/20 text-purple-600 dark:text-purple-400',
    yellow: 'bg-yellow-500/10 dark:bg-yellow-500/20 text-yellow-600 dark:text-yellow-400',
    red: 'bg-red-500/10 dark:bg-red-500/20 text-red-600 dark:text-red-400',
    orange: 'bg-orange-500/10 dark:bg-orange-500/20 text-orange-600 dark:text-orange-400',
  };

  return (
    <button
      onClick={onClick}
      className="action-card w-full text-left group"
    >
      <div className="flex items-center space-x-3">
        <div className={cn('p-3 rounded-xl transition-transform group-hover:scale-110', colorClasses[color as keyof typeof colorClasses] || colorClasses.blue)}>
          {icon}
        </div>
        <span className="font-semibold text-sm text-gray-900 dark:text-white">
          {title}
        </span>
      </div>
    </button>
  );
};

interface ActivityCardProps {
  title: string;
  description: string;
  time: string;
  icon?: React.ReactNode;
  color?: string;
}

export const ActivityCard: React.FC<ActivityCardProps> = ({
  title,
  description,
  time,
  icon,
  color = 'blue',
}) => {
  return (
    <div className="activity-card">
      <div className="flex items-start space-x-3">
        {icon ? (
          <div className="flex-shrink-0 mt-1">{icon}</div>
        ) : (
          <div className="w-2 h-2 bg-brand-light-blue rounded-full mt-2 flex-shrink-0"></div>
        )}
        <div className="flex-1 min-w-0">
          <p className="text-sm text-gray-900 dark:text-white font-medium">
            {title}
          </p>
          <p className="text-xs text-gray-600 dark:text-gray-400 mt-1">
            {description}
          </p>
        </div>
        <span className="text-xs text-gray-500 dark:text-gray-400 flex-shrink-0">
          {time}
        </span>
      </div>
    </div>
  );
};

interface MetricCardProps {
  title: string;
  value: string | number;
  icon: React.ReactNode;
  description?: string;
  trend?: {
    value: string;
    isPositive: boolean;
  };
  gradient?: string;
}

export const MetricCard: React.FC<MetricCardProps> = ({
  title,
  value,
  icon,
  description,
  trend,
  gradient = 'from-brand-light-blue/30 to-brand-light-blue/10',
}) => {
  return (
    <div className="metric-card">
      <div className="flex items-center justify-between mb-4">
        <div className="flex-1">
          <p className="text-sm font-medium text-gray-600 dark:text-gray-400 mb-1">
            {title}
          </p>
          <p className="text-3xl font-bold text-gray-900 dark:text-white">
            {value}
          </p>
        </div>
        <div className={cn('p-4 rounded-xl bg-gradient-to-br', gradient)}>
          {icon}
        </div>
      </div>
      {(description || trend) && (
        <div className="flex items-center justify-between text-sm">
          {description && (
            <span className="text-gray-600 dark:text-gray-400">
              {description}
            </span>
          )}
          {trend && (
            <span
              className={cn(
                'font-semibold',
                trend.isPositive
                  ? 'text-green-600 dark:text-green-400'
                  : 'text-red-600 dark:text-red-400'
              )}
            >
              {trend.value}
            </span>
          )}
        </div>
      )}
    </div>
  );
};

