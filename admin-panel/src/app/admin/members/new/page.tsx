'use client';

import { useState } from 'react';
import { useRouter } from 'next/navigation';
import { Label } from '@/components/ui/label';
import { format } from 'date-fns';

interface MemberFormData {
  firstName: string;
  lastName: string;
  email: string;
  phone: string;
  membershipPlan: string;
  dateOfBirth?: Date;
  address: string;
  emergencyContact: string;
  emergencyPhone: string;
  notes?: string;
}

export default function NewMemberPage() {
  const router = useRouter();
  const [date, setDate] = useState<Date | undefined>(new Date());
  const [formData, setFormData] = useState<MemberFormData>({
    firstName: '',
    lastName: '',
    email: '',
    phone: '',
    membershipPlan: 'basic',
    address: '',
    emergencyContact: '',
    emergencyPhone: '',
    notes: ''
  });

  const handleChange = (e: React.ChangeEvent<HTMLInputElement | HTMLTextAreaElement>) => {
    const { name, value } = e.target;
    setFormData(prev => ({
      ...prev,
      [name]: value
    }));
  };

  const handleSelectChange = (name: string, value: string) => {
    setFormData(prev => ({
      ...prev,
      [name]: value
    }));
  };

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    // TODO: Implement form submission
    console.log('Form submitted:', { ...formData, dateOfBirth: date });
    // Redirect to members list after submission
    router.push('/admin/members');
  };

  return (
    <div className="space-y-6 animate-fade-in-up">
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-black text-gray-900 mb-2 tracking-tight">Add New Member</h1>
        <p className="text-base text-gray-600 font-semibold">
          Fill in the details below to add a new member to your gym.
        </p>
      </div>

      <div className="glass-card-premium p-8">
        <form onSubmit={handleSubmit} className="space-y-6">
          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            <div>
              <Label htmlFor="firstName" className="text-sm font-bold text-gray-900 mb-2">First Name</Label>
              <input 
                id="firstName" 
                name="firstName"
                value={formData.firstName}
                onChange={handleChange}
                placeholder="John" 
                required
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              />
            </div>
            
            <div>
              <Label htmlFor="lastName" className="text-sm font-bold text-gray-900 mb-2">Last Name</Label>
              <input 
                id="lastName" 
                name="lastName"
                value={formData.lastName}
                onChange={handleChange}
                placeholder="Doe" 
                required
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              />
            </div>

            <div>
              <Label htmlFor="email" className="text-sm font-bold text-gray-900 mb-2">Email</Label>
              <input 
                id="email" 
                name="email"
                type="email" 
                value={formData.email}
                onChange={handleChange}
                placeholder="john@example.com" 
                required
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              />
            </div>

            <div>
              <Label htmlFor="phone" className="text-sm font-bold text-gray-900 mb-2">Phone</Label>
              <input 
                id="phone" 
                name="phone"
                type="tel"
                value={formData.phone}
                onChange={handleChange}
                placeholder="+1 (555) 123-4567" 
                required
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              />
            </div>

            <div>
              <Label htmlFor="membershipPlan" className="text-sm font-bold text-gray-900 mb-2">Membership Plan</Label>
              <select 
                id="membershipPlan"
                value={formData.membershipPlan}
                onChange={(e) => handleSelectChange('membershipPlan', e.target.value)}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              >
                <option value="basic">Basic Plan</option>
                <option value="premium">Premium Plan</option>
                <option value="vip">VIP Plan</option>
              </select>
            </div>

            <div>
              <Label className="text-sm font-bold text-gray-900 mb-2">Date of Birth</Label>
              <input
                type="date"
                value={date ? format(date, 'yyyy-MM-dd') : ''}
                onChange={(e) => setDate(e.target.value ? new Date(e.target.value) : undefined)}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              />
            </div>

            <div className="md:col-span-2">
              <Label htmlFor="address" className="text-sm font-bold text-gray-900 mb-2">Address</Label>
              <textarea 
                id="address" 
                name="address"
                value={formData.address}
                onChange={handleChange}
                placeholder="123 Main St, City, Country" 
                required
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                rows={3}
              />
            </div>

            <div>
              <Label htmlFor="emergencyContact" className="text-sm font-bold text-gray-900 mb-2">Emergency Contact</Label>
              <input 
                id="emergencyContact" 
                name="emergencyContact"
                value={formData.emergencyContact}
                onChange={handleChange}
                placeholder="Jane Doe" 
                required
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              />
            </div>

            <div>
              <Label htmlFor="emergencyPhone" className="text-sm font-bold text-gray-900 mb-2">Emergency Phone</Label>
              <input 
                id="emergencyPhone" 
                name="emergencyPhone"
                type="tel"
                value={formData.emergencyPhone}
                onChange={handleChange}
                placeholder="+1 (555) 987-6543" 
                required
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              />
            </div>
          </div>

          <div className="flex justify-end space-x-3 pt-4">
            <button 
              type="button"
              onClick={() => router.push('/admin/members')}
              className="btn-glass-premium text-gray-700 font-bold px-6"
            >
              Cancel
            </button>
            <button type="submit" className="btn-glass-primary font-bold">
              Save Member
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
