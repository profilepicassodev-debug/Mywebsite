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
    <div className="flex h-screen relative overflow-hidden">
      {/* Animated Background */}
      <div className="fixed inset-0 animated-gradient opacity-20"></div>
      
      {/* Mobile sidebar */}
      <div
        className={cn(
          'fixed inset-0 z-40 lg:hidden',
          sidebarOpen ? 'block' : 'hidden'
        )}
      >
        <div className="fixed inset-0 glass-modal" onClick={() => setSidebarOpen(false)} />
        <div className="fixed inset-y-0 left-0 flex w-64 flex-col glass-sidebar">
          <div className="flex h-16 flex-shrink-0 items-center px-4 glass-gradient border-b border-white/10">
            <div className="flex items-center space-x-2">
              <div className="h-8 w-8 rounded-lg bg-white/20 backdrop-blur-md flex items-center justify-center neon-glow">
                <Icons name="Dumbbell" className="h-5 w-5 text-white" />
              </div>
              <h1 className="text-xl font-bold text-white drop-shadow-lg">TheXL Gym</h1>
            </div>
          </div>
          <nav className="flex-1 overflow-y-auto">
            <div className="space-y-1 px-2 py-4">
              {navItems.map((item) => (
                <Link
                  key={item.href}
                  href={item.href}
                  onClick={() => setSidebarOpen(false)}
                  className={cn(
                    'flex items-center px-4 py-3 text-sm font-medium rounded-lg transition-all duration-200',
                    pathname === item.href || pathname?.startsWith(`${item.href}/`)
                      ? 'glass-card text-white neon-glow'
                      : 'text-white/80 hover:glass-card hover:text-white'
                  )}
                >
                  <Icons name={item.icon as any} className="mr-3 h-5 w-5" />
                  {item.title}
                </Link>
              ))}
            </div>
          </nav>
        </div>
      </div>

      {/* Static sidebar for desktop */}
      <div className="hidden lg:fixed lg:inset-y-0 lg:flex lg:w-72 lg:flex-col z-30">
        <div className="flex min-h-0 flex-1 flex-col glass-sidebar">
          {/* Logo/Brand */}
          <div className="flex h-20 flex-shrink-0 items-center px-6 glass-gradient border-b border-white/10">
            <div className="flex items-center space-x-3">
              <div className="h-10 w-10 rounded-xl bg-white/20 backdrop-blur-md flex items-center justify-center neon-glow float">
                <Icons name="Dumbbell" className="h-6 w-6 text-white" />
              </div>
              <div>
                <h1 className="text-xl font-bold text-white drop-shadow-lg">TheXL Gym</h1>
                <p className="text-xs text-white/70">Fitness Management</p>
              </div>
            </div>
          </div>
          
          {/* Navigation */}
          <div className="flex flex-1 flex-col overflow-y-auto">
            <nav className="flex-1 space-y-2 px-4 py-6">
              <div className="mb-4">
                <p className="px-3 text-xs font-semibold text-white/60 uppercase tracking-wider">
                  Navigation
                </p>
              </div>
              {navItems.map((item) => {
                const isActive = pathname === item.href || pathname?.startsWith(`${item.href}/`);
                return (
                  <Link
                    key={item.href}
                    href={item.href}
                    className={cn(
                      'flex items-center px-4 py-3 text-sm font-medium rounded-xl transition-all duration-300 group',
                      isActive
                        ? 'glass-card text-white neon-glow scale-105'
                        : 'text-white/70 hover:glass-card hover:text-white hover:scale-102'
                    )}
                  >
                    <Icons 
                      name={item.icon as any} 
                      className={cn(
                        'mr-3 h-5 w-5 flex-shrink-0 transition-transform duration-300',
                        isActive ? 'text-white scale-110' : 'text-white/60 group-hover:scale-110'
                      )} 
                    />
                    <span className="truncate">{item.title}</span>
                    {isActive && (
                      <div className="ml-auto h-2 w-2 rounded-full bg-white neon-glow animate-pulse"></div>
                    )}
                  </Link>
                );
              })}
            </nav>
            
            {/* Quick Stats or Info */}
            <div className="border-t border-white/10 p-4">
              <div className="glass-card rounded-xl p-4">
                <p className="text-xs font-medium text-white/60 mb-1">Current Role</p>
                <p className="text-sm font-semibold text-white capitalize">
                  {userRole.replace('_', ' ')}
                </p>
              </div>
            </div>
          </div>
          
          {/* User Profile Footer */}
          <div className="flex flex-shrink-0 border-t border-white/10 p-4">
            <div className="flex items-center w-full glass-card rounded-xl p-3">
              <div className="inline-flex h-12 w-12 items-center justify-center rounded-xl bg-gradient-to-br from-blue-500/30 to-purple-500/30 backdrop-blur-md border border-white/20 shadow-lg">
                <span className="font-bold leading-none text-white text-base">
                  {userInitials}
                </span>
              </div>
              <div className="ml-3 flex-1 min-w-0">
                <p className="text-sm font-semibold text-white truncate">
                  {session.user.name}
                </p>
                <p className="text-xs text-white/60 truncate">
                  {session.user.email}
                </p>
              </div>
              <Button
                variant="ghost"
                size="sm"
                className="ml-2 h-9 w-9 p-0 glass-button text-white/80 hover:text-white"
                onClick={() => signOut({ callbackUrl: '/login' })}
                title="Sign out"
              >
                <Icons name="LogOut" className="h-4 w-4" />
              </Button>
            </div>
          </div>
        </div>
      </div>

      {/* Main content */}
      <div className="flex flex-1 flex-col lg:pl-72 relative z-10">
        {/* Top Header Bar */}
        <div className="sticky top-0 z-20 flex h-20 flex-shrink-0 glass-header">
          <div className="flex items-center justify-between w-full px-4 sm:px-6 lg:px-8">
            <div className="flex items-center">
              <button
                type="button"
                className="px-2 text-white/80 hover:text-white focus:outline-none focus:ring-2 focus:ring-inset focus:ring-white/50 lg:hidden glass-button rounded-lg"
                onClick={() => setSidebarOpen(true)}
              >
                <span className="sr-only">Open sidebar</span>
                <Icons name="Menu" className="h-6 w-6" />
              </button>
              <div className="ml-4 lg:ml-0">
                <h1 className="text-2xl font-bold text-white drop-shadow-lg">
                  {navItems.find((item) => pathname === item.href || pathname?.startsWith(`${item.href}/`))?.title || 'Dashboard'}
                </h1>
                <p className="text-sm text-white/70 hidden sm:block">
                  {session.user.name} • {userRole.replace('_', ' ')}
                </p>
              </div>
            </div>
            <div className="flex items-center space-x-3">
              <div className="hidden sm:block text-right">
                <p className="text-sm font-medium text-white">{session.user?.name || 'User'}</p>
                <p className="text-xs text-white/60 capitalize">{userRole?.replace('_', ' ') || 'Role'}</p>
              </div>
              <Button
                variant="outline"
                size="sm"
                onClick={() => signOut({ callbackUrl: '/login' })}
                className="flex items-center space-x-2 glass-button text-white/80 hover:text-white border-white/20"
              >
                <Icons name="LogOut" className="h-4 w-4" />
                <span className="hidden sm:inline">Sign Out</span>
              </Button>
            </div>
          </div>
        </div>

        {/* Main Content Area */}
        <main className="flex-1 overflow-y-auto">
          <div className="py-8">
            <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
              {children}
            </div>
          </div>
        </main>
      </div>
    </div>
  );
}
