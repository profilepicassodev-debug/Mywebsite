// Firebase removed - using direct API calls instead

export interface StaffMember {
  id: string;
  name: string;
  email: string;
  phone: string;
  role: string;
  status: 'active' | 'inactive' | 'on_leave' | 'terminated';
  hireDate: string;
  dateOfBirth?: string;
  address?: string;
  emergencyContact?: string;
  emergencyPhone?: string;
  permissions: string[];
  notes?: string;
  profileImage?: string;
  lastActive?: string;
  createdAt: string;
  updatedAt: string;
}

const STAFF_COLLECTION = 'staff';

export const getStaff = async (): Promise<StaffMember[]> => {
  const response = await fetch(`${process.env.NEXT_PUBLIC_API_URL}/api/staff`, {
    headers: {
      'Content-Type': 'application/json',
    },
    credentials: 'include',
  });

  if (!response.ok) {
    throw new Error('Failed to fetch staff');
  }

  return response.json();
};

export const getStaffById = async (id: string): Promise<StaffMember> => {
  const response = await fetch(`${process.env.NEXT_PUBLIC_API_URL}/api/staff/${id}`, {
    headers: {
      'Content-Type': 'application/json',
    },
    credentials: 'include',
  });

  if (!response.ok) {
    throw new Error('Failed to fetch staff member');
  }

  return response.json();
};

export const createStaff = async (data: Omit<StaffMember, 'id' | 'createdAt' | 'updatedAt'>): Promise<StaffMember> => {
  const response = await fetch(`${process.env.NEXT_PUBLIC_API_URL}/api/staff`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    credentials: 'include',
    body: JSON.stringify(data),
  });

  if (!response.ok) {
    const error = await response.json();
    throw new Error(error.message || 'Failed to create staff member');
  }

  return response.json();
};

export const updateStaff = async (id: string, data: Partial<StaffMember>): Promise<StaffMember> => {
  const response = await fetch(`${process.env.NEXT_PUBLIC_API_URL}/api/staff/${id}`, {
    method: 'PATCH',
    headers: {
      'Content-Type': 'application/json',
    },
    credentials: 'include',
    body: JSON.stringify(data),
  });

  if (!response.ok) {
    const error = await response.json();
    throw new Error(error.message || 'Failed to update staff member');
  }

  return response.json();
};

export const deleteStaff = async (id: string): Promise<void> => {
  const response = await fetch(`${process.env.NEXT_PUBLIC_API_URL}/api/staff/${id}`, {
    method: 'DELETE',
    headers: {
      'Content-Type': 'application/json',
    },
    credentials: 'include',
  });

  if (!response.ok) {
    const error = await response.json();
    throw new Error(error.message || 'Failed to delete staff member');
  }
};

export const updateStaffRole = async (uid: string, role: string): Promise<void> => {
  const response = await fetch(`${process.env.NEXT_PUBLIC_API_URL}/api/staff/${uid}/role`, {
    method: 'PATCH',
    headers: {
      'Content-Type': 'application/json',
    },
    credentials: 'include',
    body: JSON.stringify({ role }),
  });

  if (!response.ok) {
    const error = await response.json();
    throw new Error(error.message || 'Failed to update staff role');
  }
};
