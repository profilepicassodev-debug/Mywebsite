export type UserRole = 
  | 'super_admin'    // Full access
  | 'admin'          // Admin access
  | 'operations'     // Operations Manager
  | 'accountant'     // Accountant
  | 'front_desk'     // Front Office
  | 'back_office'    // Back Office
  | 'floor_supervisor' // Floor Supervisor (approves trainer leaves)
  | 'pt_manager'      // PT Manager
  | 'trainer'         // Trainer
  | 'nutritionist'    // Nutritionist
  | 'cafe'           // Cafe Staff
  | 'maintenance'    // Maintenance
  | 'housekeeping'   // Housekeeping Supervisor
  | 'assistant_manager'; // Assistant Manager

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
  // Reports
  | 'report:view'
  // Settings
  | 'settings:manage';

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
  admin: [
    'user:read', 'user:update',
    'member:create', 'member:read', 'member:update',
    'staff:read',
    'payment:create', 'payment:read',
    'report:view'
  ],
  operations: [
    'staff:read',
    'member:read', 'member:update',
    'report:view'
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
  floor_supervisor: [
    'staff:read',
    'member:read',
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
  maintenance: [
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
    { title: 'Dashboard', href: '/admin/dashboard', icon: 'LayoutDashboard', permissions: ['user:read'] },
    { title: 'Users', href: '/admin/users', icon: 'Users', permissions: ['user:read'] },
    { title: 'Members', href: '/admin/members', icon: 'User', permissions: ['member:read'] },
    { title: 'Staff', href: '/admin/staff', icon: 'Briefcase', permissions: ['staff:read'] },
    { title: 'HRM', href: '/hrm/dashboard', icon: 'Briefcase', permissions: ['staff:read'] },
    { title: 'Vendors', href: '/vendors', icon: 'Truck', permissions: ['staff:read'] },
    { title: 'Merchandise', href: '/merchandise', icon: 'ShoppingBag', permissions: ['staff:read'] },
    { title: 'Transportation', href: '/transportation/routes', icon: 'MapPin', permissions: ['staff:read'] },
    { title: 'Payments', href: '/accounting/payments', icon: 'CreditCard', permissions: ['payment:read'] },
    { title: 'Reports', href: '/admin/reports', icon: 'FileText', permissions: ['report:view'] },
    { title: 'Audit Trail', href: '/admin/audit-trail', icon: 'FileText', permissions: ['settings:manage'] },
    { title: 'Settings', href: '/admin/settings', icon: 'Settings', permissions: ['settings:manage'] },
  ],
  admin: [
    { title: 'Dashboard', href: '/admin', icon: 'LayoutDashboard', permissions: ['user:read'] },
    { title: 'Members', href: '/admin/members', icon: 'User', permissions: ['member:read'] },
    { title: 'Staff', href: '/admin/staff', icon: 'Briefcase', permissions: ['staff:read'] },
    { title: 'Payments', href: '/accounting/payments', icon: 'CreditCard', permissions: ['payment:read'] },
    { title: 'Reports', href: '/admin/reports', icon: 'FileText', permissions: ['report:view'] },
  ],
  operations: [
    { title: 'Dashboard', href: '/operations', icon: 'LayoutDashboard', permissions: [] },
    { title: 'Staff', href: '/operations/staff', icon: 'Briefcase', permissions: ['staff:read'] },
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
    { title: 'Cash Handover', href: '/accountant/cash-handover', icon: 'DollarSign', permissions: ['payment:read'] },
    { title: 'Monthly Sales', href: '/accountant/monthly-sales', icon: 'TrendingUp', permissions: ['payment:read'] },
    { title: 'Reports', href: '/accountant/reports', icon: 'FileText', permissions: ['report:view'] },
  ],
  front_desk: [
    { title: 'Dashboard', href: '/front-desk/dashboard', icon: 'LayoutDashboard', permissions: [] },
    { title: 'Enquiries', href: '/front-desk/enquiries', icon: 'FileText', permissions: ['member:read'] },
    { title: 'Call Assignment', href: '/front-desk/call-assignment', icon: 'Phone', permissions: ['member:read'] },
    { title: 'Monthly Service Call', href: '/front-desk/monthly-service-call', icon: 'Phone', permissions: ['member:read'] },
    { title: 'Follow-up', href: '/front-desk/follow-up', icon: 'Calendar', permissions: ['member:read'] },
    { title: 'Registrations', href: '/front-desk/registrations', icon: 'UserPlus', permissions: ['member:create'] },
  ],
  back_office: [
    { title: 'Dashboard', href: '/back-office', icon: 'LayoutDashboard', permissions: [] },
    { title: 'Thumb Attendance', href: '/back-office/thumb-attendance', icon: 'Fingerprint', permissions: ['member:read'] },
    { title: 'Daily Follow-up Report', href: '/back-office/daily-followup-report', icon: 'FileText', permissions: ['report:view'] },
    { title: 'Swimming Tasks', href: '/back-office/swimming-tasks', icon: 'Waves', permissions: ['member:read'] },
    { title: 'Reports', href: '/back-office/reports', icon: 'FileText', permissions: ['report:view'] },
  ],
  floor_supervisor: [
    { title: 'Dashboard', href: '/floor-supervisor/dashboard', icon: 'LayoutDashboard', permissions: [] },
    { title: 'Leave Approvals', href: '/floor-supervisor/leave-approvals', icon: 'CheckCircle', permissions: ['staff:read'] },
    { title: 'Trainers', href: '/floor-supervisor/trainers', icon: 'Users', permissions: ['staff:read'] },
    { title: 'Reports', href: '/floor-supervisor/reports', icon: 'FileText', permissions: ['report:view'] },
  ],
  pt_manager: [
    { title: 'Dashboard', href: '/pt-manager/dashboard', icon: 'LayoutDashboard', permissions: [] },
    { title: 'PT Sessions', href: '/pt-manager/sessions', icon: 'Calendar', permissions: ['member:read'] },
    { title: 'PT Targets', href: '/pt-manager/targets', icon: 'Target', permissions: ['report:view'] },
    { title: 'PT Trial', href: '/pt-manager/pt-trial', icon: 'PlayCircle', permissions: ['member:read'] },
    { title: 'Massage', href: '/pt-manager/massage', icon: 'Spa', permissions: ['member:read'] },
    { title: 'Reports', href: '/pt-manager/reports', icon: 'FileText', permissions: ['report:view'] },
  ],
  trainer: [
    { title: 'Dashboard', href: '/trainer/dashboard', icon: 'LayoutDashboard', permissions: [] },
    { title: 'PT Sessions', href: '/trainer/pt-sessions', icon: 'Calendar', permissions: ['member:read'] },
    { title: 'Profile', href: '/trainer/profile', icon: 'User', permissions: [] },
  ],
  nutritionist: [
    { title: 'Dashboard', href: '/nutritionist/dashboard', icon: 'LayoutDashboard', permissions: [] },
    { title: 'Appointments', href: '/nutritionist/appointments', icon: 'Calendar', permissions: ['member:read'] },
    { title: 'Pending Members', href: '/nutritionist/pending-members', icon: 'Users', permissions: ['member:read'] },
    { title: 'BC Counselling', href: '/nutritionist/bc-counselling', icon: 'Activity', permissions: ['member:update'] },
    { title: 'Supplements', href: '/nutritionist/supplements', icon: 'Package', permissions: ['member:read'] },
    { title: 'Shift Timings', href: '/nutritionist/shift-timings', icon: 'Clock', permissions: [] },
    { title: 'Member Assignment', href: '/nutritionist/member-assignment', icon: 'UserPlus', permissions: ['member:read'] },
    { title: 'Follow-up Tracking', href: '/nutritionist/follow-up-tracking', icon: 'Calendar', permissions: ['member:read'] },
    { title: 'Reports', href: '/nutritionist/reports', icon: 'FileText', permissions: ['report:view'] },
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
  maintenance: [
    { title: 'Dashboard', href: '/maintenance/dashboard', icon: 'LayoutDashboard', permissions: [] },
    { title: 'Vendors', href: '/maintenance/vendors', icon: 'Truck', permissions: [] },
    { title: 'Checklist', href: '/maintenance/checklist', icon: 'ClipboardCheck', permissions: [] },
    { title: 'Reports', href: '/maintenance/reports', icon: 'FileText', permissions: ['report:view'] },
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
};
