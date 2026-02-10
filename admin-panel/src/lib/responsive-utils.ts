/**
 * Responsive Utilities for Mobile-First Design
 * Provides helper functions and constants for consistent responsive behavior
 */

export const breakpoints = {
  sm: '640px',
  md: '768px',
  lg: '1024px',
  xl: '1280px',
  '2xl': '1536px',
} as const;

/**
 * Responsive spacing utilities
 */
export const spacing = {
  mobile: {
    container: 'px-4 py-4',
    section: 'space-y-4',
    card: 'p-4',
    gap: 'gap-3',
  },
  tablet: {
    container: 'sm:px-6 sm:py-6',
    section: 'sm:space-y-6',
    card: 'sm:p-6',
    gap: 'sm:gap-4',
  },
  desktop: {
    container: 'lg:px-8 lg:py-8',
    section: 'lg:space-y-8',
    card: 'lg:p-8',
    gap: 'lg:gap-6',
  },
} as const;

/**
 * Responsive text sizes
 */
export const textSizes = {
  h1: 'text-2xl sm:text-3xl lg:text-4xl',
  h2: 'text-xl sm:text-2xl lg:text-3xl',
  h3: 'text-lg sm:text-xl lg:text-2xl',
  h4: 'text-base sm:text-lg lg:text-xl',
  body: 'text-sm sm:text-base',
  small: 'text-xs sm:text-sm',
} as const;

/**
 * Responsive grid columns
 */
export const gridCols = {
  1: 'grid-cols-1',
  2: 'grid-cols-1 sm:grid-cols-2',
  3: 'grid-cols-1 sm:grid-cols-2 lg:grid-cols-3',
  4: 'grid-cols-1 sm:grid-cols-2 lg:grid-cols-4',
  6: 'grid-cols-2 sm:grid-cols-3 lg:grid-cols-6',
} as const;

/**
 * Responsive flex direction
 */
export const flexDirection = {
  row: 'flex-col sm:flex-row',
  column: 'flex-col',
  rowReverse: 'flex-col-reverse sm:flex-row-reverse',
} as const;

/**
 * Responsive width utilities
 */
export const widths = {
  full: 'w-full',
  auto: 'w-full sm:w-auto',
  half: 'w-full sm:w-1/2',
  third: 'w-full sm:w-1/3',
  quarter: 'w-full sm:w-1/4',
} as const;

/**
 * Responsive button sizes
 */
export const buttonSizes = {
  sm: 'text-xs px-3 py-1.5 sm:text-sm sm:px-4 sm:py-2',
  md: 'text-sm px-4 py-2 sm:text-base sm:px-6 sm:py-3',
  lg: 'text-base px-6 py-3 sm:text-lg sm:px-8 sm:py-4',
} as const;

/**
 * Responsive icon sizes
 */
export const iconSizes = {
  sm: 'h-3 w-3 sm:h-4 sm:w-4',
  md: 'h-4 w-4 sm:h-5 sm:w-5',
  lg: 'h-5 w-5 sm:h-6 sm:w-6',
  xl: 'h-6 w-6 sm:h-8 sm:w-8',
} as const;

/**
 * Combine responsive classes
 */
export function responsiveClass(...classes: (string | undefined | false)[]): string {
  return classes.filter(Boolean).join(' ');
}

/**
 * Responsive container classes
 */
export const container = {
  base: 'w-full mx-auto',
  padding: spacing.mobile.container + ' ' + spacing.tablet.container + ' ' + spacing.desktop.container,
  maxWidth: {
    sm: 'max-w-sm',
    md: 'max-w-md',
    lg: 'max-w-lg',
    xl: 'max-w-xl',
    '2xl': 'max-w-2xl',
    '4xl': 'max-w-4xl',
    '6xl': 'max-w-6xl',
    '7xl': 'max-w-7xl',
    full: 'max-w-full',
  },
} as const;

/**
 * Responsive table wrapper classes
 */
export const tableWrapper = {
  base: 'w-full overflow-x-auto -mx-4 sm:mx-0',
  container: 'inline-block min-w-full align-middle',
  padding: 'px-4 sm:px-0',
} as const;

/**
 * Responsive form classes
 */
export const form = {
  container: 'space-y-4 sm:space-y-6',
  grid: {
    two: 'grid grid-cols-1 sm:grid-cols-2 gap-4',
    three: 'grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4',
  },
  field: 'w-full',
  label: 'text-sm sm:text-base font-semibold',
  input: 'text-sm sm:text-base',
} as const;

/**
 * Responsive card classes
 */
export const card = {
  base: 'rounded-lg sm:rounded-xl',
  padding: spacing.mobile.card + ' ' + spacing.tablet.card,
  gap: spacing.mobile.gap + ' ' + spacing.tablet.gap,
} as const;

/**
 * Responsive dialog/modal classes
 */
export const dialog = {
  content: 'max-w-[95vw] sm:max-w-md lg:max-w-lg xl:max-w-xl 2xl:max-w-2xl',
  padding: 'p-4 sm:p-6',
  header: 'space-y-2 sm:space-y-3',
  footer: 'flex-col sm:flex-row gap-2 sm:gap-3',
} as const;
