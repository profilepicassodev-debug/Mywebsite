'use client';

import { useEffect, useState, useRef } from 'react';
import { useRouter } from 'next/navigation';
import { useSession } from 'next-auth/react';
import { toast } from 'sonner';
import { employeesApi, authApi } from '@/lib/services/api.service';
import { User, Mail, Phone, Shield, Camera, Save, X, Lock, Eye, EyeOff } from 'lucide-react';

export default function ProfilePage() {
  const router = useRouter();
  const { data: session, status, update: updateSession } = useSession();
  const fileInputRef = useRef<HTMLInputElement>(null);
  
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [uploadingPhoto, setUploadingPhoto] = useState(false);
  const [editing, setEditing] = useState(false);
  const [profile, setProfile] = useState({
    name: '',
    email: '',
    phone: '',
    role: '',
    profile_picture: '',
    location_id: '',
  });
  const [stats, setStats] = useState({
    document_count: 0,
    appreciation_count: 0,
    remark_count: 0,
    attendance_days_this_month: 0,
  });
  const [useDefaultPassword, setUseDefaultPassword] = useState(false);
  const [showPasswordModal, setShowPasswordModal] = useState(false);
  const [passwordData, setPasswordData] = useState({
    current_password: '',
    new_password: '',
    new_password_confirmation: '',
  });
  const [showPasswords, setShowPasswords] = useState({
    current: false,
    new: false,
    confirm: false,
  });
  const [changingPassword, setChangingPassword] = useState(false);

  useEffect(() => {
    if (status === 'loading') return;
    if (status === 'unauthenticated' || !session) {
      router.push('/login');
      return;
    }
    fetchProfile();
  }, [session, status, router]);

  const fetchProfile = async () => {
    try {
      setLoading(true);
      const response = await employeesApi.getMyProfile();
      const employee = response?.employee || {};
      const profileData = {
        name: employee.name || session?.user?.name || '',
        email: employee.email || session?.user?.email || '',
        phone: employee.phone || '',
        role: employee.role || session?.user?.role || '',
        profile_picture: employee.profile_picture || '',
        location_id: employee.location_id || session?.user?.location_id || '',
      };
      setProfile(profileData);
      setStats(response?.stats || stats);
      
      // Check if user is using default password (for members)
      const hasDefaultPassword = employee.use_default_password || false;
      setUseDefaultPassword(hasDefaultPassword);
      
      // Show password change modal if using default password and role is member
      if (hasDefaultPassword && (employee.role === 'member' || session?.user?.role === 'member')) {
        setShowPasswordModal(true);
      }
    } catch (error: any) {
      // Only log non-404 errors (404 means endpoint doesn't exist or user profile not found)
      if (error?.response?.status !== 404) {
        console.error('Error fetching profile:', error);
        toast.error(error?.response?.data?.message || 'Failed to fetch profile');
      }
      // Fallback to session data for all errors
      setProfile({
        name: session?.user?.name || '',
        email: session?.user?.email || '',
        phone: '',
        role: session?.user?.role || '',
        profile_picture: '',
        location_id: session?.user?.location_id || '',
      });
    } finally {
      setLoading(false);
    }
  };

  const handlePhotoUpload = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;

    // Validate file type
    if (!file.type.startsWith('image/')) {
      toast.error('Please select an image file');
      return;
    }

    // Validate file size (max 5MB)
    if (file.size > 5 * 1024 * 1024) {
      toast.error('Image size should be less than 5MB');
      return;
    }

    try {
      setUploadingPhoto(true);
      const response = await employeesApi.uploadMyPhoto(file);
      setProfile((prev) => ({
        ...prev,
        profile_picture: response.profile_picture || prev.profile_picture,
      }));
      // Update session to reflect new photo
      if (updateSession) {
        await updateSession();
      }
      toast.success('Profile photo updated successfully');
    } catch (error: any) {
      console.error('Error uploading photo:', error);
      toast.error(error?.response?.data?.message || 'Failed to upload photo');
    } finally {
      setUploadingPhoto(false);
      if (fileInputRef.current) {
        fileInputRef.current.value = '';
      }
    }
  };

  const handleSave = async () => {
    try {
      setSaving(true);
      await employeesApi.updateMyProfile({
        name: profile.name,
        email: profile.email,
        phone: profile.phone,
      });
      // Update session to reflect changes
      if (updateSession) {
        await updateSession();
      }
      toast.success('Profile updated successfully');
      setEditing(false);
      fetchProfile();
    } catch (error: any) {
      console.error('Error updating profile:', error);
      toast.error(error?.response?.data?.message || 'Failed to update profile');
    } finally {
      setSaving(false);
    }
  };

  const handleCancel = () => {
    fetchProfile(); // Reset to original values
    setEditing(false);
  };

  const handlePasswordChange = async () => {
    // Validate passwords
    if (!passwordData.new_password || !passwordData.new_password_confirmation) {
      toast.error('Please fill in all password fields');
      return;
    }
    
    if (passwordData.new_password.length < 8) {
      toast.error('Password must be at least 8 characters long');
      return;
    }
    
    if (passwordData.new_password !== passwordData.new_password_confirmation) {
      toast.error('New password and confirmation do not match');
      return;
    }
    
    // Only require current password if not using default password
    if (!useDefaultPassword && !passwordData.current_password) {
      toast.error('Please enter your current password');
      return;
    }
    
    try {
      setChangingPassword(true);
      await authApi.changePassword({
        current_password: useDefaultPassword ? undefined : passwordData.current_password,
        new_password: passwordData.new_password,
        new_password_confirmation: passwordData.new_password_confirmation,
      });
      
      toast.success('Password changed successfully!');
      setShowPasswordModal(false);
      setUseDefaultPassword(false);
      setPasswordData({
        current_password: '',
        new_password: '',
        new_password_confirmation: '',
      });
    } catch (error: any) {
      console.error('Error changing password:', error);
      toast.error(error?.response?.data?.detail || error?.response?.data?.message || 'Failed to change password');
    } finally {
      setChangingPassword(false);
    }
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-[60vh]">
        <div className="text-center">
          <div className="inline-block animate-spin rounded-full h-12 w-12 border-4 border-gray-300 border-t-brand-light-blue"></div>
          <p className="mt-4 text-gray-600 font-semibold">Loading profile...</p>
        </div>
      </div>
    );
  }

  const userInitials = profile.name
    .split(' ')
    .map((n) => n[0])
    .join('')
    .toUpperCase()
    .slice(0, 2);

  return (
    <div className="w-full px-4 sm:px-6 lg:px-8 py-4 sm:py-6 space-y-6">
      {/* Header */}
      <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-3xl sm:text-4xl font-black text-gray-900 tracking-tight">My Profile</h1>
          <p className="text-gray-600 font-semibold mt-1">Manage your account information</p>
        </div>
        {!editing ? (
          <button
            onClick={() => setEditing(true)}
            className="btn-glass-premium flex items-center gap-2 px-6 py-3 rounded-xl font-bold text-gray-900 hover:scale-105 transition-transform"
          >
            <User className="h-5 w-5" />
            Edit Profile
          </button>
        ) : (
          <div className="flex gap-3">
            <button
              onClick={handleCancel}
              className="btn-glass-premium flex items-center gap-2 px-6 py-3 rounded-xl font-bold text-gray-900 hover:scale-105 transition-transform"
            >
              <X className="h-5 w-5" />
              Cancel
            </button>
            <button
              onClick={handleSave}
              disabled={saving}
              className="btn-glass-premium flex items-center gap-2 px-6 py-3 rounded-xl font-bold text-white bg-gradient-to-r from-[#87CEEB] to-[#5FB8E8] hover:scale-105 transition-transform disabled:opacity-50"
            >
              <Save className="h-5 w-5" />
              {saving ? 'Saving...' : 'Save Changes'}
            </button>
          </div>
        )}
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Profile Photo & Basic Info */}
        <div className="lg:col-span-1">
          <div className="glass-card-premium rounded-2xl p-6 space-y-6">
            {/* Profile Photo */}
            <div className="flex flex-col items-center">
              <div className="relative">
                {profile.profile_picture ? (
                  <div className="w-32 h-32 rounded-full overflow-hidden ring-4 ring-white/50 shadow-xl">
                    <img
                      src={profile.profile_picture}
                      alt={profile.name}
                      className="w-full h-full object-cover"
                    />
                  </div>
                ) : (
                  <div className="w-32 h-32 rounded-full bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center shadow-xl ring-4 ring-white/50">
                    <span className="font-black text-white text-3xl">{userInitials}</span>
                  </div>
                )}
                {editing && (
                  <button
                    onClick={() => fileInputRef.current?.click()}
                    disabled={uploadingPhoto}
                    aria-label="Upload profile photo"
                    className="absolute bottom-0 right-0 w-10 h-10 rounded-full bg-white shadow-lg flex items-center justify-center hover:scale-110 transition-transform border-2 border-gray-200"
                  >
                    {uploadingPhoto ? (
                      <div className="animate-spin rounded-full h-5 w-5 border-2 border-gray-300 border-t-brand-light-blue"></div>
                    ) : (
                      <Camera className="h-5 w-5 text-gray-700" />
                    )}
                  </button>
                )}
                <input
                  ref={fileInputRef}
                  id="profile-photo-upload"
                  name="profile-photo"
                  type="file"
                  accept="image/*"
                  onChange={handlePhotoUpload}
                  className="hidden"
                  aria-label="Upload profile photo"
                />
              </div>
              <h2 className="mt-4 text-xl font-black text-gray-900">{profile.name}</h2>
              <p className="text-sm text-gray-600 font-semibold capitalize">{profile.role.replace('_', ' ')}</p>
            </div>

            {/* Stats */}
            <div className="space-y-3 pt-4 border-t border-gray-200/50">
              <div className="flex items-center justify-between">
                <span className="text-sm text-gray-600 font-semibold">Documents</span>
                <span className="text-sm font-black text-gray-900">{stats.document_count}</span>
              </div>
              <div className="flex items-center justify-between">
                <span className="text-sm text-gray-600 font-semibold">Appreciations</span>
                <span className="text-sm font-black text-gray-900">{stats.appreciation_count}</span>
              </div>
              <div className="flex items-center justify-between">
                <span className="text-sm text-gray-600 font-semibold">Attendance (This Month)</span>
                <span className="text-sm font-black text-gray-900">{stats.attendance_days_this_month} days</span>
              </div>
            </div>
          </div>
        </div>

        {/* Profile Details */}
        <div className="lg:col-span-2">
          <div className="glass-card-premium rounded-2xl p-6 space-y-6">
            <h3 className="text-xl font-black text-gray-900">Personal Information</h3>

            {/* Name */}
            <div className="space-y-2">
              <label htmlFor="profile-name" className="text-sm font-bold text-gray-700 flex items-center gap-2">
                <User className="h-4 w-4" />
                Full Name
              </label>
              {editing ? (
                <input
                  id="profile-name"
                  name="name"
                  type="text"
                  value={profile.name}
                  onChange={(e) => setProfile({ ...profile, name: e.target.value })}
                  className="w-full px-4 py-3 rounded-xl border-2 border-gray-200 focus:border-brand-light-blue focus:outline-none font-semibold text-gray-900"
                  placeholder="Enter your full name"
                  autoComplete="name"
                />
              ) : (
                <div id="profile-name-display" className="w-full px-4 py-3 rounded-xl bg-gray-50 border-2 border-transparent font-semibold text-gray-900">
                  {profile.name || 'Not set'}
                </div>
              )}
            </div>

            {/* Email */}
            <div className="space-y-2">
              <label htmlFor="profile-email" className="text-sm font-bold text-gray-700 flex items-center gap-2">
                <Mail className="h-4 w-4" />
                Email Address
              </label>
              {editing ? (
                <input
                  id="profile-email"
                  name="email"
                  type="email"
                  value={profile.email}
                  onChange={(e) => setProfile({ ...profile, email: e.target.value })}
                  className="w-full px-4 py-3 rounded-xl border-2 border-gray-200 focus:border-brand-light-blue focus:outline-none font-semibold text-gray-900"
                  placeholder="Enter your email"
                  autoComplete="email"
                />
              ) : (
                <div id="profile-email-display" className="w-full px-4 py-3 rounded-xl bg-gray-50 border-2 border-transparent font-semibold text-gray-900">
                  {profile.email || 'Not set'}
                </div>
              )}
            </div>

            {/* Phone */}
            <div className="space-y-2">
              <label htmlFor="profile-phone" className="text-sm font-bold text-gray-700 flex items-center gap-2">
                <Phone className="h-4 w-4" />
                Phone Number
              </label>
              {editing ? (
                <input
                  id="profile-phone"
                  name="phone"
                  type="tel"
                  value={profile.phone}
                  onChange={(e) => setProfile({ ...profile, phone: e.target.value })}
                  className="w-full px-4 py-3 rounded-xl border-2 border-gray-200 focus:border-brand-light-blue focus:outline-none font-semibold text-gray-900"
                  placeholder="Enter your phone number"
                  autoComplete="tel"
                />
              ) : (
                <div id="profile-phone-display" className="w-full px-4 py-3 rounded-xl bg-gray-50 border-2 border-transparent font-semibold text-gray-900">
                  {profile.phone || 'Not set'}
                </div>
              )}
            </div>

            {/* Role (Read-only) */}
            <div className="space-y-2">
              <label htmlFor="profile-role" className="text-sm font-bold text-gray-700 flex items-center gap-2">
                <Shield className="h-4 w-4" />
                Employee Role
              </label>
              <div id="profile-role" className="w-full px-4 py-3 rounded-xl bg-gray-50 border-2 border-transparent font-semibold text-gray-900 capitalize">
                {profile.role.replace('_', ' ') || 'Not set'}
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Password Change Modal for Default Password Users */}
      {showPasswordModal && (
        <div className="fixed inset-0 bg-black/50 backdrop-blur-sm z-50 flex items-center justify-center p-4">
          <div className="glass-card-premium rounded-2xl p-6 sm:p-8 max-w-md w-full border-2 border-white/60 shadow-2xl">
            <div className="flex items-center justify-between mb-6">
              <div className="flex items-center gap-3">
                <div className="h-12 w-12 rounded-xl bg-gradient-to-br from-[#87CEEB] to-[#5FB8E8] flex items-center justify-center">
                  <Lock className="h-6 w-6 text-white" />
                </div>
                <div>
                  <h2 className="text-2xl font-black text-gray-900">Set Your Password</h2>
                  <p className="text-sm text-gray-600 font-semibold">Please set a secure password for your account</p>
                </div>
              </div>
              {!useDefaultPassword && (
                <button
                  onClick={() => setShowPasswordModal(false)}
                  className="text-gray-400 hover:text-gray-600 transition-colors"
                >
                  <X className="h-5 w-5" />
                </button>
              )}
            </div>

            <div className="space-y-4">
              {!useDefaultPassword && (
                <div className="space-y-2">
                  <label htmlFor="current-password" className="text-sm font-bold text-gray-700 flex items-center gap-2">
                    <Lock className="h-4 w-4" />
                    Current Password
                  </label>
                  <div className="relative">
                    <input
                      id="current-password"
                      type={showPasswords.current ? 'text' : 'password'}
                      value={passwordData.current_password}
                      onChange={(e) => setPasswordData({ ...passwordData, current_password: e.target.value })}
                      className="w-full px-4 py-3 rounded-xl border-2 border-gray-200 focus:border-brand-light-blue focus:outline-none font-semibold text-gray-900 pr-12"
                      placeholder="Enter current password"
                      autoComplete="current-password"
                    />
                    <button
                      type="button"
                      onClick={() => setShowPasswords({ ...showPasswords, current: !showPasswords.current })}
                      className="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-600"
                    >
                      {showPasswords.current ? <EyeOff className="h-5 w-5" /> : <Eye className="h-5 w-5" />}
                    </button>
                  </div>
                </div>
              )}

              <div className="space-y-2">
                <label htmlFor="new-password" className="text-sm font-bold text-gray-700 flex items-center gap-2">
                  <Lock className="h-4 w-4" />
                  New Password
                </label>
                <div className="relative">
                  <input
                    id="new-password"
                    type={showPasswords.new ? 'text' : 'password'}
                    value={passwordData.new_password}
                    onChange={(e) => setPasswordData({ ...passwordData, new_password: e.target.value })}
                    className="w-full px-4 py-3 rounded-xl border-2 border-gray-200 focus:border-brand-light-blue focus:outline-none font-semibold text-gray-900 pr-12"
                    placeholder="Enter new password (min 8 characters)"
                    autoComplete="new-password"
                  />
                  <button
                    type="button"
                    onClick={() => setShowPasswords({ ...showPasswords, new: !showPasswords.new })}
                    className="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-600"
                  >
                    {showPasswords.new ? <EyeOff className="h-5 w-5" /> : <Eye className="h-5 w-5" />}
                  </button>
                </div>
              </div>

              <div className="space-y-2">
                <label htmlFor="confirm-password" className="text-sm font-bold text-gray-700 flex items-center gap-2">
                  <Lock className="h-4 w-4" />
                  Confirm New Password
                </label>
                <div className="relative">
                  <input
                    id="confirm-password"
                    type={showPasswords.confirm ? 'text' : 'password'}
                    value={passwordData.new_password_confirmation}
                    onChange={(e) => setPasswordData({ ...passwordData, new_password_confirmation: e.target.value })}
                    className="w-full px-4 py-3 rounded-xl border-2 border-gray-200 focus:border-brand-light-blue focus:outline-none font-semibold text-gray-900 pr-12"
                    placeholder="Confirm new password"
                    autoComplete="new-password"
                  />
                  <button
                    type="button"
                    onClick={() => setShowPasswords({ ...showPasswords, confirm: !showPasswords.confirm })}
                    className="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-600"
                  >
                    {showPasswords.confirm ? <EyeOff className="h-5 w-5" /> : <Eye className="h-5 w-5" />}
                  </button>
                </div>
              </div>

              <div className="flex gap-3 pt-4">
                {!useDefaultPassword && (
                  <button
                    onClick={() => setShowPasswordModal(false)}
                    className="flex-1 px-6 py-3 rounded-xl font-bold text-gray-900 bg-gray-100 hover:bg-gray-200 transition-colors"
                  >
                    Cancel
                  </button>
                )}
                <button
                  onClick={handlePasswordChange}
                  disabled={changingPassword}
                  className="flex-1 px-6 py-3 rounded-xl font-bold text-white bg-gradient-to-r from-[#87CEEB] to-[#5FB8E8] hover:scale-105 transition-transform disabled:opacity-50 disabled:cursor-not-allowed"
                >
                  {changingPassword ? 'Changing...' : 'Change Password'}
                </button>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
