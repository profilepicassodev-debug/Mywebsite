export type UserRole = 
  | 'super_admin'    // Full access
  | 'superadmin'     // Full access (alias)
  | 'admin'          // Admin access (includes operations manager functionality)
  | 'accountant'     // Accountant
  | 'front_desk'     // Front Office
  | 'back_office'    // Back Office
  | 'pt_manager'      // PT Manager
  | 'trainer'         // Trainer
  | 'nutritionist'    // Nutritionist
  | 'cafe'           // Cafe Staff
  | 'studio_manager'; // CrossFit/Spinning Studio Manager

export interface User {
  id: string;
  name: string;
  email: string;
  role: UserRole;
  permissions: string[];
  isActive: boolean;
  lastLogin?: Date;
  createdAt: Date;
  updatedAt: Date;
}

// Permission types
export type Permission = 
  // User Management
  | 'user:create' | 'user:read' | 'user:update' | 'user:delete'
  // Member Management
  | 'member:create' | 'member:read' | 'member:update' | 'member:delete'
  // Staff Management
  | 'staff:create' | 'staff:read' | 'staff:update' | 'staff:delete'
  // Financial
  | 'payment:create' | 'payment:read' | 'payment:update'
  // Sales
  | 'sale:manage'
  // Targets
  | 'target:manage' | 'targets:create' | 'targets:read' | 'targets:update'
  // Plans
  | 'plan:approve'
  // Reports
  | 'report:view'
  // Settings
  | 'settings:manage'
  // Classes
  | 'class:read' | 'class:create' | 'class:update' | 'class:delete';

// Role to permissions mapping
export const ROLE_PERMISSIONS: Record<UserRole, Permission[]> = {
  super_admin: [
    'user:create', 'user:read', 'user:update', 'user:delete',
    'member:create', 'member:read', 'member:update', 'member:delete',
    'staff:create', 'staff:read', 'staff:update', 'staff:delete',
    'payment:create', 'payment:read', 'payment:update',
    'report:view',
    'settings:manage',
    'targets:create', 'targets:read', 'targets:update', // Operations manager functionality
    'sale:manage', // Operations manager functionality
    'class:read' // Operations manager functionality
  ],
  superadmin: [
    'user:create', 'user:read', 'user:update', 'user:delete',
    'member:create', 'member:read', 'member:update', 'member:delete',
    'staff:create', 'staff:read', 'staff:update', 'staff:delete',
    'payment:create', 'payment:read', 'payment:update',
    'report:view',
    'settings:manage',
    'targets:create', 'targets:read', 'targets:update', // Operations manager functionality
    'sale:manage', // Operations manager functionality
    'class:read' // Operations manager functionality
  ],
  admin: [
    'user:read', 'user:update',
    'member:create', 'member:read', 'member:update',
    'staff:read', 'staff:update', // Can approve trainer leaves and manage trainers (from operations)
    'payment:create', 'payment:read',
    'report:view',
    'targets:create', 'targets:read', 'targets:update', // Can set sales targets for front desk, back office, and PT targets (from operations)
    'sale:manage', // Can manage sales, merchandising, and sales reports (from operations)
    'class:read' // Can view classes
  ],
  accountant: [
    'payment:create', 'payment:read', 'payment:update',
    'report:view'
  ],
  front_desk: [
    'member:create', 'member:read', 'member:update',
    'payment:create', 'payment:read'
  ],
  back_office: [
    'member:read', 'member:update',
    'report:view'
  ],
  pt_manager: [
    'staff:read', 'staff:update',
    'member:read', 'member:update',
    'report:view'
  ],
  trainer: [
    'member:read',
    'report:view'
  ],
  nutritionist: [
    'member:read', 'member:update',
    'report:view'
  ],
  cafe: [
    'member:read',
    'report:view'
  ],
  studio_manager: [
    'member:read',
    'staff:read',
    'report:view'
  ]
};

