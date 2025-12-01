'use client';

import { useState } from 'react';
import { useRouter } from 'next/navigation';
import { useForm, Controller } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import * as z from 'zod';
import { 
  User, Phone, Mail, Calendar, CreditCard, FileText, 
  ArrowLeft, ArrowRight, Check, Loader2 
} from 'lucide-react';
import { toast } from 'sonner';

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
  const [step, setStep] = useState(1);
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [selectedFile, setSelectedFile] = useState<File | null>(null);
  const [previewUrl, setPreviewUrl] = useState<string | null>(null);
  const [aadharFile, setAadharFile] = useState<File | null>(null);
  const [aadharPreviewUrl, setAadharPreviewUrl] = useState<string | null>(null);

  const {
    register,
    handleSubmit,
    control,
    watch,
    formState: { errors },
    trigger,
  } = useForm<FormData>({
    resolver: zodResolver(formSchema),
    defaultValues: {
      membershipType: '',
      paymentPlan: 'monthly',
      paymentMethod: 'credit_card',
      termsAccepted: false,
      hasMedicalCondition: false,
    },
  });

  const membershipType = watch('membershipType');
  const hasMedicalCondition = watch('hasMedicalCondition');

  const membershipPlans = [
    { id: 'basic', name: 'Basic', price: 1999, features: ['Gym Access', 'Locker Access', 'Basic Classes'] },
    { id: 'standard', name: 'Standard', price: 2999, features: ['Gym Access', 'Locker', 'All Classes', '1 PT Session'] },
    { id: 'premium', name: 'Premium', price: 4999, features: ['24/7 Access', 'All Classes', '5 PT Sessions', 'Nutrition Plan'] },
  ];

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
    setIsSubmitting(true);
    try {
      // In a real app, you would submit the form data to your API
      console.log('Form data:', data);
      
      toast.success('Member has been registered successfully.');
      
      // Redirect to members list or dashboard
      router.push('/front-desk/registrations');
    } catch (error) {
      console.error('Registration error:', error);
      toast.error('There was an error registering the member. Please try again.');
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
              <label className="block text-sm font-bold text-white mb-2">First Name *</label>
              <input
                type="text"
                {...register('firstName')}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Enter first name"
              />
              {errors.firstName && (
                <p className="mt-1 text-sm text-red-400">{errors.firstName.message}</p>
              )}
            </div>
            <div>
              <label className="block text-sm font-bold text-white mb-2">Last Name *</label>
              <input
                type="text"
                {...register('lastName')}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Enter last name"
              />
              {errors.lastName && (
                <p className="mt-1 text-sm text-red-400">{errors.lastName.message}</p>
              )}
            </div>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            <div>
              <label className="block text-sm font-bold text-white mb-2">Email *</label>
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
                <p className="mt-1 text-sm text-red-400">{errors.email.message}</p>
              )}
            </div>
            <div>
              <label className="block text-sm font-bold text-white mb-2">Phone *</label>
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
                <p className="mt-1 text-sm text-red-400">{errors.phone.message}</p>
              )}
            </div>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            <div>
              <label className="block text-sm font-bold text-white mb-2">Date of Birth *</label>
              <div className="relative">
                <Calendar className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
                <input
                  type="date"
                  {...register('dateOfBirth')}
                  className="glass-input w-full pl-10 pr-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              {errors.dateOfBirth && (
                <p className="mt-1 text-sm text-red-400">{errors.dateOfBirth.message}</p>
              )}
            </div>
            <div>
              <label className="block text-sm font-bold text-white mb-2">Gender *</label>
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
                <p className="mt-1 text-sm text-red-400">{errors.gender.message}</p>
              )}
            </div>
          </div>

          <div>
            <label className="block text-sm font-bold text-white mb-2">Address *</label>
            <input
              type="text"
              {...register('address')}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              placeholder="Enter street address"
            />
            {errors.address && (
              <p className="mt-1 text-sm text-red-400">{errors.address.message}</p>
            )}
          </div>

          <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
            <div>
              <label className="block text-sm font-bold text-white mb-2">City *</label>
              <input
                type="text"
                {...register('city')}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Enter city"
              />
              {errors.city && (
                <p className="mt-1 text-sm text-red-400">{errors.city.message}</p>
              )}
            </div>
            <div>
              <label className="block text-sm font-bold text-white mb-2">State *</label>
              <input
                type="text"
                {...register('state')}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Enter state"
              />
              {errors.state && (
                <p className="mt-1 text-sm text-red-400">{errors.state.message}</p>
              )}
            </div>
            <div>
              <label className="block text-sm font-bold text-white mb-2">ZIP Code *</label>
              <input
                type="text"
                {...register('zipCode')}
                className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                placeholder="Enter ZIP code"
              />
              {errors.zipCode && (
                <p className="mt-1 text-sm text-red-400">{errors.zipCode.message}</p>
              )}
            </div>
          </div>

          <div className="border-t border-white/20 pt-6">
            <h3 className="text-lg font-black text-white mb-4">Emergency Contact</h3>
            <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
              <div>
                <label className="block text-sm font-bold text-white mb-2">Contact Name *</label>
                <input
                  type="text"
                  {...register('emergencyContactName')}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter contact name"
                />
                {errors.emergencyContactName && (
                  <p className="mt-1 text-sm text-red-400">{errors.emergencyContactName.message}</p>
                )}
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Contact Phone *</label>
                <input
                  type="tel"
                  {...register('emergencyContactPhone')}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter contact phone"
                />
                {errors.emergencyContactPhone && (
                  <p className="mt-1 text-sm text-red-400">{errors.emergencyContactPhone.message}</p>
                )}
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Relationship *</label>
                <input
                  type="text"
                  {...register('emergencyContactRelation')}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Enter relationship"
                />
                {errors.emergencyContactRelation && (
                  <p className="mt-1 text-sm text-red-400">{errors.emergencyContactRelation.message}</p>
                )}
              </div>
            </div>
          </div>

          {/* Photo Upload */}
          <div>
            <label className="block text-sm font-bold text-white mb-2">Photo *</label>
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
              <p className="mt-1 text-sm text-white/70">Please upload a photo</p>
            )}
          </div>

          {/* Aadhar Card Upload */}
          <div>
            <label className="block text-sm font-bold text-white mb-2">Aadhar Card *</label>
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
              <p className="mt-1 text-sm text-white/70">Please upload Aadhar Card (Image or PDF)</p>
            )}
          </div>
        </div>
      );
    }

    if (step === 2) {
      return (
        <div className="space-y-6">
          <div>
            <label className="block text-sm font-bold text-white mb-2">Membership Type *</label>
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
                  <h4 className="font-black text-white mb-2">{plan.name}</h4>
                  <p className="text-2xl font-black text-[#87CEEB] mb-3">₹{plan.price}</p>
                  <ul className="space-y-1">
                    {plan.features.map((feature, idx) => (
                      <li key={idx} className="text-sm font-semibold text-white/70 flex items-center gap-2">
                        <Check size={14} />
                        {feature}
                      </li>
                    ))}
                  </ul>
                </div>
              ))}
            </div>
            {errors.membershipType && (
              <p className="mt-1 text-sm text-red-400">{errors.membershipType.message}</p>
            )}
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            <div>
              <label className="block text-sm font-bold text-white mb-2">Start Date *</label>
              <div className="relative">
                <Calendar className="absolute left-3 top-1/2 transform -translate-y-1/2 text-gray-400" size={18} />
                <input
                  type="date"
                  {...register('startDate')}
                  className="glass-input w-full pl-10 pr-4 py-2.5 rounded-xl font-medium"
                />
              </div>
              {errors.startDate && (
                <p className="mt-1 text-sm text-red-400">{errors.startDate.message}</p>
              )}
            </div>
            <div>
              <label className="block text-sm font-bold text-white mb-2">Payment Plan *</label>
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
                <p className="mt-1 text-sm text-red-400">{errors.paymentPlan.message}</p>
              )}
            </div>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            <div>
              <label className="block text-sm font-bold text-white mb-2">Amount *</label>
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
                <p className="mt-1 text-sm text-red-400">{errors.amount.message}</p>
              )}
            </div>
            <div>
              <label className="block text-sm font-bold text-white mb-2">Payment Method *</label>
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
                <p className="mt-1 text-sm text-red-400">{errors.paymentMethod.message}</p>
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
            <label className="text-sm font-semibold text-white">
              I accept the terms and conditions *
            </label>
          </div>
          {errors.termsAccepted && (
            <p className="text-sm text-red-400">{errors.termsAccepted.message}</p>
          )}
        </div>
      );
    }

    if (step === 3) {
      return (
        <div className="space-y-6">
          <div>
            <label className="block text-sm font-bold text-white mb-2">Fitness Goals *</label>
            <textarea
              {...register('fitnessGoals')}
              rows={4}
              className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
              placeholder="Describe your fitness goals..."
            />
            {errors.fitnessGoals && (
              <p className="mt-1 text-sm text-red-400">{errors.fitnessGoals.message}</p>
            )}
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            <div>
              <label className="block text-sm font-bold text-white mb-2">Workout Frequency *</label>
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
                <p className="mt-1 text-sm text-red-400">{errors.workoutFrequency.message}</p>
              )}
            </div>
            <div>
              <label className="block text-sm font-bold text-white mb-2">Experience Level *</label>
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
                <p className="mt-1 text-sm text-red-400">{errors.workoutExperience.message}</p>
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
            <label className="text-sm font-semibold text-white">
              I have a medical condition
            </label>
          </div>

          {hasMedicalCondition && (
            <>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Medical Conditions</label>
                <textarea
                  {...register('medicalConditions')}
                  rows={3}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Describe any medical conditions..."
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Medications</label>
                <textarea
                  {...register('medications')}
                  rows={3}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="List any medications..."
                />
              </div>
              <div>
                <label className="block text-sm font-bold text-white mb-2">Injuries</label>
                <textarea
                  {...register('injuries')}
                  rows={3}
                  className="glass-input w-full px-4 py-2.5 rounded-xl font-medium"
                  placeholder="Describe any injuries..."
                />
              </div>
            </>
          )}
        </div>
      );
    }

    return null;
  };

  return (
    <div className="glass-container-premium p-4 md:p-8">
      <div className="max-w-4xl mx-auto">
        <div className="mb-8">
          <h1 className="text-3xl font-bold text-white">New Member Registration</h1>
          <p className="text-base text-white/70 mt-2">
            Fill in the details to register a new member
          </p>
        </div>
        
        {/* Progress Bar */}
        <div className="mb-8">
          <div className="flex justify-between mb-2">
            <span className="text-sm font-bold text-white">
              Step {step} of 3
            </span>
            <span className="text-sm font-bold text-white">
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
        <div className="glass-card-premium">
          <div className="p-6 border-b border-white/20">
            <div className="flex items-center space-x-3">
              <div className="stat-icon">
                {step === 1 && <User className="w-5 h-5 text-[#87CEEB]" />}
                {step === 2 && <CreditCard className="w-5 h-5 text-[#87CEEB]" />}
                {step === 3 && <FileText className="w-5 h-5 text-[#87CEEB]" />}
              </div>
              <h2 className="text-xl font-semibold text-white">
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
          <p className="text-sm font-semibold text-white/70">
            Step {step} of 3 • {step === 1 ? 'Personal Information' : step === 2 ? 'Membership Details' : 'Health & Fitness'}
          </p>
        </div>
      </div>
    </div>
  );
}
