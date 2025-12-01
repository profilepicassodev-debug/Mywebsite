import { ReactNode } from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { useAuthStore } from '@/store/auth-store';
import { LogoText } from '@/components/logo';
import { 
  LogOut, 
  User, 
  Home, 
  Users, 
  Calendar, 
  CreditCard, 
  FileText, 
  Settings, 
  BarChart2, 
  Dumbbell, 
  Utensils, 
  Plus, 
  CalendarDays, 
  LayoutGrid, 
  List, 
  PlusCircle, 
  UserPlus, 
  Shield, 
  DollarSign, 
  CalendarCheck, 
  Settings2, 
  Mail, 
  Plug2 
} from 'lucide-react';

type NavItem = {
  name: string;
  href: string;
  icon: ReactNode;
  children?: NavItem[];
};

export default function AdminLayout({ children }: { children: ReactNode }) {
  const pathname = usePathname();
  const { logout, user } = useAuthStore();

  const navigation: NavItem[] = [
    { name: 'Dashboard', href: '/admin/dashboard', icon: <Home className="h-5 w-5" /> },
    { 
      name: 'Members', 
      href: '/admin/members', 
      icon: <Users className="h-5 w-5" />,
      children: [
        { name: 'All Members', href: '/admin/members', icon: <Users className="h-4 w-4" /> },
        { name: 'Add New', href: '/admin/members/new', icon: <Plus className="h-4 w-4" /> },
        { name: 'Attendance', href: '/admin/attendance', icon: <Calendar className="h-4 w-4" /> },
      ]
    },
    { 
      name: 'Classes', 
      href: '/admin/classes', 
      icon: <Calendar className="h-5 w-5" />,
      children: [
        { name: 'Schedule', href: '/admin/classes/schedule', icon: <CalendarDays className="h-4 w-4" /> },
        { name: 'Manage Classes', href: '/admin/classes', icon: <LayoutGrid className="h-4 w-4" /> },
      ]
    },
    { 
      name: 'Payments', 
      href: '/admin/payments', 
      icon: <CreditCard className="h-5 w-5" />,
      children: [
        { name: 'All Payments', href: '/admin/payments', icon: <List className="h-4 w-4" /> },
        { name: 'Record Payment', href: '/admin/payments/new', icon: <PlusCircle className="h-4 w-4" /> },
        { name: 'Invoices', href: '/admin/payments/invoices', icon: <FileText className="h-4 w-4" /> },
      ]
    },
    { 
      name: 'Plans', 
      href: '/admin/membership-plans', 
      icon: <FileText className="h-5 w-5" />,
      children: [
        { name: 'Membership Plans', href: '/admin/membership-plans', icon: <CreditCard className="h-4 w-4" /> },
        { name: 'Workout Plans', href: '/admin/workout-plans', icon: <Dumbbell className="h-4 w-4" /> },
        { name: 'Nutrition Plans', href: '/admin/nutrition-plans', icon: <Utensils className="h-4 w-4" /> },
      ]
    },
    { 
      name: 'Staff', 
      href: '/admin/staff', 
      icon: <User className="h-5 w-5" />,
      children: [
        { name: 'All Staff', href: '/admin/staff', icon: <Users className="h-4 w-4" /> },
        { name: 'Add Staff', href: '/admin/staff/new', icon: <UserPlus className="h-4 w-4" /> },
        { name: 'Roles & Permissions', href: '/admin/staff/roles', icon: <Shield className="h-4 w-4" /> },
      ]
    },
    { 
      name: 'Reports', 
      href: '/admin/reports', 
      icon: <BarChart2 className="h-5 w-5" />,
      children: [
        { name: 'Financial', href: '/admin/reports/financial', icon: <DollarSign className="h-4 w-4" /> },
        { name: 'Attendance', href: '/admin/reports/attendance', icon: <CalendarCheck className="h-4 w-4" /> },
        { name: 'Membership', href: '/admin/reports/membership', icon: <Users className="h-4 w-4" /> },
      ]
    },
    { 
      name: 'Settings', 
      href: '/admin/settings', 
      icon: <Settings className="h-5 w-5" />,
      children: [
        { name: 'General', href: '/admin/settings/general', icon: <Settings2 className="h-4 w-4" /> },
        { name: 'Email Templates', href: '/admin/settings/email', icon: <Mail className="h-4 w-4" /> },
        { name: 'Integrations', href: '/admin/settings/integrations', icon: <Plug2 className="h-4 w-4" /> },
      ]
    },
  ];

  const isActive = (href: string) => {
    return pathname === href || pathname?.startsWith(`${href}/`);
  };

  return (
    <div className="flex h-screen bg-gray-50 dark:bg-gray-900">
      {/* Sidebar */}
      <div className="hidden md:flex md:flex-shrink-0">
        <div className="flex flex-col w-64 border-r border-gray-200 dark:border-gray-700 bg-white dark:bg-gray-800">
          <div className="flex flex-col flex-grow pt-5 pb-4 overflow-y-auto">
            <div className="flex items-center flex-shrink-0 px-4">
              <LogoText size="md" variant="default" />
            </div>
            <div className="mt-5 flex-1 flex flex-col">
              <nav className="flex-1 px-2 space-y-1">
                {navigation.map((item) => (
                  <div key={item.name}>
                    <Link
                      href={item.href}
                      className={`group flex items-center px-2 py-2 text-sm font-medium rounded-md transition-colors ${
                        isActive(item.href)
                          ? 'bg-brand-light-blue/20 text-brand-light-blue dark:bg-brand-light-blue/30 dark:text-brand-light-blue'
                          : 'text-gray-600 hover:bg-brand-yellow/10 hover:text-gray-900 dark:text-gray-300 dark:hover:bg-gray-700 dark:hover:text-white'
                      }`}
                    >
                      <span className="mr-3">{item.icon}</span>
                      {item.name}
                    </Link>
                    {item.children && isActive(item.href) && (
                      <div className="ml-4 mt-1 space-y-1">
                        {item.children.map((child) => (
                          <Link
                            key={child.name}
                            href={child.href}
                            className={`group flex items-center px-3 py-1.5 text-sm rounded-md transition-colors ${
                              isActive(child.href)
                                ? 'text-brand-light-blue dark:text-brand-light-blue font-medium'
                                : 'text-gray-500 hover:text-gray-900 dark:text-gray-400 dark:hover:text-white'
                            }`}
                          >
                            {child.name}
                          </Link>
                        ))}
                      </div>
                    )}
                  </div>
                ))}
              </nav>
            </div>
          </div>
          <div className="flex-shrink-0 flex border-t border-gray-200 dark:border-gray-700 p-4">
            <div className="flex items-center">
              <div className="h-9 w-9 rounded-full bg-gray-200 dark:bg-gray-600 flex items-center justify-center">
                <User className="h-5 w-5 text-gray-500 dark:text-gray-300" />
              </div>
              <div className="ml-3">
                <p className="text-sm font-medium text-gray-700 dark:text-gray-200">
                  {user?.name || 'Admin User'}
                </p>
                <p className="text-xs font-medium text-gray-500 dark:text-gray-400 group-hover:text-gray-700">
                  {user?.role || 'Admin'}
                </p>
              </div>
            </div>
            <button
              onClick={logout}
              className="ml-auto p-1.5 rounded-md text-gray-400 hover:text-gray-500 hover:bg-gray-100 dark:hover:bg-gray-700"
            >
              <LogOut className="h-5 w-5" />
            </button>
          </div>
        </div>
      </div>

      {/* Main content */}
      <div className="flex flex-col w-0 flex-1 overflow-hidden">
        <main className="flex-1 relative z-0 overflow-y-auto focus:outline-none">
          <div className="py-6">
            <div className="max-w-7xl mx-auto px-4 sm:px-6 md:px-8">
              {children}
            </div>
          </div>
        </main>
      </div>
    </div>
  );
}
