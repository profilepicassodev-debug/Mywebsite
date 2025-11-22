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
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select';
import { Switch } from '@/components/ui/switch';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Progress } from '@/components/ui/progress';
import { useToast } from '@/components/ui/use-toast';
import { format } from 'date-fns';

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
  const { toast } = useToast();
  const [step, setStep] = useState(1);
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [selectedFile, setSelectedFile] = useState<File | null>(null);
  const [previewUrl, setPreviewUrl] = useState<string | null>(null);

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

  const nextStep = async () => {
    let isValid = false;
    
    if (step === 1) {
      isValid = await trigger([
        'firstName', 'lastName', 'email', 'phone', 'dateOfBirth', 'gender',
        'address', 'city', 'state', 'zipCode', 'emergencyContactName',
        'emergencyContactPhone', 'emergencyContactRelation'
      ]);
    } else if (step === 2) {
      isValid = await trigger([
        'membershipType', 'startDate', 'paymentPlan', 'amount',
        'paymentMethod', 'termsAccepted'
      ]);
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
      
      // Simulate API call
      await new Promise(resolve => setTimeout(resolve, 2000));
      
      toast({
        title: 'Success!',
        description: 'Member registered successfully!',
      });
      
      router.push('/front-desk/registrations');
    } catch (error) {
      console.error('Error submitting form:', error);
      toast({
        title: 'Error',
        description: 'Failed to register member. Please try again.',
        variant: 'destructive',
      });
    } finally {
      setIsSubmitting(false);
    }
  };

  const renderStep = (): JSX.Element | null => {
    if (step === 1) {
      return (
          <div className="space-y-6">
            <h2 className="text-xl font-semibold">Personal Information</h2>
            
            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              <div>
                <Label htmlFor="firstName">First Name *</Label>
                <Input
                  id="firstName"
                  {...register('firstName')}
                  placeholder="John"
                />
                {errors.firstName && (
                  <p className="text-sm text-red-500 mt-1">{errors.firstName.message}</p>
                )}
              </div>
              
              <div>
                <Label htmlFor="lastName">Last Name *</Label>
                <Input
                  id="lastName"
                  {...register('lastName')}
                  placeholder="Doe"
                />
                {errors.lastName && (
                  <p className="text-sm text-red-500 mt-1">{errors.lastName.message}</p>
                )}
              </div>
              
              <div>
                <Label htmlFor="email">Email *</Label>
                <Input
                  id="email"
                  type="email"
                  {...register('email')}
                  placeholder="john@example.com"
                />
                {errors.email && (
                  <p className="text-sm text-red-500 mt-1">{errors.email.message}</p>
                )}
              </div>
              
              <div>
                <Label htmlFor="phone">Phone *</Label>
                <Input
                  id="phone"
                  type="tel"
                  {...register('phone')}
                  placeholder="+91 9876543210"
                />
                {errors.phone && (
                  <p className="text-sm text-red-500 mt-1">{errors.phone.message}</p>
                )}
              </div>
              
              <div>
                <Label htmlFor="dateOfBirth">Date of Birth *</Label>
                <Input
                  id="dateOfBirth"
                  type="date"
                  {...register('dateOfBirth')}
                />
                {errors.dateOfBirth && (
                  <p className="text-sm text-red-500 mt-1">{errors.dateOfBirth.message}</p>
                )}
              </div>
              
              <div>
                <Label>Gender *</Label>
                <Controller
                  name="gender"
                  control={control}
                  render={({ field }) => (
                    <Select onValueChange={field.onChange} value={field.value}>
                      <SelectTrigger>
                        <SelectValue placeholder="Select gender" />
                      </SelectTrigger>
                      <SelectContent>
                        <SelectItem value="male">Male</SelectItem>
                        <SelectItem value="female">Female</SelectItem>
                        <SelectItem value="other">Other</SelectItem>
                      </SelectContent>
                    </Select>
                  )}
                />
                {errors.gender && (
                  <p className="text-sm text-red-500 mt-1">{errors.gender.message}</p>
                )}
              </div>
              
              <div className="md:col-span-2">
                <Label htmlFor="address">Address *</Label>
                <Input
                  id="address"
                  {...register('address')}
                  placeholder="123 Main St"
                />
                {errors.address && (
                  <p className="text-sm text-red-500 mt-1">{errors.address.message}</p>
                )}
              </div>
              
              <div>
                <Label htmlFor="city">City *</Label>
                <Input
                  id="city"
                  {...register('city')}
                  placeholder="Mumbai"
                />
                {errors.city && (
                  <p className="text-sm text-red-500 mt-1">{errors.city.message}</p>
                )}
              </div>
              
              <div>
                <Label htmlFor="state">State *</Label>
                <Input
                  id="state"
                  {...register('state')}
                  placeholder="Maharashtra"
                />
                {errors.state && (
                  <p className="text-sm text-red-500 mt-1">{errors.state.message}</p>
                )}
              </div>
              
              <div>
                <Label htmlFor="zipCode">ZIP Code *</Label>
                <Input
                  id="zipCode"
                  {...register('zipCode')}
                  placeholder="400001"
                />
                {errors.zipCode && (
                  <p className="text-sm text-red-500 mt-1">{errors.zipCode.message}</p>
                )}
              </div>
            </div>
            
            <div className="mt-8">
              <h3 className="text-lg font-medium mb-4">Emergency Contact</h3>
              <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
                <div>
                  <Label htmlFor="emergencyContactName">Name *</Label>
                  <Input
                    id="emergencyContactName"
                    {...register('emergencyContactName')}
                    placeholder="Emergency contact name"
                  />
                  {errors.emergencyContactName && (
                    <p className="text-sm text-red-500 mt-1">
                      {errors.emergencyContactName.message}
                    </p>
                  )}
                </div>
                
                <div>
                  <Label htmlFor="emergencyContactPhone">Phone *</Label>
                  <Input
                    id="emergencyContactPhone"
                    type="tel"
                    {...register('emergencyContactPhone')}
                    placeholder="+91 9876543210"
                  />
                  {errors.emergencyContactPhone && (
                    <p className="text-sm text-red-500 mt-1">
                      {errors.emergencyContactPhone.message}
                    </p>
                  )}
                </div>
                
                <div>
                  <Label htmlFor="emergencyContactRelation">Relationship *</Label>
                  <Input
                    id="emergencyContactRelation"
                    {...register('emergencyContactRelation')}
                    placeholder="e.g., Spouse, Parent, Sibling"
                  />
                  {errors.emergencyContactRelation && (
                    <p className="text-sm text-red-500 mt-1">
                      {errors.emergencyContactRelation.message}
                    </p>
                  )}
                </div>
              </div>
            </div>
          </div>
        );
    }
    
    if (step === 2) {
      return (
          <div className="space-y-6">
            <h2 className="text-xl font-semibold">Membership Details</h2>
            
            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              <div className="md:col-span-2">
                <Label>Membership Type *</Label>
                <div className="grid grid-cols-1 md:grid-cols-3 gap-4 mt-2">
                  {membershipPlans.map((plan) => (
                    <div
                      key={plan.id}
                      className={`border rounded-lg p-4 cursor-pointer transition-all ${
                        membershipType === plan.id
                          ? 'border-blue-500 bg-blue-50 dark:bg-blue-900/20'
                          : 'border-gray-200 dark:border-gray-700 hover:border-blue-300'
                      }`}
                      onClick={() => {
                        // Update form value
                        const event = { target: { name: 'membershipType', value: plan.id } };
                        // @ts-ignore
                        register('membershipType').onChange(event);
                        
                        // Also update the amount
                        const amountEvent = { target: { name: 'amount', value: plan.price } };
                        // @ts-ignore
                        register('amount').onChange(amountEvent);
                      }}
                    >
                      <div className="flex justify-between items-start">
                        <h3 className="font-medium">{plan.name}</h3>
                        <span className="text-lg font-bold">₹{plan.price}/mo</span>
                      </div>
                      <ul className="mt-3 space-y-2 text-sm text-gray-600 dark:text-gray-400">
                        {plan.features.map((feature, i) => (
                          <li key={i} className="flex items-center">
                            <Check className="w-4 h-4 mr-2 text-green-500" />
                            {feature}
                          </li>
                        ))}
                      </ul>
                    </div>
                  ))}
                </div>
                {errors.membershipType && (
                  <p className="text-sm text-red-500 mt-1">
                    {errors.membershipType.message}
                  </p>
                )}
              </div>
              
              <div>
                <Label htmlFor="startDate">Start Date *</Label>
                <Input
                  id="startDate"
                  type="date"
                  {...register('startDate')}
                />
                {errors.startDate && (
                  <p className="text-sm text-red-500 mt-1">
                    {errors.startDate.message}
                  </p>
                )}
              </div>
              
              <div>
                <Label>Payment Plan *</Label>
                <Controller
                  name="paymentPlan"
                  control={control}
                  render={({ field }) => (
                    <Select onValueChange={field.onChange} value={field.value}>
                      <SelectTrigger>
                        <SelectValue placeholder="Select payment plan" />
                      </SelectTrigger>
                      <SelectContent>
                        <SelectItem value="monthly">Monthly</SelectItem>
                        <SelectItem value="quarterly">Quarterly (5% off)</SelectItem>
                        <SelectItem value="yearly">Yearly (15% off)</SelectItem>
                      </SelectContent>
                    </Select>
                  )}
                />
                {errors.paymentPlan && (
                  <p className="text-sm text-red-500 mt-1">
                    {errors.paymentPlan.message}
                  </p>
                )}
              </div>
              
              <div>
                <Label>Payment Method *</Label>
                <Controller
                  name="paymentMethod"
                  control={control}
                  render={({ field }) => (
                    <Select onValueChange={field.onChange} value={field.value}>
                      <SelectTrigger>
                        <SelectValue placeholder="Select payment method" />
                      </SelectTrigger>
                      <SelectContent>
                        <SelectItem value="credit_card">Credit Card</SelectItem>
                        <SelectItem value="debit_card">Debit Card</SelectItem>
                        <SelectItem value="upi">UPI</SelectItem>
                        <SelectItem value="net_banking">Net Banking</SelectItem>
                        <SelectItem value="cash">Cash</SelectItem>
                      </SelectContent>
                    </Select>
                  )}
                />
                {errors.paymentMethod && (
                  <p className="text-sm text-red-500 mt-1">
                    {errors.paymentMethod.message}
                  </p>
                )}
              </div>
              
              <div>
                <Label>Amount (₹) *</Label>
                <Input
                  type="number"
                  {...register('amount', { valueAsNumber: true })}
                  placeholder="0.00"
                  readOnly
                />
                {errors.amount && (
                  <p className="text-sm text-red-500 mt-1">
                    {errors.amount.message}
                  </p>
                )}
              </div>
              
              <div className="md:col-span-2">
                <div className="flex items-center space-x-2">
                  <Controller
                    name="termsAccepted"
                    control={control}
                    render={({ field }) => (
                      <Switch
                        id="terms"
                        checked={field.value}
                        onCheckedChange={field.onChange}
                      />
                    )}
                  />
                  <Label htmlFor="terms" className="!m-0">
                    I agree to the terms and conditions *
                  </Label>
                </div>
                {errors.termsAccepted && (
                  <p className="text-sm text-red-500 mt-1">
                    {errors.termsAccepted.message}
                  </p>
                )}
              </div>
            </div>
          </div>
        );
        
      case 3:
        return (
          <div className="space-y-6">
            <h2 className="text-xl font-semibold">Health & Fitness Information</h2>
            
            <div className="space-y-6">
              <div>
                <h3 className="text-lg font-medium mb-4">Medical Information</h3>
                <div className="space-y-4">
                  <div className="flex items-center space-x-2">
                    <Controller
                      name="hasMedicalCondition"
                      control={control}
                      render={({ field }) => (
                        <Switch
                          id="hasMedicalCondition"
                          checked={field.value}
                          onCheckedChange={field.onChange}
                        />
                      )}
                    />
                    <Label htmlFor="hasMedicalCondition" className="!m-0">
                      Do you have any medical conditions we should know about?
                    </Label>
                  </div>
                  
                  {hasMedicalCondition && (
                    <div className="space-y-4 pl-10">
                      <div>
                            <Label htmlFor="medicalConditions">Medical Conditions</Label>
                            <Input
                              id="medicalConditions"
                              {...register('medicalConditions')}
                              placeholder="e.g., Asthma, Diabetes, High Blood Pressure"
                            />
                            {errors.medicalConditions && (
                              <p className="text-sm text-red-500 mt-1">
                                {errors.medicalConditions.message}
                              </p>
                            )}
                          </div>
                          
                          <div>
                            <Label htmlFor="medications">Current Medications</Label>
                            <Input
                              id="medications"
                              {...register('medications')}
                              placeholder="List any medications you're currently taking"
                            />
                            {errors.medications && (
                              <p className="text-sm text-red-500 mt-1">
                                {errors.medications.message}
                              </p>
                            )}
                          </div>
                          
                          <div>
                            <Label htmlFor="injuries">Previous Injuries</Label>
                            <Input
                              id="injuries"
                              {...register('injuries')}
                              placeholder="List any previous injuries"
                            />
                            {errors.injuries && (
                              <p className="text-sm text-red-500 mt-1">
                                {errors.injuries.message}
                              </p>
                            )}
                          </div>
                        </div>
                      )}
                    </div>
                  </div>
                  
                  <div className="space-y-4">
                    <div>
                      <h3 className="text-lg font-medium">Fitness Goals</h3>
                      <p className="text-sm text-gray-500 dark:text-gray-400 mb-4">
                        Help us understand your fitness objectives
                      </p>
                    </div>
                    
                    <div>
                      <Label htmlFor="fitnessGoals">What are your main fitness goals? *</Label>
                      <textarea
                        id="fitnessGoals"
                        {...register('fitnessGoals')}
                        className="flex min-h-[100px] w-full rounded-md border border-input bg-background px-3 py-2 text-sm ring-offset-background placeholder:text-muted-foreground focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 disabled:cursor-not-allowed disabled:opacity-50"
                        placeholder="e.g., Lose weight, build muscle, improve endurance, train for a marathon, etc."
                      />
                      {errors.fitnessGoals && (
                        <p className="text-sm text-red-500 mt-1">
                          {errors.fitnessGoals.message}
                        </p>
                      )}
                    </div>
                    
                    <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                      <div>
                        <Label>How often do you plan to work out? *</Label>
                        <Controller
                          name="workoutFrequency"
                          control={control}
                          render={({ field }) => (
                            <Select onValueChange={field.onChange} value={field.value}>
                              <SelectTrigger>
                                <SelectValue placeholder="Select frequency" />
                              </SelectTrigger>
                              <SelectContent>
                                <SelectItem value="1-2">1-2 times per week</SelectItem>
                                <SelectItem value="3-4">3-4 times per week</SelectItem>
                                <SelectItem value="5+">5+ times per week</SelectItem>
                                <SelectItem value="daily">Daily</SelectItem>
                              </SelectContent>
                            </Select>
                          )}
                        />
                        {errors.workoutFrequency && (
                          <p className="text-sm text-red-500 mt-1">
                            {errors.workoutFrequency.message}
                          </p>
                        )}
                      </div>
                      
                      <div>
                        <Label>Your fitness experience level *</Label>
                        <Controller
                          name="workoutExperience"
                          control={control}
                          render={({ field }) => (
                            <Select onValueChange={field.onChange} value={field.value}>
                              <SelectTrigger>
                                <SelectValue placeholder="Select experience level" />
                              </SelectTrigger>
                              <SelectContent>
                                <SelectItem value="beginner">Beginner (0-6 months)</SelectItem>
                                <SelectItem value="intermediate">Intermediate (6 months - 2 years)</SelectItem>
                                <SelectItem value="advanced">Advanced (2+ years)</SelectItem>
                                <SelectItem value="athlete">Athlete</SelectItem>
                              </SelectContent>
                            </Select>
                          )}
                        />
                        {errors.workoutExperience && (
                          <p className="text-sm text-red-500 mt-1">
                            {errors.workoutExperience.message}
                          </p>
                        )}
                      </div>
                    </div>
                    
                    <div className="pt-4">
                      <Label>Upload Photo (Optional)</Label>
                      <div className="mt-2 flex items-center gap-4">
                        <div className="w-24 h-24 rounded-full border-2 border-dashed border-gray-300 dark:border-gray-600 flex items-center justify-center overflow-hidden">
                          {previewUrl ? (
                            <img
                              src={previewUrl}
                              alt="Profile preview"
                              className="w-full h-full object-cover"
                            />
                          ) : (
                            <User className="w-10 h-10 text-gray-400" />
                          )}
                        </div>
                        <div>
                          <label className="cursor-pointer">
                            <span className="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-md shadow-sm text-white bg-blue-600 hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500">
                              Choose Photo
                            </span>
                            <input
                              type="file"
                              className="hidden"
                              accept="image/*"
                              onChange={handleFileChange}
                            />
                          </label>
                          <p className="mt-1 text-xs text-gray-500">
                            {selectedFile ? selectedFile.name : 'JPG, PNG up to 5MB'}
                          </p>
                        </div>
                      </div>
                    </div>
                  </div>
                </div>
              );
              
      default:
        return null;
    }
  };

  return (
            <div className="min-h-screen bg-gray-50 dark:bg-gray-900 p-4 md:p-8">
              <div className="max-w-4xl mx-auto">
                <div className="mb-8">
                  <h1 className="text-2xl md:text-3xl font-bold">New Member Registration</h1>
                  <p className="text-gray-500 dark:text-gray-400 mt-2">
                    Fill in the details to register a new member
                  </p>
                </div>
                
                {/* Progress Bar */}
                <div className="mb-8">
                  <div className="flex justify-between mb-2">
                    <span className="text-sm font-medium">
                      Step {step} of 3
                    </span>
                    <span className="text-sm font-medium">
                      {Math.round((step / 3) * 100)}% Complete
                    </span>
                  </div>
                  <Progress value={(step / 3) * 100} className="h-2" />
                </div>
                
                {/* Form */}
                <Card>
                  <CardHeader>
                    <div className="flex items-center space-x-2">
                      <div className="p-2 rounded-full bg-blue-100 dark:bg-blue-900/30">
                        {step === 1 && <User className="w-5 h-5 text-blue-600 dark:text-blue-400" />}
                        {step === 2 && <CreditCard className="w-5 h-5 text-blue-600 dark:text-blue-400" />}
                        {step === 3 && <FileText className="w-5 h-5 text-blue-600 dark:text-blue-400" />}
                      </div>
                      <CardTitle>
                        {step === 1 && 'Personal Information'}
                        {step === 2 && 'Membership Details'}
                        {step === 3 && 'Health & Fitness Information'}
                      </CardTitle>
                    </div>
                  </CardHeader>
                  <CardContent>
                    <form onSubmit={handleSubmit(onSubmit)}>
                      {renderStep()}
                      
                      <div className="mt-8 pt-6 border-t border-gray-200 dark:border-gray-700 flex justify-between">
                        <Button
                          type="button"
                          variant="outline"
                          onClick={prevStep}
                          disabled={step === 1 || isSubmitting}
                        >
                          <ArrowLeft className="w-4 h-4 mr-2" />
                          Previous
                        </Button>
                        
                        {step < 3 ? (
                          <Button
                            type="button"
                            onClick={nextStep}
                            disabled={isSubmitting}
                          >
                            Next
                            <ArrowRight className="w-4 h-4 ml-2" />
                          </Button>
                        ) : (
                          <Button type="submit" disabled={isSubmitting}>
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
                          </Button>
                        )}
                      </div>
                    </form>
                  </CardContent>
                </Card>
                
                <div className="mt-6 text-center">
                  <p className="text-sm text-gray-500 dark:text-gray-400">
                    Step {step} of 3 • {step === 1 ? 'Personal Information' : step === 2 ? 'Membership Details' : 'Health & Fitness'}
                  </p>
                </div>
              </div>
            </div>
          );
}
