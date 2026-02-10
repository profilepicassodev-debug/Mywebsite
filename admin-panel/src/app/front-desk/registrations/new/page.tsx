'use client';

import { useState, useEffect } from 'react';
import { useRouter } from 'next/navigation';
import { useSession } from 'next-auth/react';
import { useForm, Controller } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import * as z from 'zod';
import { useQuery } from '@tanstack/react-query';
import { 
  User, Phone, Mail, Calendar, CreditCard, FileText, 
  ArrowLeft, ArrowRight, Check, Loader2 
} from 'lucide-react';
import { toast } from 'sonner';
import { membersApi, paymentsApi, enquiriesApi, registrationApi } from '@/lib/services/api.service';
import { useLocation } from '@/contexts/LocationContext';

// Form schemas
const personalInfoSchema = z.object({
  firstName: z.string().min(2, 'First name is required'),
  lastName: z.string().min(2, 'Last name is required'),
  email: z.string().email('Invalid email address'),
  phone: z.string().min(10, 'Phone number is required'),
  dateOfBirth: z.string().min(1, 'Date of birth is required'),
  gender: z.enum(['male', 'female', 'other']),
  address: z.string().min(5, 'Address is required'),
  city: z.string().min(2, 'City is required'),
  state: z.string().min(2, 'State is required'),
  zipCode: z.string().min(3, 'ZIP code is required'),
  emergencyContactName: z.string().min(2, 'Emergency contact name is required'),
  emergencyContactPhone: z.string().min(10, 'Emergency contact phone is required'),
  emergencyContactRelation: z.string().min(2, 'Relationship is required'),
});

const membershipSchema = z.object({
  membershipType: z.string().min(1, 'Membership type is required'),
  startDate: z.string().min(1, 'Start date is required'),
  paymentPlan: z.string().min(1, 'Payment plan is required'),
  amount: z.number().min(1, 'Amount is required'),
  paymentMethod: z.string().min(1, 'Payment method is required'),
  termsAccepted: z.boolean().refine(val => val === true, {
    message: 'You must accept the terms and conditions',
  }),
  fitnessJourney5Year: z.boolean().optional().default(false),
  fitnessJourneyIncludes: z.array(z.string()).optional().default([]),
  fitnessJourneyExcludes: z.array(z.string()).optional().default([]),
});

const healthInfoSchema = z.object({
  hasMedicalCondition: z.boolean().default(false),
  medicalConditions: z.string().optional(),
  medications: z.string().optional(),
  injuries: z.string().optional(),
  fitnessGoals: z.string().min(1, 'Fitness goals are required'),
  workoutFrequency: z.string().min(1, 'Workout frequency is required'),
  workoutExperience: z.string().min(1, 'Experience level is required'),
});

const formSchema = personalInfoSchema.merge(membershipSchema).merge(healthInfoSchema);

type FormData = z.infer<typeof formSchema>;

