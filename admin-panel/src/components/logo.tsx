import React from 'react';
import Image from 'next/image';
import { cn } from '@/lib/utils';

interface LogoProps {
  className?: string;
  size?: 'sm' | 'md' | 'lg' | 'xl';
  showTagline?: boolean;
  variant?: 'default' | 'light' | 'dark';
  iconClassName?: string;
  textClassName?: string;
}

const sizeClasses = {
  sm: { icon: 'h-8 w-8', text: 'text-base', container: 'h-10' },
  md: { icon: 'h-10 w-10', text: 'text-xl', container: 'h-12' },
  lg: { icon: 'h-12 w-12', text: 'text-2xl', container: 'h-16' },
  xl: { icon: 'h-16 w-16', text: 'text-3xl', container: 'h-20' },
};

export function Logo({ 
  className, 
  size = 'md', 
  showTagline = false,
  variant = 'default',
  iconClassName,
  textClassName
}: LogoProps) {
  const sizes = sizeClasses[size];
  
  return (
    <div className={cn('flex items-center space-x-3', className)}>
      {/* Logo Image */}
      <div className={cn(
        'flex items-center justify-center rounded-full overflow-hidden',
        sizes.container,
        sizes.container,
        'shadow-lg',
        iconClassName
      )}>
        <Image
          src="/TheXlGymlogo.png"
          alt="theXL gym logo"
          width={size === 'sm' ? 32 : size === 'md' ? 40 : size === 'lg' ? 48 : 64}
          height={size === 'sm' ? 32 : size === 'md' ? 40 : size === 'lg' ? 48 : 64}
          className="object-contain"
          priority
          unoptimized
        />
      </div>
      
      {/* Text */}
      <div className="flex flex-col">
        <h1 className={cn(
          'font-bold leading-tight',
          sizes.text,
          variant === 'dark' ? 'text-white' : 'text-gray-900',
          textClassName
        )}>
          <span className={variant === 'dark' ? 'text-white' : 'text-gray-900'}>the</span>
          <span className="text-[#87CEEB]">XL</span>
          <span className="text-[#87CEEB]"> gym</span>
          <span className="text-xs align-super">®</span>
        </h1>
        {showTagline && (
          <p className={cn(
            'text-xs italic leading-none mt-0.5',
            variant === 'dark' ? 'text-white/70' : 'text-gray-600'
          )}>
            Fitness is life
          </p>
        )}
      </div>
    </div>
  );
}

// Text-only logo variant for headers
export function LogoText({ 
  className, 
  size = 'md',
  variant = 'default'
}: Omit<LogoProps, 'showTagline' | 'iconClassName' | 'textClassName'>) {
  const textSizeClasses = {
    sm: 'text-lg',
    md: 'text-xl',
    lg: 'text-2xl',
    xl: 'text-3xl',
  };
  
  const iconSizes = {
    sm: { width: 28, height: 28 },
    md: { width: 36, height: 36 },
    lg: { width: 44, height: 44 },
    xl: { width: 56, height: 56 },
  };
  
  return (
    <div className={cn('flex items-center space-x-3', className)}>
      <div className={cn(
        'rounded-full flex items-center justify-center overflow-hidden',
        'shadow-lg',
        size === 'sm' ? 'h-10 w-10' : 
        size === 'md' ? 'h-12 w-12' : 
        size === 'lg' ? 'h-16 w-16' : 'h-20 w-20'
      )}>
        <Image
          src="/TheXlGymlogo.png"
          alt="theXL gym logo"
          width={iconSizes[size].width}
          height={iconSizes[size].height}
          className="object-contain"
          priority
          unoptimized
        />
      </div>
      <div className="flex flex-col">
        <h1 className={cn(
          'font-bold leading-tight',
          textSizeClasses[size],
          variant === 'dark' ? 'text-white' : 'text-gray-900'
        )}>
          <span className={variant === 'dark' ? 'text-white' : 'text-gray-900'}>the</span>
          <span className="text-[#87CEEB]">XL</span>
          <span className="text-[#87CEEB]"> gym</span>
          <span className="text-xs align-super">®</span>
        </h1>
        {size !== 'sm' && (
          <p className={cn(
            'text-xs italic leading-none mt-0.5',
            variant === 'dark' ? 'text-white/70' : 'text-gray-600'
          )}>
            Fitness is life
          </p>
        )}
      </div>
    </div>
  );
}
