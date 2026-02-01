'use client';

import { useState, useEffect, useRef } from 'react';
import { useSession } from 'next-auth/react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { NAV_ITEMS, UserRole } from '@/types/user';
import { cn } from '@/lib/utils';
import { signOut } from 'next-auth/react';
import { 
  LogOut, 
  X,
  Layout,
  MapPin,
  Users,
  UserCog,
  ClipboardList,
  CreditCard,
  MonitorSmartphone,
  Salad,
  Dumbbell,
  Coffee,
  Truck,
  ShoppingBag,
  Waves,
  Target,
  TrendingUp,
  BarChart3,
  Settings,
  UserCheck,
  FileText,
  Briefcase,
  Car,
  Wrench,
  Shield,
  Calendar,
  ClipboardCheck,
  Package,
  DollarSign,
  Fingerprint,
  UserPlus,
  AlertTriangle,
  Gift,
  MessageSquare,
  Phone,
  Activity,
  Pause,
  Database,
  LucideIcon
} from 'lucide-react';
import { LocationBadge } from '@/components/location-badge';

// Icon mapping from string names to Lucide icon components
const iconMap: Record<string, LucideIcon> = {
  'LayoutDashboard': Layout,
  'Layout': Layout,
  'MapPin': MapPin,
  'Users': Users,
  'UserCog': UserCog,
  'ClipboardList': ClipboardList,
  'CreditCard': CreditCard,
  'MonitorSmartphone': MonitorSmartphone,
  'Salad': Salad,
  'Dumbbell': Dumbbell,
  'Coffee': Coffee,
  'Truck': Truck,
  'ShoppingBag': ShoppingBag,
  'Waves': Waves,
  'Target': Target,
  'TrendingUp': TrendingUp,
  'BarChart3': BarChart3,
  'Settings': Settings,
  'UserCheck': UserCheck,
  'FileText': FileText,
  'Briefcase': Briefcase,
  'Car': Car,
  'Wrench': Wrench,
  'Shield': Shield,
  'User': Users,
  'Calendar': Calendar,
  'ClipboardCheck': ClipboardCheck,
  'Package': Package,
  'DollarSign': DollarSign,
  'Fingerprint': Fingerprint,
  'UserPlus': UserPlus,
  'AlertTriangle': AlertTriangle,
  'Gift': Gift,
  'MessageSquare': MessageSquare,
  'Phone': Phone,
  'Activity': Activity,
  'Pause': Pause,
  'Database': Database,
};

// Color mapping for icons - assigns vibrant colors based on icon type
const getIconColor = (iconName: string, title: string): string => {
  const colorMap: Record<string, string> = {
    // Dashboard - Blue
    'LayoutDashboard': '#3B82F6',
    'Layout': '#3B82F6',
    
    // Users & Members - Purple
    'Users': '#8B5CF6',
    'User': '#8B5CF6',
    'UserCog': '#8B5CF6',
    'UserCheck': '#8B5CF6',
    'UserPlus': '#8B5CF6',
    
    // Financial - Green
    'CreditCard': '#10B981',
    'DollarSign': '#10B981',
    'Pause': '#6366F1', // Indigo for freeze/pause
    
    // Locations & Maps - Cyan
    'MapPin': '#06B6D4',
    
    // Lists & Forms - Orange
    'ClipboardList': '#F59E0B',
    'ClipboardCheck': '#F59E0B',
    'FileText': '#F59E0B',
    
    // Enquiries & Communication - Pink
    'MonitorSmartphone': '#EC4899',
    'Phone': '#EC4899',
    'MessageSquare': '#EC4899',
    
    // Health & Fitness - Emerald
    'Salad': '#10B981',
    'Dumbbell': '#10B981',
    'Activity': '#10B981',
    
    // Operations - Indigo
    'Truck': '#6366F1',
    'ShoppingBag': '#6366F1',
    'Package': '#6366F1',
    
    // Water/Swimming - Sky Blue
    'Waves': '#0EA5E9',
    
    // Targets & Performance - Amber
    'Target': '#F59E0B',
    'TrendingUp': '#F59E0B',
    
    // Analytics & Reports - Blue
    'BarChart3': '#3B82F6',
    
    // Settings - Slate
    'Settings': '#64748B',
    
    // Calendar - Rose
    'Calendar': '#F43F5E',
    
    // Database & Integration - Cyan/Teal
    'Database': '#14B8A6',
    
    // Alerts - Red
    'AlertTriangle': '#EF4444',
    
    // Gifts & Special - Violet
    'Gift': '#A855F7',
    
    // Security - Teal
    'Fingerprint': '#14B8A6',
    
    // Coffee - Brown/Amber
    'Coffee': '#D97706',
    
    // Maintenance - Gray
    'Wrench': '#6B7280',
    'Car': '#6B7280',
    
    // Security/Admin - Indigo
    'Shield': '#6366F1',
    'Briefcase': '#6366F1',
  };
  
  // Try icon name first, then title
  return colorMap[iconName] || colorMap[title] || '#3B82F6'; // Default to blue
};

