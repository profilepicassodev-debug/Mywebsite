export type UserRole = 
  | 'super_admin'    // Full access
  | 'superadmin'     // Full access (alias)
  | 'admin'          // Admin access
  | 'operations'     // Operations Manager
  | 'accountant'     // Accountant
  | 'front_desk'     // Front Office
  | 'back_office'    // Back Office
  | 'pt_manager'      // PT Manager
  | 'trainer'         // Trainer
  | 'nutritionist'    // Nutritionist
  | 'cafe'           // Cafe Staff
  | 'housekeeping'   // Housekeeping Supervisor
  | 'assistant_manager' // Assistant Manager
  | 'studio_manager' // CrossFit/Spinning Studio Manager
  | 'hrm';           // Human Resource Management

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
    'settings:manage'
  ],
  superadmin: [
    'user:create', 'user:read', 'user:update', 'user:delete',
    'member:create', 'member:read', 'member:update', 'member:delete',
    'staff:create', 'staff:read', 'staff:update', 'staff:delete',
    'payment:create', 'payment:read', 'payment:update',
    'report:view',
    'settings:manage'
  ],
  admin: [
    'user:read', 'user:update',
    'member:create', 'member:read', 'member:update',
    'staff:read',
    'payment:create', 'payment:read',
    'report:view'
  ],
  operations: [
    'staff:read', 'staff:update', // Can approve trainer leaves and manage trainers
    'member:read', 'member:update',
    'report:view',
    'targets:create', 'targets:read', 'targets:update', // Can set sales targets for front desk, back office, and PT targets
    'sale:manage', // Can manage sales, merchandising, and sales reports
    'payment:read' // Can view sales data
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
  housekeeping: [
    'report:view'
  ],
  assistant_manager: [
    'member:read', 'member:update',
    'staff:read',
    'payment:read',
    'report:view'
  ],
  hrm: [
    'staff:create', 'staff:read', 'staff:update', 'staff:delete',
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
    { title: 'HRM', href: '/hrm/dashboard', icon: 'UserCheck', permissions: ['staff:read'] },
    { title: 'Nutrition', href: '/nutritionist/dashboard', icon: 'Salad', permissions: ['member:read'] },
    { title: 'Classes', href: '/admin/classes', icon: 'Dumbbell', permissions: ['member:read'] },
    { title: 'Cafe', href: '/cafe/dashboard', icon: 'Coffee', permissions: ['member:read'] },
    
    // Operations
    { title: 'Vendors', href: '/vendors', icon: 'Truck', permissions: ['staff:read'] },
    { title: 'Merchandise', href: '/merchandise', icon: 'ShoppingBag', permissions: ['staff:read'] },
    
    // Reports & Analytics
    { title: 'Reports', href: '/admin/reports', icon: 'BarChart3', permissions: ['report:view'] },
    { title: 'Analytics', href: '/admin/analytics', icon: 'TrendingUp', permissions: ['report:view'] },
    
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
    
    // Departments
    { title: 'Front Desk', href: '/admin/front-desk', icon: 'MonitorSmartphone', permissions: ['member:read'] },
    { title: 'HRM', href: '/hrm/dashboard', icon: 'UserCheck', permissions: ['staff:read'] },
    { title: 'Nutrition', href: '/nutritionist/dashboard', icon: 'Salad', permissions: ['member:read'] },
    { title: 'Classes', href: '/admin/classes', icon: 'Dumbbell', permissions: ['member:read'] },
    { title: 'Cafe', href: '/cafe/dashboard', icon: 'Coffee', permissions: ['member:read'] },
    
    // Operations
    { title: 'Vendors', href: '/vendors', icon: 'Truck', permissions: ['staff:read'] },
    { title: 'Merchandise', href: '/merchandise', icon: 'ShoppingBag', permissions: ['staff:read'] },
    
    // Reports & Analytics
    { title: 'Reports', href: '/admin/reports', icon: 'BarChart3', permissions: ['report:view'] },
    { title: 'Analytics', href: '/admin/analytics', icon: 'TrendingUp', permissions: ['report:view'] },
    
    // Settings
    { title: 'Settings', href: '/admin/settings', icon: 'Settings', permissions: ['settings:manage'] },
  ],
  operations: [
    { title: 'Dashboard', href: '/operations', icon: 'LayoutDashboard', permissions: [] },
    { title: 'Vendors', href: '/vendors', icon: 'Truck', permissions: ['staff:read'] },
    { title: 'Merchandise', href: '/merchandise', icon: 'ShoppingBag', permissions: ['sale:manage'] },
    { title: 'Classes', href: '/admin/classes', icon: 'Calendar', permissions: ['class:read'] },
    { title: 'Staff', href: '/operations/staff', icon: 'Briefcase', permissions: ['staff:read'] },
    { title: 'Call Assignment', href: '/front-desk/call-assignment', icon: 'Phone', permissions: ['member:read'] },
    { title: 'Monthly Service Call', href: '/front-desk/monthly-service-call', icon: 'Phone', permissions: ['member:read'] },
    { title: 'Front Office Targets', href: '/operations/front-office-targets', icon: 'Target', permissions: ['targets:create'] },
    { title: 'Back Office Targets', href: '/operations/back-office-targets', icon: 'Target', permissions: ['targets:create'] },
    { title: 'Leave Approvals', href: '/floor-supervisor/leave-approvals', icon: 'CheckCircle', permissions: ['staff:read'] },
    { title: 'Trainers', href: '/floor-supervisor/trainers', icon: 'Users', permissions: ['staff:read'] },
    { title: 'Trainer Profiles', href: '/trainer/public-profile', icon: 'User', permissions: ['staff:read'] },
    { title: 'Rules & Regulations', href: '/floor-supervisor/rules-regulations', icon: 'FileText', permissions: ['staff:read'] },
    { title: 'PT Targets', href: '/floor-supervisor/pt-targets', icon: 'Target', permissions: ['target:manage'] },
    { title: 'Monthly Sales', href: '/operations/monthly-sales', icon: 'TrendingUp', permissions: ['sale:manage'] },
    { title: 'Merchandising', href: '/operations/merchandising', icon: 'ShoppingBag', permissions: ['sale:manage'] },
    { title: 'Sales Tracking', href: '/operations/sales-tracking', icon: 'TrendingUp', permissions: ['sale:manage'] },
    { title: 'Department Sales Report', href: '/operations/department-sales-report', icon: 'BarChart3', permissions: ['report:view'] },
    { title: 'Reports', href: '/operations/reports', icon: 'FileText', permissions: ['report:view'] },
  ],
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
    { title: 'Enquiries', href: '/front-desk/enquiries', icon: 'FileText', permissions: ['member:read'] },
    { title: 'Registrations', href: '/front-desk/registrations', icon: 'UserPlus', permissions: ['member:create'] },
    { title: 'Membership Expiry', href: '/front-desk/membership-expiry', icon: 'AlertTriangle', permissions: ['member:read'] },
    { title: 'Buddy Referrals', href: '/front-desk/buddy-referrals', icon: 'UserPlus', permissions: ['member:read'] },
    { title: 'New Member Checklist', href: '/front-desk/new-member-checklist', icon: 'ClipboardCheck', permissions: ['member:read'] },
    { title: 'Birthday Wishes', href: '/front-desk/birthday-wishes', icon: 'Gift', permissions: ['member:read'] },
    { title: 'Thank You Messages', href: '/front-desk/thank-you-message', icon: 'MessageSquare', permissions: ['member:read'] },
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
    { title: 'Swimming Tasks', href: '/back-office/swimming-tasks', icon: 'Waves', permissions: ['member:read'] },
    { title: 'Reports', href: '/back-office/reports', icon: 'FileText', permissions: ['report:view'] },
  ],
  pt_manager: [
    { title: 'Dashboard', href: '/pt-manager/dashboard', icon: 'LayoutDashboard', permissions: [] },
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
    { title: 'Dashboard', href: '/trainer/dashboard', icon: 'LayoutDashboard', permissions: [] },
    { title: 'InBody BC', href: '/admin/inbody', icon: 'Activity', permissions: ['member:read'] },
    { title: 'PT Sessions', href: '/trainer/pt-sessions', icon: 'Calendar', permissions: ['member:read'] },
    { title: 'Profile', href: '/trainer/profile', icon: 'User', permissions: [] },
  ],
  nutritionist: [
    { title: 'Dashboard', href: '/nutritionist/dashboard', icon: 'LayoutDashboard', permissions: [] },
    { title: 'InBody BC', href: '/admin/inbody', icon: 'Activity', permissions: ['member:read'] },
    { title: 'InBody User Mapping', href: '/admin/inbody/user-mapping', icon: 'User', permissions: ['member:read'] },
    { title: 'Appointments', href: '/nutritionist/appointments', icon: 'Calendar', permissions: ['member:read'] },
    { title: 'Pending Members', href: '/nutritionist/pending-members', icon: 'Users', permissions: ['member:read'] },
    { title: 'BC Counselling', href: '/nutritionist/bc-counselling', icon: 'Activity', permissions: ['member:update'] },
    { title: 'Supplements', href: '/nutritionist/supplements', icon: 'Package', permissions: ['member:read'] },
    { title: 'Shift Timings', href: '/nutritionist/shift-timings', icon: 'Clock', permissions: [] },
    { title: 'Member Assignment', href: '/nutritionist/member-assignment', icon: 'UserPlus', permissions: ['member:read'] },
    { title: 'Follow-up Tracking', href: '/nutritionist/follow-up-tracking', icon: 'Calendar', permissions: ['member:read'] },
    { title: 'Follow-up Calls', href: '/nutritionist/follow-up-calls', icon: 'Phone', permissions: ['member:read'] },
    { title: 'Birthday Wishes', href: '/nutritionist/birthday-wishes', icon: 'Gift', permissions: ['member:read'] },
    { title: 'Plan Notifications', href: '/nutritionist/plan-notifications', icon: 'Bell', permissions: ['member:read'] },
    { title: 'Paid Nutrition Plans', href: '/nutritionist/paid-nutrition-plan', icon: 'DollarSign', permissions: ['member:read'] },
    { title: 'Result Sheet Upload', href: '/nutritionist/result-sheet', icon: 'Upload', permissions: ['member:read'] },
    { title: 'Non-member Paid BC', href: '/nutritionist/non-member-bc', icon: 'User', permissions: ['member:read'] },
    { title: 'Reports', href: '/nutritionist/reports', icon: 'FileText', permissions: ['report:view'] },
    { title: 'Manager Approval', href: '/nutritionist/manager-approval', icon: 'CheckCircle', permissions: ['plan:approve'] },
  ],
  cafe: [
    { title: 'Dashboard', href: '/cafe/dashboard', icon: 'LayoutDashboard', permissions: [] },
    { title: 'Menu', href: '/cafe/menu', icon: 'Utensils', permissions: [] },
    { title: 'Orders', href: '/cafe/orders', icon: 'ShoppingCart', permissions: [] },
    { title: 'Staff Attendance', href: '/cafe/staff-attendance', icon: 'Users', permissions: [] },
    { title: 'Stock', href: '/cafe/stock', icon: 'Package', permissions: [] },
    { title: 'Asset Checklist', href: '/cafe/asset-checklist', icon: 'ClipboardCheck', permissions: [] },
    { title: 'Monthly Audit', href: '/cafe/monthly-audit', icon: 'FileText', permissions: [] },
    { title: 'Member Nutrition Plans', href: '/cafe/member-nutrition-plans', icon: 'Utensils', permissions: ['member:read'] },
  ],
  housekeeping: [
    { title: 'Dashboard', href: '/housekeeping/dashboard', icon: 'LayoutDashboard', permissions: [] },
    { title: 'Reports', href: '/housekeeping/reports', icon: 'FileText', permissions: ['report:view'] },
  ],
  assistant_manager: [
    { title: 'Dashboard', href: '/assistant-manager/dashboard', icon: 'LayoutDashboard', permissions: [] },
    { title: 'Members', href: '/assistant-manager/members', icon: 'User', permissions: ['member:read'] },
    { title: 'Staff', href: '/assistant-manager/staff', icon: 'Briefcase', permissions: ['staff:read'] },
    { title: 'Reports', href: '/assistant-manager/reports', icon: 'FileText', permissions: ['report:view'] },
  ],
  hrm: [
    { title: 'Dashboard', href: '/hrm/dashboard', icon: 'LayoutDashboard', permissions: [] },
    { title: 'Staff Onboarding', href: '/hrm/staff-onboarding', icon: 'UserPlus', permissions: ['staff:read'] },
    { title: 'Appointment Letters', href: '/hrm/appointment-letters', icon: 'FileText', permissions: ['staff:read'] },
    { title: 'Offer Letters', href: '/hrm/offer-letters', icon: 'FileText', permissions: ['staff:read'] },
    { title: 'Promotions', href: '/hrm/promotions', icon: 'TrendingUp', permissions: ['staff:read'] },
    { title: 'Warning Letters', href: '/hrm/warning-letters', icon: 'AlertTriangle', permissions: ['staff:read'] },
    { title: 'Termination Letters', href: '/hrm/termination-letters', icon: 'XCircle', permissions: ['staff:read'] },
    { title: 'Notice to Staff', href: '/hrm/notice-to-staff', icon: 'Bell', permissions: ['staff:read'] },
    { title: 'Salary', href: '/hrm/salary', icon: 'DollarSign', permissions: ['staff:read'] },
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
    { title: 'HRM', href: '/hrm/dashboard', icon: 'UserCheck', permissions: ['staff:read'] },
    { title: 'Nutrition', href: '/nutritionist/dashboard', icon: 'Salad', permissions: ['member:read'] },
    { title: 'Classes', href: '/admin/classes', icon: 'Dumbbell', permissions: ['member:read'] },
    { title: 'Cafe', href: '/cafe/dashboard', icon: 'Coffee', permissions: ['member:read'] },
    
    // Operations
    { title: 'Vendors', href: '/vendors', icon: 'Truck', permissions: ['staff:read'] },
    { title: 'Merchandise', href: '/merchandise', icon: 'ShoppingBag', permissions: ['staff:read'] },
    
    // Reports & Analytics
    { title: 'Reports', href: '/admin/reports', icon: 'BarChart3', permissions: ['report:view'] },
    { title: 'Analytics', href: '/admin/analytics', icon: 'TrendingUp', permissions: ['report:view'] },
    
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
