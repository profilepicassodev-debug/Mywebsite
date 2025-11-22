/**
 * Comprehensive API Service Layer
 * All API calls should go through this service
 */
import api from '../api';

// Auth API
export const authApi = {
  login: async (email: string, password: string) => {
    const response = await api.post('/auth/login', {
      email,
      password,
      device_name: typeof window !== 'undefined' ? navigator.userAgent : 'web',
    });
    return response.data;
  },
  refresh: async (refreshToken: string) => {
    const response = await api.post('/auth/refresh', {
      refresh_token: refreshToken,
    });
    return response.data;
  },
  setupMPIN: async (mpin: string) => {
    const response = await api.post('/auth/mpin/setup', { mpin });
    return response.data;
  },
  verifyMPIN: async (mpin: string) => {
    const response = await api.post('/auth/mpin/verify', { mpin });
    return response.data;
  },
  changeMPIN: async (oldMPIN: string, newMPIN: string) => {
    const response = await api.post('/auth/mpin/change', {
      old_mpin: oldMPIN,
      new_mpin: newMPIN,
    });
    return response.data;
  },
  getMPINStatus: async () => {
    const response = await api.get('/auth/mpin/status');
    return response.data;
  },
};

// Types
export interface ApiResponse<T> {
  data: T;
  message?: string;
  success: boolean;
}

