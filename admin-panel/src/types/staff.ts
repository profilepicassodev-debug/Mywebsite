export type StaffRole = 'front_desk' | 'trainer' | 'nutritionist' | 'cafe' | 'accountant' | 'pt_manager' | 'maintenance' | 'admin';
export type StaffStatus = 'active' | 'inactive' | 'on_leave' | 'terminated';

export interface StaffMember {
  id: string;
  name: string;
  email: string;
  phone: string;
  role: StaffRole;
  status: StaffStatus;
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
  authUid?: string;
}

export interface CreateStaffDto {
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
}

export interface UpdateStaffDto extends Partial<CreateStaffDto> {}

export interface StaffQueryParams {
  search?: string;
  role?: string;
  status?: string;
  page?: number;
  limit?: number;
}
