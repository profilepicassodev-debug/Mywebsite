import React from 'react';
import { cn } from '@/lib/utils';
import { GlassButton } from '../ui/GlassButton';

interface PageContainerProps {
  children: React.ReactNode;
  title?: string;
  subtitle?: string;
  actions?: React.ReactNode;
  breadcrumbs?: Array<{ label: string; href?: string }>;
  className?: string;
  maxWidth?: 'sm' | 'md' | 'lg' | 'xl' | '2xl' | '7xl' | 'full';
}

export const PageContainer: React.FC<PageContainerProps> = ({
  children,
  title,
  subtitle,
  actions,
  breadcrumbs,
  className,
  maxWidth = '7xl',
}) => {
  const maxWidthClasses = {
    sm: 'max-w-sm',
    md: 'max-w-md',
    lg: 'max-w-lg',
    xl: 'max-w-xl',
    '2xl': 'max-w-2xl',
    '7xl': 'max-w-7xl',
    full: 'max-w-full',
  };

  return (
    <div className="min-h-screen gradient-mesh">
      <div className="absolute inset-0 grid-pattern opacity-20 dark:opacity-10"></div>
      <div className={cn('relative mx-auto px-4 sm:px-6 lg:px-8 py-8', maxWidthClasses[maxWidth], className)}>
        {/* Breadcrumbs */}
        {breadcrumbs && breadcrumbs.length > 0 && (
          <nav className="mb-4 flex items-center space-x-2 text-sm">
            {breadcrumbs.map((crumb, index) => (
              <React.Fragment key={index}>
                {index > 0 && (
                  <span className="text-gray-400 dark:text-gray-600">/</span>
                )}
                {crumb.href ? (
                  <a
                    href={crumb.href}
                    className="text-gray-600 dark:text-gray-400 hover:text-brand-light-blue transition-colors"
                  >
                    {crumb.label}
                  </a>
                ) : (
                  <span className="text-gray-900 dark:text-white font-medium">
                    {crumb.label}
                  </span>
                )}
              </React.Fragment>
            ))}
          </nav>
        )}

        {/* Header */}
        {(title || actions) && (
          <div className="mb-4 sm:mb-8 animate-fade-in-up">
            <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
              <div className="flex-1 min-w-0">
                {title && (
                  <h1 className="text-2xl sm:text-3xl lg:text-4xl font-bold text-gray-900 dark:text-white mb-2 leading-tight truncate">
                    {title}
                  </h1>
                )}
                {subtitle && (
                  <p className="text-sm sm:text-base text-gray-600 dark:text-gray-400 font-medium">
                    {subtitle}
                  </p>
                )}
              </div>
              {actions && <div className="flex flex-col sm:flex-row gap-2 sm:gap-3 w-full sm:w-auto">{actions}</div>}
            </div>
          </div>
        )}

        {/* Content */}
        <div className="animate-fade-in-up" style={{ animationDelay: '0.1s' }}>
          {children}
        </div>
      </div>
    </div>
  );
};

interface PageHeaderProps {
  title: string;
  subtitle?: string;
  actions?: React.ReactNode;
  icon?: React.ReactNode;
  gradient?: boolean;
}

export const PageHeader: React.FC<PageHeaderProps> = ({
  title,
  subtitle,
  actions,
  icon,
  gradient = false,
}) => {
  return (
    <div
      className={cn(
        'rounded-2xl p-6 mb-8',
        gradient
          ? 'bg-gradient-to-r from-brand-light-blue to-brand-light-blue/80 text-white'
          : 'glass-card-strong'
      )}
    >
      <div className="flex items-center justify-between">
        <div className="flex items-center space-x-4">
          {icon && (
            <div
              className={cn(
                'p-3 rounded-xl',
                gradient
                  ? 'bg-white/20'
                  : 'bg-brand-light-blue/10 text-brand-light-blue'
              )}
            >
              {icon}
            </div>
          )}
          <div className="flex-1 min-w-0">
            <h1
              className={cn(
                'text-xl sm:text-2xl lg:text-3xl font-bold mb-1 leading-tight truncate',
                gradient ? 'text-white' : 'text-gray-900 dark:text-white'
              )}
            >
              {title}
            </h1>
            {subtitle && (
              <p
                className={cn(
                  'text-xs sm:text-sm',
                  gradient
                    ? 'text-white/90'
                    : 'text-gray-600 dark:text-gray-400'
                )}
              >
                {subtitle}
              </p>
            )}
          </div>
        </div>
        {actions && <div className="flex gap-3">{actions}</div>}
      </div>
    </div>
  );
};

interface SectionProps {
  title?: string;
  description?: string;
  children: React.ReactNode;
  className?: string;
  actions?: React.ReactNode;
}

export const Section: React.FC<SectionProps> = ({
  title,
  description,
  children,
  className,
  actions,
}) => {
  return (
    <div className={cn('mb-8', className)}>
      {(title || actions) && (
        <div className="flex items-center justify-between mb-4">
          <div>
            {title && (
              <h2 className="text-xl md:text-2xl font-bold text-gray-900 dark:text-white">
                {title}
              </h2>
            )}
            {description && (
              <p className="text-sm text-gray-600 dark:text-gray-400 mt-1">
                {description}
              </p>
            )}
          </div>
          {actions && <div className="flex gap-3">{actions}</div>}
        </div>
      )}
      {children}
    </div>
  );
};

