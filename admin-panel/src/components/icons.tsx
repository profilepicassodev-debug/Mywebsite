import * as LucideIcons from 'lucide-react';

type IconName = keyof typeof LucideIcons;

interface IconProps extends React.SVGProps<SVGSVGElement> {
  name: IconName | string;
}

export function Icons({ name, ...props }: IconProps) {
  const IconComponent = LucideIcons[name as IconName];
  if (!IconComponent) {
    console.warn(`Icon "${name}" not found in lucide-react`);
    return null;
  }
  return <IconComponent {...props} />;
}

// Re-export all icons for direct usage
export * from 'lucide-react';
