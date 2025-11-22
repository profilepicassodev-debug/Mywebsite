import { getAuth } from 'firebase/auth';
import { httpsCallable } from 'firebase/functions';
import { functions } from '@/lib/firebase';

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
  const auth = getAuth();
  const idToken = await auth.currentUser?.getIdToken();
  
  const response = await fetch(`${process.env.NEXT_PUBLIC_API_URL}/api/staff`, {
    headers: {
      'Authorization': `Bearer ${idToken}`,
      'Content-Type': 'application/json',
    },
  });

  if (!response.ok) {
    throw new Error('Failed to fetch staff');
  }

  return response.json();
};

export const getStaffById = async (id: string): Promise<StaffMember> => {
  const auth = getAuth();
  const idToken = await auth.currentUser?.getIdToken();
  
  const response = await fetch(`${process.env.NEXT_PUBLIC_API_URL}/api/staff/${id}`, {
    headers: {
      'Authorization': `Bearer ${idToken}`,
      'Content-Type': 'application/json',
    },
  });

  if (!response.ok) {
    throw new Error('Failed to fetch staff member');
  }

  return response.json();
};

export const createStaff = async (data: Omit<StaffMember, 'id' | 'createdAt' | 'updatedAt'>): Promise<StaffMember> => {
  const auth = getAuth();
  const idToken = await auth.currentUser?.getIdToken();
  
  const response = await fetch(`${process.env.NEXT_PUBLIC_API_URL}/api/staff`, {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${idToken}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(data),
  });

  if (!response.ok) {
    const error = await response.json();
    throw new Error(error.message || 'Failed to create staff member');
  }

  return response.json();
};

export const updateStaff = async (id: string, data: Partial<StaffMember>): Promise<StaffMember> => {
  const auth = getAuth();
  const idToken = await auth.currentUser?.getIdToken();
  
  const response = await fetch(`${process.env.NEXT_PUBLIC_API_URL}/api/staff/${id}`, {
    method: 'PATCH',
    headers: {
      'Authorization': `Bearer ${idToken}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(data),
  });

  if (!response.ok) {
    const error = await response.json();
    throw new Error(error.message || 'Failed to update staff member');
  }

  return response.json();
};

export const deleteStaff = async (id: string): Promise<void> => {
  const auth = getAuth();
  const idToken = await auth.currentUser?.getIdToken();
  
  const response = await fetch(`${process.env.NEXT_PUBLIC_API_URL}/api/staff/${id}`, {
    method: 'DELETE',
    headers: {
      'Authorization': `Bearer ${idToken}`,
      'Content-Type': 'application/json',
    },
  });

  if (!response.ok) {
    const error = await response.json();
    throw new Error(error.message || 'Failed to delete staff member');
  }
};

export const updateStaffRole = async (uid: string, role: string): Promise<void> => {
  const setRole = httpsCallable(functions, 'setUserRole');
  await setRole({ uid, role });
};
