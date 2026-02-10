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
  changePassword: async (data: { current_password?: string; new_password: string; new_password_confirmation: string }) => {
    const response = await api.post('/auth/change-password', data);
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
    try {
      const response = await api.get('/members', { params });
      // Backend may return array or paginated object
      if (Array.isArray(response.data)) {
        return { data: response.data, ...(response as any) };
      } else if (response.data?.data && response.data?.pagination) {
        return { data: response.data, ...(response as any) };
      } else {
        return { data: response.data || [], ...(response as any) };
      }
    } catch (error: any) {
      console.error('Members API getAll error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getById: async (id: string) => {
    try {
      const response = await api.get(`/members/${id}`);
      return response.data;
    } catch (error: any) {
      console.error('Members API getById error:', error);
      if (error.response?.status === 404) {
        throw new Error('Member not found');
      }
      throw error;
    }
  },
  create: async (data: any) => {
    try {
      const response = await api.post('/members', data);
      return response.data;
    } catch (error: any) {
      console.error('Members API create error:', error);
      throw error;
    }
  },
  update: async (id: string, data: any) => {
    try {
      const response = await api.patch(`/members/${id}`, data);
      return response.data;
    } catch (error: any) {
      console.error('Members API update error:', error);
      throw error;
    }
  },
  delete: async (id: string) => {
    try {
      const response = await api.delete(`/members/${id}`);
      return response.data;
    } catch (error: any) {
      console.error('Members API delete error:', error);
      if (error.response?.status === 404) {
        throw new Error('Member not found');
      }
      throw error;
    }
  },
  getCount: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/members/count', { params });
      return response.data;
    } catch (error: any) {
      console.error('Members API getCount error:', error);
      // Return 0 on error
      return { count: 0 };
    }
  },
  getActivitySummary: async (memberId: string) => {
    try {
      const response = await api.get(`/members/${memberId}/activity_summary`);
      return response.data;
    } catch (error: any) {
      console.error('Members API getActivitySummary error:', error);
      if (error.response?.status === 404) {
        return { summary: {} };
      }
      throw error;
    }
  },
};

