'use client';

import { useState } from 'react';
import { useSession } from 'next-auth/react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { NAV_ITEMS, UserRole } from '@/types/user';
import { cn } from '@/lib/utils';
import { Button } from '@/components/ui/button';
import { Icons } from '@/components/icons';
import { signOut } from 'next-auth/react';
import { LogoText } from '@/components/logo';
import { LogOut, X, Menu as MenuIcon } from 'lucide-react';
import { LocationSelector } from '@/components/location-selector';
import { LocationBadge } from '@/components/location-badge';

export function DashboardLayout({ children }: { children: React.ReactNode }) {
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const { data: session } = useSession();
  const pathname = usePathname();

  if (!session) return null;

  const navItems = NAV_ITEMS[session.user.role as UserRole] || [];
  const userRole = session.user.role;
  const userInitials = session.user.name
    .split(' ')
    .map((n) => n[0])
    .join('')
    .toUpperCase();

  return (
    <div className="flex h-screen relative overflow-hidden bg-gradient-to-br from-gray-50 via-white to-gray-50">
      {/* Subtle background pattern */}
      <div className="fixed inset-0 opacity-[0.02]" style={{
        backgroundImage: `linear-gradient(rgba(135, 206, 235, 0.1) 1px, transparent 1px), linear-gradient(90deg, rgba(135, 206, 235, 0.1) 1px, transparent 1px)`,
        backgroundSize: '50px 50px'
      }}></div>

      {/* Mobile sidebar overlay */}
      {sidebarOpen && (
        <div
          className="fixed inset-0 z-40 lg:hidden bg-gray-900/50 backdrop-blur-sm animate-fade-in-up"
          onClick={() => setSidebarOpen(false)}
        />
      )}
      
      {/* Mobile sidebar */}
      <div
        className={cn(
          'fixed inset-y-0 left-0 z-50 w-72 transform transition-transform duration-300 ease-in-out lg:hidden',
          sidebarOpen ? 'translate-x-0' : '-translate-x-full'
        )}
      >
        <div className="sidebar-premium h-full flex flex-col shadow-2xl">
          {/* Mobile header */}
          <div className="flex items-center justify-between h-20 px-6 border-b border-gray-200/50">
            <LogoText size="md" variant="default" />
            <button
              onClick={() => setSidebarOpen(false)}
              className="p-2 rounded-lg hover:bg-gray-100 transition-colors"
            >
              <X className="h-5 w-5 text-gray-600" />
            </button>
          </div>
          
          {/* Mobile navigation */}
          <nav className="flex-1 overflow-y-auto px-4 py-6">
            {navItems.map((item) => {
              const isActive = pathname === item.href || pathname?.startsWith(`${item.href}/`);
              return (
                <Link
                  key={item.href}
                  href={item.href}
                  onClick={() => setSidebarOpen(false)}
                  className={cn(
                    'sidebar-nav-item',
                    isActive && 'active'
                  )}
                >
                  <Icons name={item.icon as any} className="h-5 w-5 mr-3 flex-shrink-0" />
                  <span className="truncate">{item.title}</span>
                </Link>
              );
            })}
          </nav>

          {/* Mobile user section */}
          <div className="border-t border-gray-200/50 p-4">
            <div className="glass-card-premium rounded-2xl p-4 relative overflow-hidden">
              <div className="absolute top-0 right-0 w-24 h-24 gradient-orb-blue opacity-30"></div>
              <div className="relative z-10">
                <div className="flex items-center mb-4">
                  <div className="inline-flex h-12 w-12 items-center justify-center rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] shadow-lg ring-2 ring-white/50">
                    <span className="font-black text-white text-sm">{userInitials}</span>
                  </div>
                  <div className="ml-3 flex-1 min-w-0">
                    <p className="text-sm font-black text-gray-900 truncate">{session.user.name}</p>
                    <p className="text-xs text-gray-600 font-semibold truncate capitalize">{userRole.replace('_', ' ')}</p>
                  </div>
                </div>
                <button
                  onClick={() => signOut({ callbackUrl: '/login' })}
                  className="w-full flex items-center justify-center px-4 py-3 bg-gradient-to-r from-red-500 to-red-600 text-white rounded-xl font-black text-sm hover:from-red-600 hover:to-red-700 transition-all shadow-lg hover:shadow-xl border-2 border-white/30"
                >
                  <LogOut className="h-4 w-4 mr-2" />
                  Sign Out
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Desktop sidebar */}
      <div className="hidden lg:flex lg:w-72 lg:flex-col z-30 relative">
        <div className="sidebar-premium h-full flex flex-col">
          {/* Logo */}
          <div className="flex h-20 items-center px-6 border-b border-gray-200/50">
            <LogoText size="md" variant="default" />
          </div>
          
          {/* Location Selector (for superadmin) */}
          <LocationSelector />
          
          {/* Navigation */}
          <nav className="flex-1 overflow-y-auto px-4 py-6 space-y-1">
              {navItems.map((item) => {
                const isActive = pathname === item.href || pathname?.startsWith(`${item.href}/`);
                return (
                  <Link
                    key={item.href}
                    href={item.href}
                    className={cn(
                    'sidebar-nav-item',
                    isActive && 'active'
                    )}
                  >
                  <Icons name={item.icon as any} className={cn(
                    'h-5 w-5 mr-3 flex-shrink-0 transition-colors',
                    isActive ? 'text-[#87CEEB]' : 'text-gray-500'
                  )} />
                    <span className="truncate">{item.title}</span>
                  </Link>
                );
              })}
            </nav>
            
          {/* Current Role Badge */}
          <div className="px-4 pb-4">
            <div className="glass-card-premium rounded-2xl p-4 relative overflow-hidden">
              <div className="absolute top-0 right-0 w-20 h-20 gradient-orb-blue opacity-30"></div>
              <div className="relative z-10">
                <p className="text-xs font-bold text-gray-600 mb-1 uppercase tracking-wider">Current Role</p>
                <p className="text-sm font-black text-gray-900 capitalize mb-2">{userRole.replace('_', ' ')}</p>
                <LocationBadge />
              </div>
            </div>
          </div>
          
          {/* User Profile & Sign Out */}
          <div className="border-t border-gray-200/50 p-4">
            <div className="glass-card-premium rounded-2xl p-4 relative overflow-hidden">
              <div className="absolute top-0 right-0 w-24 h-24 gradient-orb-blue opacity-30"></div>
              <div className="relative z-10">
                <div className="flex items-center mb-4">
                  <div className="inline-flex h-12 w-12 items-center justify-center rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] shadow-lg ring-2 ring-white/50">
                    <span className="font-black text-white text-sm">{userInitials}</span>
                  </div>
                  <div className="ml-3 flex-1 min-w-0">
                    <p className="text-sm font-black text-gray-900 truncate">{session.user.name}</p>
                    <p className="text-xs text-gray-600 font-semibold truncate">{session.user.email}</p>
                  </div>
                </div>
                <button
                  onClick={() => signOut({ callbackUrl: '/login' })}
                  className="w-full flex items-center justify-center px-4 py-3 bg-gradient-to-r from-red-500 to-red-600 text-white rounded-xl font-black text-sm hover:from-red-600 hover:to-red-700 transition-all shadow-lg hover:shadow-xl hover:scale-105 active:scale-95 border-2 border-white/30"
                >
                  <LogOut className="h-4 w-4 mr-2" />
                  Sign Out
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Main content - NO TOP BAR */}
      <div className="flex-1 flex flex-col lg:pl-0 relative z-10 overflow-hidden">
        {/* Mobile menu button - floating */}
              <button
                type="button"
          className="lg:hidden fixed top-4 left-4 z-30 p-3 glass-card-premium rounded-xl shadow-lg"
                onClick={() => setSidebarOpen(true)}
              >
          <MenuIcon className="h-6 w-6 text-white" />
              </button>

        {/* Main Content Area - Full height, no header */}
        <main className="flex-1 overflow-y-auto">
          <div className="py-8 px-4 sm:px-6 lg:px-8 max-w-[1600px] mx-auto">
              {children}
          </div>
        </main>
      </div>
    </div>
  );
}
