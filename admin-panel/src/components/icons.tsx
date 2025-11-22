import * as LucideIcons from 'lucide-react';

type IconName = keyof typeof LucideIcons;

interface IconProps extends React.SVGProps<SVGSVGElement> {
  name: IconName;
}

export function Icons({ name, ...props }: IconProps) {
  const IconComponent = LucideIcons[name];
  return <IconComponent {...props} />;
}

// Re-export all icons for direct usage
export * from 'lucide-react';
