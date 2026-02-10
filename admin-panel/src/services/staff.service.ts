import { CreateStaffDto, UpdateStaffDto, StaffQueryParams, StaffMember } from '@/types/staff';
import { getSession } from 'next-auth/react';

const API_URL = process.env.NEXT_PUBLIC_API_URL || 'https://backend-ten-phi-91.vercel.app';

class StaffService {
  private async getAuthHeader() {
    const session = await getSession();
    if (!session?.accessToken) throw new Error('User not authenticated');
    
    return {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${session.accessToken}`
    };
  }

  async getStaffMembers(params?: StaffQueryParams): Promise<StaffMember[]> {
    const query = new URLSearchParams();
    if (params) {
      Object.entries(params).forEach(([key, value]) => {
        if (value !== undefined && value !== '') {
          query.append(key, String(value));
        }
      });
    }

    const response = await fetch(`${API_URL}/api/staff?${query.toString()}`, {
      headers: await this.getAuthHeader(),
    });

    if (!response.ok) {
      const error = await response.json();
      throw new Error(error.message || 'Failed to fetch staff members');
    }

    return response.json();
  }

  async getStaffMember(id: string): Promise<StaffMember> {
    const response = await fetch(`${API_URL}/api/staff/${id}`, {
      headers: await this.getAuthHeader(),
    });

    if (!response.ok) {
      const error = await response.json();
      throw new Error(error.message || 'Failed to fetch staff member');
    }

    return response.json();
  }

  async createStaff(staffData: CreateStaffDto): Promise<StaffMember> {
    const response = await fetch(`${API_URL}/api/staff`, {
      method: 'POST',
      headers: await this.getAuthHeader(),
      body: JSON.stringify(staffData),
    });

    if (!response.ok) {
      const error = await response.json();
      throw new Error(error.message || 'Failed to create staff member');
    }

    return response.json();
  }

  async updateStaff(id: string, staffData: UpdateStaffDto): Promise<StaffMember> {
    const response = await fetch(`${API_URL}/api/staff/${id}`, {
      method: 'PATCH',
      headers: await this.getAuthHeader(),
      body: JSON.stringify(staffData),
    });

    if (!response.ok) {
      const error = await response.json();
      throw new Error(error.message || 'Failed to update staff member');
    }

    return response.json();
  }

  async deleteStaff(id: string): Promise<void> {
    const response = await fetch(`${API_URL}/api/staff/${id}`, {
      method: 'DELETE',
      headers: await this.getAuthHeader(),
    });

    if (!response.ok) {
      const error = await response.json();
      throw new Error(error.message || 'Failed to delete staff member');
    }
  }

  async updateStaffRole(staffId: string, role: string): Promise<void> {
    const response = await fetch(`${API_URL}/api/staff/${staffId}/role`, {
      method: 'PATCH',
      headers: await this.getAuthHeader(),
      body: JSON.stringify({ role }),
    });

    if (!response.ok) {
      const error = await response.json();
      throw new Error(error.message || 'Failed to update staff role');
    }
  }
}

export const staffService = new StaffService();