export default function NewRegistrationPage() {
  const router = useRouter();
  const { data: session, status } = useSession();
  const { selectedLocation, isSuperAdmin } = useLocation();
  const [step, setStep] = useState(1);
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [selectedFile, setSelectedFile] = useState<File | null>(null);
  const [previewUrl, setPreviewUrl] = useState<string | null>(null);
  const [aadharFile, setAadharFile] = useState<File | null>(null);
  const [aadharPreviewUrl, setAadharPreviewUrl] = useState<string | null>(null);
  const [enquiryData, setEnquiryData] = useState<any>(null);
  const [enquiryId, setEnquiryId] = useState<string | null>(null);
  
  // Names for records
  const [parentGuardianName, setParentGuardianName] = useState<string>('');
  const [counselorName, setCounselorName] = useState<string>('');
  const [frontDeskOfficerName, setFrontDeskOfficerName] = useState<string>('');

  // Get return URL from query params or default to registrations page
  const getReturnUrl = () => {
    if (typeof window !== 'undefined') {
      const params = new URLSearchParams(window.location.search);
      return params.get('return') || '/front-desk/registrations';
    }
    return '/front-desk/registrations';
  };

  // Authentication check
  useEffect(() => {
    if (status === "loading") return;
    const allowedRoles = ['front_desk', 'admin', 'super_admin', 'superadmin'];
    if (status === "unauthenticated" || !allowedRoles.includes(session?.user?.role || '')) {
      router.push("/login");
      return;
    }
  }, [session, status, router]);

  // Load enquiry data from query params if present
  useEffect(() => {
    if (typeof window !== 'undefined') {
      const params = new URLSearchParams(window.location.search);
      const enquiryParam = params.get('enquiry');
      if (enquiryParam) {
        try {
          const data = JSON.parse(decodeURIComponent(enquiryParam));
          setEnquiryData(data);
          setEnquiryId(data.enquiryId || null);
        } catch (e) {
          console.error('Failed to parse enquiry data:', e);
        }
      }
    }
  }, []);

  const {
    register,
    handleSubmit,
    control,
    watch,
    formState: { errors },
    trigger,
    setValue,
  } = useForm<FormData>({
    resolver: zodResolver(formSchema),
    defaultValues: {
      firstName: enquiryData?.firstName || '',
      lastName: enquiryData?.lastName || '',
      email: enquiryData?.email || '',
      phone: enquiryData?.phone || '',
      dateOfBirth: enquiryData?.dateOfBirth || '',
      gender: enquiryData?.gender || 'male',
      address: enquiryData?.address || '',
      zipCode: enquiryData?.pinCode || '',
      membershipType: '',
      paymentPlan: 'monthly',
      paymentMethod: 'credit_card',
      termsAccepted: false,
      hasMedicalCondition: false,
    },
  });

  // Auto-fill form when enquiry data is loaded
  useEffect(() => {
    if (enquiryData) {
      if (enquiryData.firstName) setValue('firstName', enquiryData.firstName);
      if (enquiryData.lastName) setValue('lastName', enquiryData.lastName);
      if (enquiryData.email) setValue('email', enquiryData.email);
      if (enquiryData.phone) setValue('phone', enquiryData.phone);
      if (enquiryData.dateOfBirth) setValue('dateOfBirth', enquiryData.dateOfBirth);
      if (enquiryData.gender) setValue('gender', enquiryData.gender);
      if (enquiryData.address) setValue('address', enquiryData.address);
      if (enquiryData.pinCode) setValue('zipCode', enquiryData.pinCode);
    }
  }, [enquiryData, setValue]);

  const membershipType = watch('membershipType');
  const hasMedicalCondition = watch('hasMedicalCondition');

  // Fetch membership plans dynamically
  const [membershipPlans, setMembershipPlans] = useState<any[]>([]);
  const [plansLoading, setPlansLoading] = useState(true);

  useEffect(() => {
    const fetchMembershipPlans = async () => {
      try {
        setPlansLoading(true);
        const userLocationId = session?.user?.location_id || null;
        const params = userLocationId ? { location_id: userLocationId } : {};
        
        const { registrationApi } = await import('@/lib/services/api.service');
        const plans = await registrationApi.getMembershipPlans(params);
        
        setMembershipPlans(plans || []);
      } catch (error) {
        console.error('Error fetching membership plans:', error);
        // Fallback to default plans
        setMembershipPlans([
          { id: 'silver', name: 'Silver', price: 1999, features: ['Gym Access', 'Locker Access', 'Group Classes'] },
          { id: 'gold', name: 'Gold', price: 2999, features: ['Gym Access', 'Locker', 'All Classes', '1 PT Session'] },
          { id: 'platinum', name: 'Platinum', price: 4999, features: ['24/7 Access', 'All Classes', '5 PT Sessions', 'Nutrition Plan'] },
        ]);
      } finally {
        setPlansLoading(false);
      }
    };

    if (session) {
      fetchMembershipPlans();
    }
  }, [session]);

  const handleFileChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (file) {
      setSelectedFile(file);
      setPreviewUrl(URL.createObjectURL(file));
    }
  };

  const handleAadharChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (file) {
      setAadharFile(file);
      setAadharPreviewUrl(URL.createObjectURL(file));
    }
  };

  const nextStep = async () => {
    let isValid = false;
    
    if (step === 1) {
      isValid = await trigger([
        'firstName', 'lastName', 'email', 'phone', 'dateOfBirth', 'gender',
        'address', 'city', 'state', 'zipCode',
        'emergencyContactName', 'emergencyContactPhone', 'emergencyContactRelation'
      ]);
    } else if (step === 2) {
      isValid = await trigger(['membershipType', 'startDate', 'paymentPlan', 'amount', 'paymentMethod', 'termsAccepted']);
    } else if (step === 3) {
      isValid = await trigger([
        'fitnessGoals', 'workoutFrequency', 'workoutExperience'
      ]);
    }

    if (isValid) {
      setStep(step + 1);
      window.scrollTo(0, 0);
    }
  };

  const prevStep = () => {
    setStep(step - 1);
    window.scrollTo(0, 0);
  };

  const onSubmit = async (data: FormData) => {
    // Validation for required fields (signatures removed)
    
    setIsSubmitting(true);
    try {
      // Map form data to API payload
      const payload: any = {
        first_name: data.firstName,
        last_name: data.lastName,
        full_name: `${data.firstName} ${data.lastName}`,
        email: data.email,
        phone: data.phone,
        date_of_birth: data.dateOfBirth,
        gender: data.gender,
        address: data.address,
        city: data.city,
        state: data.state,
        pin_code: data.zipCode,
        emergency_contact_name: data.emergencyContactName,
        emergency_contact_phone: data.emergencyContactPhone,
        emergency_contact_relation: data.emergencyContactRelation,
        membership_type: data.membershipType,
        membership_start: data.startDate,
        payment_plan: data.paymentPlan,
        payment_method: data.paymentMethod,
        // 5-year fitness journey (stored in members table columns + documents fallback)
        fitness_journey_5_year: data.fitnessJourney5Year || false,
        fitness_journey_includes: data.fitnessJourneyIncludes || [],
        fitness_journey_excludes: data.fitnessJourneyExcludes || [],
        fitness_goals: data.fitnessGoals,
        workout_frequency: data.workoutFrequency,
        workout_experience: data.workoutExperience,
        status: 'active',
        registered_by: session?.user?.id,
      };

      // Add medical information if provided
      if (data.hasMedicalCondition) {
        payload.medical_history = {
          medical_conditions: data.medicalConditions || '',
          medications: data.medications || '',
          injuries: data.injuries || '',
        };
      }
      
      // Add names for records
      payload.additional_details = {
        parent_guardian: {
          name: parentGuardianName || null,
        },
        counselor: {
          name: counselorName || null,
        },
        front_desk_officer: {
          name: frontDeskOfficerName || session?.user?.name || null,
        },
      };

      // Get location_id: For location admins, use session location_id; for superadmins, use selectedLocation
      const userLocationId = (session?.user as any)?.location_id || null;
      const locationId = isSuperAdmin && selectedLocation && selectedLocation !== 'all' 
        ? selectedLocation 
        : userLocationId;
      
      if (locationId) {
        payload.location_id = locationId;
      }

      // Link to enquiry if converting from enquiry
      if (enquiryId) {
        payload.enquiry_id = enquiryId;
      }

      // Initialize new member checklist automatically
      payload.new_member_checklist = [
        { id: 'bc', label: 'BC (Body Composition)', completed: false },
        { id: 'nutrition', label: 'Nutrition Counselling', completed: false },
        { id: 'workout_card', label: 'Workout Card', completed: false },
        { id: 'diet_plan', label: 'Diet Plan', completed: false },
      ];

      // Set join_date for filtering new members
      payload.join_date = data.startDate || new Date().toISOString().split('T')[0];

      // Handle file uploads if present
      if (selectedFile) {
        try {
          const base64Photo = await new Promise<string>((resolve, reject) => {
            const reader = new FileReader();
            reader.onloadend = () => resolve(reader.result as string);
            reader.onerror = reject;
            reader.readAsDataURL(selectedFile);
          });
          payload.profile_picture = base64Photo;
        } catch (photoError) {
          console.error('Error processing photo:', photoError);
          toast.warning('Photo upload failed, but continuing with registration...');
        }
      }

      if (aadharFile) {
        try {
          const base64Aadhar = await new Promise<string>((resolve, reject) => {
            const reader = new FileReader();
            reader.onloadend = () => resolve(reader.result as string);
            reader.onerror = reject;
            reader.readAsDataURL(aadharFile);
          });
          payload.id_proof = base64Aadhar;
        } catch (aadharError) {
          console.error('Error processing Aadhar:', aadharError);
          toast.warning('Aadhar upload failed, but continuing with registration...');
        }
      }

      console.log('📝 [REGISTRATION FORM] Submitting payload:', { 
        ...payload, 
        location_id: payload.location_id,
        userLocationId: (session?.user as any)?.location_id,
        selectedLocation,
        isSuperAdmin,
        userRole: session?.user?.role
      });
      
      const response = await membersApi.create(payload);
      console.log('✅ [REGISTRATION FORM] Member registered successfully:', response);
      
      const memberId = response?.id || response?.data?.id || response?._id;
      
      if (!memberId) {
        console.error('❌ [REGISTRATION FORM] No member ID in response:', response);
        throw new Error('Failed to get member ID from server response. Please check the console for details.');
      }
      
      // If converting from enquiry, update enquiry status
      if (enquiryId && memberId) {
        try {
          await enquiriesApi.update(enquiryId, {
            converted_to_member_id: memberId,
            converted_at: new Date().toISOString(),
            status: 'resolved'
          });
          console.log('✅ [REGISTRATION FORM] Enquiry converted successfully');
        } catch (error: any) {
          console.error('Failed to update enquiry:', error);
          toast.warning('Member registered but failed to update enquiry status');
        }
      }
      
      // Create payment record
      if (memberId && data.amount) {
        try {
          const paymentPayload: any = {
            member_id: memberId,
            amount: data.amount,
            payment_date: data.startDate || new Date().toISOString().split('T')[0],
            status: 'completed',
            payment_method: data.paymentMethod,
            description: `Membership registration - ${data.membershipType}`,
            membership_type: data.membershipType,
            processed_by: session?.user?.id,
          };
          
          if (locationId) {
            paymentPayload.location_id = locationId;
          }
          
          await paymentsApi.create(paymentPayload);
          console.log('✅ [REGISTRATION FORM] Payment record created successfully');
          
          // TODO: Backend should send receipt and rules PDF via email after payment creation
          // This would be handled by the backend email service
        } catch (error: any) {
          console.error('Failed to create payment record:', error);
          toast.warning('Member registered but failed to create payment record');
        }
      }
      
      toast.success('Member has been registered successfully!');
      
      // Get return URL from query params or default to registrations page
      const returnUrl = getReturnUrl();
      // Add a timestamp query param to force refresh, then navigate
      const separator = returnUrl.includes('?') ? '&' : '?';
      router.push(`${returnUrl}${separator}refresh=${Date.now()}`);
      // Also force a router refresh to ensure data is refetched
      router.refresh();
    } catch (error: any) {
      console.error('❌ [REGISTRATION FORM] Registration error:', error);
      console.error('Error details:', {
        message: error?.message,
        response: error?.response,
        status: error?.response?.status,
        statusText: error?.response?.statusText,
        data: error?.response?.data,
        stack: error?.stack,
      });
      
      let errorMessage = 'There was an error registering the member. Please try again.';
      
      if (error?.response?.data?.detail) {
        errorMessage = error.response.data.detail;
      } else if (error?.response?.data?.message) {
        errorMessage = error.response.data.message;
      } else if (error?.message) {
        errorMessage = error.message;
      } else if (error?.response?.status === 422) {
        errorMessage = 'Validation error: Please check all required fields are filled correctly.';
      } else if (error?.response?.status === 401) {
        errorMessage = 'Authentication error: Please log in again.';
        setTimeout(() => router.push('/login'), 2000);
      } else if (error?.response?.status === 403) {
        errorMessage = 'Permission denied: You do not have access to register members.';
      } else if (error?.response?.status === 500) {
        errorMessage = 'Server error: Please try again later or contact support.';
      }
      
      toast.error(errorMessage, {
        duration: 5000,
      });
    } finally {
      setIsSubmitting(false);
    }
  };

  const renderStep = () => {
    if (step === 1) {
      return (
        <div className="space-y-6">
          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">First Name *</label>
              <input
                type="text"
                {...register('firstName')}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Enter first name"
              />
              {errors.firstName && (
                <p className="mt-1 text-sm text-red-600 font-semibold">{errors.firstName.message}</p>
              )}
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Last Name *</label>
              <input
                type="text"
                {...register('lastName')}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Enter last name"
              />
              {errors.lastName && (
                <p className="mt-1 text-sm text-red-600">{errors.lastName.message}</p>
              )}
            </div>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Email *</label>
              <div className="relative">
                <Mail className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
                <input
                  type="email"
                  {...register('email')}
                  className="glass-input w-full pl-10 pr-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter email address"
                />
              </div>
              {errors.email && (
                <p className="mt-1 text-sm text-red-600">{errors.email.message}</p>
              )}
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Phone *</label>
              <div className="relative">
                <Phone className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
                <input
                  type="tel"
                  {...register('phone')}
                  className="glass-input w-full pl-10 pr-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter phone number"
                />
              </div>
              {errors.phone && (
                <p className="mt-1 text-sm text-red-600">{errors.phone.message}</p>
              )}
            </div>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Date of Birth *</label>
              <div className="relative">
                <Calendar className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
                <input
                  type="date"
                  {...register('dateOfBirth')}
                  className="glass-input w-full pl-10 pr-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              {errors.dateOfBirth && (
                <p className="mt-1 text-sm text-red-600">{errors.dateOfBirth.message}</p>
              )}
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Gender *</label>
              <Controller
                name="gender"
                control={control}
                render={({ field }) => (
                  <select {...field} className="glass-select w-full px-4 py-2.5 rounded-xl font-medium">
                    <option value="">Select gender</option>
                    <option value="male">Male</option>
                    <option value="female">Female</option>
                    <option value="other">Other</option>
                  </select>
                )}
              />
              {errors.gender && (
                <p className="mt-1 text-sm text-red-600">{errors.gender.message}</p>
              )}
            </div>
          </div>

          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Address *</label>
            <input
              type="text"
              {...register('address')}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              placeholder="Enter street address"
            />
            {errors.address && (
              <p className="mt-1 text-sm text-red-600">{errors.address.message}</p>
            )}
          </div>

          <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">City *</label>
              <input
                type="text"
                {...register('city')}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Enter city"
              />
              {errors.city && (
                <p className="mt-1 text-sm text-red-600">{errors.city.message}</p>
              )}
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">State *</label>
              <input
                type="text"
                {...register('state')}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Enter state"
              />
              {errors.state && (
                <p className="mt-1 text-sm text-red-600">{errors.state.message}</p>
              )}
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">ZIP Code *</label>
              <input
                type="text"
                {...register('zipCode')}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Enter ZIP code"
              />
              {errors.zipCode && (
                <p className="mt-1 text-sm text-red-600">{errors.zipCode.message}</p>
              )}
            </div>
          </div>

          <div className="border-t border-white/20 pt-6">
            <h3 className="text-lg font-black text-gray-900 mb-4">Emergency Contact</h3>
            <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Contact Name *</label>
                <input
                  type="text"
                  {...register('emergencyContactName')}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter contact name"
                />
                {errors.emergencyContactName && (
                  <p className="mt-1 text-sm text-red-600">{errors.emergencyContactName.message}</p>
                )}
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Contact Phone *</label>
                <input
                  type="tel"
                  {...register('emergencyContactPhone')}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter contact phone"
                />
                {errors.emergencyContactPhone && (
                  <p className="mt-1 text-sm text-red-600">{errors.emergencyContactPhone.message}</p>
                )}
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Relationship *</label>
                <input
                  type="text"
                  {...register('emergencyContactRelation')}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter relationship"
                />
                {errors.emergencyContactRelation && (
                  <p className="mt-1 text-sm text-red-600">{errors.emergencyContactRelation.message}</p>
                )}
              </div>
            </div>
          </div>

          {/* Photo Upload */}
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Photo *</label>
            <div className="flex items-center gap-4">
              <div className="flex-1">
                <input
                  type="file"
                  accept="image/*"
                  onChange={handleFileChange}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              {previewUrl && (
                <div className="w-20 h-20 rounded-lg overflow-hidden border-2 border-white/30">
                  <img src={previewUrl} alt="Photo preview" className="w-full h-full object-cover" />
                </div>
              )}
            </div>
            {!selectedFile && (
              <p className="mt-1 text-sm text-gray-900/70">Please upload a photo</p>
            )}
          </div>

          {/* Aadhar Card Upload */}
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Aadhar Card *</label>
            <div className="flex items-center gap-4">
              <div className="flex-1">
                <input
                  type="file"
                  accept="image/*,.pdf"
                  onChange={handleAadharChange}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              {aadharPreviewUrl && (
                <div className="w-20 h-20 rounded-lg overflow-hidden border-2 border-white/30">
                  <img src={aadharPreviewUrl} alt="Aadhar preview" className="w-full h-full object-cover" />
                </div>
              )}
            </div>
            {!aadharFile && (
              <p className="mt-1 text-sm text-gray-900/70">Please upload Aadhar Card (Image or PDF)</p>
            )}
          </div>
        </div>
      );
    }

    if (step === 2) {
      return (
        <div className="space-y-6">
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Membership Type *</label>
            {plansLoading ? (
              <div className="flex justify-center items-center py-12">
                <div className="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-[#87CEEB]"></div>
              </div>
            ) : membershipPlans.length === 0 ? (
              <div className="text-center py-12 glass-card-premium rounded-xl">
                <p className="text-gray-600 font-semibold">No membership plans available</p>
              </div>
            ) : (
              <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
                {membershipPlans.map((plan) => (
                  <div
                    key={plan.id}
                    onClick={() => {
                      const setValue = (control as any)._formValues;
                      setValue('membershipType', plan.id);
                      setValue('amount', plan.price);
                      trigger('membershipType');
                      trigger('amount');
                    }}
                    className={`glass-card-premium p-4 cursor-pointer transition-all ${
                      membershipType === plan.id ? 'ring-2 ring-[#87CEEB]' : ''
                    }`}
                  >
                    <h4 className="font-black text-gray-900 mb-2">{plan.name}</h4>
                    <p className="text-2xl font-black text-[#87CEEB] mb-3">₹{plan.price.toLocaleString('en-IN')}</p>
                    {plan.duration_months && plan.duration_months > 1 && (
                      <p className="text-xs font-bold text-gray-600 mb-2">{plan.duration_months} Month{plan.duration_months > 1 ? 's' : ''}</p>
                    )}
                    <ul className="space-y-1">
                      {(plan.features || []).map((feature: string, idx: number) => (
                        <li key={idx} className="text-sm font-semibold text-gray-900/70 flex items-center gap-2">
                          <Check size={14} />
                          {feature}
                        </li>
                    ))}
                  </ul>
                </div>
              ))}
            </div>
            )}
            {errors.membershipType && (
              <p className="mt-1 text-sm text-red-600">{errors.membershipType.message}</p>
            )}
          </div>

          {/* 5-Year Fitness Journey Plan Option for Platinum */}
          {membershipType && (membershipType.includes('platinum') || membershipType.includes('premium')) && (
            <div className="glass-card-premium p-4 rounded-xl border-2 border-white/60">
              <Controller
                name="fitnessJourney5Year"
                control={control}
                render={({ field }) => (
                  <div className="flex items-start gap-3">
                    <input
                      type="checkbox"
                      checked={field.value || false}
                      onChange={field.onChange}
                      className="mt-1 w-4 h-4 rounded border-white/30 bg-white/20 text-[#87CEEB] focus:ring-[#87CEEB]"
                    />
                    <div className="flex-1">
                      <label className="text-sm font-black text-gray-900 cursor-pointer">
                        5 Year's Fitness Journey Plan
                      </label>
                      <p className="text-xs text-gray-600 font-semibold mt-1">
                        Exclusive founder member plan with lifetime benefits. After 5 years, become a Platinum Member with ₹15,000/- per year for lifetime.
                      </p>
                      {field.value && (
                        <div className="mt-3">
                          <p className="text-xs text-[#87CEEB] font-black mb-3">Benefits: ₹1,000/- discount on every year renewal</p>

                          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                            <div className="bg-white/60 border border-white/40 rounded-xl p-3">
                              <p className="text-xs font-black text-gray-900 mb-2">Package Includes</p>
                              {[
                                "CrossFit",
                                "Spinning",
                                "Gym floor",
                                "Cardio",
                                "Zumba",
                                "Aerobics, Yoga",
                              ].map((item) => {
                                const selected = (watch('fitnessJourneyIncludes') || []) as string[]
                                const checked = selected.includes(item)
                                return (
                                  <label key={item} className="flex items-center gap-2 text-xs font-semibold text-gray-800 mb-1">
                                    <input
                                      type="checkbox"
                                      checked={checked}
                                      onChange={(e) => {
                                        const next = e.target.checked
                                          ? [...selected, item]
                                          : selected.filter((x) => x !== item)
                                        ;(control as any)._formValues.fitnessJourneyIncludes = next
                                        trigger('fitnessJourneyIncludes')
                                      }}
                                      className="w-4 h-4"
                                    />
                                    <span>{item}</span>
                                  </label>
                                )
                              })}
                            </div>
                            <div className="bg-white/60 border border-white/40 rounded-xl p-3">
                              <p className="text-xs font-black text-gray-900 mb-2">Package Excludes</p>
                              {[
                                "Swimming",
                                "NutriCafe",
                                "Massage",
                                "Personal Training",
                                "Aerial Yoga",
                                "Bungee Jumping",
                                "Trampoline Training",
                              ].map((item) => {
                                const selected = (watch('fitnessJourneyExcludes') || []) as string[]
                                const checked = selected.includes(item)
                                return (
                                  <label key={item} className="flex items-center gap-2 text-xs font-semibold text-gray-800 mb-1">
                                    <input
                                      type="checkbox"
                                      checked={checked}
                                      onChange={(e) => {
                                        const next = e.target.checked
                                          ? [...selected, item]
                                          : selected.filter((x) => x !== item)
                                        ;(control as any)._formValues.fitnessJourneyExcludes = next
                                        trigger('fitnessJourneyExcludes')
                                      }}
                                      className="w-4 h-4"
                                    />
                                    <span>{item}</span>
                                  </label>
                                )
                              })}
                            </div>
                          </div>

                          <div className="mt-3 text-[11px] text-gray-700 font-semibold">
                            <p>Note: This form is to be filled before taking membership and once in a lifetime.</p>
                          </div>
                        </div>
                      )}
                    </div>
                  </div>
                )}
              />
            </div>
          )}

          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Start Date *</label>
              <div className="relative">
                <Calendar className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
                <input
                  type="date"
                  {...register('startDate')}
                  className="glass-input w-full pl-10 pr-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              {errors.startDate && (
                <p className="mt-1 text-sm text-red-600">{errors.startDate.message}</p>
              )}
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Payment Plan *</label>
              <Controller
                name="paymentPlan"
                control={control}
                render={({ field }) => (
                  <select {...field} className="glass-select w-full px-4 py-2.5 rounded-xl font-medium">
                    <option value="monthly">Monthly</option>
                    <option value="quarterly">Quarterly</option>
                    <option value="yearly">Yearly</option>
                  </select>
                )}
              />
              {errors.paymentPlan && (
                <p className="mt-1 text-sm text-red-600">{errors.paymentPlan.message}</p>
              )}
            </div>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Amount *</label>
              <div className="relative">
                <CreditCard className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
                <input
                  type="number"
                  {...register('amount', { valueAsNumber: true })}
                  className="glass-input w-full pl-10 pr-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter amount"
                />
              </div>
              {errors.amount && (
                <p className="mt-1 text-sm text-red-600">{errors.amount.message}</p>
              )}
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Payment Method *</label>
              <Controller
                name="paymentMethod"
                control={control}
                render={({ field }) => (
                  <select {...field} className="glass-select w-full px-4 py-2.5 rounded-xl font-medium">
                    <option value="credit_card">Credit Card</option>
                    <option value="debit_card">Debit Card</option>
                    <option value="cash">Cash</option>
                    <option value="upi">UPI</option>
                  </select>
                )}
              />
              {errors.paymentMethod && (
                <p className="mt-1 text-sm text-red-600">{errors.paymentMethod.message}</p>
              )}
            </div>
          </div>

          <div className="flex items-start gap-3">
            <Controller
              name="termsAccepted"
              control={control}
              render={({ field }) => (
                <input
                  type="checkbox"
                  checked={field.value}
                  onChange={field.onChange}
                  className="mt-1 w-4 h-4 rounded border-white/30 bg-white/20 text-[#87CEEB] focus:ring-[#87CEEB]"
                />
              )}
            />
            <label className="text-sm font-semibold text-gray-900">
              I accept the terms and conditions *
            </label>
          </div>
          {errors.termsAccepted && (
            <p className="text-sm text-red-600">{errors.termsAccepted.message}</p>
          )}
        </div>
      );
    }

    if (step === 3) {
      return (
        <div className="space-y-6">
          <div>
            <label className="block text-sm font-bold text-gray-900 mb-2">Fitness Goals *</label>
            <textarea
              {...register('fitnessGoals')}
              rows={4}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              placeholder="Describe your fitness goals..."
            />
            {errors.fitnessGoals && (
              <p className="mt-1 text-sm text-red-600">{errors.fitnessGoals.message}</p>
            )}
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Workout Frequency *</label>
              <Controller
                name="workoutFrequency"
                control={control}
                render={({ field }) => (
                  <select {...field} className="glass-select w-full px-4 py-2.5 rounded-xl font-medium">
                    <option value="">Select frequency</option>
                    <option value="daily">Daily</option>
                    <option value="3-4_times">3-4 times per week</option>
                    <option value="1-2_times">1-2 times per week</option>
                    <option value="occasional">Occasional</option>
                  </select>
                )}
              />
              {errors.workoutFrequency && (
                <p className="mt-1 text-sm text-red-600">{errors.workoutFrequency.message}</p>
              )}
            </div>
            <div>
              <label className="block text-sm font-bold text-gray-900 mb-2">Experience Level *</label>
              <Controller
                name="workoutExperience"
                control={control}
                render={({ field }) => (
                  <select {...field} className="glass-select w-full px-4 py-2.5 rounded-xl font-medium">
                    <option value="">Select experience</option>
                    <option value="beginner">Beginner</option>
                    <option value="intermediate">Intermediate</option>
                    <option value="advanced">Advanced</option>
                  </select>
                )}
              />
              {errors.workoutExperience && (
                <p className="mt-1 text-sm text-red-600">{errors.workoutExperience.message}</p>
              )}
            </div>
          </div>

          <div className="flex items-start gap-3">
            <Controller
              name="hasMedicalCondition"
              control={control}
              render={({ field }) => (
                <input
                  type="checkbox"
                  checked={field.value}
                  onChange={field.onChange}
                  className="mt-1 w-4 h-4 rounded border-white/30 bg-white/20 text-[#87CEEB] focus:ring-[#87CEEB]"
                />
              )}
            />
            <label className="text-sm font-semibold text-gray-900">
              I have a medical condition
            </label>
          </div>

          {hasMedicalCondition && (
            <>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Medical Conditions</label>
                <textarea
                  {...register('medicalConditions')}
                  rows={3}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Describe any medical conditions..."
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Medications</label>
                <textarea
                  {...register('medications')}
                  rows={3}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="List any medications..."
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">Injuries</label>
                <textarea
                  {...register('injuries')}
                  rows={3}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Describe any injuries..."
                />
              </div>
            </>
          )}
          
          {/* Signature Section */}
          <div className="mt-6 pt-6 border-t border-white/20">
            <h3 className="text-lg font-bold text-gray-900 mb-4">Signatures</h3>
            <div className="space-y-6">
              {/* Member Name */}
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">
                  Member Name <span className="text-red-500">*</span>
                </label>
                <input
                  type="text"
                  value={`${watch('firstName') || ''} ${watch('lastName') || ''}`}
                  readOnly
                  className="w-full px-4 py-2.5 border-2 border-gray-300 rounded-xl text-sm font-medium bg-gray-50"
                />
              </div>
              
              {/* Parent/Guardian Name */}
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">
                  Parent/Guardian Name (if applicable)
                </label>
                <input
                  type="text"
                  value={parentGuardianName}
                  onChange={(e) => setParentGuardianName(e.target.value)}
                  className="w-full px-4 py-2.5 border-2 border-gray-300 rounded-xl text-sm font-medium focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB]"
                  placeholder="Enter parent/guardian name"
                />
              </div>
              
              {/* Counselor Name */}
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">
                  Counselor Name (if applicable)
                </label>
                <input
                  type="text"
                  value={counselorName}
                  onChange={(e) => setCounselorName(e.target.value)}
                  className="w-full px-4 py-2.5 border-2 border-gray-300 rounded-xl text-sm font-medium focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB]"
                  placeholder="Enter counselor name"
                />
              </div>
              
              {/* Front Desk Officer Name */}
              <div>
                <label className="block text-sm font-bold text-gray-900 mb-2">
                  Front Desk Officer Name <span className="text-red-500">*</span>
                </label>
                <input
                  type="text"
                  value={frontDeskOfficerName || session?.user?.name || ''}
                  onChange={(e) => setFrontDeskOfficerName(e.target.value)}
                  className="w-full px-4 py-2.5 border-2 border-gray-300 rounded-xl text-sm font-medium focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB]"
                  placeholder="Enter officer name"
                  required
                />
              </div>
            </div>
          </div>
        </div>
      );
    }

    return null;
  };

  return (
    <div className="space-y-6 animate-fade-in-up">
      <div className="mb-8">
        <div className="flex items-center gap-3 mb-2">
          <h1 className="text-3xl font-black text-gray-900 tracking-tight">New Member Registration</h1>
          {(session?.user as any)?.location_name && (
            <span className="px-3 py-1 rounded-xl bg-[#87CEEB]/20 border-2 border-[#87CEEB]/50 text-sm font-bold text-[#87CEEB]">
              {(session?.user as any)?.location_name}
            </span>
          )}
        </div>
        <p className="text-base text-gray-600 font-semibold">Fill in the details to register a new member</p>
      </div>
      
      <div className="max-w-4xl mx-auto">
        
        {/* Progress Bar */}
        <div className="mb-8">
          <div className="flex justify-between mb-2">
            <span className="text-sm font-bold text-gray-900">
              Step {step} of 3
            </span>
            <span className="text-sm font-bold text-gray-900">
              {Math.round((step / 3) * 100)}% Complete
            </span>
          </div>
          <div className="w-full bg-white/20 rounded-full h-2">
            <div 
              className="bg-gradient-to-r from-brand-light-blue to-brand-yellow h-2 rounded-full transition-all duration-300"
              style={{ width: `${(step / 3) * 100}%` }}
            />
          </div>
        </div>
        
        {/* Form */}
        <div className="glass-card-premium rounded-2xl border-2 border-white/60">
          <div className="p-6 border-b border-white/20">
            <div className="flex items-center space-x-3">
              <div className="stat-icon" style={{ background: 'linear-gradient(135deg, #87CEEB30 0%, #87CEEB20 100%)', border: '1px solid #87CEEB30' }}>
                {step === 1 && <User className="w-5 h-5 text-[#87CEEB]" />}
                {step === 2 && <CreditCard className="w-5 h-5 text-[#87CEEB]" />}
                {step === 3 && <FileText className="w-5 h-5 text-[#87CEEB]" />}
              </div>
              <h2 className="text-xl font-black text-gray-900">
                {step === 1 && 'Personal Information'}
                {step === 2 && 'Membership Details'}
                {step === 3 && 'Health & Fitness Information'}
              </h2>
            </div>
          </div>
          <div className="p-6">
            <form onSubmit={handleSubmit(onSubmit)}>
              {renderStep()}
              
              <div className="mt-8 pt-6 border-t border-white/20 flex justify-between">
                <button
                  type="button"
                  onClick={prevStep}
                  disabled={step === 1 || isSubmitting}
                  className="btn-glass-secondary font-bold flex items-center disabled:opacity-50 disabled:cursor-not-allowed"
                >
                  <ArrowLeft className="w-4 h-4 mr-2" />
                  Previous
                </button>
                
                {step < 3 ? (
                  <button
                    type="button"
                    onClick={nextStep}
                    disabled={isSubmitting}
                    className="btn-glass-primary font-bold flex items-center"
                  >
                    Next
                    <ArrowRight className="w-4 h-4 ml-2" />
                  </button>
                ) : (
                  <button 
                    type="submit" 
                    disabled={isSubmitting}
                    className="btn-glass-primary font-bold flex items-center disabled:opacity-50 disabled:cursor-not-allowed"
                  >
                    {isSubmitting ? (
                      <>
                        <Loader2 className="w-4 h-4 mr-2 animate-spin" />
                        Submitting...
                      </>
                    ) : (
                      <>
                        Complete Registration
                        <Check className="w-4 h-4 ml-2" />
                      </>
                    )}
                  </button>
                )}
              </div>
            </form>
          </div>
        </div>
        
        <div className="mt-6 text-center">
          <p className="text-sm font-semibold text-gray-900/70">
            Step {step} of 3 • {step === 1 ? 'Personal Information' : step === 2 ? 'Membership Details' : 'Health & Fitness'}
          </p>
        </div>
      </div>
    </div>
  );
}
