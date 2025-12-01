import * as React from 'react';
import { cva, type VariantProps } from 'class-variance-authority';
import { cn } from '@/lib/utils';

const buttonVariants = cva(
  'inline-flex items-center justify-center rounded-md text-sm font-medium transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 disabled:opacity-50 disabled:pointer-events-none ring-offset-background',
  {
      variants: {
        variant: {
          default: 'bg-brand-light-blue text-white hover:bg-brand-light-blue/90 font-semibold shadow-sm hover:shadow-md transition-all',
          destructive: 'bg-red-600 text-white hover:bg-red-700 font-semibold shadow-sm hover:shadow-md transition-all',
          outline: 'border-2 border-brand-light-blue bg-transparent hover:bg-brand-light-blue hover:text-white text-brand-light-blue font-semibold transition-all',
          secondary: 'bg-brand-yellow text-black hover:bg-brand-yellow/90 font-semibold shadow-sm hover:shadow-md transition-all',
          ghost: 'hover:bg-brand-light-blue/10 hover:text-brand-light-blue text-gray-700 dark:text-gray-300 font-medium transition-all',
          link: 'underline-offset-4 hover:underline text-brand-light-blue font-medium',
        },
      size: {
        default: 'h-10 py-2 px-4',
        sm: 'h-9 px-3 rounded-md',
        lg: 'h-11 px-8 rounded-md',
        icon: 'h-10 w-10',
      },
    },
    defaultVariants: {
      variant: 'default',
      size: 'default',
    },
  }
);

export interface ButtonProps
  extends React.ButtonHTMLAttributes<HTMLButtonElement>,
    VariantProps<typeof buttonVariants> {
  asChild?: boolean;
}

const Button = React.forwardRef<HTMLButtonElement, ButtonProps>(
  ({ className, variant, size, asChild = false, ...props }, ref) => {
    const Comp = asChild ? 'button' : 'button';
    return (
      <Comp
        className={cn(buttonVariants({ variant, size, className }))}
        ref={ref}
        {...props}
      />
    );
  }
);
Button.displayName = 'Button';

export { Button, buttonVariants };
