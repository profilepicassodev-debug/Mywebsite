import React from 'react';
import { cn } from '@/lib/utils';

interface GlassInputProps extends React.InputHTMLAttributes<HTMLInputElement> {
  label?: string;
  error?: string;
  icon?: React.ReactNode;
  iconPosition?: 'left' | 'right';
  helperText?: string;
  suffix?: React.ReactNode;
}

export const GlassInput = React.forwardRef<HTMLInputElement, GlassInputProps>(({
  label,
  error,
  icon,
  iconPosition = 'left',
  helperText,
  suffix,
  className,
  id,
  name,
  ...props
}, ref) => {
  // Generate an ID if not provided (for label association)
  const inputId = id || (label ? `glass-input-${label.toLowerCase().replace(/\s+/g, '-')}-${Math.random().toString(36).substr(2, 9)}` : `glass-input-${Math.random().toString(36).substr(2, 9)}`);
  // Generate a name if not provided (for form autofill)
  const inputName = name || (label ? label.toLowerCase().replace(/\s+/g, '-') : inputId);
  
  return (
    <div className="w-full">
      {label && (
        <label 
          htmlFor={inputId}
          className="block text-sm font-semibold text-gray-700 dark:text-gray-300 mb-2"
        >
          {label}
        </label>
      )}
      <div className="relative">
        {icon && iconPosition === 'left' && (
          <div className="absolute left-4 top-1/2 -translate-y-1/2 text-gray-500 dark:text-gray-400 z-10">
            {icon}
          </div>
        )}
        <input
          ref={ref}
          id={inputId}
          name={inputName}
          className={cn(
            'input-glass w-full',
            icon && iconPosition === 'left' && 'pl-12',
            icon && iconPosition === 'right' && !suffix && 'pr-12',
            suffix && 'pr-12',
            error && 'border-red-500 focus:border-red-500 focus:ring-red-500/20',
            className
          )}
          {...props}
        />
        {icon && iconPosition === 'right' && !suffix && (
          <div className="absolute right-4 top-1/2 -translate-y-1/2 text-gray-500 dark:text-gray-400 z-10">
            {icon}
          </div>
        )}
        {suffix && (
          <div className="absolute right-4 top-1/2 -translate-y-1/2 z-10">
            {suffix}
          </div>
        )}
      </div>
      {error && (
        <p className="mt-2 text-sm text-red-600 dark:text-red-400">{error}</p>
      )}
      {helperText && !error && (
        <p className="mt-2 text-sm text-gray-500 dark:text-gray-400">
          {helperText}
        </p>
      )}
    </div>
  );
});

GlassInput.displayName = 'GlassInput';

interface GlassTextareaProps extends React.TextareaHTMLAttributes<HTMLTextAreaElement> {
  label?: string;
  error?: string;
  helperText?: string;
}

export const GlassTextarea: React.FC<GlassTextareaProps> = ({
  label,
  error,
  helperText,
  className,
  id,
  name,
  ...props
}) => {
  // Generate an ID if not provided (for label association)
  const textareaId = id || (label ? `glass-textarea-${label.toLowerCase().replace(/\s+/g, '-')}-${Math.random().toString(36).substr(2, 9)}` : `glass-textarea-${Math.random().toString(36).substr(2, 9)}`);
  // Generate a name if not provided (for form autofill)
  const textareaName = name || (label ? label.toLowerCase().replace(/\s+/g, '-') : textareaId);
  
  return (
    <div className="w-full">
      {label && (
        <label 
          htmlFor={textareaId}
          className="block text-sm font-semibold text-gray-700 dark:text-gray-300 mb-2"
        >
          {label}
        </label>
      )}
      <textarea
        id={textareaId}
        name={textareaName}
        className={cn(
          'input-glass w-full min-h-[100px] resize-y',
          error && 'border-red-500 focus:border-red-500 focus:ring-red-500/20',
          className
        )}
        {...props}
      />
      {error && (
        <p className="mt-2 text-sm text-red-600 dark:text-red-400">{error}</p>
      )}
      {helperText && !error && (
        <p className="mt-2 text-sm text-gray-500 dark:text-gray-400">
          {helperText}
        </p>
      )}
    </div>
  );
};

interface GlassSelectProps extends React.SelectHTMLAttributes<HTMLSelectElement> {
  label?: string;
  error?: string;
  helperText?: string;
  options: Array<{ value: string; label: string }>;
}

export const GlassSelect: React.FC<GlassSelectProps> = ({
  label,
  error,
  helperText,
  options,
  className,
  id,
  name,
  ...props
}) => {
  // Generate an ID if not provided (for label association)
  const selectId = id || (label ? `glass-select-${label.toLowerCase().replace(/\s+/g, '-')}-${Math.random().toString(36).substr(2, 9)}` : `glass-select-${Math.random().toString(36).substr(2, 9)}`);
  // Generate a name if not provided (for form autofill)
  const selectName = name || (label ? label.toLowerCase().replace(/\s+/g, '-') : selectId);
  
  return (
    <div className="w-full">
      {label && (
        <label 
          htmlFor={selectId}
          className="block text-sm font-semibold text-gray-700 dark:text-gray-300 mb-2"
        >
          {label}
        </label>
      )}
      <select
        id={selectId}
        name={selectName}
        className={cn(
          'input-glass w-full appearance-none cursor-pointer',
          error && 'border-red-500 focus:border-red-500 focus:ring-red-500/20',
          className
        )}
        {...props}
      >
        {options.map((option) => (
          <option key={option.value} value={option.value}>
            {option.label}
          </option>
        ))}
      </select>
      {error && (
        <p className="mt-2 text-sm text-red-600 dark:text-red-400">{error}</p>
      )}
      {helperText && !error && (
        <p className="mt-2 text-sm text-gray-500 dark:text-gray-400">
          {helperText}
        </p>
      )}
    </div>
  );
};