// Navigation items based on roles
export const NAV_ITEMS: Record<UserRole, Array<{
  title: string;
  href: string;
  icon: string;
  permissions: Permission[];
}>> = {
  super_admin: [
    // Main Dashboard
    { title: 'Dashboard', href: '/admin/superadmin-dashboard', icon: 'LayoutDashboard', permissions: ['user:read'] },
    
    // Core Management
    { title: 'Locations', href: '/admin/locations', icon: 'MapPin', permissions: ['settings:manage'] },
    { title: 'Members', href: '/admin/members', icon: 'Users', permissions: ['member:read'] },
    { title: 'Users', href: '/admin/users', icon: 'UserCog', permissions: ['user:read'] },
    
    // Enquiries & Registration
    { title: 'Enquiries', href: '/admin/enquiries', icon: 'ClipboardList', permissions: ['member:read'] },
    
    // Financial
    { title: 'Payments', href: '/admin/payments', icon: 'CreditCard', permissions: ['payment:read'] },
    
    // Departments
    { title: 'Front Desk', href: '/admin/front-desk', icon: 'MonitorSmartphone', permissions: ['member:read'] },
    // { title: 'HRM', href: '/hrm/dashboard', icon: 'UserCheck', permissions: ['staff:read'] }, // HRM disabled
    { title: 'Nutrition', href: '/nutritionist/dashboard', icon: 'Salad', permissions: ['member:read'] },
    { title: 'Classes', href: '/admin/classes', icon: 'Dumbbell', permissions: ['member:read'] },
    { title: 'Cafe', href: '/cafe', icon: 'Coffee', permissions: ['member:read'] },
    
    // Operations (formerly operations manager)
    { title: 'Vendors', href: '/vendors', icon: 'Truck', permissions: ['staff:read'] },
    { title: 'Merchandise', href: '/merchandise', icon: 'ShoppingBag', permissions: ['staff:read'] },
    { title: 'Front Office Targets', href: '/operations/front-office-targets', icon: 'Target', permissions: ['targets:create'] },
    { title: 'Back Office Targets', href: '/operations/back-office-targets', icon: 'Target', permissions: ['targets:create'] },
    { title: 'Front Office Performance', href: '/operations/front-office-performance', icon: 'TrendingUp', permissions: ['targets:read'] },
    { title: 'Back Office Performance', href: '/operations/back-office-performance', icon: 'TrendingUp', permissions: ['targets:read'] },
    
    // Integrations
    { title: 'eSSL Integration', href: '/admin/essl', icon: 'Fingerprint', permissions: ['member:read'] },
    { title: 'eSSL Database', href: '/admin/essl-database', icon: 'Database', permissions: ['member:read'] },
    
    // Settings
    { title: 'Settings', href: '/admin/settings', icon: 'Settings', permissions: ['settings:manage'] },
  ],
  admin: [
    // Main Dashboard - Location-specific
    { title: 'Dashboard', href: '/admin/dashboard', icon: 'LayoutDashboard', permissions: ['user:read'] },
    
    // Core Management
    { title: 'Members', href: '/admin/members', icon: 'Users', permissions: ['member:read'] },
    { title: 'Users', href: '/admin/users', icon: 'UserCog', permissions: ['user:read'] },
    
    // Enquiries & Registration
    { title: 'Enquiries', href: '/admin/enquiries', icon: 'ClipboardList', permissions: ['member:read'] },
    
    // Financial
    { title: 'Payments', href: '/admin/payments', icon: 'CreditCard', permissions: ['payment:read'] },
    { title: 'Membership Freeze', href: '/admin/membership-freeze', icon: 'Pause', permissions: ['member:read'] },
    
    // Departments
    { title: 'Front Desk', href: '/admin/front-desk', icon: 'MonitorSmartphone', permissions: ['member:read'] },
    { title: 'Nutrition', href: '/nutritionist/dashboard', icon: 'Salad', permissions: ['member:read'] },
    { title: 'Classes', href: '/admin/classes', icon: 'Dumbbell', permissions: ['member:read'] },
    { title: 'Cafe', href: '/cafe', icon: 'Coffee', permissions: ['member:read'] },
    
    // Operations (formerly operations manager)
    { title: 'Vendors', href: '/vendors', icon: 'Truck', permissions: ['staff:read'] },
    { title: 'Merchandise', href: '/merchandise', icon: 'ShoppingBag', permissions: ['staff:read'] },
    { title: 'Front Office Targets', href: '/operations/front-office-targets', icon: 'Target', permissions: ['targets:create'] },
    { title: 'Back Office Targets', href: '/operations/back-office-targets', icon: 'Target', permissions: ['targets:create'] },
    { title: 'Front Office Performance', href: '/operations/front-office-performance', icon: 'TrendingUp', permissions: ['targets:read'] },
    { title: 'Back Office Performance', href: '/operations/back-office-performance', icon: 'TrendingUp', permissions: ['targets:read'] },
    
    // Integrations
    { title: 'eSSL Integration', href: '/admin/essl', icon: 'Fingerprint', permissions: ['member:read'] },
    { title: 'eSSL Database', href: '/admin/essl-database', icon: 'Database', permissions: ['member:read'] },
    
    // Settings
    { title: 'Settings', href: '/admin/settings', icon: 'Settings', permissions: ['settings:manage'] },
  ],
  // operations: removed - functionality moved to admin/superadmin
  accountant: [
    { title: 'Dashboard', href: '/accountant/dashboard', icon: 'LayoutDashboard', permissions: [] },
    { title: 'PT Sessions', href: '/accountant/pt-sessions', icon: 'Calendar', permissions: ['payment:read'] },
    { title: 'Staff Attendance', href: '/accountant/staff-attendance', icon: 'Users', permissions: ['payment:read'] },
    { title: 'Appointment Letters', href: '/accountant/appointment-letters', icon: 'FileText', permissions: ['payment:read'] },
    { title: 'Leaves', href: '/accountant/leaves', icon: 'Calendar', permissions: ['payment:read'] },
    { title: 'Gym Checklist', href: '/accountant/gym-checklist', icon: 'ClipboardCheck', permissions: ['payment:read'] },
    { title: 'Gym Stock', href: '/accountant/gym-stock', icon: 'Package', permissions: ['payment:read'] },
    { title: 'Gym Expenses', href: '/accountant/gym-expenses', icon: 'DollarSign', permissions: ['payment:read'] },
    { title: 'PT Slot Sheet', href: '/accountant/pt-slot-sheet', icon: 'Calendar', permissions: ['payment:read'] },
    { title: 'Cash Handover', href: '/accountant/cash-handover', icon: 'DollarSign', permissions: ['payment:read'] },
    { title: 'Reports', href: '/accountant/reports', icon: 'FileText', permissions: ['report:view'] },
  ],
  front_desk: [
    { title: 'Dashboard', href: '/front-desk/dashboard', icon: 'LayoutDashboard', permissions: [] },
    { title: 'Classes', href: '/admin/classes', icon: 'Calendar', permissions: ['class:read'] },
    { title: 'Attendance (eSSL)', href: '/front-desk/attendance', icon: 'Fingerprint', permissions: ['member:read'] },
    { title: 'eSSL Database', href: '/admin/essl-database', icon: 'Database', permissions: ['member:read'] },
    { title: 'Enquiries', href: '/front-desk/enquiries', icon: 'FileText', permissions: ['member:read'] },
    { title: 'Registrations', href: '/front-desk/registrations', icon: 'UserPlus', permissions: ['member:create'] },
    { title: 'Slot Bookings', href: '/front-desk/bookings', icon: 'Calendar', permissions: ['member:read'] },
    { title: 'Membership Expiry', href: '/front-desk/membership-expiry', icon: 'AlertTriangle', permissions: ['member:read'] },
    { title: 'Buddy Referrals', href: '/front-desk/buddy-referrals', icon: 'UserPlus', permissions: ['member:read'] },
    { title: 'New Member Checklist', href: '/front-desk/new-member-checklist', icon: 'ClipboardCheck', permissions: ['member:read'] },
    { title: 'Birthday Wishes', href: '/front-desk/birthday-wishes', icon: 'Gift', permissions: ['member:read'] },
    { title: 'Membership Accessories', href: '/front-desk/membership-accessories', icon: 'Gift', permissions: ['member:read'] },
    { title: 'BC & Nutrition Appointment', href: '/front-desk/bc-nutrition-appointment', icon: 'Calendar', permissions: ['member:read'] },
    { title: 'Referral Extension', href: '/front-desk/buddy-referral-extension', icon: 'Gift', permissions: ['member:read'] },
  ],
  back_office: [
    { title: 'Dashboard', href: '/back-office', icon: 'LayoutDashboard', permissions: [] },
    { title: 'Thumb Attendance', href: '/back-office/thumb-attendance', icon: 'Fingerprint', permissions: ['member:read'] },
    { title: 'Follow-up Calls', href: '/front-desk/follow-up', icon: 'Phone', permissions: ['member:read'] },
    { title: 'Absent Follow-up', href: '/back-office/absent-followup', icon: 'Phone', permissions: ['member:read'] },
    { title: 'Membership Expiry', href: '/front-desk/membership-expiry', icon: 'AlertTriangle', permissions: ['member:read'] },
    { title: 'Service Calls', href: '/front-desk/service-calls', icon: 'Phone', permissions: ['member:read'] },
    { title: 'Daily Follow-up Report', href: '/back-office/daily-followup-report', icon: 'FileText', permissions: ['report:view'] },
    { title: 'Birthday Wishes', href: '/back-office/birthday-wishes', icon: 'Gift', permissions: ['member:read'] },
    { title: 'Reports', href: '/back-office/reports', icon: 'FileText', permissions: ['report:view'] },
  ],
  pt_manager: [
    // Dashboard removed - PT Managers use mobile app only
    { title: 'Classes', href: '/admin/classes', icon: 'Calendar', permissions: ['class:read'] },
    { title: 'InBody BC', href: '/admin/inbody', icon: 'Activity', permissions: ['member:read'] },
    { title: 'PT Sessions', href: '/pt-manager/sessions', icon: 'Calendar', permissions: ['member:read'] },
    { title: 'PT Targets', href: '/pt-manager/targets', icon: 'Target', permissions: ['report:view'] },
    { title: 'PT Trial', href: '/pt-manager/pt-trial', icon: 'PlayCircle', permissions: ['member:read'] },
    { title: 'Massage', href: '/pt-manager/massage', icon: 'Spa', permissions: ['member:read'] },
    { title: 'Therapist Profiles', href: '/pt-manager/massage/therapist-profiles', icon: 'User', permissions: ['member:read'] },
    { title: 'Appointment Sheet', href: '/pt-manager/massage/appointment-sheet', icon: 'Calendar', permissions: ['member:read'] },
    { title: 'Massage Checklist', href: '/pt-manager/massage/checklist', icon: 'ClipboardCheck', permissions: ['member:read'] },
    { title: 'Massage Stock', href: '/pt-manager/massage/stock', icon: 'Package', permissions: ['member:read'] },
    { title: 'Reports', href: '/pt-manager/reports', icon: 'FileText', permissions: ['report:view'] },
  ],
  trainer: [
    // Dashboard removed - Trainers use mobile app only
    { title: 'InBody BC', href: '/admin/inbody', icon: 'Activity', permissions: ['member:read'] },
    { title: 'PT Sessions', href: '/trainer/pt-sessions', icon: 'Calendar', permissions: ['member:read'] },
    { title: 'Profile', href: '/trainer/profile', icon: 'User', permissions: [] },
  ],
  nutritionist: [
    { title: 'Dashboard', href: '/nutritionist/dashboard', icon: 'LayoutDashboard', permissions: [] },
    { title: 'BC Reports', href: '/nutritionist/bc-reports', icon: 'FileText', permissions: ['member:read'] },
    { title: 'Appointments', href: '/nutritionist/appointments', icon: 'Calendar', permissions: ['member:read'] },
    { title: 'Supplements', href: '/nutritionist/supplements', icon: 'Package', permissions: ['member:read'] },
    { title: 'Plan Notifications', href: '/nutritionist/plan-notifications', icon: 'Bell', permissions: ['member:read'] },
    { title: 'Result Sheet Upload', href: '/nutritionist/result-sheet', icon: 'Upload', permissions: ['member:read'] },
  ],
  cafe: [
    { title: 'Orders', href: '/cafe', icon: 'ShoppingCart', permissions: [] },
    { title: 'Menu', href: '/cafe/menu', icon: 'Utensils', permissions: [] },
    { title: 'Stock', href: '/cafe/stock', icon: 'Package', permissions: [] },
  ],
  // Superadmin (lowercase alias) - same as super_admin
  superadmin: [
    // Main Dashboard
    { title: 'Dashboard', href: '/admin/superadmin-dashboard', icon: 'LayoutDashboard', permissions: ['user:read'] },
    
    // Core Management
    { title: 'Locations', href: '/admin/locations', icon: 'MapPin', permissions: ['settings:manage'] },
    { title: 'Members', href: '/admin/members', icon: 'Users', permissions: ['member:read'] },
    { title: 'Users', href: '/admin/users', icon: 'UserCog', permissions: ['user:read'] },
    
    // Enquiries & Registration
    { title: 'Enquiries', href: '/admin/enquiries', icon: 'ClipboardList', permissions: ['member:read'] },
    
    // Financial
    { title: 'Payments', href: '/admin/payments', icon: 'CreditCard', permissions: ['payment:read'] },
    
    // Departments
    { title: 'Front Desk', href: '/admin/front-desk', icon: 'MonitorSmartphone', permissions: ['member:read'] },
    // { title: 'HRM', href: '/hrm/dashboard', icon: 'UserCheck', permissions: ['staff:read'] }, // HRM disabled
    { title: 'Nutrition', href: '/nutritionist/dashboard', icon: 'Salad', permissions: ['member:read'] },
    { title: 'Classes', href: '/admin/classes', icon: 'Dumbbell', permissions: ['member:read'] },
    { title: 'Cafe', href: '/cafe', icon: 'Coffee', permissions: ['member:read'] },
    
    // Operations (formerly operations manager)
    { title: 'Vendors', href: '/vendors', icon: 'Truck', permissions: ['staff:read'] },
    { title: 'Merchandise', href: '/merchandise', icon: 'ShoppingBag', permissions: ['staff:read'] },
    { title: 'Front Office Targets', href: '/operations/front-office-targets', icon: 'Target', permissions: ['targets:create'] },
    { title: 'Back Office Targets', href: '/operations/back-office-targets', icon: 'Target', permissions: ['targets:create'] },
    { title: 'Front Office Performance', href: '/operations/front-office-performance', icon: 'TrendingUp', permissions: ['targets:read'] },
    { title: 'Back Office Performance', href: '/operations/back-office-performance', icon: 'TrendingUp', permissions: ['targets:read'] },
    
    // Integrations
    { title: 'eSSL Integration', href: '/admin/essl', icon: 'Fingerprint', permissions: ['member:read'] },
    { title: 'eSSL Database', href: '/admin/essl-database', icon: 'Database', permissions: ['member:read'] },
    
    // Settings
    { title: 'Settings', href: '/admin/settings', icon: 'Settings', permissions: ['settings:manage'] },
  ],
  // Studio Manager (CrossFit/Spinning)
  studio_manager: [
    { title: 'Dashboard', href: '/studio/dashboard', icon: 'LayoutDashboard', permissions: [] },
    { title: 'Classes', href: '/studio/classes', icon: 'Calendar', permissions: [] },
    { title: 'Bookings', href: '/studio/bookings', icon: 'ClipboardCheck', permissions: [] },
    { title: 'Instructors', href: '/studio/instructors', icon: 'Users', permissions: [] },
    { title: 'Equipment', href: '/studio/equipment', icon: 'Dumbbell', permissions: [] },
    { title: 'Checklists', href: '/studio/checklists', icon: 'ClipboardList', permissions: [] },
    { title: 'Reports', href: '/studio/reports', icon: 'FileText', permissions: ['report:view'] },
  ],
};
