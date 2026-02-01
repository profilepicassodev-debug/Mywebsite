export type UserRole = 
  | 'super_admin'    // Full access
  | 'superadmin'     // Full access (alias)
  | 'admin'          // Admin access (includes operations manager functionality)
  | 'manager'        // Branch manager (same profile as accountant + more visibility)
  | 'accountant'     // Accountant
  | 'front_desk'     // Front Office
  | 'back_office'    // Back Office
  | 'pt_manager'      // PT Manager
  | 'trainer'         // Trainer
  | 'nutritionist'    // Nutritionist
  | 'cafe'           // Cafe Staff
  | 'floor_supervisor' // Floor Supervisor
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
  manager: [
    // Branch managers generally need visibility across finance + staff + reports
    'member:read', 'member:update',
    'staff:read', 'staff:update',
    'payment:read',
    'report:view',
    'targets:read'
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
  floor_supervisor: [
    'member:read',
    'staff:read',
    'targets:read',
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
    
    // Bookings & Scheduling
    { title: 'Slot Bookings', href: '/front-desk/bookings', icon: 'Calendar', permissions: ['member:read'] },
    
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
    
    // Bookings & Scheduling
    { title: 'Slot Bookings', href: '/front-desk/bookings', icon: 'Calendar', permissions: ['member:read'] },
    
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
    
    // Settings
    { title: 'Settings', href: '/admin/settings', icon: 'Settings', permissions: ['settings:manage'] },
  ],
  // operations: removed - functionality moved to admin/superadmin
  accountant: [
    { title: 'Dashboard', href: '/accountant/dashboard', icon: 'LayoutDashboard', permissions: [] },
    
    // Financial Management
    { title: 'Payments', href: '/front-desk/payments', icon: 'CreditCard', permissions: ['payment:read'] },
    { title: 'Sales Tracking', href: '/accountant/sales-tracking', icon: 'TrendingUp', permissions: ['payment:read'] },
    { title: 'Gym Expenses', href: '/accountant/gym-expenses', icon: 'DollarSign', permissions: ['payment:read'] },
    { title: 'Cash Handover', href: '/accountant/cash-handover', icon: 'DollarSign', permissions: ['payment:read'] },
    { title: 'Pending Amount', href: '/accountant/pending-amount', icon: 'FileText', permissions: ['payment:read'] },
    
    // Sales Reports
    { title: 'Monthly Sales Sheet', href: '/accountant/monthly-sales-sheet', icon: 'FileText', permissions: ['payment:read'] },
    { title: 'Annual Sales', href: '/accountant/annual-sales', icon: 'BarChart3', permissions: ['payment:read'] },
    { title: 'Department Sales', href: '/accountant/department-sales-report', icon: 'TrendingUp', permissions: ['payment:read'] },
    
    // HR & Operations
    { title: 'Leaves', href: '/accountant/leaves', icon: 'Calendar', permissions: ['payment:read'] },
    { title: 'Salary Sheet', href: '/accountant/salary-sheet', icon: 'Users', permissions: ['payment:read'] },
    { title: 'Staff Attendance', href: '/accountant/staff-attendance', icon: 'Users', permissions: ['payment:read'] },
    { title: 'PT Slot Sheet', href: '/accountant/pt-slot-sheet', icon: 'Calendar', permissions: ['payment:read'] },
    { title: 'PT Sessions', href: '/accountant/pt-sessions', icon: 'Calendar', permissions: ['payment:read'] },
    { title: 'Gym Stock', href: '/accountant/gym-stock', icon: 'Package', permissions: ['payment:read'] },
    { title: 'All Stocks', href: '/accountant/stock-overview', icon: 'Package', permissions: ['payment:read'] },
    { title: 'Staff Documents', href: '/accountant/staff-documents', icon: 'FileText', permissions: ['staff:read'] },
    
    // Reports
    { title: 'Reports', href: '/accountant/reports', icon: 'FileText', permissions: ['report:view'] },
  ],

  manager: [
    { title: 'Dashboard', href: '/manager/dashboard', icon: 'LayoutDashboard', permissions: [] },
    // Manager uses the same working screens as accountant (per your flow notes)
    { title: 'Payments', href: '/front-desk/payments', icon: 'CreditCard', permissions: ['payment:read'] },
    { title: 'Sales Tracking', href: '/accountant/sales-tracking', icon: 'TrendingUp', permissions: ['payment:read'] },
    { title: 'Gym Expenses', href: '/accountant/gym-expenses', icon: 'DollarSign', permissions: ['payment:read'] },
    { title: 'Cash Handover', href: '/accountant/cash-handover', icon: 'DollarSign', permissions: ['payment:read'] },
    { title: 'Pending Amount', href: '/accountant/pending-amount', icon: 'FileText', permissions: ['payment:read'] },
    { title: 'Monthly Sales Sheet', href: '/accountant/monthly-sales-sheet', icon: 'FileText', permissions: ['payment:read'] },
    { title: 'Annual Sales', href: '/accountant/annual-sales', icon: 'BarChart3', permissions: ['payment:read'] },
    { title: 'Department Sales', href: '/accountant/department-sales-report', icon: 'TrendingUp', permissions: ['payment:read'] },
    { title: 'Leaves', href: '/accountant/leaves', icon: 'Calendar', permissions: ['staff:read'] },
    { title: 'Salary Sheet', href: '/accountant/salary-sheet', icon: 'Users', permissions: ['staff:read'] },
    { title: 'Staff Attendance', href: '/accountant/staff-attendance', icon: 'Users', permissions: ['staff:read'] },
    { title: 'PT Slot Sheet', href: '/accountant/pt-slot-sheet', icon: 'Calendar', permissions: ['report:view'] },
    { title: 'PT Sessions', href: '/accountant/pt-sessions', icon: 'Calendar', permissions: ['report:view'] },
    { title: 'All Stocks', href: '/accountant/stock-overview', icon: 'Package', permissions: ['report:view'] },
    { title: 'Staff Documents', href: '/accountant/staff-documents', icon: 'FileText', permissions: ['staff:read'] },
    { title: 'Reports', href: '/accountant/reports', icon: 'FileText', permissions: ['report:view'] },
  ],
  front_desk: [
    { title: 'Dashboard', href: '/front-desk/dashboard', icon: 'LayoutDashboard', permissions: [] },
    { title: 'Classes', href: '/front-desk/classes', icon: 'Dumbbell', permissions: ['class:read'] },
    { title: 'Enquiries', href: '/front-desk/enquiries', icon: 'FileText', permissions: ['member:read'] },
    { title: 'Registrations', href: '/front-desk/registrations', icon: 'UserPlus', permissions: ['member:create'] },
    { title: 'Payments', href: '/front-desk/payments', icon: 'CreditCard', permissions: ['payment:read'] },
    { title: 'Slot Bookings', href: '/front-desk/bookings', icon: 'Calendar', permissions: ['member:read'] },
    { title: 'Membership Expiry', href: '/front-desk/membership-expiry', icon: 'AlertTriangle', permissions: ['member:read'] },
    { title: 'Buddy Referrals', href: '/front-desk/buddy-referrals', icon: 'UserPlus', permissions: ['member:read'] },
    { title: 'New Member Checklist', href: '/front-desk/new-member-checklist', icon: 'ClipboardCheck', permissions: ['member:read'] },
    { title: 'Birthday Wishes', href: '/front-desk/birthday-wishes', icon: 'Gift', permissions: ['member:read'] },
  ],
  back_office: [
    { title: 'Dashboard', href: '/back-office', icon: 'LayoutDashboard', permissions: [] },
    { title: 'Membership Expiry', href: '/front-desk/membership-expiry', icon: 'AlertTriangle', permissions: ['member:read'] },
    { title: 'Birthday Wishes', href: '/back-office/birthday-wishes', icon: 'Gift', permissions: ['member:read'] },
    { title: 'Enquiries', href: '/back-office/enquiries', icon: 'ClipboardList', permissions: ['member:read'] },
    { title: 'Absent Follow-up', href: '/back-office/absent-followup', icon: 'Phone', permissions: ['member:read'] },
  ],
  pt_manager: [
    // Dashboard removed - PT Managers use mobile app only
    { title: 'Profile', href: '/pt-manager/profile', icon: 'User', permissions: [] },
    { title: 'Classes', href: '/admin/classes', icon: 'Calendar', permissions: ['class:read'] },
    { title: 'PT Sessions', href: '/pt-manager/sessions', icon: 'Calendar', permissions: ['member:read'] },
    { title: 'Fitness Scheduler', href: '/pt-manager/fitness-scheduler', icon: 'Calendar', permissions: ['member:read'] },
    { title: 'PT Targets', href: '/pt-manager/targets', icon: 'Target', permissions: ['report:view'] },
    { title: 'PT Trial', href: '/pt-manager/pt-trial', icon: 'PlayCircle', permissions: ['member:read'] },
    { title: 'Massage', href: '/pt-manager/massage', icon: 'Spa', permissions: ['member:read'] },
    { title: 'Therapist Profiles', href: '/pt-manager/massage/therapist-profiles', icon: 'User', permissions: ['member:read'] },
    { title: 'Massage Checklist', href: '/pt-manager/massage/checklist', icon: 'ClipboardCheck', permissions: ['member:read'] },
    { title: 'Massage Stock', href: '/pt-manager/massage/stock', icon: 'Package', permissions: ['member:read'] },
    { title: 'Reports', href: '/pt-manager/reports', icon: 'FileText', permissions: ['report:view'] },
  ],
  trainer: [
    // Dashboard removed - Trainers use mobile app only
    { title: 'PT Sessions', href: '/trainer/pt-sessions', icon: 'Calendar', permissions: ['member:read'] },
    { title: 'Fitness Scheduler', href: '/pt-manager/fitness-scheduler', icon: 'Calendar', permissions: ['member:read'] },
    { title: 'Profile', href: '/trainer/profile', icon: 'User', permissions: [] },
  ],
  nutritionist: [
    { title: 'Dashboard', href: '/nutritionist/dashboard', icon: 'LayoutDashboard', permissions: [] },
    { title: 'BC Reports', href: '/nutritionist/bc-reports', icon: 'FileText', permissions: ['member:read'] },
    { title: 'BC Checklist', href: '/nutritionist/bc-checklist', icon: 'ClipboardCheck', permissions: ['member:read'] },
    { title: 'Supplements', href: '/nutritionist/supplements', icon: 'Package', permissions: ['member:read'] },
    { title: 'Plan Notifications', href: '/nutritionist/plan-notifications', icon: 'Bell', permissions: ['member:read'] },
    { title: 'Result Sheet Upload', href: '/nutritionist/result-sheet', icon: 'Upload', permissions: ['member:read'] },
  ],
  cafe: [
    { title: 'Orders', href: '/cafe', icon: 'ShoppingCart', permissions: [] },
    { title: 'Menu', href: '/cafe/menu', icon: 'Utensils', permissions: [] },
    { title: 'Stock', href: '/cafe/stock', icon: 'Package', permissions: [] },
    { title: 'Member Nutrition Plans', href: '/cafe/member-nutrition-plans', icon: 'UtensilsCrossed', permissions: ['member:read'] },
    { title: 'Birthday Wishes', href: '/cafe/birthday-wishes', icon: 'Gift', permissions: ['member:read'] },
    { title: 'Follow-ups', href: '/cafe/follow-ups', icon: 'MessageSquare', permissions: ['member:read'] },
  ],
  floor_supervisor: [
    { title: 'Dashboard', href: '/floor-supervisor/dashboard', icon: 'LayoutDashboard', permissions: [] },
    { title: 'Trainer Leaves', href: '/floor-supervisor/trainer-leaves', icon: 'Calendar', permissions: ['staff:read'] },
    { title: 'Front Office Targets', href: '/operations/front-office-targets', icon: 'Target', permissions: ['targets:read'] },
    { title: 'Back Office Targets', href: '/operations/back-office-targets', icon: 'Target', permissions: ['targets:read'] },
    { title: 'PT Targets', href: '/pt-manager/targets', icon: 'Target', permissions: ['targets:read'] },
    { title: 'Card Plan', href: '/front-desk/workout-card', icon: 'ClipboardCheck', permissions: ['member:read'] },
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
    
    // Bookings & Scheduling
    { title: 'Slot Bookings', href: '/front-desk/bookings', icon: 'Calendar', permissions: ['member:read'] },
    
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
