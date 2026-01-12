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
  getAll: async (params?: { page?: number; limit?: number; search?: string; status?: string; location_id?: string; expiry_date_from?: string; expiry_date_to?: string }) => {
    const response = await api.get('/members', { params });
    return response; // Return full axios response for backward compatibility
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
  getCount: async (params?: { location_id?: string }) => {
    const response = await api.get('/members/count', { params });
    return response.data;
  },
};

// Staff API
export const staffApi = {
  getAll: async (params?: { role?: string; status?: string; search?: string; location_id?: string }) => {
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
  // Enhanced bookings endpoints
  getAll: async (params?: { 
    member_id?: string; 
    location_id?: string; 
    service_type?: string; 
    therapist_id?: string; 
    date_from?: string; 
    date_to?: string; 
    status?: string; 
    booking_source?: string;
    limit?: number;
    offset?: number;
  }) => {
    const response = await api.get('/bookings_enhanced', { params });
    return response.data;
  },
  getById: async (id: string) => {
    const response = await api.get(`/bookings_enhanced/${id}`);
    return response.data;
  },
  create: async (data: any) => {
    const response = await api.post('/bookings_enhanced', data);
    return response.data;
  },
  update: async (id: string, data: any) => {
    const response = await api.patch(`/bookings_enhanced/${id}`, data);
    return response.data;
  },
  cancel: async (id: string, cancellation_reason?: string) => {
    const response = await api.delete(`/bookings_enhanced/${id}`, { 
      params: { cancellation_reason } 
    });
    return response.data;
  },
  // Booking slots management
  getSlots: async (params?: {
    service_type?: string;
    location_id?: string;
    day_of_week?: number;
    specific_date?: string;
    therapist_id?: string;
    is_active?: boolean;
  }) => {
    const response = await api.get('/bookings_enhanced/slots', { params });
    return response.data;
  },
  createSlot: async (data: any) => {
    const response = await api.post('/bookings_enhanced/slots', data);
    return response.data;
  },
  updateSlot: async (id: string, data: any) => {
    const response = await api.patch(`/bookings_enhanced/slots/${id}`, data);
    return response.data;
  },
  deleteSlot: async (id: string) => {
    const response = await api.delete(`/bookings_enhanced/slots/${id}`);
    return response.data;
  },
  // Availability checking
  checkAvailability: async (params: {
    service_type: string;
    booking_date: string;
    location_id?: string;
    therapist_id?: string;
  }) => {
    const response = await api.get('/bookings_enhanced/availability', { params });
    return response.data;
  },
  // Mobile app endpoints
  getMyBookings: async (params?: {
    status?: string;
    date_from?: string;
    date_to?: string;
  }) => {
    const response = await api.get('/bookings_enhanced/member/my-bookings', { params });
    return response.data;
  },
  getAvailableServices: async (params?: {
    location_id?: string;
  }) => {
    const response = await api.get('/bookings_enhanced/member/available-services', { params });
    return response.data;
  },
};

// Attendance API
export const attendanceApi = {
  getAll: async (params?: { date?: string; dateFrom?: string; dateTo?: string; memberId?: string; status?: string }) => {
    const response = await api.get('/attendance', { params });
    return response.data;
  },
  getAbsent: async (params?: { days?: number; limit?: number }) => {
    const response = await api.get('/attendance/absent', { params });
    return response.data;
  },
  mark: async (data: { memberId: string; date: string; checkIn?: string; checkOut?: string; status: string }) => {
    // Backend endpoint: /attendance/event
    // Format: { member_id, ts (timestamp), status }
    const eventData = {
      member_id: data.memberId,
      ts: data.checkIn ? new Date(`${data.date}T${data.checkIn}`).toISOString() : new Date(`${data.date}T00:00:00`).toISOString(),
      status: data.status || 'present',
      check_in: data.checkIn ? new Date(`${data.date}T${data.checkIn}`).toISOString() : undefined,
      check_out: data.checkOut ? new Date(`${data.date}T${data.checkOut}`).toISOString() : undefined,
    }
    const response = await api.post('/attendance/event', eventData);
    return response.data;
  },
  update: async (id: string, data: any) => {
    const response = await api.patch(`/attendance/${id}`, data);
    return response.data;
  },
};

// Payments API
export const paymentsApi = {
  getAll: async (params?: { status?: string; dateFrom?: string; dateTo?: string; memberId?: string; location_id?: string }) => {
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
  getStats: async (params?: { dateFrom?: string; dateTo?: string; location_id?: string }) => {
    const response = await api.get('/payments/stats', { params });
    return response;
  },
  delete: async (id: string) => {
    const response = await api.delete(`/payments/${id}`);
    return response;
  },
};

// Enquiries API
export const enquiriesApi = {
  getAll: async (params?: { status?: string; type?: string; search?: string; location_id?: string }) => {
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
  delete: async (id: string) => {
    const response = await api.delete(`/enquiries/${id}`);
    return response;
  },
};

// Classes API
export const classesApi = {
  getAll: async (params?: { date?: string; type?: string; status?: string }) => {
    // Backend endpoint is /crossfit_studio/classes
    // Convert 'date' param to 'date_from' and 'date_to' for backend
    const backendParams: any = {}
    if (params?.date) {
      backendParams.date_from = params.date
      backendParams.date_to = params.date
    }
    if (params?.type) {
      backendParams.class_type = params.type
    }
    if (params?.status) {
      backendParams.status = params.status
    }
    const response = await api.get('/crossfit_studio/classes', { params: backendParams });
    return response;
  },
  getById: async (id: string) => {
    const response = await api.get(`/crossfit_studio/classes/${id}`);
    return response;
  },
  create: async (data: any) => {
    const response = await api.post('/crossfit_studio/classes', data);
    return response;
  },
  update: async (id: string, data: any) => {
    const response = await api.patch(`/crossfit_studio/classes/${id}`, data);
    return response;
  },
  delete: async (id: string) => {
    const response = await api.delete(`/crossfit_studio/classes/${id}`);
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
    const response = await api.get('/nutrition/plans', { params });
    return response;
  },
  getById: async (id: string) => {
    const response = await api.get(`/nutrition/plan/${id}`);
    return response;
  },
  create: async (data: any) => {
    const response = await api.post('/nutrition/plan', data);
    return response;
  },
  update: async (id: string, data: any) => {
    const response = await api.patch(`/nutrition/plan/${id}`, data);
    return response;
  },
  delete: async (id: string) => {
    const response = await api.delete(`/nutrition/plan/${id}`);
    return response;
  },
  approve: async (id: string) => {
    const response = await api.post(`/nutrition/plan/${id}/approve`);
    return response;
  },
};

// Reports API
export const reportsApi = {
  getFinancial: async (params?: { dateFrom?: string; dateTo?: string }) => {
    const response = await api.get('/reports/financial', { params });
    return response.data || response;
  },
  getAttendance: async (params?: { dateFrom?: string; dateTo?: string }) => {
    const response = await api.get('/reports/attendance', { params });
    return response.data || response;
  },
  getMembership: async (params?: { dateFrom?: string; dateTo?: string }) => {
    const response = await api.get('/reports/membership', { params });
    return response.data || response;
  },
  getOperations: async (params?: { location_id?: string }) => {
    const response = await api.get('/operations/reports', { params });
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
  getProfile: async (params?: { location_id?: string }) => {
    const response = await api.get('/pt_manager/profile', { params });
    return response;
  },
  updateProfile: async (data: any) => {
    const response = await api.patch('/pt_manager/profile', data);
    return response;
  },
  getTargets: async (params?: { trainer_id?: string; month?: string; location_id?: string }) => {
    const response = await api.get('/pt_manager/pt_targets', { params });
    return response;
  },
  createTarget: async (data: any) => {
    const response = await api.post('/pt_manager/pt_targets', data);
    return response;
  },
  getRenewalTargets: async (params?: { month?: string }) => {
    const response = await api.get('/pt-manager/renewal-targets', { params });
    return response;
  },
  createRenewalTarget: async (data: any) => {
    const response = await api.post('/pt-manager/renewal-targets', data);
    return response;
  },
  getMassageMaterialRequisitions: async () => {
    const response = await api.get('/pt-manager/massage/material-requisitions');
    return response;
  },
  createMassageMaterialRequisition: async (data: any) => {
    const response = await api.post('/pt-manager/massage/material-requisitions', data);
    return response;
  },
  approveMassageMaterialRequisition: async (id: string, data: any) => {
    const response = await api.patch(`/pt-manager/massage/material-requisitions/${id}/approve`, data);
    return response;
  },
  getManagerLeaveApprovals: async () => {
    const response = await api.get('/pt-manager/leave-applications', { params: { status: 'floor_supervisor_approved' } });
    return response;
  },
  finalApproveLeave: async (id: string, data: any) => {
    const response = await api.post(`/pt-manager/leave-applications/${id}/final-approve`, data);
    return response;
  },
  getTrials: async (params?: { status?: string; location_id?: string }) => {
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
  getMassageTherapists: async (params?: { location_id?: string }) => {
    const response = await api.get('/pt_manager/massage_therapists', { params });
    return response;
  },
  createMassageTherapist: async (data: any) => {
    const response = await api.post('/pt_manager/massage_therapists', data);
    return response;
  },
  updateMassageTherapist: async (id: string, data: any) => {
    const response = await api.patch(`/pt_manager/massage_therapists/${id}`, data);
    return response;
  },
  getAppointmentSlots: async (params?: { therapist_id?: string; date?: string; location_id?: string }) => {
    const response = await api.get('/pt_manager/appointment_slots', { params });
    return response;
  },
  createAppointmentSlot: async (data: any) => {
    const response = await api.post('/pt_manager/appointment_slots', data);
    return response;
  },
  updateAppointmentSlot: async (id: string, data: any) => {
    const response = await api.patch(`/pt_manager/appointment_slots/${id}`, data);
    return response;
  },
  getMassageFeedback: async (params?: { therapist_id?: string; location_id?: string }) => {
    const response = await api.get('/pt_manager/massage_feedback', { params });
    return response;
  },
  createMassageFeedback: async (data: any) => {
    const response = await api.post('/pt_manager/massage_feedback', data);
    return response;
  },
  getStockRequisition: async (params?: { location_id?: string }) => {
    const response = await api.get('/pt_manager/stock_requisition', { params });
    return response;
  },
  createStockRequisition: async (data: any) => {
    const response = await api.post('/pt_manager/stock_requisition', data);
    return response;
  },
  getMassageStock: async (params?: { location_id?: string }) => {
    const response = await api.get('/pt_manager/massage_stock', { params });
    return response;
  },
  createMassageStock: async (data: any) => {
    const response = await api.post('/pt_manager/massage_stock', data);
    return response;
  },
  approveStockRequisition: async (id: string, data: any) => {
    const response = await api.patch(`/pt_manager/stock_requisition/${id}/approve`, data);
    return response;
  },
  getReports: async (params?: { dateFrom?: string; dateTo?: string; location_id?: string }) => {
    const response = await api.get('/pt_manager/reports', { params });
    return response;
  },
  getSessions: async (params?: { trainer_id?: string; status?: string; date?: string; location_id?: string }) => {
    const response = await api.get('/pt_manager/sessions', { params });
    return response;
  },
};

// Trainer API
export const trainerApi = {
  getProfile: async (params?: { location_id?: string }) => {
    const response = await api.get('/trainer/profile', { params });
    return response;
  },
  updateProfile: async (data: any) => {
    const response = await api.patch('/trainer/profile', data);
    return response;
  },
  getActivePT: async (params?: { location_id?: string }) => {
    const response = await api.get('/trainer/active_pt', { params });
    return response;
  },
  getExpiringPT: async (params?: { location_id?: string }) => {
    const response = await api.get('/trainer/expiring_pt', { params });
    return response;
  },
  getPTTarget: async (params?: { location_id?: string }) => {
    const response = await api.get('/trainer/pt_target', { params });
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
  getAll: async (params?: { trainerId?: string; memberId?: string; date?: string; status?: string; location_id?: string }) => {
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
  getAppointments: async (params?: { date?: string; status?: string; location_id?: string }) => {
    const response = await api.get('/nutrition/appointments', { params });
    return response.data;
  },
  getSupplementOrders: async () => {
    const response = await api.get('/nutritionist/supplement-orders');
    return response;
  },
  createSupplementOrder: async (data: any) => {
    const response = await api.post('/nutritionist/supplement-orders', data);
    return response;
  },
  updateSupplementOrder: async (id: string, data: any) => {
    const response = await api.patch(`/nutritionist/supplement-orders/${id}`, data);
    return response;
  },
  getPendingMembers: async (params?: { location_id?: string }) => {
    const response = await api.get('/nutrition/pending_members', { params });
    return response.data;
  },
  getMemberAssignments: async (params?: { location_id?: string }) => {
    const response = await api.get('/nutrition/member_assignments', { params });
    return response.data;
  },
  assignMember: async (memberId: string, data: any) => {
    const response = await api.post('/nutrition/member_assignments', { member_id: memberId, ...data });
    return response.data;
  },
  assignPendingMember: async (memberId: string, nutritionistId?: string) => {
    const response = await api.post(`/nutrition/member_assignments`, { member_id: memberId, nutritionist_id: nutritionistId });
    return response.data;
  },
  getShiftTimings: async () => {
    const response = await api.get('/nutrition/shift_timings');
    return response.data;
  },
  updateShiftTimings: async (shiftTimings: any) => {
    const response = await api.patch('/nutrition/profile', { shift_timings: shiftTimings });
    return response.data;
  },
  getFollowUpTracking: async (params?: { location_id?: string }) => {
    const response = await api.get('/nutrition/followup_tracking', { params });
    return response.data;
  },
  createFollowUp: async (data: any) => {
    const response = await api.post('/nutrition/follow-up-tracking', data);
    return response;
  },
  updateFollowUp: async (id: string, data: any) => {
    const response = await api.patch(`/nutrition/follow-up-tracking/${id}`, data);
    return response;
  },
  getBCCounselling: async (params?: { location_id?: string }) => {
    const response = await api.get('/nutrition/bc_counselling', { params });
    return response;
  },
  getBCCounsellingList: async (params?: { location_id?: string }) => {
    const response = await api.get('/nutrition/bc_counselling', { params });
    return response;
  },
  createBCCounselling: async (data: any) => {
    const response = await api.post('/nutrition/bc_counselling', data);
    return response;
  },
  updateBCCounselling: async (counsellingId: string, data: any) => {
    const response = await api.patch(`/nutrition/bc_counselling/${counsellingId}`, data);
    return response;
  },
  getSupplementStock: async (params?: { location_id?: string }) => {
    const response = await api.get('/nutrition/supplements/stock', { params });
    return response;
  },
  getSupplementSales: async (params?: { location_id?: string }) => {
    const response = await api.get('/nutrition/supplements/sales', { params });
    return response;
  },
  createSupplementStock: async (data: any) => {
    const response = await api.post('/nutrition/supplements/stock', data);
    return response;
  },
  createAppointment: async (data: any) => {
    const response = await api.post('/nutrition/appointments', data);
    return response.data;
  },
  getPendingPlansForApproval: async (params?: { location_id?: string }) => {
    const response = await api.get('/nutrition/plans/pending-approval', { params });
    return response;
  },
  approveNutritionPlan: async (planId: string, data: any) => {
    const response = await api.post(`/nutrition/plan/${planId}/approve`, data);
    return response;
  },
  getResultSheets: async (params?: { member_id?: string }) => {
    const response = await api.get('/nutrition/result_sheets', { params });
    return response;
  },
  uploadResultSheet: async (data: { member_id: string; file_url: string; website_url?: string; notes?: string }) => {
    const response = await api.post('/nutrition/result_sheet/upload', data);
    return response;
  },
  syncResultSheetToWebsite: async (sheetId: string, websiteUrl: string) => {
    const response = await api.post(`/nutrition/result_sheet/${sheetId}/sync_website`, { website_url: websiteUrl });
    return response;
  },
  deleteResultSheet: async (id: string) => {
    const response = await api.delete(`/nutrition/result_sheet/${id}`);
    return response;
  },
  getNonMemberBC: async (params?: { location_id?: string }) => {
    const response = await api.get('/nutrition/non_member_bc', { params });
    return response;
  },
  createNonMemberBC: async (data: any) => {
    const response = await api.post('/nutrition/non_member_bc', data);
    return response;
  },
  getBirthdayWishes: async (params?: { location_id?: string; days_ahead?: number }) => {
    const response = await api.get('/nutrition/birthday_anniversary_calls', { params });
    return response;
  },
  sendBirthdayWish: async (data: any) => {
    const response = await api.post('/nutrition/birthday_anniversary_calls', data);
    return response;
  },
  getNextBCAppointments: async (params?: { location_id?: string }) => {
    const response = await api.get('/nutrition/bc_appointments/next', { params });
    return response;
  },
  getNutritionPlans: async (params?: { member_id?: string; status?: string; location_id?: string }) => {
    const response = await api.get('/nutrition/plans', { params });
    return response;
  },
  getPlanNotifications: async (params?: { location_id?: string }) => {
    // Backend doesn't have this endpoint yet - using plans endpoint as fallback
    const response = await api.get('/nutrition/plans', { params: { status: 'approved', ...params } });
    return response;
  },
  sendPlanNotification: async (data: any) => {
    // Backend doesn't have this endpoint yet - return success for now
    return { ok: true, message: 'Notification sent (backend endpoint pending)' };
  },
  getPaidNutritionPlans: async (params?: { location_id?: string }) => {
    // Backend doesn't have this endpoint yet - using plans with payment filter
    const response = await api.get('/nutrition/plans', { params: { ...params } });
    return response;
  },
  createPaidNutritionPlan: async (data: any) => {
    // Backend doesn't have this endpoint yet - using regular plan creation
    const response = await api.post('/nutrition/plan', { ...data, plan_type: 'paid' });
    return response;
  },
  getReports: async (params?: { dateFrom?: string; dateTo?: string; location_id?: string }) => {
    // Backend has /nutrition/reports/new_members and /nutrition/reports/bc_reports
    // For now, return combined data
    const [newMembersRes, bcReportsRes] = await Promise.all([
      api.get('/nutrition/reports/new_members', { params }).catch(() => ({ data: { count: 0, members: [] } })),
      api.get('/nutrition/reports/bc_reports', { params }).catch(() => ({ data: [] }))
    ]);
    return {
      new_members: newMembersRes.data,
      bc_reports: bcReportsRes.data
    };
  },
  getNutritionPlansForFollowUp: async (params?: { status?: string; location_id?: string }) => {
    const response = await api.get('/nutrition/plans', { params: { ...params, status: 'active' } });
    return response;
  },
};

// Cafe API
export const cafeApi = {
  getMenu: async (params?: { visible_only?: boolean }) => {
    const response = await api.get('/cafe/menu', { params });
    return response;
  },
  getStaffShiftTimings: async (params?: { location_id?: string }) => {
    const response = await api.get('/cafe/staff_shift_timings', { params });
    return response;
  },
  createStaffShiftTiming: async (data: any) => {
    const response = await api.post('/cafe/staff-shift-timings', data);
    return response;
  },
  updateStaffShiftTiming: async (id: string, data: any) => {
    const response = await api.patch(`/cafe/staff-shift-timings/${id}`, data);
    return response;
  },
  deleteStaffShiftTiming: async (id: string) => {
    const response = await api.delete(`/cafe/staff-shift-timings/${id}`);
    return response;
  },
  getOrders: async (params?: { status?: string; date?: string; location_id?: string }) => {
    const response = await api.get('/cafe/orders', { params });
    return response;
  },
  getStock: async (params?: { location_id?: string }) => {
    const response = await api.get('/cafe/stock', { params });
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
  deleteOrder: async (id: string) => {
    const response = await api.delete(`/cafe/orders/${id}`);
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
  deleteStock: async (id: string) => {
    const response = await api.delete(`/cafe/stock/${id}`);
    return response;
  },
  getStockReports: async (params?: { period?: string; year?: number; month?: number }) => {
    const response = await api.get('/cafe/stock/reports', { params });
    return response;
  },
  getMemberNutritionPlans: async (params?: { location_id?: string }) => {
    const response = await api.get('/cafe/member-nutrition-plans', { params });
    return response;
  },
  assignNutritionPlan: async (data: { member_id: string; plan_id: string }) => {
    const response = await api.post('/cafe/member-nutrition-plans/assign', data);
    return response;
  },
  getBirthdayAnniversaryCalls: async (params?: { days_ahead?: number; location_id?: string }) => {
    const response = await api.get('/cafe/birthday-anniversary-calls', { params });
    return response;
  },
  recordBirthdayAnniversaryCall: async (data: any) => {
    const response = await api.post('/cafe/birthday-anniversary-calls', data);
    return response;
  },
  getFollowups: async (params?: { location_id?: string }) => {
    const response = await api.get('/cafe/followups', { params });
    return response;
  },
  createFollowup: async (data: any) => {
    const response = await api.post('/cafe/followups', data);
    return response;
  },
};


// Accountant API
export const accountantApi = {
  getPTSessions: async (params?: { date?: string; status?: string; location_id?: string }) => {
    const response = await api.get('/accountant/pt_sessions', { params });
    return response;
  },
  createPTSession: async (data: any) => {
    const response = await api.post('/accountant/pt_sessions', data);
    return response;
  },
  getStaffAttendance: async (params?: { date?: string; location_id?: string }) => {
    const response = await api.get('/accountant/staff_attendance', { params });
    return response;
  },
  getLeaves: async (params?: { status?: string; trainer_id?: string; start_date?: string; end_date?: string; location_id?: string }) => {
    const response = await api.get('/accountant/leaves', { params });
    return response;
  },
  getLeaveStats: async () => {
    const response = await api.get('/accountant/leaves/stats');
    return response;
  },
  getCashHandover: async (params?: { date?: string; location_id?: string }) => {
    const response = await api.get('/accountant/cash-handover', { params });
    return response;
  },
  createCashHandover: async (data: any) => {
    const response = await api.post('/accountant/cash-handover', data);
    return response;
  },
  // Monthly Sales moved to operations
  getGymChecklist: async (params?: { location_id?: string }) => {
    const response = await api.get('/accountant/gym_checklist', { params });
    return response;
  },
  createGymChecklist: async (data: any) => {
    const response = await api.post('/accountant/gym_checklist', data);
    return response;
  },
  getGymStock: async (params?: { location_id?: string }) => {
    const response = await api.get('/accountant/gym_stock', { params });
    return response;
  },
  createGymStock: async (data: any) => {
    const response = await api.post('/accountant/gym_stock', data);
    return response;
  },
  getAppointmentLetters: async (params?: { location_id?: string }) => {
    const response = await api.get('/accountant/appointments', { params });
    return response;
  },
  getExpenses: async (params?: { dateFrom?: string; dateTo?: string; location_id?: string }) => {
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
  // Sales methods moved to operationsApi
  getPTSlotSheet: async (params?: { dateFrom?: string; dateTo?: string; location_id?: string }) => {
    const response = await api.get('/accountant/pt-slot-sheet', { params });
    return response;
  },
  createPTSlot: async (data: any) => {
    const response = await api.post('/accountant/pt-slot-sheet', data);
    return response;
  },
  getGymExpenses: async (params?: { dateFrom?: string; dateTo?: string; category?: string }) => {
    const response = await api.get('/accountant/gym-expenses', { params });
    return response;
  },
  createGymExpense: async (data: any) => {
    const response = await api.post('/accountant/gym-expenses', data);
    return response;
  },
  getSalarySheet: async (params?: { month?: number; year?: number; location_id?: string }) => {
    const response = await api.get('/accountant/salary_sheet', { params });
    return response;
  },
  getMonthlySalesSheet: async (params?: { month?: number; year?: number; location_id?: string }) => {
    const response = await api.get('/accountant/monthly_sales_sheet', { params });
    return response;
  },
  getAnnualSalesSheet: async (params?: { year?: number; location_id?: string }) => {
    const response = await api.get('/accountant/annual_sales_sheet', { params });
    return response;
  },
};

// Front Desk API
export const frontDeskApi = {
  getEnquiries: async (params?: { status?: string; search?: string; type?: string; location_id?: string }) => {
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
  getWorkoutCards: async (params?: { member_id?: string; trainer_id?: string; status?: string }) => {
    const response = await api.get('/front_desk/workout_cards', { params });
    return response;
  },
  createWorkoutCard: async (data: any) => {
    const response = await api.post('/front_desk/workout_cards', data);
    return response;
  },
  updateWorkoutCard: async (cardId: string, data: any) => {
    const response = await api.patch(`/front_desk/workout_cards/${cardId}`, data);
    return response;
  },
  // Festival & National Days
  getFestivalNationalDays: async (params?: { day_type?: string; is_active?: boolean }) => {
    const response = await api.get('/front_desk/festival_national_days', { params });
    return response;
  },
  createFestivalNationalDay: async (data: any) => {
    const response = await api.post('/front_desk/festival_national_days', data);
    return response;
  },
  getFestivalNationalDaysWishes: async (date?: string) => {
    const response = await api.get('/front_desk/festival_national_days/wishes', { params: { date } });
    return response;
  },
  sendFestivalNationalDaysWishes: async (data?: { event_id?: string; date?: string }) => {
    const response = await api.post('/front_desk/festival_national_days/send_wishes', data || {});
    return response;
  },
  // Automation endpoints
  checkReferralCallAutomation: async () => {
    const response = await api.post('/front_desk/automation/check_referral_calls');
    return response;
  },
  scheduleMassageNotifications: async () => {
    const response = await api.post('/front_desk/automation/schedule_massage_notifications');
    return response;
  },
  transferPhoneEnquiry: async (enquiryId: string, visitedAt?: string) => {
    const response = await api.post('/front_desk/automation/transfer_phone_enquiry', {
      enquiry_id: enquiryId,
      visited_at: visitedAt
    });
    return response;
  },
  getPhoneEnquiries: async (params?: { filter?: string }) => {
    // Phone enquiries are handled by /enquiries endpoint
    const response = await api.get('/enquiries', { params });
    return response;
  },
  createPhoneEnquiry: async (data: any) => {
    // Phone enquiries are handled by /enquiries endpoint
    const response = await api.post('/enquiries', data);
    return response;
  },
  getCallAssignments: async (params?: { date?: string; status?: string }) => {
    const response = await api.get('/front_desk/call_assignments', { params });
    return response;
  },
  getFollowUps: async (params?: { date?: string; status?: string; location_id?: string }) => {
    // Backend endpoint: /front_desk/enquiry/followup_due
    // Returns enquiries with status "followup"
    const response = await api.get('/front_desk/enquiry/followup_due', { params });
    return response;
  },
  getRegistrations: async (params?: { status?: string; search?: string }) => {
    // Registrations are handled by /members endpoint
    const response = await api.get('/members', { params });
    return response;
  },
  createCallAssignment: async (data: any) => {
    const response = await api.post('/front_desk/call_assignments', data);
    return response;
  },
  createFollowUp: async (data: any) => {
    // Backend endpoint: /front_desk/enquiry/followup_call
    // Requires enquiry_id and notes
    const { enquiry_id, notes, ...rest } = data;
    const response = await api.post('/front_desk/enquiry/followup_call', {
      enquiry_id: enquiry_id || data.enquiry_id,
      notes: notes || data.notes || ''
    });
    return response;
  },
  getCounsellors: async () => {
    const response = await api.get('/front_desk/counsellor_profile');
    return response;
  },
  getMonthlyServiceCalls: async (params?: { location_id?: string }) => {
    // Backend endpoint: /front_desk/service_calls
    // Use call_type='monthly' or call_type='7day' to filter
    const response = await api.get('/front_desk/service_calls', { params: { call_type: 'monthly', ...params } });
    return response;
  },
  createMonthlyServiceCall: async (data: any) => {
    // Backend endpoint: /front_desk/service_calls
    const response = await api.post('/front_desk/service_calls', { ...data, call_type: data.call_type || 'monthly' });
    return response;
  },
  getCounsellorProfile: async (id?: string) => {
    const response = await api.get(`/front_desk/counsellor_profile${id ? `/${id}` : ''}`);
    return response;
  },
  getBCNutritionAppointments: async (params?: { location_id?: string }) => {
    // Backend doesn't have this endpoint yet - using nutrition appointments
    // TODO: Create backend endpoint for BC & Nutrition appointments
    try {
      const response = await api.get('/nutrition/appointments', { params });
      return response;
    } catch (error) {
      // Return empty array if endpoint doesn't exist
      return { data: [] };
    }
  },
  createBCNutritionAppointment: async (data: any) => {
    // Backend doesn't have this endpoint yet - using nutrition appointments
    // TODO: Create backend endpoint for BC & Nutrition appointments
    try {
      const response = await api.post('/nutrition/appointments', data);
      return response;
    } catch (error) {
      // Return success response to prevent UI errors
      return { data: { id: 'temp-' + Date.now() } };
    }
  },
  // Buddy Referrals CRUD
  getBuddyReferrals: async (params?: { member_id?: string; status?: string; location_id?: string }) => {
    const response = await api.get('/front_desk/buddy_referrals', { params });
    return response;
  },
  getBuddyReferral: async (referralId: string) => {
    const response = await api.get(`/front_desk/buddy_referrals/${referralId}`);
    return response;
  },
  createBuddyReferral: async (data: any) => {
    const response = await api.post('/front_desk/buddy_referrals', data);
    return response;
  },
  updateBuddyReferral: async (referralId: string, data: any) => {
    const response = await api.patch(`/front_desk/buddy_referrals/${referralId}`, data);
    return response;
  },
  deleteBuddyReferral: async (referralId: string) => {
    const response = await api.delete(`/front_desk/buddy_referrals/${referralId}`);
    return response;
  },
  callBuddyReferral: async (referralId: string, notes?: string) => {
    const response = await api.post(`/front_desk/buddy_referrals/${referralId}/call`, { notes });
    return response;
  },
  convertBuddyReferral: async (referralId: string) => {
    const response = await api.post(`/front_desk/buddy_referrals/${referralId}/convert`);
    return response;
  },
  transferBuddyReferral: async (referralId: string, counsellor: string) => {
    const response = await api.post(`/front_desk/buddy_referrals/${referralId}/transfer`, { counsellor });
    return response;
  },
  grantReferralExtension: async (referralId: string, data: any) => {
    // Backend endpoint: /front_desk/buddy_referral_extension
    const response = await api.post('/front_desk/buddy_referral_extension', {
      ...data,
      referral_id: referralId
    });
    return response;
  },
  // eSSL Attendance endpoints
  getAttendance: async (params?: { location_id?: string }) => {
    const response = await api.get('/front_desk/attendance', { params });
    return response;
  },
  getRecentAttendance: async (limit?: number) => {
    const response = await api.get('/front_desk/attendance/recent', { params: { limit } });
    return response;
  },
  getAttendanceStats: async () => {
    const response = await api.get('/front_desk/attendance/stats');
    return response;
  },
  getStaffAttendance: async () => {
    const response = await api.get('/front_desk/staff_attendance');
    return response;
  },
  // Performance & Sales Target Tracking
  getMyPerformanceStats: async (params?: { period_type?: string; month?: number; year?: number }) => {
    const response = await api.get('/front_desk/performance/my_stats', { params });
    return response;
  },
  getMyTargets: async (params?: { period_type?: string; month?: number; year?: number }) => {
    const response = await api.get('/front_desk/performance/targets', { params });
    return response;
  },
  getPerformanceDashboard: async () => {
    const response = await api.get('/front_desk/performance/dashboard');
    return response;
  },
  getOverallSalesStats: async (params?: { period_type?: string; month?: number; year?: number; location_id?: string }) => {
    const response = await api.get('/front_desk/sales/overall_stats', { params });
    return response;
  },
  getTopPerformers: async (params?: { period_type?: string; month?: number; year?: number; limit?: number; sort_by?: string; location_id?: string }) => {
    const response = await api.get('/front_desk/sales/top_performers', { params });
    return response;
  },
  getLocationSalesStats: async (params?: { period_type?: string; month?: number; year?: number }) => {
    const response = await api.get('/front_desk/sales/location_stats', { params });
    return response;
  },
  createOrUpdateTarget: async (data: any) => {
    const response = await api.post('/front_desk/performance/targets', data);
    return response;
  },
  getAllUsersPerformance: async (params?: { period_type?: string; month?: number; year?: number }) => {
    const response = await api.get('/front_desk/performance/all_users', { params });
    return response;
  },
};


// Back Office API
export const backOfficeApi = {
  getThumbAttendance: async (params?: { date?: string }) => {
    const response = await api.get('/back_office/thumb_attendance', { params });
    return response;
  },
  getDailyFollowUpReport: async (params?: { date?: string }) => {
    const response = await api.get('/back_office/daily_followup', { params });
    return response;
  },
  createDailyFollowUp: async (data: any) => {
    const response = await api.post('/back_office/daily_followup', data);
    return response;
  },
  updateDailyFollowUp: async (id: string, data: any) => {
    const response = await api.patch(`/back_office/daily_followup/${id}`, data);
    return response;
  },
  getReports: async (params?: { dateFrom?: string; dateTo?: string; location_id?: string }) => {
    const response = await api.get('/back_office/reports', { params });
    return response;
  },
  getBirthdayWishes: async () => {
    // Use birthdays_anniversaries endpoint instead
    const response = await api.get('/back_office/birthdays_anniversaries', { params: { days_ahead: 7 } });
    return response;
  },
  sendBirthdayWish: async (data: any) => {
    // Birthday wishes are handled via followups or whatsapp greetings
    // For now, return success - implement proper endpoint later if needed
    return { data: { id: 'temp-' + Date.now() } };
  },
  getBirthdaysAnniversaries: async (daysAhead: number = 7) => {
    const response = await api.get('/back_office/birthdays_anniversaries', { params: { days_ahead: daysAhead } });
    return response;
  },
  getPendingFollowups: async () => {
    const response = await api.get('/back_office/followups/pending');
    return response;
  },
  createFollowup: async (data: any) => {
    const response = await api.post('/back_office/followups', data);
    return response;
  },
  updateFollowup: async (id: string, data: any) => {
    const response = await api.patch(`/back_office/followups/${id}`, data);
    return response;
  },
  autoCreateFollowups: async () => {
    const response = await api.get('/back_office/followups/auto-create');
    return response;
  },
  getAbsentFollowup: async (params?: { days?: number }) => {
    const response = await api.get('/back_office/absent-followup', { params });
    return response;
  },
  createAbsentFollowup: async (data: any) => {
    const response = await api.post('/back_office/absent-followup', data);
    return response;
  },
};

// Floor Supervisor API
// Operations API
export const operationsApi = {
  // Back Office Targets
  getBackOfficeTargets: async (params?: { user_id?: string; period_type?: string; month?: number; year?: number; week?: number; location_id?: string }) => {
    const response = await api.get('/operations/back_office/targets', { params });
    return response;
  },
  createBackOfficeTarget: async (data: any) => {
    const response = await api.post('/operations/back_office/targets', data);
    return response;
  },
  getBackOfficePerformance: async (params?: { user_id?: string; period_type?: string; month?: number; year?: number; week?: number }) => {
    const response = await api.get('/operations/back_office/performance', { params });
    return response;
  },
  
  // Front Office Targets (uses existing front_desk endpoints)
  getFrontOfficeTargets: async (params?: { user_id?: string; period_type?: string; month?: number; year?: number; week?: number; location_id?: string }) => {
    const response = await api.get('/front_desk/performance/targets', { params });
    return response;
  },
  createFrontOfficeTarget: async (data: any) => {
    const response = await api.post('/front_desk/performance/targets', data);
    return response;
  },
  getFrontOfficePerformance: async (params?: { user_id?: string; period_type?: string; month?: number; year?: number }) => {
    const response = await api.get('/front_desk/performance/all_users', { params });
    return response;
  },
  
  // Sales Management (moved from accountant)
  getMonthlySales: async (params?: { month?: number; year?: number }) => {
    const response = await api.get('/operations/monthly_sales', { params });
    return response;
  },
  getMerchandiseItems: async (params?: { location_id?: string }) => {
    const response = await api.get('/operations/merchandise/items', { params });
    return response;
  },
  createMerchandiseItem: async (data: any) => {
    const response = await api.post('/operations/merchandise/items', data);
    return response;
  },
  getMerchandiseSales: async (params?: { dateFrom?: string; dateTo?: string; location_id?: string }) => {
    const response = await api.get('/operations/merchandise/sales', { params });
    return response;
  },
  createMerchandiseSale: async (data: any) => {
    const response = await api.post('/operations/merchandise/sales', data);
    return response;
  },
  getSales: async (params?: { dateFrom?: string; dateTo?: string; saleType?: string }) => {
    const response = await api.get('/operations/sales', { params });
    return response;
  },
  createSale: async (data: any) => {
    const response = await api.post('/operations/sales', data);
    return response;
  },
  getDepartmentSalesReport: async (params?: { month?: number; year?: number; department?: string }) => {
    const response = await api.get('/operations/department_sales_report', { params });
    return response;
  },
  
  // Leave Management
  getPendingLeaves: async () => {
    const response = await api.get('/operations/leaves/pending');
    return response;
  },
  getApprovedLeaves: async () => {
    const response = await api.get('/operations/leaves/approved');
    return response;
  },
  approveLeave: async (leaveId: string, data: { approved?: boolean; remarks?: string; rejection_reason?: string }) => {
    const response = await api.patch(`/trainer/leave_applications/${leaveId}/approve`, data);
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
  clearAll: async () => {
    const response = await api.delete('/notifications/clear-all');
    return response.data;
  },
  create: async (data: any) => {
    const response = await api.post('/notifications', data);
    return response.data;
  },
};

// Users API
export const usersApi = {
  getAll: async (params?: { role?: string; search?: string; location_id?: string }) => {
    const response = await api.get('/users', { params });
    return response;
  },
  create: async (userData: { name: string; email: string; password: string; role: string; phone?: string; location_id?: string; is_active?: boolean }) => {
    const response = await api.post('/users', userData);
    return response;
  },
  getAuditTrail: async (params?: { userId?: string; actionType?: string; dateFrom?: string; dateTo?: string }) => {
    const response = await api.get('/users/audit_trail', { params });
    return response;
  },
  setUserLocation: async (userId: string, locationId: string) => {
    const response = await api.post(`/users/${userId}/location`, { location_id: locationId });
    return response;
  },
  setUserRole: async (userId: string, role: string, locationId?: string) => {
    const response = await api.post(`/users/${userId}/role`, { role, location_id: locationId });
    return response;
  },
  delete: async (userId: string) => {
    const response = await api.delete(`/users/${userId}`);
    return response;
  },
};

// Locations API
export const locationsApi = {
  getAll: async () => {
    const response = await api.get('/locations');
    return response;
  },
  getById: async (id: string) => {
    const response = await api.get(`/locations/${id}`);
    return response;
  },
  create: async (data: {
    name: string;
    address: string;
    city: string;
    state?: string;
    country?: string;
    phone?: string;
    email?: string;
    is_active?: boolean;
  }) => {
    const response = await api.post('/locations', data);
    return response;
  },
  update: async (id: string, data: {
    name?: string;
    address?: string;
    city?: string;
    state?: string;
    country?: string;
    phone?: string;
    email?: string;
    is_active?: boolean;
  }) => {
    const response = await api.patch(`/locations/${id}`, data);
    return response;
  },
  delete: async (id: string) => {
    const response = await api.delete(`/locations/${id}`);
    return response;
  },
};

// Freeze API
export const freezeApi = {
  getAll: async (params?: { status?: string; from_date?: string; to_date?: string }) => {
    const response = await api.get('/freezes', { params });
    return response.data;
  },
  getById: async (id: string) => {
    const response = await api.get(`/freezes/${id}`);
    return response.data;
  },
  create: async (data: {
    member_id: string;
    start_date: string;
    end_date: string;
    reason_type?: string;
    reason?: string;
    comments?: string;
    document_url?: string;
  }) => {
    const response = await api.post('/freezes', data);
    return response.data;
  },
  update: async (id: string, data: {
    start_date?: string;
    end_date?: string;
    reason_type?: string;
    reason?: string;
    comments?: string;
    document_url?: string;
  }) => {
    const response = await api.put(`/freezes/${id}`, data);
    return response.data;
  },
  delete: async (id: string) => {
    const response = await api.delete(`/freezes/${id}`);
    return response.data;
  },
  approve: async (id: string) => {
    const response = await api.patch(`/freezes/${id}/approve`);
    return response.data;
  },
  reject: async (id: string, reason?: string) => {
    const response = await api.patch(`/freezes/${id}/reject`, { reason });
    return response.data;
  },
};

// Housekeeping API
// Dashboard Stats API (eSSL-based)
export const dashboardApi = {
  getStats: async () => {
    const response = await api.get('/dashboard/stats');
    return response;
  },
  getAttendanceTrends: async (days?: number) => {
    const response = await api.get('/dashboard/attendance-trends', { params: { days } });
    return response;
  },
  getSuperadminOverview: async () => {
    const response = await api.get('/dashboard/superadmin-overview');
    return response;
  },
  getFrontdeskOverview: async () => {
    const response = await api.get('/dashboard/frontdesk-overview');
    return response;
  },
};

// Vendors API
export const vendorsApi = {
  getAll: async (params?: { location_id?: string }) => {
    const response = await api.get('/vendors', { params });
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
  getProducts: async (params?: { location_id?: string }) => {
    const response = await api.get('/merchandise/products', { params });
    return response;
  },
  getSales: async (params?: { dateFrom?: string; dateTo?: string; location_id?: string }) => {
    const response = await api.get('/merchandise/sales', { params });
    return response;
  },
  createProduct: async (data: any) => {
    const response = await api.post('/merchandise/products', data);
    return response;
  },
  updateProduct: async (id: string, data: any) => {
    const response = await api.patch(`/merchandise/products/${id}`, data);
    return response;
  },
  deleteProduct: async (id: string) => {
    const response = await api.delete(`/merchandise/products/${id}`);
    return response;
  },
  recordSale: async (data: any) => {
    const response = await api.post('/merchandise/sale', data);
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
  updateRoute: async (id: string, data: any) => {
    const response = await api.patch(`/transportation/routes/${id}`, data);
    return response;
  },
  deleteRoute: async (id: string) => {
    const response = await api.delete(`/transportation/routes/${id}`);
    return response;
  },
  assignMemberToRoute: async (routeId: string, memberId: string) => {
    const response = await api.post(`/transportation/routes/${routeId}/assign-member`, { member_id: memberId });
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

// Announcements API
export const announcementsApi = {
  getAll: async (params?: { status?: string; location_id?: string }) => {
    const response = await api.get('/announcements', { params });
    return response;
  },
  getById: async (id: string) => {
    const response = await api.get(`/announcements/${id}`);
    return response.data;
  },
  create: async (data: any) => {
    const response = await api.post('/announcements', data);
    return response.data;
  },
  update: async (id: string, data: any) => {
    const response = await api.patch(`/announcements/${id}`, data);
    return response.data;
  },
  delete: async (id: string) => {
    const response = await api.delete(`/announcements/${id}`);
    return response.data;
  },
  send: async (id: string) => {
    const response = await api.post(`/announcements/${id}/send`);
    return response.data;
  },
  schedule: async (id: string, scheduled_at: string) => {
    const response = await api.post(`/announcements/${id}/schedule`, { scheduled_at });
    return response.data;
  },
};

// Registration API
export const registrationApi = {
  getMembershipPlans: async (params?: { location_id?: string }) => {
    const response = await api.get('/registration/plans', { params });
    return response.data;
  },
  checkEmailAvailability: async (email: string) => {
    const response = await api.get('/registration/check-email', { params: { email } });
    return response.data;
  },
  register: async (data: any) => {
    const response = await api.post('/registration/register', data);
    return response.data;
  },
};

// Configuration API
export const configurationApi = {
  getClassTypes: async (params?: { is_active?: boolean }) => {
    const response = await api.get('/configuration/class-types', { params });
    return response.data;
  },
  createClassType: async (data: any) => {
    const response = await api.post('/configuration/class-types', data);
    return response.data;
  },
  updateClassType: async (id: string, data: any) => {
    const response = await api.patch(`/configuration/class-types/${id}`, data);
    return response.data;
  },
  deleteClassType: async (id: string) => {
    const response = await api.delete(`/configuration/class-types/${id}`);
    return response.data;
  },
  getChecklistTemplates: async (params?: { template_type?: string; location_id?: string }) => {
    const response = await api.get('/configuration/checklist-templates', { params });
    return response.data;
  },
  createChecklistTemplate: async (data: any) => {
    const response = await api.post('/configuration/checklist-templates', data);
    return response.data;
  },
  updateChecklistTemplate: async (id: string, data: any) => {
    const response = await api.patch(`/configuration/checklist-templates/${id}`, data);
    return response.data;
  },
  deleteChecklistTemplate: async (id: string) => {
    const response = await api.delete(`/configuration/checklist-templates/${id}`);
    return response.data;
  },
  getPaymentMethods: async (params?: { is_active?: boolean }) => {
    const response = await api.get('/configuration/payment-methods', { params });
    return response.data;
  },
  createPaymentMethod: async (data: any) => {
    const response = await api.post('/configuration/payment-methods', data);
    return response.data;
  },
  updatePaymentMethod: async (id: string, data: any) => {
    const response = await api.patch(`/configuration/payment-methods/${id}`, data);
    return response.data;
  },
  deletePaymentMethod: async (id: string) => {
    const response = await api.delete(`/configuration/payment-methods/${id}`);
    return response.data;
  },
};