export interface PaginatedResponse<T> {
  data: T[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
}

// Members API
export const membersApi = {
  getAll: async (params?: { page?: number; limit?: number; search?: string; status?: string }) => {
    const response = await api.get('/members', { params });
    return response;
  },
  getById: async (id: string) => {
    const response = await api.get(`/members/${id}`);
    return response.data;
  },
  create: async (data: any) => {
    const response = await api.post('/members', data);
    return response.data;
  },
  update: async (id: string, data: any) => {
    const response = await api.patch(`/members/${id}`, data);
    return response.data;
  },
  delete: async (id: string) => {
    const response = await api.delete(`/members/${id}`);
    return response.data;
  },
};

// Staff API
export const staffApi = {
  getAll: async (params?: { role?: string; status?: string; search?: string }) => {
    const response = await api.get('/staff', { params });
    return response;
  },
  getById: async (id: string) => {
    const response = await api.get(`/staff/${id}`);
    return response.data;
  },
  create: async (data: any) => {
    const response = await api.post('/staff', data);
    return response.data;
  },
  update: async (id: string, data: any) => {
    const response = await api.patch(`/staff/${id}`, data);
    return response.data;
  },
  delete: async (id: string) => {
    const response = await api.delete(`/staff/${id}`);
    return response.data;
  },
};

// Bookings API
export const bookingsApi = {
  getAll: async (params?: { date?: string; status?: string; memberId?: string }) => {
    const response = await api.get('/bookings', { params });
    return response.data;
  },
  getById: async (id: string) => {
    const response = await api.get(`/bookings/${id}`);
    return response.data;
  },
  create: async (data: any) => {
    const response = await api.post('/bookings', data);
    return response.data;
  },
  update: async (id: string, data: any) => {
    const response = await api.patch(`/bookings/${id}`, data);
    return response.data;
  },
  cancel: async (id: string) => {
    const response = await api.post(`/bookings/${id}/cancel`);
    return response.data;
  },
};

// Attendance API
export const attendanceApi = {
  getAll: async (params?: { date?: string; memberId?: string; status?: string }) => {
    const response = await api.get('/attendance', { params });
    return response.data;
  },
  mark: async (data: { memberId: string; date: string; checkIn?: string; checkOut?: string; status: string }) => {
    const response = await api.post('/attendance', data);
    return response.data;
  },
  update: async (id: string, data: any) => {
    const response = await api.patch(`/attendance/${id}`, data);
    return response.data;
  },
};

// Payments API
export const paymentsApi = {
  getAll: async (params?: { status?: string; dateFrom?: string; dateTo?: string; memberId?: string }) => {
    const response = await api.get('/payments', { params });
    return response;
  },
  getById: async (id: string) => {
    const response = await api.get(`/payments/${id}`);
    return response;
  },
  create: async (data: any) => {
    const response = await api.post('/payments', data);
    return response;
  },
  update: async (id: string, data: any) => {
    const response = await api.patch(`/payments/${id}`, data);
    return response;
  },
  getStats: async (params?: { dateFrom?: string; dateTo?: string }) => {
    const response = await api.get('/payments/stats', { params });
    return response;
  },
};

// Enquiries API
export const enquiriesApi = {
  getAll: async (params?: { status?: string; type?: string; search?: string }) => {
    const response = await api.get('/enquiries', { params });
    return response;
  },
  getById: async (id: string) => {
    const response = await api.get(`/enquiries/${id}`);
    return response;
  },
  create: async (data: any) => {
    const response = await api.post('/enquiries', data);
    return response;
  },
  update: async (id: string, data: any) => {
    const response = await api.patch(`/enquiries/${id}`, data);
    return response;
  },
  assign: async (id: string, staffId: string) => {
    const response = await api.post(`/enquiries/${id}/assign`, { staffId });
    return response;
  },
};

// Classes API
export const classesApi = {
  getAll: async (params?: { date?: string; type?: string; status?: string }) => {
    const response = await api.get('/classes', { params });
    return response;
  },
  getById: async (id: string) => {
    const response = await api.get(`/classes/${id}`);
    return response;
  },
  create: async (data: any) => {
    const response = await api.post('/classes', data);
    return response;
  },
  update: async (id: string, data: any) => {
    const response = await api.patch(`/classes/${id}`, data);
    return response;
  },
  delete: async (id: string) => {
    const response = await api.delete(`/classes/${id}`);
    return response;
  },
};

// Equipment API
export const equipmentApi = {
  getAll: async (params?: { status?: string; location?: string; search?: string }) => {
    const response = await api.get('/equipment', { params });
    return response.data;
  },
  getById: async (id: string) => {
    const response = await api.get(`/equipment/${id}`);
    return response.data;
  },
  create: async (data: any) => {
    const response = await api.post('/equipment', data);
    return response.data;
  },
  update: async (id: string, data: any) => {
    const response = await api.patch(`/equipment/${id}`, data);
    return response.data;
  },
  delete: async (id: string) => {
    const response = await api.delete(`/equipment/${id}`);
    return response.data;
  },
};

// Membership Plans API
export const membershipPlansApi = {
  getAll: async () => {
    const response = await api.get('/membership-plans');
    return response.data;
  },
  getById: async (id: string) => {
    const response = await api.get(`/membership-plans/${id}`);
    return response.data;
  },
  create: async (data: any) => {
    const response = await api.post('/membership-plans', data);
    return response.data;
  },
  update: async (id: string, data: any) => {
    const response = await api.patch(`/membership-plans/${id}`, data);
    return response.data;
  },
  delete: async (id: string) => {
    const response = await api.delete(`/membership-plans/${id}`);
    return response.data;
  },
};

// Workout Plans API
export const workoutPlansApi = {
  getAll: async (params?: { status?: string; difficulty?: string; type?: string }) => {
    const response = await api.get('/workout-plans', { params });
    return response.data;
  },
  getById: async (id: string) => {
    const response = await api.get(`/workout-plans/${id}`);
    return response.data;
  },
  create: async (data: any) => {
    const response = await api.post('/workout-plans', data);
    return response.data;
  },
  update: async (id: string, data: any) => {
    const response = await api.patch(`/workout-plans/${id}`, data);
    return response.data;
  },
  delete: async (id: string) => {
    const response = await api.delete(`/workout-plans/${id}`);
    return response.data;
  },
};

// Nutrition Plans API
export const nutritionPlansApi = {
  getAll: async (params?: { status?: string; goal?: string }) => {
    const response = await api.get('/nutrition-plans', { params });
    return response.data;
  },
  getById: async (id: string) => {
    const response = await api.get(`/nutrition-plans/${id}`);
    return response.data;
  },
  create: async (data: any) => {
    const response = await api.post('/nutrition-plans', data);
    return response.data;
  },
  update: async (id: string, data: any) => {
    const response = await api.patch(`/nutrition-plans/${id}`, data);
    return response.data;
  },
  delete: async (id: string) => {
    const response = await api.delete(`/nutrition-plans/${id}`);
    return response.data;
  },
};

// Reports API
export const reportsApi = {
  getFinancial: async (params?: { dateFrom?: string; dateTo?: string }) => {
    const response = await api.get('/reports/financial', { params });
    return response;
  },
  getAttendance: async (params?: { dateFrom?: string; dateTo?: string }) => {
    const response = await api.get('/reports/attendance', { params });
    return response;
  },
  getMembership: async (params?: { dateFrom?: string; dateTo?: string }) => {
    const response = await api.get('/reports/membership', { params });
    return response;
  },
  getOperations: async () => {
    const response = await api.get('/operations/reports');
    return response;
  },
  getDashboard: async (params?: { dateFrom?: string; dateTo?: string }) => {
    const response = await api.get('/admin/reports', { params });
    return response;
  },
  export: async (type: string, params?: any) => {
    const response = await api.get(`/reports/export/${type}`, { params, responseType: 'blob' });
    return response;
  },
};

// Analytics API
export const analyticsApi = {
  getDashboard: async (params?: { dateFrom?: string; dateTo?: string }) => {
    const response = await api.get('/analytics/dashboard', { params });
    return response.data;
  },
  getMetrics: async (params?: { dateFrom?: string; dateTo?: string; metric?: string }) => {
    const response = await api.get('/analytics/metrics', { params });
    return response.data;
  },
};

// PT Manager API
export const ptManagerApi = {
  getTargets: async (params?: { trainer_id?: string }) => {
    const response = await api.get('/pt_manager/pt_targets', { params });
    return response;
  },
  createTarget: async (data: any) => {
    const response = await api.post('/pt_manager/pt_targets', data);
    return response;
  },
  getTrials: async (params?: { status?: string }) => {
    const response = await api.get('/pt_manager/pt_trials', { params });
    return response;
  },
  createTrial: async (data: any) => {
    const response = await api.post('/pt_manager/pt_trials', data);
    return response;
  },
  continueTrial: async (trialId: string) => {
    const response = await api.post(`/pt_manager/pt_trials/${trialId}/continue`);
    return response;
  },
  getMassageTherapists: async () => {
    const response = await api.get('/pt_manager/massage_therapists');
    return response;
  },
  createMassageTherapist: async (data: any) => {
    const response = await api.post('/pt_manager/massage_therapists', data);
    return response;
  },
  getAppointmentSlots: async (params?: { therapist_id?: string; date?: string }) => {
    const response = await api.get('/pt_manager/appointment_slots', { params });
    return response;
  },
  createAppointmentSlot: async (data: any) => {
    const response = await api.post('/pt_manager/appointment_slots', data);
    return response;
  },
  getMassageFeedback: async (params?: { therapist_id?: string }) => {
    const response = await api.get('/pt_manager/massage_feedback', { params });
    return response;
  },
  createMassageFeedback: async (data: any) => {
    const response = await api.post('/pt_manager/massage_feedback', data);
    return response;
  },
  getStockRequisition: async () => {
    const response = await api.get('/pt_manager/stock_requisition');
    return response;
  },
  createStockRequisition: async (data: any) => {
    const response = await api.post('/pt_manager/stock_requisition', data);
    return response;
  },
  getReports: async (params?: { dateFrom?: string; dateTo?: string }) => {
    const response = await api.get('/pt_manager/reports', { params });
    return response;
  },
  getSessions: async (params?: { trainer_id?: string; status?: string; date?: string }) => {
    const response = await api.get('/pt_manager/sessions', { params });
    return response;
  },
};

// Trainer API
export const trainerApi = {
  getProfile: async () => {
    const response = await api.get('/trainer/profile');
    return response;
  },
  updateProfile: async (data: any) => {
    const response = await api.patch('/trainer/profile', data);
    return response;
  },
  getActivePT: async () => {
    const response = await api.get('/trainer/active_pt');
    return response;
  },
  getExpiringPT: async () => {
    const response = await api.get('/trainer/expiring_pt');
    return response;
  },
  getPTTarget: async () => {
    const response = await api.get('/trainer/pt_target');
    return response;
  },
  getLeaveApplications: async (params?: { status?: string }) => {
    const response = await api.get('/trainer/leave_applications', { params });
    return response;
  },
  createLeaveApplication: async (data: any) => {
    const response = await api.post('/trainer/leave_applications', data);
    return response;
  },
  updateLeaveApplicationStatus: async (id: string, data: any) => {
    const response = await api.patch(`/trainer/leave_applications/${id}/approve`, data);
    return response;
  },
};

// PT Sessions API
export const ptSessionsApi = {
  getAll: async (params?: { trainerId?: string; memberId?: string; date?: string; status?: string }) => {
    const response = await api.get('/pt-manager/sessions', { params });
    return response;
  },
  create: async (data: any) => {
    const response = await api.post('/pt-manager/sessions', data);
    return response;
  },
  update: async (id: string, data: any) => {
    const response = await api.patch(`/pt-manager/sessions/${id}`, data);
    return response;
  },
};

// Nutritionist API
export const nutritionistApi = {
  getAppointments: async (params?: { date?: string; status?: string }) => {
    const response = await api.get('/nutrition/appointments', { params });
    return response.data;
  },
  getPendingMembers: async () => {
    const response = await api.get('/nutrition/pending-members');
    return response.data;
  },
  getMemberAssignments: async () => {
    const response = await api.get('/nutrition/member-assignments');
    return response.data;
  },
  assignMember: async (memberId: string, data: any) => {
    const response = await api.post('/nutrition/member-assignments', { member_id: memberId, ...data });
    return response.data;
  },
  assignPendingMember: async (memberId: string) => {
    const response = await api.post(`/nutrition/pending-members/${memberId}/assign`);
    return response.data;
  },
  getShiftTimings: async () => {
    const response = await api.get('/nutrition/shift-timings');
    return response.data;
  },
  updateShiftTimings: async (shiftTimings: any) => {
    const response = await api.patch('/nutrition/shift-timings', { shift_timings: shiftTimings });
    return response.data;
  },
  getFollowUpTracking: async () => {
    const response = await api.get('/nutrition/follow-up-tracking');
    return response.data;
  },
  getBCCounselling: async () => {
    const response = await api.get('/nutrition/bc-counselling');
    return response.data;
  },
  createBCCounselling: async (data: any) => {
    const response = await api.post('/nutrition/bc-counselling', data);
    return response.data;
  },
  getSupplementStock: async () => {
    const response = await api.get('/nutrition/supplement-stock');
    return response.data;
  },
  getSupplementSales: async () => {
    const response = await api.get('/nutrition/supplement-sales');
    return response.data;
  },
  createSupplementStock: async (data: any) => {
    const response = await api.post('/nutrition/supplement-stock', data);
    return response.data;
  },
  createAppointment: async (data: any) => {
    const response = await api.post('/nutrition/appointments', data);
    return response.data;
  },
};

// Cafe API
export const cafeApi = {
  getMenu: async (params?: { visible_only?: boolean }) => {
    const response = await api.get('/cafe/menu', { params });
    return response;
  },
  getOrders: async (params?: { status?: string; date?: string }) => {
    const response = await api.get('/cafe/orders', { params });
    return response;
  },
  getStock: async () => {
    const response = await api.get('/cafe/stock');
    return response;
  },
  getStaffAttendance: async (params?: { date?: string }) => {
    const response = await api.get('/cafe/staff_attendance', { params });
    return response;
  },
  createMenuItem: async (data: any) => {
    const response = await api.post('/cafe/menu', data);
    return response;
  },
  updateMenuItem: async (id: string, data: any) => {
    const response = await api.patch(`/cafe/menu/${id}`, data);
    return response;
  },
  deleteMenuItem: async (id: string) => {
    const response = await api.delete(`/cafe/menu/${id}`);
    return response;
  },
  createOrder: async (data: any) => {
    const response = await api.post('/cafe/orders', data);
    return response;
  },
  updateOrder: async (id: string, data: any) => {
    const response = await api.patch(`/cafe/orders/${id}`, data);
    return response;
  },
  createStock: async (data: any) => {
    const response = await api.post('/cafe/stock', data);
    return response;
  },
  updateStock: async (id: string, data: any) => {
    const response = await api.patch(`/cafe/stock/${id}`, data);
    return response;
  },
  markStaffAttendance: async (data: any) => {
    const response = await api.post('/cafe/staff_attendance', data);
    return response;
  },
  getMemberNutritionPlans: async (params?: { member_id?: string }) => {
    const response = await api.get('/cafe/member_nutrition_plans', { params });
    return response;
  },
  getAssetChecklist: async (params?: { date?: string }) => {
    const response = await api.get('/cafe/asset_checklist', { params });
    return response;
  },
  createAssetChecklist: async (data: any) => {
    const response = await api.post('/cafe/asset_checklist', data);
    return response;
  },
  getMonthlyAudit: async (params?: { month?: string; year?: string }) => {
    const response = await api.get('/cafe/monthly_audit', { params });
    return response;
  },
  createMonthlyAudit: async (data: any) => {
    const response = await api.post('/cafe/monthly_audit', data);
    return response;
  },
};

// HRM API
export const hrmApi = {
  getOfferLetters: async () => {
    const response = await api.get('/hrm/offer_letters');
    return response;
  },
  getAppointmentLetters: async () => {
    const response = await api.get('/hrm/appointment_letters');
    return response;
  },
  getSalary: async (params?: { employeeId?: string; month?: string; year?: string }) => {
    const response = await api.get('/hrm/salary', { params });
    return response;
  },
  createSalary: async (data: any) => {
    const response = await api.post('/hrm/salary', data);
    return response;
  },
  updateSalary: async (id: string, data: any) => {
    const response = await api.patch(`/hrm/salary/${id}`, data);
    return response;
  },
  getPromotions: async () => {
    const response = await api.get('/hrm/promotions');
    return response;
  },
  getWarningLetters: async () => {
    const response = await api.get('/hrm/warning_letters');
    return response;
  },
  getTerminationLetters: async () => {
    const response = await api.get('/hrm/termination_letters');
    return response;
  },
  createOfferLetter: async (data: any) => {
    const response = await api.post('/hrm/offer_letters', data);
    return response;
  },
  createAppointmentLetter: async (data: any) => {
    const response = await api.post('/hrm/appointment_letters', data);
    return response;
  },
  createPromotion: async (data: any) => {
    const response = await api.post('/hrm/promotions', data);
    return response;
  },
  createWarningLetter: async (data: any) => {
    const response = await api.post('/hrm/warning_letters', data);
    return response;
  },
  createTerminationLetter: async (data: any) => {
    const response = await api.post('/hrm/termination_letters', data);
    return response;
  },
};

// Accountant API
export const accountantApi = {
  getPTSessions: async (params?: { date?: string; status?: string }) => {
    const response = await api.get('/accountant/pt_sessions', { params });
    return response;
  },
  createPTSession: async (data: any) => {
    const response = await api.post('/accountant/pt_sessions', data);
    return response;
  },
  getStaffAttendance: async (params?: { date?: string }) => {
    const response = await api.get('/accountant/staff_attendance', { params });
    return response;
  },
  getLeaves: async (params?: { status?: string }) => {
    const response = await api.get('/trainer/leave_applications', { params });
    return response;
  },
  getCashHandover: async (params?: { date?: string }) => {
    const response = await api.get('/accountant/cash-handover', { params });
    return response;
  },
  createCashHandover: async (data: any) => {
    const response = await api.post('/accountant/cash-handover', data);
    return response;
  },
  getMonthlySales: async (params?: { month?: string; year?: string }) => {
    const response = await api.get('/accountant/monthly_sales', { params });
    return response;
  },
  getGymChecklist: async () => {
    const response = await api.get('/accountant/gym_checklist');
    return response;
  },
  createGymChecklist: async (data: any) => {
    const response = await api.post('/accountant/gym_checklist', data);
    return response;
  },
  getGymStock: async () => {
    const response = await api.get('/accountant/gym_stock');
    return response;
  },
  createGymStock: async (data: any) => {
    const response = await api.post('/accountant/gym_stock', data);
    return response;
  },
  getAppointmentLetters: async () => {
    const response = await api.get('/accountant/appointments');
    return response;
  },
  getExpenses: async (params?: { dateFrom?: string; dateTo?: string }) => {
    const response = await api.get('/accountant/expenses', { params });
    return response;
  },
  getReports: async (params?: { type?: string; report_type?: string; dateFrom?: string; dateTo?: string }) => {
    const response = await api.get('/accountant/reports', { params });
    return response;
  },
  getPayments: async (params?: { dateFrom?: string; dateTo?: string; status?: string }) => {
    const response = await api.get('/accountant/payments', { params });
    return response;
  },
};

// Front Desk API
export const frontDeskApi = {
  getEnquiries: async (params?: { status?: string; search?: string }) => {
    const response = await api.get('/enquiries', { params });
    return response;
  },
  createEnquiry: async (data: any) => {
    const response = await api.post('/enquiries', data);
    return response;
  },
  updateEnquiry: async (id: string, data: any) => {
    const response = await api.patch(`/enquiries/${id}`, data);
    return response;
  },
  getCallAssignments: async (params?: { date?: string; status?: string }) => {
    const response = await api.get('/front-desk/call-assignments', { params });
    return response;
  },
  getFollowUps: async (params?: { date?: string; status?: string }) => {
    const response = await api.get('/front-desk/follow-ups', { params });
    return response;
  },
  getRegistrations: async (params?: { status?: string; search?: string }) => {
    const response = await api.get('/front-desk/registrations', { params });
    return response;
  },
  createCallAssignment: async (data: any) => {
    const response = await api.post('/front-desk/call-assignments', data);
    return response;
  },
  createFollowUp: async (data: any) => {
    const response = await api.post('/front-desk/follow-ups', data);
    return response;
  },
  getCounsellors: async () => {
    const response = await api.get('/front_desk/counsellor_profile');
    return response;
  },
  getMonthlyServiceCalls: async () => {
    const response = await api.get('/front_desk/bonus_calls');
    return response;
  },
  createMonthlyServiceCall: async (data: any) => {
    const response = await api.post('/front_desk/bonus_calls', data);
    return response;
  },
  getCounsellorProfile: async (id?: string) => {
    const response = await api.get(`/front_desk/counsellor_profile${id ? `/${id}` : ''}`);
    return response;
  },
};

// Back Office API
export const backOfficeApi = {
  getThumbAttendance: async (params?: { date?: string }) => {
    const response = await api.get('/back-office/thumb-attendance', { params });
    return response;
  },
  getDailyFollowUpReport: async (params?: { date?: string }) => {
    const response = await api.get('/back-office/daily-followup-report', { params });
    return response;
  },
  getSwimmingTasks: async (params?: { date?: string; status?: string }) => {
    const response = await api.get('/back_office/swimming_tasks', { params });
    return response;
  },
  createSwimmingTask: async (data: any) => {
    const response = await api.post('/back_office/swimming_tasks', data);
    return response;
  },
  getReports: async (params?: { dateFrom?: string; dateTo?: string }) => {
    const response = await api.get('/back-office/reports', { params });
    return response;
  },
};

// Maintenance API
export const maintenanceApi = {
  getVendors: async () => {
    const response = await api.get('/maintenance/vendors');
    return response;
  },
  getReports: async (params?: { dateFrom?: string; dateTo?: string }) => {
    const response = await api.get('/maintenance/reports', { params });
    return response;
  },
  getChecklist: async (params?: { date?: string }) => {
    const response = await api.get('/maintenance/checklist', { params });
    return response;
  },
  createVendor: async (data: any) => {
    const response = await api.post('/maintenance/vendors', data);
    return response;
  },
  updateVendor: async (id: string, data: any) => {
    const response = await api.patch(`/maintenance/vendors/${id}`, data);
    return response;
  },
  deleteVendor: async (id: string) => {
    const response = await api.delete(`/maintenance/vendors/${id}`);
    return response;
  },
  createReport: async (data: any) => {
    const response = await api.post('/maintenance/reports', data);
    return response;
  },
  createChecklist: async (data: any) => {
    const response = await api.post('/maintenance/checklist', data);
    return response;
  },
};

// Floor Supervisor API
export const floorSupervisorApi = {
  getLeaveApplications: async (params?: { status?: string }) => {
    const response = await api.get('/trainer/leave_applications', { params });
    return response;
  },
  getTrainers: async () => {
    const response = await api.get('/floor-supervisor/trainers');
    return response;
  },
  getReports: async (params?: { dateFrom?: string; dateTo?: string }) => {
    const response = await api.get('/floor_supervisor/reports', { params });
    return response;
  },
  approveLeave: async (id: string, data: any) => {
    const response = await api.patch(`/trainer/leave_applications/${id}/approve`, data);
    return response;
  },
  rejectLeave: async (id: string, data: any) => {
    const response = await api.patch(`/trainer/leave_applications/${id}/approve`, {
      ...data,
      first_approval: false,
    });
    return response;
  },
};

// Notifications API
export const notificationsApi = {
  getAll: async (params?: { userId?: string; read?: boolean }) => {
    const response = await api.get('/notifications', { params });
    return response.data;
  },
  markAsRead: async (id: string) => {
    const response = await api.patch(`/notifications/${id}/read`);
    return response.data;
  },
  markAllAsRead: async () => {
    const response = await api.post('/notifications/read-all');
    return response.data;
  },
  create: async (data: any) => {
    const response = await api.post('/notifications', data);
    return response.data;
  },
};

// Users API
export const usersApi = {
  getAll: async (params?: { role?: string; search?: string }) => {
    const response = await api.get('/users', { params });
    return response;
  },
  getAuditTrail: async (params?: { userId?: string; actionType?: string; dateFrom?: string; dateTo?: string }) => {
    const response = await api.get('/users/audit_trail', { params });
    return response;
  },
};

// Assistant Manager API
export const assistantManagerApi = {
  getMembers: async (params?: { search?: string; status?: string }) => {
    const response = await api.get('/assistant-manager/members', { params });
    return response;
  },
  getStaff: async (params?: { role?: string; search?: string }) => {
    const response = await api.get('/assistant-manager/staff', { params });
    return response;
  },
  getReports: async (params?: { dateFrom?: string; dateTo?: string }) => {
    const response = await api.get('/assistant-manager/reports', { params });
    return response;
  },
};

// Housekeeping API
export const housekeepingApi = {
  getStats: async () => {
    const response = await api.get('/housekeeping/stats');
    return response;
  },
  getReports: async (params?: { dateFrom?: string; dateTo?: string }) => {
    const response = await api.get('/housekeeping/reports', { params });
    return response;
  },
};

// Vendors API
export const vendorsApi = {
  getAll: async () => {
    const response = await api.get('/vendors');
    return response;
  },
  create: async (data: any) => {
    const response = await api.post('/vendors', data);
    return response;
  },
  update: async (id: string, data: any) => {
    const response = await api.patch(`/vendors/${id}`, data);
    return response;
  },
  delete: async (id: string) => {
    const response = await api.delete(`/vendors/${id}`);
    return response;
  },
};

// Merchandise API
export const merchandiseApi = {
  getProducts: async () => {
    const response = await api.get('/merchandise/products');
    return response;
  },
  getSales: async (params?: { dateFrom?: string; dateTo?: string }) => {
    const response = await api.get('/merchandise/sales', { params });
    return response;
  },
  createProduct: async (data: any) => {
    const response = await api.post('/merchandise/products', data);
    return response;
  },
};

// Transportation API
export const transportationApi = {
  getRoutes: async () => {
    const response = await api.get('/transportation/routes');
    return response;
  },
  createRoute: async (data: any) => {
    const response = await api.post('/transportation/routes', data);
    return response;
  },
};

// Settings API
export const settingsApi = {
  get: async () => {
    const response = await api.get('/settings');
    return response;
  },
  update: async (data: any) => {
    const response = await api.patch('/settings', data);
    return response;
  },
};