interface CircularDrawerProps {
  isOpen: boolean;
  onClose: () => void;
}

export function CircularDrawer({ isOpen, onClose }: CircularDrawerProps) {
  const { data: session } = useSession();
  const pathname = usePathname();
  const drawerRef = useRef<HTMLDivElement>(null);

  // Close drawer when clicking outside - MUST be before early return (React Hooks rule)
  useEffect(() => {
    const handleClickOutside = (event: MouseEvent) => {
      if (drawerRef.current && !drawerRef.current.contains(event.target as Node)) {
        // Don't close if clicking on the toggle button
        const target = event.target as HTMLElement;
        if (!target.closest('[data-drawer-toggle]')) {
          onClose();
        }
      }
    };

    if (isOpen) {
      document.addEventListener('mousedown', handleClickOutside);
      return () => document.removeEventListener('mousedown', handleClickOutside);
    }
  }, [isOpen, onClose]);

  // Early return after all hooks
  if (!session) return null;

  const navItems = NAV_ITEMS[session.user.role as UserRole] || [];
  const userRole = session.user.role;
  const userInitials = session.user.name
    .split(' ')
    .map((n) => n[0])
    .join('')
    .toUpperCase();

  // Calculate positions for pie diagram layout
  const totalItems = navItems.length;
  const angleStep = (360 / totalItems) * (Math.PI / 180); // Convert to radians
  const radius = 180; // Distance from center - increased to accommodate all tabs
  // Center point - will be relative to the centered container
  const centerX = 500; // Center of the 1000px container
  const centerY = 500;

  return (
    <>
      {/* Backdrop */}
      {isOpen && (
        <div
          className="fixed inset-0 z-[9998] bg-black/10 backdrop-blur-sm transition-opacity duration-300"
          onClick={onClose}
        />
      )}

      {/* Circular Drawer Container - Centered */}
      <div
        ref={drawerRef}
        className={cn(
          'fixed z-[9999] transition-all duration-500 ease-out overflow-visible',
          isOpen 
            ? 'opacity-100 pointer-events-auto' 
            : 'opacity-0 pointer-events-none',
          isOpen
            ? 'top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2'
            : 'top-4 left-4'
        )}
        style={{
          transformOrigin: isOpen ? 'center center' : 'top left',
          width: isOpen ? '1000px' : '80px',
          height: isOpen ? '1000px' : '80px',
        }}
        onMouseEnter={() => {
          // Keep drawer open when hovering over it
        }}
        onMouseLeave={(e) => {
          // Only close if mouse leaves the entire drawer area
          const rect = drawerRef.current?.getBoundingClientRect();
          if (rect && (e.clientX < rect.left || e.clientX > rect.right || e.clientY < rect.top || e.clientY > rect.bottom)) {
            // Mouse left the drawer area
          }
        }}
      >
        {/* Center Circle - Logo/User */}
        <Link
          href="/profile"
          onClick={onClose}
          className={cn(
            'absolute w-20 h-20 rounded-full bg-white/95 backdrop-blur-md flex items-center justify-center shadow-2xl border-4 border-white z-10 hover:scale-110 transition-transform cursor-pointer',
            isOpen ? 'top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2' : 'top-0 left-0'
          )}
        >
          <div className="w-16 h-16 rounded-full bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-lg">
            <span className="font-black text-white text-lg">{userInitials}</span>
          </div>
          
          {/* Close button */}
          {isOpen && (
            <button
              onClick={(e) => {
                e.preventDefault();
                e.stopPropagation();
                onClose();
              }}
              className="absolute top-0 right-0 w-9 h-9 rounded-full bg-red-500 hover:bg-red-600 text-white flex items-center justify-center shadow-xl transition-all hover:scale-110 z-20 border-2 border-white -translate-y-1/2 translate-x-1/2"
            >
              <X className="h-5 w-5" />
            </button>
          )}
        </Link>

        {/* Navigation Items - Pie Layout */}
        {navItems.map((item, index) => {
          const isActive = pathname === item.href || pathname?.startsWith(`${item.href}/`);
          // Start from top (-90 degrees) and distribute evenly
          const angle = (index * angleStep) - (Math.PI / 2);
          const x = centerX + Math.cos(angle) * radius;
          const y = centerY + Math.sin(angle) * radius;

          return (
            <Link
              key={item.href}
              href={item.href}
              onClick={onClose}
              className={cn(
                'absolute w-20 h-20 rounded-full flex items-center justify-center transition-all duration-500 hover:scale-125 group',
                isActive
                  ? 'border-[#87CEEB] bg-white/95 scale-110'
                  : 'border-gray-400 bg-white/95 hover:border-[#87CEEB] hover:bg-white/95',
                isOpen ? 'opacity-100 scale-100' : 'opacity-0 scale-0'
              )}
              style={{
                backgroundColor: 'rgba(255, 255, 255, 0.95)',
                backdropFilter: 'blur(20px) saturate(180%)',
                WebkitBackdropFilter: 'blur(20px) saturate(180%)',
                border: isActive ? (() => {
                  const color = getIconColor(item.icon, item.title);
                  const r = parseInt(color.slice(1, 3), 16);
                  const g = parseInt(color.slice(3, 5), 16);
                  const b = parseInt(color.slice(5, 7), 16);
                  return `2px solid rgba(${r}, ${g}, ${b}, 0.5)`;
                })() : '2px solid rgba(156, 163, 175, 0.3)',
                boxShadow: `
                  0 10px 40px rgba(31, 38, 135, 0.1),
                  0 2px 8px rgba(31, 38, 135, 0.06),
                  inset 0 2px 0 rgba(255, 255, 255, 0.9),
                  ${isActive ? (() => {
                    const color = getIconColor(item.icon, item.title);
                    const r = parseInt(color.slice(1, 3), 16);
                    const g = parseInt(color.slice(3, 5), 16);
                    const b = parseInt(color.slice(5, 7), 16);
                    return `0 0 30px rgba(${r}, ${g}, ${b}, 0.3)`;
                  })() : ''}
                `,
                left: `${x - 40}px`, // Center the 80px (w-20) circle
                top: `${y - 40}px`,
                transitionDelay: isOpen ? `${index * 40}ms` : '0ms',
                zIndex: 10 + index,
              }}
              title={item.title}
            >
              <div className="flex items-center justify-center w-full h-full relative z-20">
                {(() => {
                  const IconComponent = iconMap[item.icon] || Layout;
                  const baseColor = getIconColor(item.icon, item.title);
                  const iconColor = isActive ? baseColor : baseColor;
                  // Convert hex to rgba for gradient
                  const hexToRgba = (hex: string, alpha: number) => {
                    const r = parseInt(hex.slice(1, 3), 16);
                    const g = parseInt(hex.slice(3, 5), 16);
                    const b = parseInt(hex.slice(5, 7), 16);
                    return `rgba(${r}, ${g}, ${b}, ${alpha})`;
                  };
                  return (
                    <div 
                      className="inline-flex items-center justify-center p-4 rounded-[20px] transition-all duration-300 group-hover:scale-[1.15] group-hover:rotate-[10deg]"
                      style={{ 
                        background: `linear-gradient(135deg, ${hexToRgba(iconColor, 0.3)} 0%, ${hexToRgba(iconColor, 0.2)} 100%)`, 
                        border: `1px solid ${hexToRgba(iconColor, 0.3)}`,
                        boxShadow: `
                          0 10px 30px rgba(0, 0, 0, 0.15),
                          inset 0 1px 0 rgba(255, 255, 255, 0.3),
                          ${isActive ? `0 0 20px ${hexToRgba(iconColor, 0.4)}` : ''}
                        `,
                        backdropFilter: 'blur(10px) saturate(180%)',
                        WebkitBackdropFilter: 'blur(10px) saturate(180%)',
                      }}
                      onMouseEnter={(e) => {
                        e.currentTarget.style.boxShadow = `
                          0 15px 40px rgba(0, 0, 0, 0.2),
                          inset 0 1px 0 rgba(255, 255, 255, 0.4),
                          0 0 25px ${hexToRgba(iconColor, 0.5)}
                        `;
                      }}
                      onMouseLeave={(e) => {
                        e.currentTarget.style.boxShadow = `
                          0 10px 30px rgba(0, 0, 0, 0.15),
                          inset 0 1px 0 rgba(255, 255, 255, 0.3),
                          ${isActive ? `0 0 20px ${hexToRgba(iconColor, 0.4)}` : ''}
                        `;
                      }}
                    >
                      <IconComponent
                        className="h-6 w-6 transition-all duration-300"
                        style={{ color: iconColor }}
                      />
                    </div>
                  );
                })()}
              </div>
              {/* Tooltip with better visibility */}
              {isOpen && (
                <span className="absolute left-full ml-4 px-4 py-2 rounded-xl bg-white/95 backdrop-blur-md text-sm font-black text-gray-900 whitespace-nowrap opacity-0 group-hover:opacity-100 transition-opacity pointer-events-none z-50 border-2 border-[#87CEEB]/30 shadow-xl">
                  {item.title}
                </span>
              )}
            </Link>
          );
        })}

        {/* User Profile & Sign Out - Positioned at extreme left */}
        {isOpen && (
          <div
            className="fixed bottom-6 left-0 bg-white/95 backdrop-blur-md rounded-r-2xl rounded-tl-none rounded-bl-none p-5 w-72 shadow-2xl border-r-3 border-t-3 border-b-3 border-white/80 transition-all duration-500 z-50"
            style={{
              transitionDelay: `${totalItems * 40}ms`,
              opacity: isOpen ? 1 : 0,
            }}
          >
            <div className="flex items-center mb-4">
              <div className="inline-flex h-12 w-12 items-center justify-center rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] shadow-lg ring-2 ring-white/50 mr-3 flex-shrink-0">
                <span className="font-black text-white text-sm">{userInitials}</span>
              </div>
              <div className="flex-1 min-w-0">
                <p className="text-sm font-black text-gray-900 truncate">{session.user.name}</p>
                <p className="text-xs text-gray-700 font-bold truncate capitalize">{userRole.replace('_', ' ')}</p>
                <p className="text-xs text-gray-500 truncate mt-1">{session.user.email}</p>
              </div>
            </div>
            <div className="mb-4">
              <LocationBadge />
            </div>
            <button
              onClick={() => signOut({ callbackUrl: '/login' })}
              className="w-full flex items-center justify-center px-4 py-2.5 bg-gradient-to-r from-red-500 to-red-600 text-white rounded-xl font-black text-sm hover:from-red-600 hover:to-red-700 transition-all shadow-lg hover:shadow-xl hover:scale-105 active:scale-95 border-2 border-white/30"
            >
              <LogOut className="h-4 w-4 mr-2" />
              Sign Out
            </button>
          </div>
        )}
      </div>
    </>
  );
}