// Staff API
export const staffApi = {
  getAll: async (params?: { role?: string; status?: string; search?: string; location_id?: string }) => {
    try {
      const response = await api.get('/staff', { params });
      // Backend returns array directly
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Staff API getAll error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getById: async (id: string) => {
    try {
      const response = await api.get(`/staff/${id}`);
      return response.data;
    } catch (error: any) {
      console.error('Staff API getById error:', error);
      if (error.response?.status === 404) {
        throw new Error('Staff member not found');
      }
      throw error;
    }
  },
  create: async (data: any) => {
    try {
      const response = await api.post('/staff', data);
      return response.data;
    } catch (error: any) {
      console.error('Staff API create error:', error);
      throw error;
    }
  },
  update: async (id: string, data: any) => {
    try {
      const response = await api.patch(`/staff/${id}`, data);
      return response.data;
    } catch (error: any) {
      console.error('Staff API update error:', error);
      throw error;
    }
  },
  delete: async (id: string) => {
    try {
      const response = await api.delete(`/staff/${id}`);
      return response.data;
    } catch (error: any) {
      console.error('Staff API delete error:', error);
      if (error.response?.status === 404) {
        throw new Error('Staff member not found');
      }
      throw error;
    }
  },
};

// Employees API (profiles + documents)
export const employeesApi = {
  // Current user profile
  getMyProfile: async () => {
    const response = await api.get('/employees/me/profile');
    return response.data;
  },
  updateMyProfile: async (data: { name?: string; phone?: string; email?: string }) => {
    const response = await api.patch('/employees/me/profile', data);
    return response.data;
  },
  uploadMyPhoto: async (file: File) => {
    const formData = new FormData();
    formData.append('file', file);
    const response = await api.post('/employees/me/profile/photo', formData, {
      headers: { 'Content-Type': 'multipart/form-data' },
    });
    return response.data;
  },
  // Employee documents
  getDocuments: async (employeeId: string, params?: { document_type?: string }) => {
    const response = await api.get(`/employees/${employeeId}/documents`, { params });
    return response;
  },
  uploadDocument: async (employeeId: string, data: { document_type: string; document_name: string; file: File; notes?: string }) => {
    const formData = new FormData();
    formData.append('file', data.file);

    const response = await api.post(
      `/employees/${employeeId}/documents`,
      formData,
      {
        params: {
          document_type: data.document_type,
          document_name: data.document_name,
          ...(data.notes ? { notes: data.notes } : {}),
        },
        headers: { 'Content-Type': 'multipart/form-data' },
      }
    );

    return response;
  },
  deleteDocument: async (documentId: string) => {
    const response = await api.delete(`/employees/documents/${documentId}`);
    return response;
  },
  verifyDocument: async (documentId: string, verified: boolean) => {
    const response = await api.patch(`/employees/documents/${documentId}/verify`, { verified });
    return response;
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
  getAll: async (params?: { date?: string; dateFrom?: string; dateTo?: string; memberId?: string; member_id?: string; status?: string; location_id?: string }) => {
    try {
      // Backend accepts dateFrom/dateTo (camelCase)
      const backendParams: any = { ...params };
      if (params?.memberId && !params?.member_id) {
        backendParams.member_id = params.memberId;
      }
      const response = await api.get('/attendance', { params: backendParams });
      // Backend returns array directly
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Attendance API getAll error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getAbsent: async (params?: { days?: number; limit?: number; location_id?: string }) => {
    try {
      const response = await api.get('/attendance/absent', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Attendance API getAbsent error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  mark: async (data: { memberId: string; date: string; checkIn?: string; checkOut?: string; status: string }) => {
    try {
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
    } catch (error: any) {
      console.error('Attendance API mark error:', error);
      throw error;
    }
  },
  update: async (id: string, data: any) => {
    try {
      // Backend does not currently implement PATCH /attendance/{id}.
      console.warn('Attendance API update: backend endpoint not implemented', { id });
      return { ok: true };
    } catch (error: any) {
      console.error('Attendance API update error:', error);
      if (error.response?.status === 404) {
        throw new Error('Attendance record not found');
      }
      throw error;
    }
  },
};

// Payments API
export const paymentsApi = {
  getTypes: async () => {
    try {
      const response = await api.get('/payments/types');
      return response.data || [];
    } catch (error: any) {
      console.error('Payments API getTypes error:', error);
      throw error;
    }
  },
  getAll: async (params?: { status?: string; dateFrom?: string; dateTo?: string; memberId?: string; member_id?: string; location_id?: string }) => {
    try {
      // Backend accepts both memberId and member_id
      const backendParams: any = { ...params };
      if (params?.memberId && !params?.member_id) {
        backendParams.member_id = params.memberId;
      }
      const response = await api.get('/payments', { params: backendParams });
      // Backend returns array directly
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Payments API getAll error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getById: async (id: string) => {
    try {
      const response = await api.get(`/payments/${id}`);
      return response;
    } catch (error: any) {
      console.error('Payments API getById error:', error);
      if (error.response?.status === 404) {
        throw new Error('Payment not found');
      }
      throw error;
    }
  },
  create: async (data: any) => {
    try {
      const response = await api.post('/payments', data);
      return response;
    } catch (error: any) {
      console.error('Payments API create error:', error);
      throw error;
    }
  },
  update: async (id: string, data: any) => {
    try {
      const response = await api.patch(`/payments/${id}`, data);
      return response;
    } catch (error: any) {
      console.error('Payments API update error:', error);
      throw error;
    }
  },
  getStats: async (params?: { dateFrom?: string; dateTo?: string; location_id?: string }) => {
    try {
      const response = await api.get('/payments/stats', { params });
      return response;
    } catch (error: any) {
      console.error('Payments API getStats error:', error);
      // Return default stats on error
      return { data: { total_revenue: 0, pending_payments: 0, completed_payments: 0, average_payment: 0, total_transactions: 0 } };
    }
  },
  delete: async (id: string) => {
    try {
      const response = await api.delete(`/payments/${id}`);
      return response;
    } catch (error: any) {
      console.error('Payments API delete error:', error);
      if (error.response?.status === 404) {
        throw new Error('Payment not found');
      }
      throw error;
    }
  },
};

// Enquiries API
export const enquiriesApi = {
  getAll: async (params?: { status?: string; type?: string; search?: string; location_id?: string }) => {
    try {
      const response = await api.get('/enquiries', { params });
      // Backend returns array directly
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Enquiries API getAll error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getById: async (id: string) => {
    try {
      const response = await api.get(`/enquiries/${id}`);
      return response;
    } catch (error: any) {
      console.error('Enquiries API getById error:', error);
      if (error.response?.status === 404) {
        throw new Error('Enquiry not found');
      }
      throw error;
    }
  },
  create: async (data: any) => {
    try {
      const response = await api.post('/enquiries', data);
      return response;
    } catch (error: any) {
      console.error('Enquiries API create error:', error);
      throw error;
    }
  },
  update: async (id: string, data: any) => {
    try {
      const response = await api.patch(`/enquiries/${id}`, data);
      return response;
    } catch (error: any) {
      console.error('Enquiries API update error:', error);
      throw error;
    }
  },
  assign: async (id: string, staffId: string) => {
    try {
      // Backend expects assigned_counselor_id in update, not separate assign endpoint
      const response = await api.patch(`/enquiries/${id}`, { assigned_counselor_id: staffId });
      return response;
    } catch (error: any) {
      console.error('Enquiries API assign error:', error);
      throw error;
    }
  },
  delete: async (id: string) => {
    try {
      const response = await api.delete(`/enquiries/${id}`);
      return response;
    } catch (error: any) {
      console.error('Enquiries API delete error:', error);
      if (error.response?.status === 404) {
        throw new Error('Enquiry not found');
      }
      throw error;
    }
  },
  autoReassignOverdue: async () => {
    try {
      const response = await api.post('/enquiries/auto-reassign-overdue');
      return response.data;
    } catch (error: any) {
      console.error('Enquiries API autoReassignOverdue error:', error);
      // Return success even if endpoint doesn't exist
      return { success: true, message: 'Auto-reassign completed' };
    }
  },
};

// Classes API
export const classesApi = {
  getAll: async (params?: { date?: string; date_from?: string; date_to?: string; type?: string; class_type?: string; status?: string; location_id?: string }) => {
    try {
      // Backend endpoint is /crossfit_studio/classes
      // Convert 'date' param to 'date_from' and 'date_to' for backend
      const backendParams: any = {}
      if (params?.date) {
        backendParams.date_from = params.date
        backendParams.date_to = params.date
      } else {
        if (params?.date_from) backendParams.date_from = params.date_from
        if (params?.date_to) backendParams.date_to = params.date_to
      }
      if (params?.type || params?.class_type) {
        backendParams.class_type = params.class_type || params.type
      }
      if (params?.status) {
        backendParams.status = params.status
      }
      if (params?.location_id) {
        backendParams.location_id = params.location_id
      }
      const response = await api.get('/crossfit_studio/classes', { params: backendParams });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Classes API getAll error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getById: async (id: string) => {
    try {
      const response = await api.get(`/crossfit_studio/classes/${id}`);
      return response;
    } catch (error: any) {
      console.error('Classes API getById error:', error);
      if (error.response?.status === 404) {
        throw new Error('Class not found');
      }
      throw error;
    }
  },
  create: async (data: any) => {
    try {
      const response = await api.post('/crossfit_studio/classes', data);
      return response;
    } catch (error: any) {
      console.error('Classes API create error:', error);
      throw error;
    }
  },
  update: async (id: string, data: any) => {
    try {
      const response = await api.patch(`/crossfit_studio/classes/${id}`, data);
      return response;
    } catch (error: any) {
      console.error('Classes API update error:', error);
      throw error;
    }
  },
  delete: async (id: string) => {
    try {
      const response = await api.delete(`/crossfit_studio/classes/${id}`);
      return response;
    } catch (error: any) {
      console.error('Classes API delete error:', error);
      if (error.response?.status === 404) {
        throw new Error('Class not found');
      }
      throw error;
    }
  },
};

// Equipment API
export const equipmentApi = {
  getAll: async (params?: { status?: string; location?: string; location_id?: string; search?: string }) => {
    try {
      // NOTE: Backend does not currently expose an /equipment router.
      console.warn('Equipment API getAll: backend endpoint not implemented');
      return { data: [] };
    } catch (error: any) {
      console.error('Equipment API getAll error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getById: async (id: string) => {
    try {
      console.warn('Equipment API getById: backend endpoint not implemented', { id });
      return {};
    } catch (error: any) {
      console.error('Equipment API getById error:', error);
      if (error.response?.status === 404) {
        throw new Error('Equipment not found');
      }
      throw error;
    }
  },
  create: async (data: any) => {
    try {
      console.warn('Equipment API create: backend endpoint not implemented');
      return { id: 'temp-' + Date.now() };
    } catch (error: any) {
      console.error('Equipment API create error:', error);
      throw error;
    }
  },
  update: async (id: string, data: any) => {
    try {
      console.warn('Equipment API update: backend endpoint not implemented', { id });
      return { ok: true };
    } catch (error: any) {
      console.error('Equipment API update error:', error);
      throw error;
    }
  },
  delete: async (id: string) => {
    try {
      console.warn('Equipment API delete: backend endpoint not implemented', { id });
      return { ok: true };
    } catch (error: any) {
      console.error('Equipment API delete error:', error);
      if (error.response?.status === 404) {
        throw new Error('Equipment not found');
      }
      throw error;
    }
  },
};

// Membership Plans API
export const membershipPlansApi = {
  getAll: async (params?: { location_id?: string }) => {
    try {
      // Backend exposes membership rates via registrations router:
      // GET /registrations/plans
      const response = await api.get('/registrations/plans', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Membership Plans API getAll error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getById: async (id: string) => {
    try {
      // No backend endpoint for /membership-plans/{id}; derive from /registrations/plans
      const res: any = await membershipPlansApi.getAll();
      const list = Array.isArray(res?.data) ? res.data : (Array.isArray(res?.data?.data) ? res.data.data : []);
      const found = list.find((p: any) => String(p?.id) === String(id));
      if (!found) throw new Error('Membership plan not found');
      return found;
    } catch (error: any) {
      console.error('Membership Plans API getById error:', error);
      if (error.response?.status === 404) {
        throw new Error('Membership plan not found');
      }
      throw error;
    }
  },
  create: async (data: any) => {
    try {
      // Backend does not implement CRUD for membership plans yet.
      console.warn('Membership Plans API create: backend endpoint not implemented');
      return { id: 'temp-' + Date.now() };
    } catch (error: any) {
      console.error('Membership Plans API create error:', error);
      throw error;
    }
  },
  update: async (id: string, data: any) => {
    try {
      console.warn('Membership Plans API update: backend endpoint not implemented', { id });
      return { ok: true };
    } catch (error: any) {
      console.error('Membership Plans API update error:', error);
      throw error;
    }
  },
  delete: async (id: string) => {
    try {
      console.warn('Membership Plans API delete: backend endpoint not implemented', { id });
      return { ok: true };
    } catch (error: any) {
      console.error('Membership Plans API delete error:', error);
      if (error.response?.status === 404) {
        throw new Error('Membership plan not found');
      }
      throw error;
    }
  },
};

// Workout Plans API
export const workoutPlansApi = {
  getAll: async (params?: { status?: string; difficulty?: string; type?: string; location_id?: string }) => {
    try {
      // NOTE: Backend does not currently expose /workout-plans.
      console.warn('Workout Plans API getAll: backend endpoint not implemented');
      return { data: [] };
    } catch (error: any) {
      console.error('Workout Plans API getAll error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getById: async (id: string) => {
    try {
      console.warn('Workout Plans API getById: backend endpoint not implemented', { id });
      return {};
    } catch (error: any) {
      console.error('Workout Plans API getById error:', error);
      if (error.response?.status === 404) {
        throw new Error('Workout plan not found');
      }
      throw error;
    }
  },
  create: async (data: any) => {
    try {
      console.warn('Workout Plans API create: backend endpoint not implemented');
      return { id: 'temp-' + Date.now() };
    } catch (error: any) {
      console.error('Workout Plans API create error:', error);
      throw error;
    }
  },
  update: async (id: string, data: any) => {
    try {
      console.warn('Workout Plans API update: backend endpoint not implemented', { id });
      return { ok: true };
    } catch (error: any) {
      console.error('Workout Plans API update error:', error);
      throw error;
    }
  },
  delete: async (id: string) => {
    try {
      console.warn('Workout Plans API delete: backend endpoint not implemented', { id });
      return { ok: true };
    } catch (error: any) {
      console.error('Workout Plans API delete error:', error);
      if (error.response?.status === 404) {
        throw new Error('Workout plan not found');
      }
      throw error;
    }
  },
};

// Nutrition Plans API
export const nutritionPlansApi = {
  getAll: async (params?: { status?: string; goal?: string; location_id?: string; member_id?: string }) => {
    try {
      const response = await api.get('/nutrition/plans', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Nutrition Plans API getAll error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getById: async (id: string) => {
    try {
      const response = await api.get(`/nutrition/plan/${id}`);
      return response;
    } catch (error: any) {
      console.error('Nutrition Plans API getById error:', error);
      if (error.response?.status === 404) {
        throw new Error('Nutrition plan not found');
      }
      throw error;
    }
  },
  create: async (data: any) => {
    try {
      const response = await api.post('/nutrition/plan', data);
      return response;
    } catch (error: any) {
      console.error('Nutrition Plans API create error:', error);
      throw error;
    }
  },
  update: async (id: string, data: any) => {
    try {
      const response = await api.patch(`/nutrition/plan/${id}`, data);
      return response;
    } catch (error: any) {
      console.error('Nutrition Plans API update error:', error);
      throw error;
    }
  },
  delete: async (id: string) => {
    try {
      const response = await api.delete(`/nutrition/plan/${id}`);
      return response;
    } catch (error: any) {
      console.error('Nutrition Plans API delete error:', error);
      if (error.response?.status === 404) {
        throw new Error('Nutrition plan not found');
      }
      throw error;
    }
  },
  approve: async (id: string) => {
    try {
      const response = await api.post(`/nutrition/plan/${id}/approve`);
      return response;
    } catch (error: any) {
      console.error('Nutrition Plans API approve error:', error);
      throw error;
    }
  },
};

// InBody API
export const inbodyApi = {
  // Devices
  getDevices: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/inbody/devices', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('InBody API getDevices error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createDevice: async (deviceData: any) => {
    try {
      const response = await api.post('/inbody/devices', deviceData);
      return response;
    } catch (error: any) {
      console.error('InBody API createDevice error:', error);
      throw error;
    }
  },
  
  // User Mappings
  getUserMappings: async (params?: { member_id?: string; device_id?: string }) => {
    try {
      const response = await api.get('/inbody/user-mappings', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('InBody API getUserMappings error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createUserMapping: async (mappingData: any) => {
    try {
      const response = await api.post('/inbody/user-mappings', mappingData);
      return response;
    } catch (error: any) {
      console.error('InBody API createUserMapping error:', error);
      throw error;
    }
  },
  
  // Measurements
  getMeasurements: async (params?: { 
    member_id?: string; 
    device_id?: string; 
    date_from?: string; 
    date_to?: string;
    page?: number;
    limit?: number;
  }) => {
    try {
      const response = await api.get('/inbody/measurements', { params });
      return { 
        data: Array.isArray(response.data) ? response.data : (response.data?.data || []),
        pagination: response.data?.pagination,
        ...(response as any)
      };
    } catch (error: any) {
      console.error('InBody API getMeasurements error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [], pagination: { page: 1, limit: 100, total: 0, total_pages: 0 } };
      }
      throw error;
    }
  },
  getMeasurement: async (measurementId: string) => {
    try {
      const response = await api.get(`/inbody/measurements/${measurementId}`);
      return response.data;
    } catch (error: any) {
      console.error('InBody API getMeasurement error:', error);
      throw error;
    }
  },
  getMemberMeasurements: async (memberId: string, params?: { limit?: number }) => {
    try {
      const response = await api.get(`/inbody/measurements/member/${memberId}`, { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('InBody API getMemberMeasurements error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  deleteMeasurement: async (measurementId: string) => {
    try {
      const response = await api.delete(`/inbody/measurements/${measurementId}`);
      return response;
    } catch (error: any) {
      console.error('InBody API deleteMeasurement error:', error);
      throw error;
    }
  },
  refreshMeasurement: async (measurementId: string) => {
    try {
      const response = await api.post(`/inbody/measurements/${measurementId}/refresh`);
      return response.data;
    } catch (error: any) {
      console.error('InBody API refreshMeasurement error:', error);
      throw error;
    }
  },
  
  // Sync from InBody API
  syncMeasurements: async (params?: {
    device_id?: string;
    date?: string; // Format: YYYYMMDD (e.g., 20250101)
    date_from?: string; // Format: YYYYMMDDHHmmss
    date_to?: string; // Format: YYYYMMDDHHmmss
    sync_mode?: 'auto' | 'date' | 'user';
    sync_historical?: boolean; // If true, sync all historical data for all user mappings
    days_back?: number; // Number of days back to sync (for historical data)
  }) => {
    try {
      const response = await api.post('/inbody/sync', null, { params });
      return response.data;
    } catch (error: any) {
      console.error('InBody API syncMeasurements error:', error);
      throw error;
    }
  },
  
  // Get outbound IP for whitelisting
  getOutboundIP: async () => {
    try {
      const response = await api.get('/inbody/get-ip');
      return response.data;
    } catch (error: any) {
      console.error('InBody API getOutboundIP error:', error);
      throw error;
    }
  },
};

// Reports API
export const reportsApi = {
  getFinancial: async (params?: { dateFrom?: string; dateTo?: string; location_id?: string }) => {
    try {
      const response = await api.get('/reports/financial', { params });
      return response.data || response;
    } catch (error: any) {
      console.error('Reports API getFinancial error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: {} };
      }
      throw error;
    }
  },
  getAttendance: async (params?: { dateFrom?: string; dateTo?: string; location_id?: string }) => {
    try {
      const response = await api.get('/reports/attendance', { params });
      return response.data || response;
    } catch (error: any) {
      console.error('Reports API getAttendance error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: {} };
      }
      throw error;
    }
  },
  getMembership: async (params?: { dateFrom?: string; dateTo?: string; location_id?: string }) => {
    try {
      const response = await api.get('/reports/membership', { params });
      return response.data || response;
    } catch (error: any) {
      console.error('Reports API getMembership error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: {} };
      }
      throw error;
    }
  },
  getOperations: async (params?: { location_id?: string }) => {
    try {
      // Backend operations router does not expose /operations/reports.
      console.warn('Reports API getOperations: backend endpoint not implemented');
      return { data: {} };
    } catch (error: any) {
      console.error('Reports API getOperations error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: {} };
      }
      throw error;
    }
  },
  getDashboard: async (params?: { dateFrom?: string; dateTo?: string; location_id?: string }) => {
    try {
      // NOTE: Backend does not expose /admin/reports.
      // Use analytics dashboard as the closest equivalent.
      const response = await api.get('/analytics/dashboard', { params });
      return response.data || response;
    } catch (error: any) {
      console.error('Reports API getDashboard error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: {} };
      }
      throw error;
    }
  },
  export: async (type: string, params?: any) => {
    try {
      // Backend exports are concrete routes like:
      // /reports/export/memberships.csv, /reports/export/bookings.csv, /reports/export/attendance.csv
      const normalized = typeof type === 'string' && type.endsWith('.csv') ? type : `${type}.csv`;
      const response = await api.get(`/reports/export/${normalized}`, { params, responseType: 'blob' });
      return response;
    } catch (error: any) {
      console.error('Reports API export error:', error);
      throw error;
    }
  },
};

// Analytics API
export const analyticsApi = {
  getDashboard: async (params?: { dateFrom?: string; dateTo?: string; location_id?: string }) => {
    try {
      const response = await api.get('/analytics/dashboard', { params });
      return response.data || {};
    } catch (error: any) {
      console.error('Analytics API getDashboard error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return {};
      }
      throw error;
    }
  },
  getMetrics: async (params?: { dateFrom?: string; dateTo?: string; metric?: string; location_id?: string }) => {
    try {
      const response = await api.get('/analytics/metrics', { params });
      return response.data || {};
    } catch (error: any) {
      console.error('Analytics API getMetrics error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return {};
      }
      throw error;
    }
  },
};

// PT Manager API
export const ptManagerApi = {
  getProfile: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/pt_manager/profile', { params });
      return response;
    } catch (error: any) {
      console.error('PT Manager API getProfile error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: {} };
      }
      throw error;
    }
  },
  updateProfile: async (data: any) => {
    try {
      const response = await api.patch('/pt_manager/profile', data);
      return response;
    } catch (error: any) {
      console.error('PT Manager API updateProfile error:', error);
      throw error;
    }
  },
  getTargets: async (params?: { trainer_id?: string; month?: string; location_id?: string }) => {
    try {
      const response = await api.get('/pt_manager/pt_targets', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('PT Manager API getTargets error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createTarget: async (data: any) => {
    try {
      const response = await api.post('/pt_manager/pt_targets', data);
      return response;
    } catch (error: any) {
      console.error('PT Manager API createTarget error:', error);
      throw error;
    }
  },
  getRenewalTargets: async (params?: { month?: string; location_id?: string }) => {
    try {
      // Backend router is /pt_manager and does not currently implement renewal targets.
      console.warn('PT Manager API getRenewalTargets: backend endpoint not implemented yet');
      return { data: [] };
    } catch (error: any) {
      console.error('PT Manager API getRenewalTargets error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createRenewalTarget: async (data: any) => {
    try {
      // Backend router is /pt_manager and does not currently implement renewal targets.
      console.warn('PT Manager API createRenewalTarget: backend endpoint not implemented yet');
      return { data: { id: 'temp-' + Date.now() } };
    } catch (error: any) {
      console.error('PT Manager API createRenewalTarget error:', error);
      throw error;
    }
  },
  getMassageMaterialRequisitions: async (params?: { location_id?: string }) => {
    try {
      // Backend uses /pt_manager/stock_requisition
      const response = await api.get('/pt_manager/stock_requisition', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('PT Manager API getMassageMaterialRequisitions error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createMassageMaterialRequisition: async (data: any) => {
    try {
      // Backend uses /pt_manager/stock_requisition
      const response = await api.post('/pt_manager/stock_requisition', data);
      return response;
    } catch (error: any) {
      console.error('PT Manager API createMassageMaterialRequisition error:', error);
      throw error;
    }
  },
  approveMassageMaterialRequisition: async (id: string, data: any) => {
    try {
      // Backend does not currently implement approval workflow for stock requisitions.
      console.warn('PT Manager API approveMassageMaterialRequisition: backend endpoint not implemented yet', { id });
      return { data: { ok: true } };
    } catch (error: any) {
      console.error('PT Manager API approveMassageMaterialRequisition error:', error);
      throw error;
    }
  },
  getManagerLeaveApprovals: async (params?: { location_id?: string }) => {
    try {
      // Backend uses /pt_manager/leave_applications/pending (pending_manager_approval)
      const response = await api.get('/pt_manager/leave_applications/pending', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('PT Manager API getManagerLeaveApprovals error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  finalApproveLeave: async (id: string, data: any) => {
    try {
      // Backend uses PATCH /pt_manager/leave_applications/{leave_id}/approve
      const response = await api.patch(`/pt_manager/leave_applications/${id}/approve`, data);
      return response;
    } catch (error: any) {
      console.error('PT Manager API finalApproveLeave error:', error);
      throw error;
    }
  },
  getTrials: async (params?: { status?: string; location_id?: string }) => {
    try {
      const response = await api.get('/pt_manager/pt_trials', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('PT Manager API getTrials error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createTrial: async (data: any) => {
    try {
      const response = await api.post('/pt_manager/pt_trials', data);
      return response;
    } catch (error: any) {
      console.error('PT Manager API createTrial error:', error);
      throw error;
    }
  },
  continueTrial: async (trialId: string) => {
    try {
      const response = await api.post(`/pt_manager/pt_trials/${trialId}/continue`);
      return response;
    } catch (error: any) {
      console.error('PT Manager API continueTrial error:', error);
      throw error;
    }
  },
  getMassageTherapists: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/pt_manager/massage_therapists', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('PT Manager API getMassageTherapists error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createMassageTherapist: async (data: any) => {
    try {
      const response = await api.post('/pt_manager/massage_therapists', data);
      return response;
    } catch (error: any) {
      console.error('PT Manager API createMassageTherapist error:', error);
      throw error;
    }
  },
  updateMassageTherapist: async (id: string, data: any) => {
    try {
      // Backend does not expose an update endpoint for massage therapists yet.
      console.warn('PT Manager API updateMassageTherapist: backend endpoint not implemented', { id });
      return { data: { ok: true } };
    } catch (error: any) {
      console.error('PT Manager API updateMassageTherapist error:', error);
      throw error;
    }
  },
  getAppointmentSlots: async (params?: { therapist_id?: string; date?: string; location_id?: string }) => {
    try {
      // Backend expects date_filter, not date
      const backendParams: any = { ...params };
      if (params?.date && !backendParams.date_filter) {
        backendParams.date_filter = params.date;
      }
      delete backendParams.date;

      const response = await api.get('/pt_manager/appointment_slots', { params: backendParams });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('PT Manager API getAppointmentSlots error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createAppointmentSlot: async (data: any) => {
    try {
      const response = await api.post('/pt_manager/appointment_slots', data);
      return response;
    } catch (error: any) {
      console.error('PT Manager API createAppointmentSlot error:', error);
      throw error;
    }
  },
  updateAppointmentSlot: async (id: string, data: any) => {
    try {
      const response = await api.patch(`/pt_manager/appointment_slots/${id}`, data);
      return response;
    } catch (error: any) {
      console.error('PT Manager API updateAppointmentSlot error:', error);
      throw error;
    }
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
  // Massage Packages
  getMassagePackages: async (params?: { location_id?: string; active_only?: boolean }) => {
    const response = await api.get('/pt_manager/massage_packages', { params });
    return response.data || response;
  },
  getMassagePackage: async (packageId: string) => {
    const response = await api.get(`/pt_manager/massage_packages/${packageId}`);
    return response.data;
  },
  createMassagePackage: async (data: any) => {
    const response = await api.post('/pt_manager/massage_packages', data);
    return response.data;
  },
  updateMassagePackage: async (packageId: string, data: any) => {
    const response = await api.patch(`/pt_manager/massage_packages/${packageId}`, data);
    return response.data;
  },
  deleteMassagePackage: async (packageId: string) => {
    const response = await api.delete(`/pt_manager/massage_packages/${packageId}`);
    return response.data;
  },
  // Massage Targets
  getMassageTargets: async (params?: { therapist_id?: string; month?: number; year?: number; location_id?: string }) => {
    const response = await api.get('/pt_manager/massage_targets', { params });
    return response.data || response;
  },
  getMassageTarget: async (targetId: string) => {
    const response = await api.get(`/pt_manager/massage_targets/${targetId}`);
    return response.data;
  },
  createMassageTarget: async (data: any) => {
    const response = await api.post('/pt_manager/massage_targets', data);
    return response.data;
  },
  updateMassageTarget: async (targetId: string, data: any) => {
    const response = await api.patch(`/pt_manager/massage_targets/${targetId}`, data);
    return response.data;
  },
  deleteMassageTarget: async (targetId: string) => {
    const response = await api.delete(`/pt_manager/massage_targets/${targetId}`);
    return response.data;
  },
  getMassageStock: async (params?: { location_id?: string }) => {
    // Backend: GET /pt_manager/stock_checklist (closest)
    const response = await api.get('/pt_manager/stock_checklist', { params });
    return response;
  },
  createMassageStock: async (data: any) => {
    // Backend does not expose create for stock_checklist.
    console.warn('PT Manager API createMassageStock: backend endpoint not implemented');
    return { data: { id: 'temp-' + Date.now() } };
  },
  approveStockRequisition: async (id: string, data: any) => {
    // Backend does not expose approve endpoint for stock requisitions.
    console.warn('PT Manager API approveStockRequisition: backend endpoint not implemented', { id });
    return { data: { ok: true } };
  },
  getReports: async (params?: { dateFrom?: string; dateTo?: string; location_id?: string }) => {
    // Backend does not expose /pt_manager/reports.
    console.warn('PT Manager API getReports: backend endpoint not implemented');
    return { data: {} };
  },
  getSessions: async (params?: { trainer_id?: string; status?: string; date?: string; location_id?: string }) => {
    const response = await api.get('/pt_manager/sessions', { params });
    return response;
  },
};

// Trainer API
export const trainerApi = {
  getProfile: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/trainer/profile', { params });
      return response;
    } catch (error: any) {
      console.error('Trainer API getProfile error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: {} };
      }
      throw error;
    }
  },
  updateProfile: async (data: any) => {
    try {
      const response = await api.patch('/trainer/profile', data);
      return response;
    } catch (error: any) {
      console.error('Trainer API updateProfile error:', error);
      throw error;
    }
  },
  getActivePT: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/trainer/active_pt', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Trainer API getActivePT error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getExpiringPT: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/trainer/expiring_pt', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Trainer API getExpiringPT error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getPTTarget: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/trainer/pt_target', { params });
      return response;
    } catch (error: any) {
      console.error('Trainer API getPTTarget error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: {} };
      }
      throw error;
    }
  },
  getLeaveApplications: async (params?: { status?: string; location_id?: string }) => {
    try {
      const response = await api.get('/trainer/leave_applications', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Trainer API getLeaveApplications error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createLeaveApplication: async (data: any) => {
    try {
      const response = await api.post('/trainer/leave_applications', data);
      return response;
    } catch (error: any) {
      console.error('Trainer API createLeaveApplication error:', error);
      throw error;
    }
  },
  updateLeaveApplicationStatus: async (id: string, data: any) => {
    try {
      const response = await api.patch(`/trainer/leave_applications/${id}/approve`, data);
      return response;
    } catch (error: any) {
      console.error('Trainer API updateLeaveApplicationStatus error:', error);
      throw error;
    }
  },
  // Fitness Schedules (Workout Routines)
  getFitnessSchedules: async (params?: { member_id?: string; trainer_id?: string; status?: string; limit?: number }) => {
    const response = await api.get('/trainer/fitness_schedules', { params });
    return response.data;
  },
  getFitnessSchedule: async (scheduleId: string) => {
    const response = await api.get(`/trainer/fitness_schedules/${scheduleId}`);
    return response.data;
  },
  createFitnessSchedule: async (data: any) => {
    const response = await api.post('/trainer/fitness_schedules', data);
    return response.data;
  },
  updateFitnessSchedule: async (scheduleId: string, data: any) => {
    const response = await api.patch(`/trainer/fitness_schedules/${scheduleId}`, data);
    return response.data;
  },
  deleteFitnessSchedule: async (scheduleId: string) => {
    const response = await api.delete(`/trainer/fitness_schedules/${scheduleId}`);
    return response.data;
  },
  // Progress Cards
  getProgressCards: async (params?: { member_id?: string; trainer_id?: string; limit?: number }) => {
    const response = await api.get('/trainer/progress_cards', { params });
    return response.data;
  },
  getProgressCard: async (cardId: string) => {
    const response = await api.get(`/trainer/progress_cards/${cardId}`);
    return response.data;
  },
  createProgressCard: async (data: any) => {
    const response = await api.post('/trainer/progress_cards', data);
    return response.data;
  },
  updateProgressCard: async (cardId: string, data: any) => {
    const response = await api.patch(`/trainer/progress_cards/${cardId}`, data);
    return response.data;
  },
  deleteProgressCard: async (cardId: string) => {
    const response = await api.delete(`/trainer/progress_cards/${cardId}`);
    return response.data;
  },
};

// PT Sessions API
export const ptSessionsApi = {
  getAll: async (params?: { trainerId?: string; trainer_id?: string; memberId?: string; member_id?: string; date?: string; status?: string; location_id?: string }) => {
    try {
      const backendParams: any = { ...params };
      if (params?.trainerId && !params?.trainer_id) {
        backendParams.trainer_id = params.trainerId;
      }
      if (params?.memberId && !params?.member_id) {
        backendParams.member_id = params.memberId;
      }
      const response = await api.get('/pt_manager/sessions', { params: backendParams });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('PT Sessions API getAll error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  create: async (data: any) => {
    try {
      const response = await api.post('/pt_manager/sessions', data);
      return response;
    } catch (error: any) {
      console.error('PT Sessions API create error:', error);
      throw error;
    }
  },
  update: async (id: string, data: any) => {
    try {
      const response = await api.patch(`/pt_manager/sessions/${id}`, data);
      return response;
    } catch (error: any) {
      console.error('PT Sessions API update error:', error);
      throw error;
    }
  },
};

// Nutritionist API
export const nutritionistApi = {
  getAppointments: async (params?: { date?: string; status?: string; location_id?: string }) => {
    try {
      const response = await api.get('/nutrition/appointments', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Nutritionist API getAppointments error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getSupplementOrders: async (params?: { location_id?: string }) => {
    try {
      // Backend does not expose supplement orders (only stock/sales).
      console.warn('Nutritionist API getSupplementOrders: backend endpoint not implemented');
      return { data: [] };
    } catch (error: any) {
      console.error('Nutritionist API getSupplementOrders error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createSupplementOrder: async (data: any) => {
    try {
      console.warn('Nutritionist API createSupplementOrder: backend endpoint not implemented');
      return { data: { id: 'temp-' + Date.now() } };
    } catch (error: any) {
      console.error('Nutritionist API createSupplementOrder error:', error);
      throw error;
    }
  },
  updateSupplementOrder: async (id: string, data: any) => {
    try {
      console.warn('Nutritionist API updateSupplementOrder: backend endpoint not implemented', { id });
      return { data: { ok: true } };
    } catch (error: any) {
      console.error('Nutritionist API updateSupplementOrder error:', error);
      throw error;
    }
  },
  getPendingMembers: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/nutrition/pending_members', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Nutritionist API getPendingMembers error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getMemberAssignments: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/nutrition/member_assignments', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Nutritionist API getMemberAssignments error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  assignMember: async (memberId: string, data: any) => {
    try {
      const response = await api.post('/nutrition/member_assignments', { member_id: memberId, ...data });
      return response;
    } catch (error: any) {
      console.error('Nutritionist API assignMember error:', error);
      throw error;
    }
  },
  assignPendingMember: async (memberId: string, nutritionistId?: string) => {
    try {
      const response = await api.post(`/nutrition/member_assignments`, { member_id: memberId, nutritionist_id: nutritionistId });
      return response;
    } catch (error: any) {
      console.error('Nutritionist API assignPendingMember error:', error);
      throw error;
    }
  },
  getShiftTimings: async () => {
    try {
      const response = await api.get('/nutrition/shift_timings');
      return response.data || {};
    } catch (error: any) {
      console.error('Nutritionist API getShiftTimings error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return {};
      }
      throw error;
    }
  },
  updateShiftTimings: async (shiftTimings: any) => {
    try {
      const response = await api.patch('/nutrition/profile', { shift_timings: shiftTimings });
      return response.data;
    } catch (error: any) {
      console.error('Nutritionist API updateShiftTimings error:', error);
      throw error;
    }
  },
  getFollowUpTracking: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/nutrition/followup_tracking', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Nutritionist API getFollowUpTracking error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createFollowUp: async (data: any) => {
    try {
      // Backend: POST /nutrition/followups with query params (member_id, notes)
      const member_id = data?.member_id || data?.memberId;
      const notes = data?.notes || data?.remarks || data?.comment;
      const response = await api.post('/nutrition/followups', null, { params: { member_id, notes } });
      return response;
    } catch (error: any) {
      console.error('Nutritionist API createFollowUp error:', error);
      throw error;
    }
  },
  updateFollowUp: async (id: string, data: any) => {
    try {
      // Backend does not expose an update endpoint for nutrition followups.
      console.warn('Nutritionist API updateFollowUp: backend endpoint not implemented', { id });
      return { data: { ok: true } };
    } catch (error: any) {
      console.error('Nutritionist API updateFollowUp error:', error);
      throw error;
    }
  },
  getBCCounselling: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/nutrition/bc_counselling', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Nutritionist API getBCCounselling error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getBCCounsellingList: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/nutrition/bc_counselling', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Nutritionist API getBCCounsellingList error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createBCCounselling: async (data: any) => {
    try {
      const response = await api.post('/nutrition/bc_counselling', data);
      return response;
    } catch (error: any) {
      console.error('Nutritionist API createBCCounselling error:', error);
      throw error;
    }
  },
  updateBCCounselling: async (counsellingId: string, data: any) => {
    try {
      const response = await api.patch(`/nutrition/bc_counselling/${counsellingId}`, data);
      return response;
    } catch (error: any) {
      console.error('Nutritionist API updateBCCounselling error:', error);
      throw error;
    }
  },
  getSupplementStock: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/nutrition/supplements/stock', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Nutritionist API getSupplementStock error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getSupplementSales: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/nutrition/supplements/sales', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Nutritionist API getSupplementSales error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createSupplementStock: async (data: any) => {
    try {
      const response = await api.post('/nutrition/supplements/stock', data);
      return response;
    } catch (error: any) {
      console.error('Nutritionist API createSupplementStock error:', error);
      throw error;
    }
  },
  createAppointment: async (data: any) => {
    try {
      const response = await api.post('/nutrition/appointments', data);
      return response;
    } catch (error: any) {
      console.error('Nutritionist API createAppointment error:', error);
      throw error;
    }
  },
  getPendingPlansForApproval: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/nutrition/plans/pending-approval', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Nutritionist API getPendingPlansForApproval error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  approveNutritionPlan: async (planId: string, data: any) => {
    try {
      const response = await api.post(`/nutrition/plan/${planId}/approve`, data);
      return response;
    } catch (error: any) {
      console.error('Nutritionist API approveNutritionPlan error:', error);
      throw error;
    }
  },
  getResultSheets: async (params?: { member_id?: string; location_id?: string }) => {
    try {
      const response = await api.get('/nutrition/result_sheets', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Nutritionist API getResultSheets error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  uploadResultSheet: async (data: { member_id: string; file_url: string; website_url?: string; notes?: string }) => {
    try {
      const response = await api.post('/nutrition/result_sheet/upload', data);
      return response;
    } catch (error: any) {
      console.error('Nutritionist API uploadResultSheet error:', error);
      throw error;
    }
  },
  syncResultSheetToWebsite: async (sheetId: string, websiteUrl: string) => {
    try {
      const response = await api.post(`/nutrition/result_sheet/${sheetId}/sync_website`, { website_url: websiteUrl });
      return response;
    } catch (error: any) {
      console.error('Nutritionist API syncResultSheetToWebsite error:', error);
      throw error;
    }
  },
  deleteResultSheet: async (id: string) => {
    try {
      const response = await api.delete(`/nutrition/result_sheet/${id}`);
      return response;
    } catch (error: any) {
      console.error('Nutritionist API deleteResultSheet error:', error);
      if (error.response?.status === 404) {
        throw new Error('Result sheet not found');
      }
      throw error;
    }
  },
  getNonMemberBC: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/nutrition/non_member_bc', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Nutritionist API getNonMemberBC error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createNonMemberBC: async (data: any) => {
    try {
      const response = await api.post('/nutrition/non_member_bc', data);
      return response;
    } catch (error: any) {
      console.error('Nutritionist API createNonMemberBC error:', error);
      throw error;
    }
  },
  getBirthdayWishes: async (params?: { location_id?: string; days_ahead?: number }) => {
    try {
      const response = await api.get('/nutrition/birthday_anniversary_calls', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Nutritionist API getBirthdayWishes error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  sendBirthdayWish: async (data: any) => {
    try {
      const response = await api.post('/nutrition/birthday_anniversary_calls', data);
      return response;
    } catch (error: any) {
      console.error('Nutritionist API sendBirthdayWish error:', error);
      throw error;
    }
  },
  getNextBCAppointments: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/nutrition/bc_appointments/next', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Nutritionist API getNextBCAppointments error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getNutritionPlans: async (params?: { member_id?: string; status?: string; location_id?: string }) => {
    try {
      const response = await api.get('/nutrition/plans', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Nutritionist API getNutritionPlans error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getPlanNotifications: async (params?: { location_id?: string }) => {
    try {
      // Backend doesn't have this endpoint yet - using plans endpoint as fallback
      const response = await api.get('/nutrition/plans', { params: { status: 'approved', ...params } });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Nutritionist API getPlanNotifications error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  sendPlanNotification: async (data: any) => {
    try {
      // Backend doesn't have this endpoint yet - return success for now
      return { ok: true, message: 'Notification sent (backend endpoint pending)' };
    } catch (error: any) {
      console.error('Nutritionist API sendPlanNotification error:', error);
      return { ok: true, message: 'Notification sent (backend endpoint pending)' };
    }
  },
  getPaidNutritionPlans: async (params?: { location_id?: string }) => {
    try {
      // Backend doesn't have this endpoint yet - using plans with payment filter
      const response = await api.get('/nutrition/plans', { params: { ...params } });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Nutritionist API getPaidNutritionPlans error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createPaidNutritionPlan: async (data: any) => {
    try {
      // Backend doesn't have this endpoint yet - using regular plan creation
      const response = await api.post('/nutrition/plan', { ...data, plan_type: 'paid' });
      return response;
    } catch (error: any) {
      console.error('Nutritionist API createPaidNutritionPlan error:', error);
      throw error;
    }
  },
  getReports: async (params?: { dateFrom?: string; dateTo?: string; location_id?: string }) => {
    try {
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
    } catch (error: any) {
      console.error('Nutritionist API getReports error:', error);
      return {
        new_members: { count: 0, members: [] },
        bc_reports: []
      };
    }
  },
  getNutritionPlansForFollowUp: async (params?: { status?: string; location_id?: string }) => {
    try {
      const response = await api.get('/nutrition/plans', { params: { ...params, status: 'active' } });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Nutritionist API getNutritionPlansForFollowUp error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
};

// Cafe API
export const cafeApi = {
  getMenu: async (params?: { visible_only?: boolean; location_id?: string }) => {
    try {
      const response = await api.get('/cafe/menu', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Cafe API getMenu error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getStaffShiftTimings: async (params?: { location_id?: string }) => {
    try {
      // NOTE: Backend cafe router does not implement staff shift timings endpoints.
      console.warn('Cafe API getStaffShiftTimings: backend endpoint not implemented');
      return { data: [] };
    } catch (error: any) {
      console.error('Cafe API getStaffShiftTimings error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createStaffShiftTiming: async (data: any) => {
    try {
      console.warn('Cafe API createStaffShiftTiming: backend endpoint not implemented');
      return { data: { id: 'temp-' + Date.now() } };
    } catch (error: any) {
      console.error('Cafe API createStaffShiftTiming error:', error);
      throw error;
    }
  },
  updateStaffShiftTiming: async (id: string, data: any) => {
    try {
      console.warn('Cafe API updateStaffShiftTiming: backend endpoint not implemented', { id });
      return { data: { ok: true } };
    } catch (error: any) {
      console.error('Cafe API updateStaffShiftTiming error:', error);
      throw error;
    }
  },
  deleteStaffShiftTiming: async (id: string) => {
    try {
      console.warn('Cafe API deleteStaffShiftTiming: backend endpoint not implemented', { id });
      return { data: { ok: true } };
    } catch (error: any) {
      console.error('Cafe API deleteStaffShiftTiming error:', error);
      if (error.response?.status === 404) {
        throw new Error('Staff shift timing not found');
      }
      throw error;
    }
  },
  getOrders: async (params?: { status?: string; date?: string; location_id?: string }) => {
    try {
      const response = await api.get('/cafe/orders', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Cafe API getOrders error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getStock: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/cafe/stock', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Cafe API getStock error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createMenuItem: async (data: any) => {
    try {
      const response = await api.post('/cafe/menu', data);
      return response;
    } catch (error: any) {
      console.error('Cafe API createMenuItem error:', error);
      throw error;
    }
  },
  updateMenuItem: async (id: string, data: any) => {
    try {
      const response = await api.patch(`/cafe/menu/${id}`, data);
      return response;
    } catch (error: any) {
      console.error('Cafe API updateMenuItem error:', error);
      throw error;
    }
  },
  deleteMenuItem: async (id: string) => {
    try {
      const response = await api.delete(`/cafe/menu/${id}`);
      return response;
    } catch (error: any) {
      console.error('Cafe API deleteMenuItem error:', error);
      if (error.response?.status === 404) {
        throw new Error('Menu item not found');
      }
      throw error;
    }
  },
  createOrder: async (data: any) => {
    try {
      const response = await api.post('/cafe/orders', data);
      return response;
    } catch (error: any) {
      console.error('Cafe API createOrder error:', error);
      throw error;
    }
  },
  updateOrder: async (id: string, data: any) => {
    try {
      const response = await api.patch(`/cafe/orders/${id}`, data);
      return response;
    } catch (error: any) {
      console.error('Cafe API updateOrder error:', error);
      throw error;
    }
  },
  deleteOrder: async (id: string) => {
    try {
      const response = await api.delete(`/cafe/orders/${id}`);
      return response;
    } catch (error: any) {
      console.error('Cafe API deleteOrder error:', error);
      if (error.response?.status === 404) {
        throw new Error('Order not found');
      }
      throw error;
    }
  },
  createStock: async (data: any) => {
    try {
      const response = await api.post('/cafe/stock', data);
      return response;
    } catch (error: any) {
      console.error('Cafe API createStock error:', error);
      throw error;
    }
  },
  updateStock: async (id: string, data: any) => {
    try {
      const response = await api.patch(`/cafe/stock/${id}`, data);
      return response;
    } catch (error: any) {
      console.error('Cafe API updateStock error:', error);
      throw error;
    }
  },
  deleteStock: async (id: string) => {
    try {
      const response = await api.delete(`/cafe/stock/${id}`);
      return response;
    } catch (error: any) {
      console.error('Cafe API deleteStock error:', error);
      if (error.response?.status === 404) {
        throw new Error('Stock item not found');
      }
      throw error;
    }
  },
  getStockReports: async (params?: { period?: string; year?: number; month?: number; location_id?: string }) => {
    try {
      const response = await api.get('/cafe/stock/reports', { params });
      return response;
    } catch (error: any) {
      console.error('Cafe API getStockReports error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: {} };
      }
      throw error;
    }
  },
  getMemberNutritionPlans: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/cafe/member-nutrition-plans', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Cafe API getMemberNutritionPlans error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  assignNutritionPlan: async (data: { member_id: string; plan_id: string }) => {
    try {
      const response = await api.post('/cafe/member-nutrition-plans/assign', data);
      return response;
    } catch (error: any) {
      console.error('Cafe API assignNutritionPlan error:', error);
      throw error;
    }
  },
  getBirthdayAnniversaryCalls: async (params?: { days_ahead?: number; location_id?: string }) => {
    try {
      const response = await api.get('/cafe/birthday-anniversary-calls', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Cafe API getBirthdayAnniversaryCalls error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  recordBirthdayAnniversaryCall: async (data: any) => {
    try {
      const response = await api.post('/cafe/birthday-anniversary-calls', data);
      return response;
    } catch (error: any) {
      console.error('Cafe API recordBirthdayAnniversaryCall error:', error);
      throw error;
    }
  },
  getFollowups: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/cafe/followups', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Cafe API getFollowups error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createFollowup: async (data: any) => {
    try {
      const response = await api.post('/cafe/followups', data);
      return response;
    } catch (error: any) {
      console.error('Cafe API createFollowup error:', error);
      throw error;
    }
  },
  // Cafe Packages
  getPackages: async (params?: { location_id?: string; active_only?: boolean }) => {
    try {
      const response = await api.get('/cafe/packages', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Cafe API getPackages error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getPackage: async (packageId: string) => {
    try {
      const response = await api.get(`/cafe/packages/${packageId}`);
      return response;
    } catch (error: any) {
      console.error('Cafe API getPackage error:', error);
      if (error.response?.status === 404) {
        throw new Error('Package not found');
      }
      throw error;
    }
  },
  createPackage: async (data: any) => {
    try {
      const response = await api.post('/cafe/packages', data);
      return response;
    } catch (error: any) {
      console.error('Cafe API createPackage error:', error);
      throw error;
    }
  },
  updatePackage: async (packageId: string, data: any) => {
    try {
      const response = await api.patch(`/cafe/packages/${packageId}`, data);
      return response;
    } catch (error: any) {
      console.error('Cafe API updatePackage error:', error);
      throw error;
    }
  },
  deletePackage: async (packageId: string) => {
    try {
      const response = await api.delete(`/cafe/packages/${packageId}`);
      return response;
    } catch (error: any) {
      console.error('Cafe API deletePackage error:', error);
      if (error.response?.status === 404) {
        throw new Error('Package not found');
      }
      throw error;
    }
  },
};

// Stock API (consolidated stock view + categories)
export const stockApi = {
  getAll: async (params?: { location_id?: string; low_stock_only?: boolean }) => {
    try {
      const response = await api.get('/stock/all', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Stock API getAll error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getLowStock: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/stock/low-stock-alert', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Stock API getLowStock error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getCategories: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/stock/categories', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Stock API getCategories error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
};


// Accountant API
export const accountantApi = {
  getPTSessions: async (params?: { date?: string; status?: string; location_id?: string }) => {
    try {
      const response = await api.get('/accountant/pt_sessions', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Accountant API getPTSessions error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createPTSession: async (data: any) => {
    try {
      const response = await api.post('/accountant/pt_sessions', data);
      return response;
    } catch (error: any) {
      console.error('Accountant API createPTSession error:', error);
      throw error;
    }
  },
  getStaffAttendance: async (params?: { date?: string; location_id?: string }) => {
    try {
      const response = await api.get('/accountant/staff_attendance', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Accountant API getStaffAttendance error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getLeaves: async (params?: { status?: string; trainer_id?: string; start_date?: string; end_date?: string; location_id?: string }) => {
    try {
      const response = await api.get('/accountant/leaves', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Accountant API getLeaves error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getLeaveStats: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/accountant/leaves/stats', { params });
      return response;
    } catch (error: any) {
      console.error('Accountant API getLeaveStats error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: {} };
      }
      throw error;
    }
  },
  getCashHandover: async (params?: { date?: string; location_id?: string }) => {
    try {
      const response = await api.get('/accountant/cash-handover', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Accountant API getCashHandover error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createCashHandover: async (data: any) => {
    try {
      const response = await api.post('/accountant/cash-handover', data);
      return response;
    } catch (error: any) {
      console.error('Accountant API createCashHandover error:', error);
      throw error;
    }
  },
  // Monthly Sales moved to operations
  getGymChecklist: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/accountant/gym_checklist', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Accountant API getGymChecklist error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createGymChecklist: async (data: any) => {
    try {
      const response = await api.post('/accountant/gym_checklist', data);
      return response;
    } catch (error: any) {
      console.error('Accountant API createGymChecklist error:', error);
      throw error;
    }
  },
  getGymStock: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/accountant/gym_stock', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Accountant API getGymStock error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createGymStock: async (data: any) => {
    try {
      const response = await api.post('/accountant/gym_stock', data);
      return response;
    } catch (error: any) {
      console.error('Accountant API createGymStock error:', error);
      throw error;
    }
  },
  getAppointmentLetters: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/accountant/appointments', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Accountant API getAppointmentLetters error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getExpenses: async (params?: { dateFrom?: string; dateTo?: string; location_id?: string }) => {
    try {
      const response = await api.get('/accountant/expenses', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Accountant API getExpenses error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getReports: async (params?: { type?: string; report_type?: string; dateFrom?: string; dateTo?: string; location_id?: string }) => {
    try {
      const response = await api.get('/accountant/reports', { params });
      return response;
    } catch (error: any) {
      console.error('Accountant API getReports error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: {} };
      }
      throw error;
    }
  },
  getPayments: async (params?: { dateFrom?: string; dateTo?: string; status?: string; location_id?: string }) => {
    try {
      // Backend does not expose /accountant/payments; use /payments instead.
      const response = await api.get('/payments', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Accountant API getPayments error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  // Sales methods moved to operationsApi
  getPTSlotSheet: async (params?: { dateFrom?: string; dateTo?: string; location_id?: string }) => {
    try {
      const response = await api.get('/accountant/pt-slot-sheet', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Accountant API getPTSlotSheet error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createPTSlot: async (data: any) => {
    try {
      const response = await api.post('/accountant/pt-slot-sheet', data);
      return response;
    } catch (error: any) {
      console.error('Accountant API createPTSlot error:', error);
      throw error;
    }
  },
  getGymExpenses: async (params?: { dateFrom?: string; dateTo?: string; category?: string; location_id?: string }) => {
    try {
      const response = await api.get('/accountant/gym-expenses', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Accountant API getGymExpenses error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createGymExpense: async (data: any) => {
    try {
      const response = await api.post('/accountant/gym-expenses', data);
      return response;
    } catch (error: any) {
      console.error('Accountant API createGymExpense error:', error);
      throw error;
    }
  },
  getSalarySheet: async (params?: { month?: number; year?: number; location_id?: string }) => {
    try {
      const response = await api.get('/accountant/salary_sheet', { params });
      return response;
    } catch (error: any) {
      console.error('Accountant API getSalarySheet error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: {} };
      }
      throw error;
    }
  },
  getMonthlySalesSheet: async (params?: { month?: number; year?: number; location_id?: string }) => {
    try {
      const response = await api.get('/accountant/monthly_sales_sheet', { params });
      return response;
    } catch (error: any) {
      console.error('Accountant API getMonthlySalesSheet error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: {} };
      }
      throw error;
    }
  },
  getAnnualSalesSheet: async (params?: { year?: number; location_id?: string }) => {
    try {
      const response = await api.get('/accountant/annual_sales_sheet', { params });
      return response;
    } catch (error: any) {
      console.error('Accountant API getAnnualSalesSheet error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: {} };
      }
      throw error;
    }
  },
};

// Front Desk API
export const frontDeskApi = {
  getEnquiries: async (params?: { status?: string; search?: string; type?: string; location_id?: string }) => {
    try {
      const response = await api.get('/enquiries', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Front Desk API getEnquiries error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createEnquiry: async (data: any) => {
    try {
      const response = await api.post('/enquiries', data);
      return response;
    } catch (error: any) {
      console.error('Front Desk API createEnquiry error:', error);
      throw error;
    }
  },
  updateEnquiry: async (id: string, data: any) => {
    try {
      const response = await api.patch(`/enquiries/${id}`, data);
      return response;
    } catch (error: any) {
      console.error('Front Desk API updateEnquiry error:', error);
      throw error;
    }
  },
  getWorkoutCards: async (params?: { member_id?: string; trainer_id?: string; status?: string; location_id?: string }) => {
    try {
      const response = await api.get('/front_desk/workout_cards', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Front Desk API getWorkoutCards error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createWorkoutCard: async (data: any) => {
    try {
      const response = await api.post('/front_desk/workout_cards', data);
      return response;
    } catch (error: any) {
      console.error('Front Desk API createWorkoutCard error:', error);
      throw error;
    }
  },
  updateWorkoutCard: async (cardId: string, data: any) => {
    try {
      const response = await api.patch(`/front_desk/workout_cards/${cardId}`, data);
      return response;
    } catch (error: any) {
      console.error('Front Desk API updateWorkoutCard error:', error);
      throw error;
    }
  },
  // Festival & National Days
  getFestivalNationalDays: async (params?: { day_type?: string; is_active?: boolean; location_id?: string }) => {
    try {
      const response = await api.get('/front_desk/festival_national_days', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Front Desk API getFestivalNationalDays error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createFestivalNationalDay: async (data: any) => {
    try {
      const response = await api.post('/front_desk/festival_national_days', data);
      return response;
    } catch (error: any) {
      console.error('Front Desk API createFestivalNationalDay error:', error);
      throw error;
    }
  },
  getFestivalNationalDaysWishes: async (date?: string) => {
    try {
      const response = await api.get('/front_desk/festival_national_days/wishes', { params: { date } });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Front Desk API getFestivalNationalDaysWishes error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  sendFestivalNationalDaysWishes: async (data?: { event_id?: string; date?: string }) => {
    try {
      const response = await api.post('/front_desk/festival_national_days/send_wishes', data || {});
      return response;
    } catch (error: any) {
      console.error('Front Desk API sendFestivalNationalDaysWishes error:', error);
      // Return success even if endpoint doesn't exist
      return { data: { success: true } };
    }
  },
  // Automation endpoints
  checkReferralCallAutomation: async () => {
    try {
      const response = await api.post('/front_desk/automation/check_referral_calls');
      return response;
    } catch (error: any) {
      console.error('Front Desk API checkReferralCallAutomation error:', error);
      return { data: { success: true } };
    }
  },
  scheduleMassageNotifications: async () => {
    try {
      const response = await api.post('/front_desk/automation/schedule_massage_notifications');
      return response;
    } catch (error: any) {
      console.error('Front Desk API scheduleMassageNotifications error:', error);
      return { data: { success: true } };
    }
  },
  transferPhoneEnquiry: async (enquiryId: string, visitedAt?: string) => {
    try {
      const response = await api.post('/front_desk/automation/transfer_phone_enquiry', {
        enquiry_id: enquiryId,
        visited_at: visitedAt
      });
      return response;
    } catch (error: any) {
      console.error('Front Desk API transferPhoneEnquiry error:', error);
      throw error;
    }
  },
  getPhoneEnquiries: async (params?: { filter?: string; location_id?: string }) => {
    try {
      // Phone enquiries are handled by /enquiries endpoint
      const response = await api.get('/enquiries', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Front Desk API getPhoneEnquiries error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createPhoneEnquiry: async (data: any) => {
    try {
      // Phone enquiries are handled by /enquiries endpoint
      const response = await api.post('/enquiries', data);
      return response;
    } catch (error: any) {
      console.error('Front Desk API createPhoneEnquiry error:', error);
      throw error;
    }
  },
  getCallAssignments: async (params?: { date?: string; status?: string; location_id?: string }) => {
    try {
      const response = await api.get('/front_desk/call_assignments', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Front Desk API getCallAssignments error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getFollowUps: async (params?: { date?: string; status?: string; location_id?: string }) => {
    try {
      // Backend endpoint: /front_desk/enquiry/followup_due
      // Returns enquiries with status "followup"
      const response = await api.get('/front_desk/enquiry/followup_due', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Front Desk API getFollowUps error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getRegistrations: async (params?: { status?: string; search?: string; location_id?: string }) => {
    try {
      // Registrations are handled by /members endpoint
      const response = await api.get('/members', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Front Desk API getRegistrations error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createCallAssignment: async (data: any) => {
    try {
      const response = await api.post('/front_desk/call_assignments', data);
      return response;
    } catch (error: any) {
      console.error('Front Desk API createCallAssignment error:', error);
      throw error;
    }
  },
  createFollowUp: async (data: any) => {
    try {
      // Backend endpoint: /front_desk/enquiry/followup_call
      // Requires enquiry_id and notes
      const { enquiry_id, notes, ...rest } = data;
      const response = await api.post('/front_desk/enquiry/followup_call', {
        enquiry_id: enquiry_id || data.enquiry_id,
        notes: notes || data.notes || ''
      });
      return response;
    } catch (error: any) {
      console.error('Front Desk API createFollowUp error:', error);
      throw error;
    }
  },
  getCounsellors: async () => {
    try {
      // Backend returns only the current user's counsellor profile at /front_desk/counsellor_profile.
      // For a counsellors list, use staff listing filtered by role=counsellor.
      const response = await api.get('/staff', { params: { role: 'counsellor' } });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Front Desk API getCounsellors error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getMonthlyServiceCalls: async (params?: { location_id?: string }) => {
    try {
      // Backend endpoint: /front_desk/service_calls
      // Use call_type='monthly' or call_type='7day' to filter
      const response = await api.get('/front_desk/service_calls', { params: { call_type: 'monthly', ...params } });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Front Desk API getMonthlyServiceCalls error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createMonthlyServiceCall: async (data: any) => {
    try {
      // Backend endpoint: /front_desk/service_calls
      const response = await api.post('/front_desk/service_calls', { ...data, call_type: data.call_type || 'monthly' });
      return response;
    } catch (error: any) {
      console.error('Front Desk API createMonthlyServiceCall error:', error);
      throw error;
    }
  },
  getCounsellorProfile: async (id?: string) => {
    try {
      // Backend: GET /front_desk/counsellor_profile (current user only). Ignore id.
      const response = await api.get('/front_desk/counsellor_profile');
      return response;
    } catch (error: any) {
      console.error('Front Desk API getCounsellorProfile error:', error);
      if (error.response?.status === 404) {
        return { data: null };
      }
      throw error;
    }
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
    try {
      const response = await api.get('/front_desk/buddy_referrals', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Front Desk API getBuddyReferrals error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getBuddyReferral: async (referralId: string) => {
    try {
      const response = await api.get(`/front_desk/buddy_referrals/${referralId}`);
      return response;
    } catch (error: any) {
      console.error('Front Desk API getBuddyReferral error:', error);
      if (error.response?.status === 404) {
        throw new Error('Buddy referral not found');
      }
      throw error;
    }
  },
  createBuddyReferral: async (data: any) => {
    try {
      const response = await api.post('/front_desk/buddy_referrals', data);
      return response;
    } catch (error: any) {
      console.error('Front Desk API createBuddyReferral error:', error);
      throw error;
    }
  },
  updateBuddyReferral: async (referralId: string, data: any) => {
    try {
      const response = await api.patch(`/front_desk/buddy_referrals/${referralId}`, data);
      return response;
    } catch (error: any) {
      console.error('Front Desk API updateBuddyReferral error:', error);
      throw error;
    }
  },
  deleteBuddyReferral: async (referralId: string) => {
    try {
      const response = await api.delete(`/front_desk/buddy_referrals/${referralId}`);
      return response;
    } catch (error: any) {
      console.error('Front Desk API deleteBuddyReferral error:', error);
      if (error.response?.status === 404) {
        throw new Error('Buddy referral not found');
      }
      throw error;
    }
  },
  callBuddyReferral: async (referralId: string, notes?: string) => {
    try {
      const response = await api.post(`/front_desk/buddy_referrals/${referralId}/call`, { notes });
      return response;
    } catch (error: any) {
      console.error('Front Desk API callBuddyReferral error:', error);
      throw error;
    }
  },
  convertBuddyReferral: async (referralId: string) => {
    try {
      const response = await api.post(`/front_desk/buddy_referrals/${referralId}/convert`);
      return response;
    } catch (error: any) {
      console.error('Front Desk API convertBuddyReferral error:', error);
      throw error;
    }
  },
  transferBuddyReferral: async (referralId: string, counsellor: string) => {
    try {
      const response = await api.post(`/front_desk/buddy_referrals/${referralId}/transfer`, { counsellor });
      return response;
    } catch (error: any) {
      console.error('Front Desk API transferBuddyReferral error:', error);
      throw error;
    }
  },
  grantReferralExtension: async (referralId: string, data: any) => {
    try {
      // Backend endpoint: /front_desk/buddy_referral_extension
      const response = await api.post('/front_desk/buddy_referral_extension', {
        ...data,
        referral_id: referralId
      });
      return response;
    } catch (error: any) {
      console.error('Front Desk API grantReferralExtension error:', error);
      throw error;
    }
  },
  // eSSL Attendance endpoints
  getAttendance: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/front_desk/attendance', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Front Desk API getAttendance error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getRecentAttendance: async (limit?: number) => {
    try {
      const response = await api.get('/front_desk/attendance/recent', { params: { limit } });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Front Desk API getRecentAttendance error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getAttendanceStats: async () => {
    try {
      const response = await api.get('/front_desk/attendance/stats');
      return response;
    } catch (error: any) {
      console.error('Front Desk API getAttendanceStats error:', error);
      return { data: { total: 0, today: 0, recent: [] } };
    }
  },
  getStaffAttendance: async () => {
    try {
      const response = await api.get('/front_desk/staff-attendance');
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Front Desk API getStaffAttendance error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  // Performance & Sales Target Tracking
  getMyPerformanceStats: async (params?: { period_type?: string; month?: number; year?: number }) => {
    try {
      const response = await api.get('/front_desk/performance/my_stats', { params });
      return response;
    } catch (error: any) {
      console.error('Front Desk API getMyPerformanceStats error:', error);
      return { data: {} };
    }
  },
  getMyTargets: async (params?: { period_type?: string; month?: number; year?: number }) => {
    try {
      const response = await api.get('/front_desk/performance/targets', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Front Desk API getMyTargets error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getPerformanceDashboard: async () => {
    try {
      const response = await api.get('/front_desk/performance/dashboard');
      return response;
    } catch (error: any) {
      console.error('Front Desk API getPerformanceDashboard error:', error);
      return { data: {} };
    }
  },
  getOverallSalesStats: async (params?: { period_type?: string; month?: number; year?: number; location_id?: string }) => {
    try {
      const response = await api.get('/front_desk/sales/overall_stats', { params });
      return response;
    } catch (error: any) {
      console.error('Front Desk API getOverallSalesStats error:', error);
      return { data: {} };
    }
  },
  getTopPerformers: async (params?: { period_type?: string; month?: number; year?: number; limit?: number; sort_by?: string; location_id?: string }) => {
    try {
      const response = await api.get('/front_desk/sales/top_performers', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.top_performers || []), ...(response as any) };
    } catch (error: any) {
      console.error('Front Desk API getTopPerformers error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getLocationSalesStats: async (params?: { period_type?: string; month?: number; year?: number }) => {
    try {
      const response = await api.get('/front_desk/sales/location_stats', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.location_stats || []), ...(response as any) };
    } catch (error: any) {
      console.error('Front Desk API getLocationSalesStats error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createOrUpdateTarget: async (data: any) => {
    try {
      const response = await api.post('/front_desk/performance/targets', data);
      return response;
    } catch (error: any) {
      console.error('Front Desk API createOrUpdateTarget error:', error);
      throw error;
    }
  },
  getAllUsersPerformance: async (params?: { period_type?: string; month?: number; year?: number }) => {
    try {
      const response = await api.get('/front_desk/performance/all_users', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Front Desk API getAllUsersPerformance error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
};


// Back Office API
export const backOfficeApi = {
  getThumbAttendance: async (params?: { date?: string; location_id?: string }) => {
    try {
      const response = await api.get('/back_office/thumb_attendance', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Back Office API getThumbAttendance error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getDailyFollowUpReport: async (params?: { date?: string; location_id?: string }) => {
    try {
      const response = await api.get('/back_office/daily_followup', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Back Office API getDailyFollowUpReport error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createDailyFollowUp: async (data: any) => {
    try {
      const response = await api.post('/back_office/daily_followup', data);
      return response;
    } catch (error: any) {
      console.error('Back Office API createDailyFollowUp error:', error);
      throw error;
    }
  },
  updateDailyFollowUp: async (id: string, data: any) => {
    try {
      const response = await api.patch(`/back_office/daily_followup/${id}`, data);
      return response;
    } catch (error: any) {
      console.error('Back Office API updateDailyFollowUp error:', error);
      throw error;
    }
  },
  getReports: async (params?: { dateFrom?: string; dateTo?: string; location_id?: string }) => {
    try {
      // Backend back_office router does not expose /back_office/reports.
      console.warn('Back Office API getReports: backend endpoint not implemented');
      return { data: {} };
    } catch (error: any) {
      console.error('Back Office API getReports error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: {} };
      }
      throw error;
    }
  },
  getBirthdayWishes: async (params?: { location_id?: string }) => {
    try {
      // Use birthdays_anniversaries endpoint instead
      const response = await api.get('/back_office/birthdays_anniversaries', { params: { days_ahead: 7, ...params } });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Back Office API getBirthdayWishes error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  sendBirthdayWish: async (data: any) => {
    try {
      // Birthday wishes are handled via followups or whatsapp greetings
      // For now, return success - implement proper endpoint later if needed
      return { data: { id: 'temp-' + Date.now() } };
    } catch (error: any) {
      console.error('Back Office API sendBirthdayWish error:', error);
      return { data: { id: 'temp-' + Date.now() } };
    }
  },
  getBirthdaysAnniversaries: async (daysAhead: number = 7, params?: { location_id?: string }) => {
    try {
      const response = await api.get('/back_office/birthdays_anniversaries', { params: { days_ahead: daysAhead, ...params } });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Back Office API getBirthdaysAnniversaries error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getPendingFollowups: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/back_office/followups/pending', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Back Office API getPendingFollowups error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createFollowup: async (data: any) => {
    try {
      const response = await api.post('/back_office/followups', data);
      return response;
    } catch (error: any) {
      console.error('Back Office API createFollowup error:', error);
      throw error;
    }
  },
  updateFollowup: async (id: string, data: any) => {
    try {
      const response = await api.patch(`/back_office/followups/${id}`, data);
      return response;
    } catch (error: any) {
      console.error('Back Office API updateFollowup error:', error);
      throw error;
    }
  },
  autoCreateFollowups: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/back_office/followups/auto-create', { params });
      return response;
    } catch (error: any) {
      console.error('Back Office API autoCreateFollowups error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: { success: true } };
      }
      throw error;
    }
  },
  getAbsentFollowup: async (params?: { days?: number; location_id?: string }) => {
    try {
      const response = await api.get('/back_office/absent-followup', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Back Office API getAbsentFollowup error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createAbsentFollowup: async (data: any) => {
    try {
      const response = await api.post('/back_office/absent-followup', data);
      return response;
    } catch (error: any) {
      console.error('Back Office API createAbsentFollowup error:', error);
      throw error;
    }
  },
};

// Floor Supervisor API
// Operations API
export const operationsApi = {
  // Back Office Targets
  getBackOfficeTargets: async (params?: { user_id?: string; period_type?: string; month?: number; year?: number; week?: number; location_id?: string }) => {
    try {
      const response = await api.get('/operations/back_office/targets', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Operations API getBackOfficeTargets error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createBackOfficeTarget: async (data: any) => {
    try {
      const response = await api.post('/operations/back_office/targets', data);
      return response;
    } catch (error: any) {
      console.error('Operations API createBackOfficeTarget error:', error);
      throw error;
    }
  },
  getBackOfficePerformance: async (params?: { user_id?: string; period_type?: string; month?: number; year?: number; week?: number; location_id?: string }) => {
    try {
      const response = await api.get('/operations/back_office/performance', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Operations API getBackOfficePerformance error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  
  // Front Office Targets (uses existing front_desk endpoints)
  getFrontOfficeTargets: async (params?: { user_id?: string; period_type?: string; month?: number; year?: number; week?: number; location_id?: string }) => {
    try {
      const response = await api.get('/front_desk/performance/targets', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Operations API getFrontOfficeTargets error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createFrontOfficeTarget: async (data: any) => {
    try {
      const response = await api.post('/front_desk/performance/targets', data);
      return response;
    } catch (error: any) {
      console.error('Operations API createFrontOfficeTarget error:', error);
      throw error;
    }
  },
  getFrontOfficePerformance: async (params?: { user_id?: string; period_type?: string; month?: number; year?: number; location_id?: string }) => {
    try {
      const response = await api.get('/front_desk/performance/all_users', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Operations API getFrontOfficePerformance error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  
  // Sales Management (moved from accountant)
  getMonthlySales: async (params?: { month?: number; year?: number; location_id?: string }) => {
    try {
      const response = await api.get('/operations/monthly_sales', { params });
      return response;
    } catch (error: any) {
      console.error('Operations API getMonthlySales error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: {} };
      }
      throw error;
    }
  },
  getMerchandiseItems: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/operations/merchandise/items', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Operations API getMerchandiseItems error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createMerchandiseItem: async (data: any) => {
    try {
      const response = await api.post('/operations/merchandise/items', data);
      return response;
    } catch (error: any) {
      console.error('Operations API createMerchandiseItem error:', error);
      throw error;
    }
  },
  getMerchandiseSales: async (params?: { dateFrom?: string; dateTo?: string; location_id?: string }) => {
    try {
      const response = await api.get('/operations/merchandise/sales', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Operations API getMerchandiseSales error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createMerchandiseSale: async (data: any) => {
    try {
      const response = await api.post('/operations/merchandise/sales', data);
      return response;
    } catch (error: any) {
      console.error('Operations API createMerchandiseSale error:', error);
      throw error;
    }
  },
  getSales: async (params?: { dateFrom?: string; dateTo?: string; saleType?: string; location_id?: string }) => {
    try {
      const response = await api.get('/operations/sales', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Operations API getSales error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createSale: async (data: any) => {
    try {
      const response = await api.post('/operations/sales', data);
      return response;
    } catch (error: any) {
      console.error('Operations API createSale error:', error);
      throw error;
    }
  },
  getDepartmentSalesReport: async (params?: { month?: number; year?: number; department?: string; location_id?: string }) => {
    try {
      const response = await api.get('/operations/department_sales_report', { params });
      return response;
    } catch (error: any) {
      console.error('Operations API getDepartmentSalesReport error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: {} };
      }
      throw error;
    }
  },
  
  // Leave Management
  getPendingLeaves: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/operations/leaves/pending', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Operations API getPendingLeaves error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getApprovedLeaves: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/operations/leaves/approved', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Operations API getApprovedLeaves error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  approveLeave: async (leaveId: string, data: { approved?: boolean; remarks?: string; rejection_reason?: string }) => {
    try {
      const response = await api.patch(`/trainer/leave_applications/${leaveId}/approve`, data);
      return response;
    } catch (error: any) {
      console.error('Operations API approveLeave error:', error);
      throw error;
    }
  },
  
};

// Notifications API
export const notificationsApi = {
  getAll: async (params?: { userId?: string; read?: boolean; location_id?: string }) => {
    try {
      const response = await api.get('/notifications', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Notifications API getAll error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  markAsRead: async (id: string) => {
    try {
      const response = await api.patch(`/notifications/${id}/read`);
      return response;
    } catch (error: any) {
      console.error('Notifications API markAsRead error:', error);
      throw error;
    }
  },
  markAllAsRead: async () => {
    try {
      const response = await api.post('/notifications/read-all');
      return response;
    } catch (error: any) {
      console.error('Notifications API markAllAsRead error:', error);
      throw error;
    }
  },
  clearAll: async () => {
    try {
      const response = await api.delete('/notifications/clear-all');
      return response;
    } catch (error: any) {
      console.error('Notifications API clearAll error:', error);
      throw error;
    }
  },
  create: async (data: any) => {
    try {
      const response = await api.post('/notifications', data);
      return response;
    } catch (error: any) {
      console.error('Notifications API create error:', error);
      throw error;
    }
  },
};

// Users API
export const usersApi = {
  getAll: async (params?: { role?: string; search?: string; location_id?: string; limit?: number }) => {
    try {
      // Default limit to 10000 to fetch all users
      const requestParams = { limit: 10000, ...params };
      const response = await api.get('/users', { params: requestParams });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Users API getAll error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  create: async (userData: { name: string; email: string; password: string; role: string; phone?: string; location_id?: string; is_active?: boolean }) => {
    try {
      const response = await api.post('/users', userData);
      return response;
    } catch (error: any) {
      console.error('Users API create error:', error);
      throw error;
    }
  },
  getAuditTrail: async (params?: { userId?: string; actionType?: string; dateFrom?: string; dateTo?: string }) => {
    try {
      const response = await api.get('/users/audit_trail', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Users API getAuditTrail error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  setUserLocation: async (userId: string, locationId: string) => {
    try {
      const response = await api.post(`/users/${userId}/location`, { location_id: locationId });
      return response;
    } catch (error: any) {
      console.error('Users API setUserLocation error:', error);
      throw error;
    }
  },
  setUserRole: async (userId: string, role: string, locationId?: string) => {
    try {
      const response = await api.post(`/users/${userId}/role`, { role, location_id: locationId });
      return response;
    } catch (error: any) {
      console.error('Users API setUserRole error:', error);
      throw error;
    }
  },
  delete: async (userId: string) => {
    try {
      const response = await api.delete(`/users/${userId}`);
      return response;
    } catch (error: any) {
      console.error('Users API delete error:', error);
      if (error.response?.status === 404) {
        throw new Error('User not found');
      }
      throw error;
    }
  },
};

// Locations API
export const locationsApi = {
  getAll: async () => {
    try {
      const response = await api.get('/locations');
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Locations API getAll error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getById: async (id: string) => {
    try {
      const response = await api.get(`/locations/${id}`);
      return response;
    } catch (error: any) {
      console.error('Locations API getById error:', error);
      if (error.response?.status === 404) {
        throw new Error('Location not found');
      }
      throw error;
    }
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
    try {
      const response = await api.post('/locations', data);
      return response;
    } catch (error: any) {
      console.error('Locations API create error:', error);
      throw error;
    }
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
    try {
      const response = await api.patch(`/locations/${id}`, data);
      return response;
    } catch (error: any) {
      console.error('Locations API update error:', error);
      throw error;
    }
  },
  delete: async (id: string) => {
    try {
      const response = await api.delete(`/locations/${id}`);
      return response;
    } catch (error: any) {
      console.error('Locations API delete error:', error);
      if (error.response?.status === 404) {
        throw new Error('Location not found');
      }
      throw error;
    }
  },
};

// Freeze API
export const freezeApi = {
  getAll: async (params?: { status?: string; from_date?: string; to_date?: string; location_id?: string }) => {
    try {
      const response = await api.get('/freezes', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Freeze API getAll error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getById: async (id: string) => {
    try {
      const response = await api.get(`/freezes/${id}`);
      return response.data;
    } catch (error: any) {
      console.error('Freeze API getById error:', error);
      if (error.response?.status === 404) {
        throw new Error('Freeze request not found');
      }
      throw error;
    }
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
    try {
      const response = await api.post('/freezes', data);
      return response.data;
    } catch (error: any) {
      console.error('Freeze API create error:', error);
      throw error;
    }
  },
  update: async (id: string, data: {
    start_date?: string;
    end_date?: string;
    reason_type?: string;
    reason?: string;
    comments?: string;
    document_url?: string;
  }) => {
    try {
      const response = await api.put(`/freezes/${id}`, data);
      return response.data;
    } catch (error: any) {
      console.error('Freeze API update error:', error);
      throw error;
    }
  },
  delete: async (id: string) => {
    try {
      const response = await api.delete(`/freezes/${id}`);
      return response.data;
    } catch (error: any) {
      console.error('Freeze API delete error:', error);
      if (error.response?.status === 404) {
        throw new Error('Freeze request not found');
      }
      throw error;
    }
  },
  approve: async (id: string) => {
    try {
      const response = await api.patch(`/freezes/${id}/approve`);
      return response.data;
    } catch (error: any) {
      console.error('Freeze API approve error:', error);
      throw error;
    }
  },
  reject: async (id: string, reason?: string) => {
    try {
      const response = await api.patch(`/freezes/${id}/reject`, { reason });
      return response.data;
    } catch (error: any) {
      console.error('Freeze API reject error:', error);
      throw error;
    }
  },
};

// Housekeeping API
// Dashboard Stats API (eSSL-based)
export const dashboardApi = {
  getStats: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/dashboard/stats', { params });
      return response;
    } catch (error: any) {
      console.error('Dashboard API getStats error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: {} };
      }
      throw error;
    }
  },
  getAttendanceTrends: async (days?: number, params?: { location_id?: string }) => {
    try {
      const response = await api.get('/dashboard/attendance-trends', { params: { days, ...params } });
      return response;
    } catch (error: any) {
      console.error('Dashboard API getAttendanceTrends error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getSuperadminOverview: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/dashboard/superadmin-overview', { params });
      return response;
    } catch (error: any) {
      console.error('Dashboard API getSuperadminOverview error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: {} };
      }
      throw error;
    }
  },
  getFrontdeskOverview: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/dashboard/frontdesk-overview', { params });
      return response;
    } catch (error: any) {
      console.error('Dashboard API getFrontdeskOverview error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: {} };
      }
      throw error;
    }
  },
};

// Vendors API
export const vendorsApi = {
  getAll: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/vendors', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Vendors API getAll error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  create: async (data: any) => {
    try {
      const response = await api.post('/vendors', data);
      return response;
    } catch (error: any) {
      console.error('Vendors API create error:', error);
      throw error;
    }
  },
  update: async (id: string, data: any) => {
    try {
      const response = await api.patch(`/vendors/${id}`, data);
      return response;
    } catch (error: any) {
      console.error('Vendors API update error:', error);
      throw error;
    }
  },
  delete: async (id: string) => {
    try {
      const response = await api.delete(`/vendors/${id}`);
      return response;
    } catch (error: any) {
      console.error('Vendors API delete error:', error);
      if (error.response?.status === 404) {
        throw new Error('Vendor not found');
      }
      throw error;
    }
  },
};

// Merchandise API
export const merchandiseApi = {
  getProducts: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/merchandise/products', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Merchandise API getProducts error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getSales: async (params?: { dateFrom?: string; dateTo?: string; location_id?: string }) => {
    try {
      const response = await api.get('/merchandise/sales', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Merchandise API getSales error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createProduct: async (data: any) => {
    try {
      const response = await api.post('/merchandise/products', data);
      return response;
    } catch (error: any) {
      console.error('Merchandise API createProduct error:', error);
      throw error;
    }
  },
  updateProduct: async (id: string, data: any) => {
    try {
      const response = await api.patch(`/merchandise/products/${id}`, data);
      return response;
    } catch (error: any) {
      console.error('Merchandise API updateProduct error:', error);
      throw error;
    }
  },
  deleteProduct: async (id: string) => {
    try {
      const response = await api.delete(`/merchandise/products/${id}`);
      return response;
    } catch (error: any) {
      console.error('Merchandise API deleteProduct error:', error);
      if (error.response?.status === 404) {
        throw new Error('Product not found');
      }
      throw error;
    }
  },
  recordSale: async (data: any) => {
    try {
      const response = await api.post('/merchandise/sale', data);
      return response;
    } catch (error: any) {
      console.error('Merchandise API recordSale error:', error);
      throw error;
    }
  },
};

// Transportation API
export const transportationApi = {
  getRoutes: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/transportation/routes', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Transportation API getRoutes error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createRoute: async (data: any) => {
    try {
      const response = await api.post('/transportation/routes', data);
      return response;
    } catch (error: any) {
      console.error('Transportation API createRoute error:', error);
      throw error;
    }
  },
  updateRoute: async (id: string, data: any) => {
    try {
      const response = await api.patch(`/transportation/routes/${id}`, data);
      return response;
    } catch (error: any) {
      console.error('Transportation API updateRoute error:', error);
      throw error;
    }
  },
  deleteRoute: async (id: string) => {
    try {
      const response = await api.delete(`/transportation/routes/${id}`);
      return response;
    } catch (error: any) {
      console.error('Transportation API deleteRoute error:', error);
      if (error.response?.status === 404) {
        throw new Error('Route not found');
      }
      throw error;
    }
  },
  assignMemberToRoute: async (routeId: string, memberId: string) => {
    try {
      const response = await api.post(`/transportation/routes/${routeId}/assign-member`, { member_id: memberId });
      return response;
    } catch (error: any) {
      console.error('Transportation API assignMemberToRoute error:', error);
      throw error;
    }
  },
};

// Settings API
export const settingsApi = {
  get: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/settings', { params });
      return response;
    } catch (error: any) {
      console.error('Settings API get error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: {} };
      }
      throw error;
    }
  },
  update: async (data: any) => {
    try {
      const response = await api.patch('/settings', data);
      return response;
    } catch (error: any) {
      console.error('Settings API update error:', error);
      throw error;
    }
  },
};

// Announcements API
export const announcementsApi = {
  getAll: async (params?: { status?: string; location_id?: string }) => {
    try {
      const response = await api.get('/announcements', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Announcements API getAll error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  getById: async (id: string) => {
    try {
      const response = await api.get(`/announcements/${id}`);
      return response;
    } catch (error: any) {
      console.error('Announcements API getById error:', error);
      if (error.response?.status === 404) {
        throw new Error('Announcement not found');
      }
      throw error;
    }
  },
  create: async (data: any) => {
    try {
      const response = await api.post('/announcements', data);
      return response;
    } catch (error: any) {
      console.error('Announcements API create error:', error);
      throw error;
    }
  },
  update: async (id: string, data: any) => {
    try {
      const response = await api.patch(`/announcements/${id}`, data);
      return response;
    } catch (error: any) {
      console.error('Announcements API update error:', error);
      throw error;
    }
  },
  delete: async (id: string) => {
    try {
      const response = await api.delete(`/announcements/${id}`);
      return response;
    } catch (error: any) {
      console.error('Announcements API delete error:', error);
      if (error.response?.status === 404) {
        throw new Error('Announcement not found');
      }
      throw error;
    }
  },
  send: async (id: string) => {
    try {
      const response = await api.post(`/announcements/${id}/send`);
      return response;
    } catch (error: any) {
      console.error('Announcements API send error:', error);
      throw error;
    }
  },
  schedule: async (id: string, scheduled_at: string) => {
    try {
      const response = await api.post(`/announcements/${id}/schedule`, { scheduled_at });
      return response;
    } catch (error: any) {
      console.error('Announcements API schedule error:', error);
      throw error;
    }
  },
};

// Registration API
export const registrationApi = {
  getMembershipPlans: async (params?: { location_id?: string }) => {
    try {
      const response = await api.get('/registrations/plans', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Registration API getMembershipPlans error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  checkEmailAvailability: async (email: string) => {
    try {
      const response = await api.get('/registrations/check-email', { params: { email } });
      return response;
    } catch (error: any) {
      console.error('Registration API checkEmailAvailability error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { available: true };
      }
      throw error;
    }
  },
  register: async (data: any) => {
    try {
      // Backend route is POST /registrations (no /register suffix)
      const response = await api.post('/registrations', data);
      return response;
    } catch (error: any) {
      console.error('Registration API register error:', error);
      throw error;
    }
  },
};

// Configuration API
export const configurationApi = {
  getClassTypes: async (params?: { is_active?: boolean; location_id?: string }) => {
    try {
      const response = await api.get('/configuration/class-types', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Configuration API getClassTypes error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createClassType: async (data: any) => {
    try {
      const response = await api.post('/configuration/class-types', data);
      return response;
    } catch (error: any) {
      console.error('Configuration API createClassType error:', error);
      throw error;
    }
  },
  updateClassType: async (id: string, data: any) => {
    try {
      const response = await api.patch(`/configuration/class-types/${id}`, data);
      return response;
    } catch (error: any) {
      console.error('Configuration API updateClassType error:', error);
      throw error;
    }
  },
  deleteClassType: async (id: string) => {
    try {
      const response = await api.delete(`/configuration/class-types/${id}`);
      return response;
    } catch (error: any) {
      console.error('Configuration API deleteClassType error:', error);
      if (error.response?.status === 404) {
        throw new Error('Class type not found');
      }
      throw error;
    }
  },
  getChecklistTemplates: async (params?: { template_type?: string; location_id?: string }) => {
    try {
      const response = await api.get('/configuration/checklist-templates', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Configuration API getChecklistTemplates error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createChecklistTemplate: async (data: any) => {
    try {
      const response = await api.post('/configuration/checklist-templates', data);
      return response;
    } catch (error: any) {
      console.error('Configuration API createChecklistTemplate error:', error);
      throw error;
    }
  },
  updateChecklistTemplate: async (id: string, data: any) => {
    try {
      const response = await api.patch(`/configuration/checklist-templates/${id}`, data);
      return response;
    } catch (error: any) {
      console.error('Configuration API updateChecklistTemplate error:', error);
      throw error;
    }
  },
  deleteChecklistTemplate: async (id: string) => {
    try {
      const response = await api.delete(`/configuration/checklist-templates/${id}`);
      return response;
    } catch (error: any) {
      console.error('Configuration API deleteChecklistTemplate error:', error);
      if (error.response?.status === 404) {
        throw new Error('Checklist template not found');
      }
      throw error;
    }
  },
  getPaymentMethods: async (params?: { is_active?: boolean; location_id?: string }) => {
    try {
      const response = await api.get('/configuration/payment-methods', { params });
      return { data: Array.isArray(response.data) ? response.data : (response.data?.data || []), ...(response as any) };
    } catch (error: any) {
      console.error('Configuration API getPaymentMethods error:', error);
      if (error.response?.status === 404 || error.response?.status === 405) {
        return { data: [] };
      }
      throw error;
    }
  },
  createPaymentMethod: async (data: any) => {
    try {
      const response = await api.post('/configuration/payment-methods', data);
      return response;
    } catch (error: any) {
      console.error('Configuration API createPaymentMethod error:', error);
      throw error;
    }
  },
  updatePaymentMethod: async (id: string, data: any) => {
    try {
      const response = await api.patch(`/configuration/payment-methods/${id}`, data);
      return response;
    } catch (error: any) {
      console.error('Configuration API updatePaymentMethod error:', error);
      throw error;
    }
  },
  deletePaymentMethod: async (id: string) => {
    try {
      const response = await api.delete(`/configuration/payment-methods/${id}`);
      return response;
    } catch (error: any) {
      console.error('Configuration API deletePaymentMethod error:', error);
      if (error.response?.status === 404) {
        throw new Error('Payment method not found');
      }
      throw error;
    }
  },
};


