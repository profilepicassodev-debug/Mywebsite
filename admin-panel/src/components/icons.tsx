import * as LucideIcons from 'lucide-react';
import { LucideIcon } from 'lucide-react';

type IconName = keyof typeof LucideIcons;

interface IconProps extends React.SVGProps<SVGSVGElement> {
  name: IconName | string;
}

// Icon name mapping for common mismatches
const iconNameMap: Record<string, string> = {
  'LayoutDashboard': 'Layout',
  'User': 'User',
  'Users': 'Users',
  'Briefcase': 'Briefcase',
  'CreditCard': 'CreditCard',
  'FileText': 'FileText',
  'UserCog': 'UserCog',
  'MapPin': 'MapPin',
  'ClipboardList': 'ClipboardList',
  'MonitorSmartphone': 'MonitorSmartphone',
  'UserCheck': 'UserCheck',
  'Salad': 'Salad',
  'Dumbbell': 'Dumbbell',
  'Coffee': 'Coffee',
  'Truck': 'Truck',
  'ShoppingBag': 'ShoppingBag',
  'Car': 'Car',
  'Wrench': 'Wrench',
  'BarChart3': 'BarChart3',
  'TrendingUp': 'TrendingUp',
  'Shield': 'Shield',
  'Settings': 'Settings',
};

export function Icons({ name, ...props }: IconProps) {
  // Try mapped name first, then original name
  const mappedName = iconNameMap[name] || name;
  let IconComponent = LucideIcons[mappedName as IconName] as LucideIcon;
  
  // If not found, try original name
  if (!IconComponent || typeof IconComponent !== 'function') {
    IconComponent = LucideIcons[name as IconName] as LucideIcon;
  }
  
  if (!IconComponent || typeof IconComponent !== 'function') {
    // Silently return null instead of warning to reduce console noise
    return null;
  }
  return <IconComponent {...props} />;
}

// Re-export all icons for direct usage
export * from 'lucide-react';
