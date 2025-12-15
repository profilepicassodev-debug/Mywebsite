'use client';

import { useState, useRef } from 'react';
import { useRouter, useSearchParams } from 'next/navigation';
import { useSession } from 'next-auth/react';
import Image from 'next/image';
import { toast } from 'sonner';
import { enquiriesApi } from '@/lib/services/api.service';
import { 
  User, Phone, Mail, MapPin, Calendar, Heart, Activity,
  Scale, Target, Megaphone, Pill, FileText, 
  Save, X, Printer, ChevronDown, ChevronUp, AlertTriangle
} from 'lucide-react';

interface EnquiryFormData {
  // Personal Information
  srNo: string;
  date: string;
  firstName: string;
  middleName: string;
  surname: string;
  address: string;
  pinCode: string;
  contactDetails: string;
  email: string;
  dateOfBirth: string;
  occupation: string;
  maritalStatus: 'married' | 'single';
  gender: 'male' | 'female';
  height: string;
  weight: string;
  bmi: string;
  
  // Workout History
  workoutFrequency: 'one_to_three' | 'more_than_three' | 'no_workout';
  monthsNotWorkedOut: string;
  
  // Current Membership
  currentMember: 'no' | 'planning' | 'yes';
  currentClubName: string;
  
  // Fitness Goals
  fitnessGoals: {
    gainMuscle: boolean;
    toneUp: boolean;
    improveFitness: boolean;
    loseWeight: boolean;
  };
  otherFitnessGoal: string;
  
  // Source
  source: {
    newspaper: boolean;
    hoarding: boolean;
    online: boolean;
    googleSearch: boolean;
    telemarketing: boolean;
    referredByMember: boolean;
    referredByStaff: boolean;
    other: boolean;
  };
  telemarketingDetails: string;
  referredByMemberName: string;
  referredByStaffName: string;
  otherSourceDetails: string;
  
  // Medical Information
  medications: string;
  ailments: string;
  
  // Medical History - Physical Activity Questions (PAR-Q)
  parQ: {
    doctorHeartCondition: { year1: boolean; year2: boolean; year3: boolean };
    chestPainActivity: { year1: boolean; year2: boolean; year3: boolean };
    chestPainPastMonth: { year1: boolean; year2: boolean; year3: boolean };
    dizziness: { year1: boolean; year2: boolean; year3: boolean };
    boneJointProblem: { year1: boolean; year2: boolean; year3: boolean };
  };
  exercisedBefore: boolean;
  purposeOfJoining: string;
  
  // Health History Form
  healthHistory: {
    heartProblems: { year1Yes: boolean; year1No: boolean; year2Yes: boolean; year2No: boolean; year3Yes: boolean; year3No: boolean };
    bloodPressure: { year1Yes: boolean; year1No: boolean; year2Yes: boolean; year2No: boolean; year3Yes: boolean; year3No: boolean };
    diabetes: { year1Yes: boolean; year1No: boolean; year2Yes: boolean; year2No: boolean; year3Yes: boolean; year3No: boolean };
    chronicIllness: { year1Yes: boolean; year1No: boolean; year2Yes: boolean; year2No: boolean; year3Yes: boolean; year3No: boolean };
    recentSurgery: { year1Yes: boolean; year1No: boolean; year2Yes: boolean; year2No: boolean; year3Yes: boolean; year3No: boolean };
    pregnancy: { year1Yes: boolean; year1No: boolean; year2Yes: boolean; year2No: boolean; year3Yes: boolean; year3No: boolean };
    thyroid: { year1Yes: boolean; year1No: boolean; year2Yes: boolean; year2No: boolean; year3Yes: boolean; year3No: boolean };
    pcod: { year1Yes: boolean; year1No: boolean; year2Yes: boolean; year2No: boolean; year3Yes: boolean; year3No: boolean };
    cholesterol: { year1Yes: boolean; year1No: boolean; year2Yes: boolean; year2No: boolean; year3Yes: boolean; year3No: boolean };
    hernia: { year1Yes: boolean; year1No: boolean; year2Yes: boolean; year2No: boolean; year3Yes: boolean; year3No: boolean };
    cancer: { year1Yes: boolean; year1No: boolean; year2Yes: boolean; year2No: boolean; year3Yes: boolean; year3No: boolean };
    corona: { year1Yes: boolean; year1No: boolean; year2Yes: boolean; year2No: boolean; year3Yes: boolean; year3No: boolean };
  };
  vaccinationFirst: boolean;
  vaccinationSecond: boolean;
  vaccinationBooster: boolean;
  habits: string;
  otherMedicalConditions: string;
  
  // Services Interested
  servicesInterested: string[];
  
  // Consent
  consentGiven: boolean;
  
  // Signatures
  attendantName: string;
}

const initialFormData: EnquiryFormData = {
  srNo: '',
  date: new Date().toISOString().split('T')[0],
  firstName: '',
  middleName: '',
  surname: '',
  address: '',
  pinCode: '',
  contactDetails: '',
  email: '',
  dateOfBirth: '',
  occupation: '',
  maritalStatus: 'single',
  gender: 'male',
  height: '',
  weight: '',
  bmi: '',
  workoutFrequency: 'no_workout',
  monthsNotWorkedOut: '',
  currentMember: 'no',
  currentClubName: '',
  fitnessGoals: {
    gainMuscle: false,
    toneUp: false,
    improveFitness: false,
    loseWeight: false,
  },
  otherFitnessGoal: '',
  source: {
    newspaper: false,
    hoarding: false,
    online: false,
    googleSearch: false,
    telemarketing: false,
    referredByMember: false,
    referredByStaff: false,
    other: false,
  },
  telemarketingDetails: '',
  referredByMemberName: '',
  referredByStaffName: '',
  otherSourceDetails: '',
  medications: '',
  ailments: '',
  parQ: {
    doctorHeartCondition: { year1: false, year2: false, year3: false },
    chestPainActivity: { year1: false, year2: false, year3: false },
    chestPainPastMonth: { year1: false, year2: false, year3: false },
    dizziness: { year1: false, year2: false, year3: false },
    boneJointProblem: { year1: false, year2: false, year3: false },
  },
  exercisedBefore: false,
  purposeOfJoining: '',
  healthHistory: {
    heartProblems: { year1Yes: false, year1No: false, year2Yes: false, year2No: false, year3Yes: false, year3No: false },
    bloodPressure: { year1Yes: false, year1No: false, year2Yes: false, year2No: false, year3Yes: false, year3No: false },
    diabetes: { year1Yes: false, year1No: false, year2Yes: false, year2No: false, year3Yes: false, year3No: false },
    chronicIllness: { year1Yes: false, year1No: false, year2Yes: false, year2No: false, year3Yes: false, year3No: false },
    recentSurgery: { year1Yes: false, year1No: false, year2Yes: false, year2No: false, year3Yes: false, year3No: false },
    pregnancy: { year1Yes: false, year1No: false, year2Yes: false, year2No: false, year3Yes: false, year3No: false },
    thyroid: { year1Yes: false, year1No: false, year2Yes: false, year2No: false, year3Yes: false, year3No: false },
    pcod: { year1Yes: false, year1No: false, year2Yes: false, year2No: false, year3Yes: false, year3No: false },
    cholesterol: { year1Yes: false, year1No: false, year2Yes: false, year2No: false, year3Yes: false, year3No: false },
    hernia: { year1Yes: false, year1No: false, year2Yes: false, year2No: false, year3Yes: false, year3No: false },
    cancer: { year1Yes: false, year1No: false, year2Yes: false, year2No: false, year3Yes: false, year3No: false },
    corona: { year1Yes: false, year1No: false, year2Yes: false, year2No: false, year3Yes: false, year3No: false },
  },
  vaccinationFirst: false,
  vaccinationSecond: false,
  vaccinationBooster: false,
  habits: '',
  otherMedicalConditions: '',
  servicesInterested: [],
  consentGiven: false,
  attendantName: '',
};

export default function NewEnquiryPage() {
  const router = useRouter();
  const { data: session } = useSession();
  
  // Get return URL from query params or default to enquiries page
  const getReturnUrl = () => {
    if (typeof window !== 'undefined') {
      const params = new URLSearchParams(window.location.search);
      return params.get('return') || '/admin/enquiries';
    }
    return '/admin/enquiries';
  };
  const [formData, setFormData] = useState<EnquiryFormData>(initialFormData);
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [showMedicalHistory, setShowMedicalHistory] = useState(true);
  const [showDisclaimer, setShowDisclaimer] = useState(false);
  const formRef = useRef<HTMLDivElement>(null);

  const handleChange = (e: React.ChangeEvent<HTMLInputElement | HTMLTextAreaElement | HTMLSelectElement>) => {
    const { name, value, type } = e.target;
    if (type === 'checkbox') {
      const checked = (e.target as HTMLInputElement).checked;
      setFormData(prev => ({ ...prev, [name]: checked }));
    } else {
      setFormData(prev => ({ ...prev, [name]: value }));
    }
  };

  const handleNestedChange = (section: string, field: string, value: any) => {
    setFormData(prev => ({
      ...prev,
      [section]: {
        ...(prev as any)[section],
        [field]: value,
      },
    }));
  };

  const handleHealthHistoryChange = (condition: string, field: string, value: boolean) => {
    setFormData(prev => ({
      ...prev,
      healthHistory: {
        ...prev.healthHistory,
        [condition]: {
          ...(prev.healthHistory as any)[condition],
          [field]: value,
        },
      },
    }));
  };

  const calculateBMI = () => {
    const heightCm = parseFloat(formData.height);
    const weightKg = parseFloat(formData.weight);
    if (heightCm && weightKg) {
      const heightM = heightCm / 100;
      const bmi = (weightKg / (heightM * heightM)).toFixed(1);
      setFormData(prev => ({ ...prev, bmi }));
    }
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    
    if (!formData.consentGiven) {
      toast.error('Please accept the consent to proceed');
      return;
    }

    setIsSubmitting(true);
    try {
      const fullName = `${formData.firstName} ${formData.middleName} ${formData.surname}`.trim();
      
      const payload = {
        name: fullName,
        first_name: formData.firstName,
        middle_name: formData.middleName,
        surname: formData.surname,
        email: formData.email,
        phone: formData.contactDetails,
        address: formData.address,
        pin_code: formData.pinCode,
        date_of_birth: formData.dateOfBirth || null,
        occupation: formData.occupation,
        gender: formData.gender,
        marital_status: formData.maritalStatus,
        height: formData.height ? parseFloat(formData.height) : null,
        weight: formData.weight ? parseFloat(formData.weight) : null,
        bmi: formData.bmi ? parseFloat(formData.bmi) : null,
        
        // Workout history
        workout_frequency: formData.workoutFrequency,
        months_not_worked_out: formData.monthsNotWorkedOut ? parseInt(formData.monthsNotWorkedOut) : null,
        
        // Current membership
        current_member_status: formData.currentMember,
        current_club_name: formData.currentClubName || null,
        
        // Fitness goals
        fitness_goals: formData.fitnessGoals,
        other_fitness_goal: formData.otherFitnessGoal || null,
        
        // Source
        enquiry_source: formData.source,
        telemarketing_details: formData.telemarketingDetails || null,
        referred_by_member: formData.referredByMemberName || null,
        referred_by_staff: formData.referredByStaffName || null,
        other_source_details: formData.otherSourceDetails || null,
        
        // Medical
        medications: formData.medications || null,
        ailments: formData.ailments || null,
        
        // PAR-Q
        par_q_responses: formData.parQ,
        exercised_before: formData.exercisedBefore,
        purpose_of_joining: formData.purposeOfJoining || null,
        
        // Health history
        health_history: formData.healthHistory,
        vaccination_first: formData.vaccinationFirst,
        vaccination_second: formData.vaccinationSecond,
        vaccination_booster: formData.vaccinationBooster,
        habits: formData.habits || null,
        other_medical_conditions: formData.otherMedicalConditions || null,
        
        // Services
        services_interested: formData.servicesInterested,
        
        // Consent & Meta
        consent_given: formData.consentGiven,
        attendant_name: formData.attendantName || session?.user?.name,
        
        // Type and status
        type: 'walkin',
        enquiry_type: 'walkin',
        status: 'new',
        source: 'in_person',
        priority: 'medium',
        
        // Add location_id from session
        location_id: (session?.user as any)?.location_id || null,
        
        // Store complete form data as sample
        form_data: formData,
      };

      await enquiriesApi.create(payload);
      toast.success('Enquiry submitted successfully!');
      
      // Get return URL from query params or default to enquiries page
      const returnUrl = getReturnUrl();
      router.push(returnUrl);
    } catch (error: any) {
      console.error('Error submitting enquiry:', error);
      toast.error(error?.response?.data?.message || 'Failed to submit enquiry');
    } finally {
      setIsSubmitting(false);
    }
  };

  const handlePrint = () => {
    window.print();
  };

  const hasParQYes = Object.values(formData.parQ).some(q => q.year1 || q.year2 || q.year3);

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 via-blue-50 to-indigo-50 print:bg-white print:min-h-0">
      {/* Header Actions */}
      <div className="sticky top-0 z-10 bg-white/80 backdrop-blur-lg border-b border-gray-200 px-6 py-4 print:hidden">
        <div className="flex items-center justify-between max-w-5xl mx-auto">
          <div>
            <h1 className="text-2xl font-black text-gray-900 tracking-tight">Enquiry Form</h1>
            <p className="text-sm text-gray-600 font-medium">Fill in the enquiry form for new visitor</p>
          </div>
          <div className="flex items-center gap-3">
            <button
              type="button"
              onClick={handlePrint}
              className="flex items-center gap-2 px-4 py-2.5 bg-gray-100 hover:bg-gray-200 text-gray-700 rounded-xl font-semibold transition-all"
            >
              <Printer className="w-4 h-4" />
              Print
            </button>
            <button
              type="button"
              onClick={() => router.push(getReturnUrl())}
              className="flex items-center gap-2 px-4 py-2.5 bg-gray-100 hover:bg-gray-200 text-gray-700 rounded-xl font-semibold transition-all"
            >
              <X className="w-4 h-4" />
              Cancel
            </button>
          </div>
        </div>
      </div>

      <div ref={formRef} className="max-w-5xl mx-auto p-6 print:p-0 print:max-w-full print:mx-0">
        <form onSubmit={handleSubmit} className="space-y-6">
          {/* Form Header with Logo */}
          <div className="bg-white rounded-2xl shadow-xl border border-gray-100 overflow-hidden">
            {/* Gym Header */}
            <div className="p-6 border-b border-gray-200 bg-gradient-to-r from-blue-50 to-indigo-50">
              <div className="flex items-start justify-between">
                <div className="flex items-start gap-4">
                  <div className="text-left">
                    <h2 className="text-xl font-bold text-gray-900">The XL Gym</h2>
                    <p className="text-xs text-gray-500 italic">by the gym</p>
                    <p className="text-sm text-gray-600 mt-2">Kisan Chowk, Market Yard, South Shivaji Nagar 2, Sangli 416 416</p>
                    <p className="text-sm text-gray-600">E-mail: thexlgym@gmail.com</p>
                  </div>
                </div>
                <div className="flex flex-col items-center gap-2">
                  <div className="relative w-24 h-24">
                    <Image
                      src="/TheXlGymlogo.png"
                      alt="TheXL Gym Logo"
                      fill
                      className="object-contain"
                    />
                  </div>
                  <p className="text-xs font-bold text-gray-900">theXL gym®</p>
                </div>
              </div>
            </div>

            {/* Form Title */}
            <div className="bg-gradient-to-r from-[#1a365d] to-[#2563eb] px-8 py-4 text-center">
              <h2 className="text-xl font-bold text-white tracking-wide">ENQUIRY FORM</h2>
            </div>

            {/* Intro Text */}
            <div className="p-6 bg-gray-50 border-b border-gray-200">
              <p className="text-sm text-gray-600 italic">
                In order to provide you the best service, please fill the following details
              </p>
              <div className="flex justify-end gap-8 mt-4">
                <div className="flex items-center gap-2">
                  <span className="text-sm font-medium text-gray-600">Sr. No.:</span>
                  <input
                    type="text"
                    name="srNo"
                    value={formData.srNo}
                    onChange={handleChange}
                    className="w-24 px-3 py-1.5 border-b-2 border-gray-300 focus:border-blue-500 outline-none text-sm bg-transparent"
                    placeholder="Auto"
                  />
                </div>
                <div className="flex items-center gap-2">
                  <span className="text-sm font-medium text-gray-600">Date:</span>
                  <input
                    type="date"
                    name="date"
                    value={formData.date}
                    onChange={handleChange}
                    className="px-3 py-1.5 border border-gray-300 rounded-lg text-sm"
                  />
                </div>
              </div>
            </div>

            {/* Personal Information */}
            <div className="p-6 space-y-4">
              <h3 className="text-sm font-bold text-gray-700 uppercase tracking-wide flex items-center gap-2 pb-2 border-b border-gray-200">
                <User className="w-4 h-4 text-blue-600" />
                Personal Information
              </h3>

              {/* Name Fields */}
              <div className="grid grid-cols-3 gap-4">
                <div>
                  <label className="text-xs font-medium text-gray-500">First Name *</label>
                  <input
                    type="text"
                    name="firstName"
                    value={formData.firstName}
                    onChange={handleChange}
                    required
                    className="w-full mt-1 px-4 py-2.5 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                    placeholder="First Name"
                  />
                </div>
                <div>
                  <label className="text-xs font-medium text-gray-500">Middle Name</label>
                  <input
                    type="text"
                    name="middleName"
                    value={formData.middleName}
                    onChange={handleChange}
                    className="w-full mt-1 px-4 py-2.5 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                    placeholder="Middle Name"
                  />
                </div>
                <div>
                  <label className="text-xs font-medium text-gray-500">Surname *</label>
                  <input
                    type="text"
                    name="surname"
                    value={formData.surname}
                    onChange={handleChange}
                    required
                    className="w-full mt-1 px-4 py-2.5 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                    placeholder="Surname"
                  />
                </div>
              </div>

              {/* Address */}
              <div>
                <label className="text-xs font-medium text-gray-500">Address for Correspondence</label>
                <div className="flex gap-4 mt-1">
                  <input
                    type="text"
                    name="address"
                    value={formData.address}
                    onChange={handleChange}
                    className="flex-1 px-4 py-2.5 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                    placeholder="Complete address"
                  />
                  <input
                    type="text"
                    name="pinCode"
                    value={formData.pinCode}
                    onChange={handleChange}
                    className="w-28 px-4 py-2.5 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                    placeholder="Pin"
                  />
                </div>
              </div>

              {/* Contact & Email */}
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="text-xs font-medium text-gray-500">Contact Details *</label>
                  <input
                    type="tel"
                    name="contactDetails"
                    value={formData.contactDetails}
                    onChange={handleChange}
                    required
                    className="w-full mt-1 px-4 py-2.5 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                    placeholder="Phone number"
                  />
                </div>
                <div>
                  <label className="text-xs font-medium text-gray-500">Email Address</label>
                  <input
                    type="email"
                    name="email"
                    value={formData.email}
                    onChange={handleChange}
                    className="w-full mt-1 px-4 py-2.5 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                    placeholder="Email"
                  />
                </div>
              </div>

              {/* DOB, Occupation */}
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="text-xs font-medium text-gray-500">Date of Birth</label>
                  <input
                    type="date"
                    name="dateOfBirth"
                    value={formData.dateOfBirth}
                    onChange={handleChange}
                    className="w-full mt-1 px-4 py-2.5 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                  />
                </div>
                <div>
                  <label className="text-xs font-medium text-gray-500">Occupation</label>
                  <input
                    type="text"
                    name="occupation"
                    value={formData.occupation}
                    onChange={handleChange}
                    className="w-full mt-1 px-4 py-2.5 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                    placeholder="Occupation"
                  />
                </div>
              </div>

              {/* Marital Status, Gender */}
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <label className="text-xs font-medium text-gray-500">Marital Status</label>
                  <div className="flex gap-6 mt-2">
                    <label className="flex items-center gap-2 cursor-pointer">
                      <input
                        type="radio"
                        name="maritalStatus"
                        value="married"
                        checked={formData.maritalStatus === 'married'}
                        onChange={handleChange}
                        className="w-4 h-4 text-blue-600"
                      />
                      <span className="text-sm">Married</span>
                    </label>
                    <label className="flex items-center gap-2 cursor-pointer">
                      <input
                        type="radio"
                        name="maritalStatus"
                        value="single"
                        checked={formData.maritalStatus === 'single'}
                        onChange={handleChange}
                        className="w-4 h-4 text-blue-600"
                      />
                      <span className="text-sm">Unmarried</span>
                    </label>
                  </div>
                </div>
                <div>
                  <label className="text-xs font-medium text-gray-500">Gender</label>
                  <div className="flex gap-6 mt-2">
                    <label className="flex items-center gap-2 cursor-pointer">
                      <input
                        type="radio"
                        name="gender"
                        value="male"
                        checked={formData.gender === 'male'}
                        onChange={handleChange}
                        className="w-4 h-4 text-blue-600"
                      />
                      <span className="text-sm">Male</span>
                    </label>
                    <label className="flex items-center gap-2 cursor-pointer">
                      <input
                        type="radio"
                        name="gender"
                        value="female"
                        checked={formData.gender === 'female'}
                        onChange={handleChange}
                        className="w-4 h-4 text-blue-600"
                      />
                      <span className="text-sm">Female</span>
                    </label>
                  </div>
                </div>
              </div>

              {/* Height, Weight, BMI */}
              <div className="grid grid-cols-3 gap-4">
                <div>
                  <label className="text-xs font-medium text-gray-500">Height (cm)</label>
                  <input
                    type="number"
                    name="height"
                    value={formData.height}
                    onChange={handleChange}
                    onBlur={calculateBMI}
                    className="w-full mt-1 px-4 py-2.5 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                    placeholder="Height"
                  />
                </div>
                <div>
                  <label className="text-xs font-medium text-gray-500">Weight (kg)</label>
                  <input
                    type="number"
                    name="weight"
                    value={formData.weight}
                    onChange={handleChange}
                    onBlur={calculateBMI}
                    className="w-full mt-1 px-4 py-2.5 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                    placeholder="Weight"
                  />
                </div>
                <div>
                  <label className="text-xs font-medium text-gray-500">BMI</label>
                  <input
                    type="text"
                    name="bmi"
                    value={formData.bmi}
                    readOnly
                    className="w-full mt-1 px-4 py-2.5 border border-gray-200 bg-gray-50 rounded-xl text-gray-600"
                    placeholder="Auto calculated"
                  />
                </div>
              </div>
            </div>

            {/* Workout History Section */}
            <div className="p-6 bg-gray-50 space-y-4">
              <h3 className="text-sm font-bold text-gray-700 uppercase tracking-wide flex items-center gap-2 pb-2 border-b border-gray-200">
                <Activity className="w-4 h-4 text-green-600" />
                Workout History
              </h3>

              <div className="space-y-3">
                <p className="text-sm font-medium text-gray-700">• How often do you workout?</p>
                <div className="ml-6 space-y-2">
                  <label className="flex items-center gap-3 cursor-pointer">
                    <input
                      type="radio"
                      name="workoutFrequency"
                      value="one_to_three"
                      checked={formData.workoutFrequency === 'one_to_three'}
                      onChange={handleChange}
                      className="w-4 h-4 text-blue-600"
                    />
                    <span className="text-sm">1-3 days per week</span>
                  </label>
                  <label className="flex items-center gap-3 cursor-pointer">
                    <input
                      type="radio"
                      name="workoutFrequency"
                      value="more_than_three"
                      checked={formData.workoutFrequency === 'more_than_three'}
                      onChange={handleChange}
                      className="w-4 h-4 text-blue-600"
                    />
                    <span className="text-sm">More than 3 days per week</span>
                  </label>
                  <div className="flex items-center gap-3">
                    <label className="flex items-center gap-3 cursor-pointer">
                      <input
                        type="radio"
                        name="workoutFrequency"
                        value="no_workout"
                        checked={formData.workoutFrequency === 'no_workout'}
                        onChange={handleChange}
                        className="w-4 h-4 text-blue-600"
                      />
                      <span className="text-sm">No I have not worked out from last</span>
                    </label>
                    <input
                      type="number"
                      name="monthsNotWorkedOut"
                      value={formData.monthsNotWorkedOut}
                      onChange={handleChange}
                      disabled={formData.workoutFrequency !== 'no_workout'}
                      className="w-20 px-3 py-1 border border-gray-300 rounded-lg text-sm disabled:bg-gray-100"
                      placeholder="months"
                    />
                  </div>
                </div>
              </div>

              <div className="space-y-3">
                <p className="text-sm font-medium text-gray-700">• Currently, are you a member of any health club?</p>
                <div className="ml-6 space-y-2">
                  <label className="flex items-center gap-3 cursor-pointer">
                    <input
                      type="radio"
                      name="currentMember"
                      value="no"
                      checked={formData.currentMember === 'no'}
                      onChange={handleChange}
                      className="w-4 h-4 text-blue-600"
                    />
                    <span className="text-sm">No, but I plan to join a health club soon</span>
                  </label>
                  <div className="flex items-center gap-3">
                    <label className="flex items-center gap-3 cursor-pointer">
                      <input
                        type="radio"
                        name="currentMember"
                        value="yes"
                        checked={formData.currentMember === 'yes'}
                        onChange={handleChange}
                        className="w-4 h-4 text-blue-600"
                      />
                      <span className="text-sm">Yes, I am a member of</span>
                    </label>
                    <input
                      type="text"
                      name="currentClubName"
                      value={formData.currentClubName}
                      onChange={handleChange}
                      disabled={formData.currentMember !== 'yes'}
                      className="flex-1 max-w-xs px-3 py-1 border border-gray-300 rounded-lg text-sm disabled:bg-gray-100"
                      placeholder="Club name"
                    />
                  </div>
                </div>
              </div>
            </div>

            {/* Fitness Goals Section */}
            <div className="p-6 space-y-4">
              <h3 className="text-sm font-bold text-gray-700 uppercase tracking-wide flex items-center gap-2 pb-2 border-b border-gray-200">
                <Target className="w-4 h-4 text-purple-600" />
                Fitness Goals
              </h3>

              <div className="space-y-3">
                <p className="text-sm font-medium text-gray-700">• What is your prime fitness goal?</p>
                <div className="ml-6 grid grid-cols-2 gap-2">
                  {[
                    { key: 'gainMuscle', label: 'Gain muscle' },
                    { key: 'toneUp', label: 'Tone up' },
                    { key: 'improveFitness', label: 'Improve fitness' },
                    { key: 'loseWeight', label: 'Lose weight' },
                  ].map(goal => (
                    <label key={goal.key} className="flex items-center gap-3 cursor-pointer p-2 rounded-lg hover:bg-gray-50">
                      <input
                        type="checkbox"
                        checked={(formData.fitnessGoals as any)[goal.key]}
                        onChange={(e) => handleNestedChange('fitnessGoals', goal.key, e.target.checked)}
                        className="w-4 h-4 text-blue-600 rounded"
                      />
                      <span className="text-sm">{goal.label}</span>
                    </label>
                  ))}
                </div>
                <div className="ml-6 flex items-center gap-2">
                  <span className="text-sm">Any other Fitness goal:</span>
                  <input
                    type="text"
                    name="otherFitnessGoal"
                    value={formData.otherFitnessGoal}
                    onChange={handleChange}
                    className="flex-1 px-3 py-1.5 border border-gray-300 rounded-lg text-sm"
                    placeholder="Specify other goals"
                  />
                </div>
              </div>
            </div>

            {/* Source Section */}
            <div className="p-6 bg-gray-50 space-y-4">
              <h3 className="text-sm font-bold text-gray-700 uppercase tracking-wide flex items-center gap-2 pb-2 border-b border-gray-200">
                <Megaphone className="w-4 h-4 text-orange-600" />
                How did you come to know about us?
              </h3>

              <div className="grid grid-cols-2 gap-3">
                <div className="space-y-2">
                  <label className="flex items-center gap-3 cursor-pointer p-2 rounded-lg hover:bg-white">
                    <input
                      type="checkbox"
                      checked={formData.source.newspaper}
                      onChange={(e) => handleNestedChange('source', 'newspaper', e.target.checked)}
                      className="w-4 h-4 text-blue-600 rounded"
                    />
                    <span className="text-sm">Advertising: Newspaper</span>
                  </label>
                  <label className="flex items-center gap-3 cursor-pointer p-2 rounded-lg hover:bg-white">
                    <input
                      type="checkbox"
                      checked={formData.source.hoarding}
                      onChange={(e) => handleNestedChange('source', 'hoarding', e.target.checked)}
                      className="w-4 h-4 text-blue-600 rounded"
                    />
                    <span className="text-sm">Hoarding</span>
                  </label>
                  <label className="flex items-center gap-3 cursor-pointer p-2 rounded-lg hover:bg-white">
                    <input
                      type="checkbox"
                      checked={formData.source.online}
                      onChange={(e) => handleNestedChange('source', 'online', e.target.checked)}
                      className="w-4 h-4 text-blue-600 rounded"
                    />
                    <span className="text-sm">Online</span>
                  </label>
                  <label className="flex items-center gap-3 cursor-pointer p-2 rounded-lg hover:bg-white">
                    <input
                      type="checkbox"
                      checked={formData.source.googleSearch}
                      onChange={(e) => handleNestedChange('source', 'googleSearch', e.target.checked)}
                      className="w-4 h-4 text-blue-600 rounded"
                    />
                    <span className="text-sm">Google Search</span>
                  </label>
                </div>
                <div className="space-y-2">
                  <div className="flex items-center gap-2 p-2">
                    <input
                      type="checkbox"
                      checked={formData.source.telemarketing}
                      onChange={(e) => handleNestedChange('source', 'telemarketing', e.target.checked)}
                      className="w-4 h-4 text-blue-600 rounded"
                    />
                    <span className="text-sm">Tele-marketing</span>
                    <input
                      type="text"
                      name="telemarketingDetails"
                      value={formData.telemarketingDetails}
                      onChange={handleChange}
                      disabled={!formData.source.telemarketing}
                      className="flex-1 px-2 py-1 border border-gray-300 rounded text-sm disabled:bg-gray-100"
                    />
                  </div>
                  <div className="flex items-center gap-2 p-2">
                    <input
                      type="checkbox"
                      checked={formData.source.referredByMember}
                      onChange={(e) => handleNestedChange('source', 'referredByMember', e.target.checked)}
                      className="w-4 h-4 text-blue-600 rounded"
                    />
                    <span className="text-sm">Referred by (Member)</span>
                    <input
                      type="text"
                      name="referredByMemberName"
                      value={formData.referredByMemberName}
                      onChange={handleChange}
                      disabled={!formData.source.referredByMember}
                      className="flex-1 px-2 py-1 border border-gray-300 rounded text-sm disabled:bg-gray-100"
                    />
                  </div>
                  <div className="flex items-center gap-2 p-2">
                    <input
                      type="checkbox"
                      checked={formData.source.referredByStaff}
                      onChange={(e) => handleNestedChange('source', 'referredByStaff', e.target.checked)}
                      className="w-4 h-4 text-blue-600 rounded"
                    />
                    <span className="text-sm">Referred by Staff</span>
                    <input
                      type="text"
                      name="referredByStaffName"
                      value={formData.referredByStaffName}
                      onChange={handleChange}
                      disabled={!formData.source.referredByStaff}
                      className="flex-1 px-2 py-1 border border-gray-300 rounded text-sm disabled:bg-gray-100"
                    />
                  </div>
                  <div className="flex items-center gap-2 p-2">
                    <input
                      type="checkbox"
                      checked={formData.source.other}
                      onChange={(e) => handleNestedChange('source', 'other', e.target.checked)}
                      className="w-4 h-4 text-blue-600 rounded"
                    />
                    <span className="text-sm">Any other source</span>
                    <input
                      type="text"
                      name="otherSourceDetails"
                      value={formData.otherSourceDetails}
                      onChange={handleChange}
                      disabled={!formData.source.other}
                      className="flex-1 px-2 py-1 border border-gray-300 rounded text-sm disabled:bg-gray-100"
                    />
                  </div>
                </div>
              </div>
            </div>

            {/* Medical Information */}
            <div className="p-6 space-y-4">
              <h3 className="text-sm font-bold text-gray-700 uppercase tracking-wide flex items-center gap-2 pb-2 border-b border-gray-200">
                <Pill className="w-4 h-4 text-red-600" />
                Medical Information
              </h3>

              <div>
                <label className="text-sm text-gray-600">• Are you taking any medications or drugs? If so, please list medication, dose and reason</label>
                <textarea
                  name="medications"
                  value={formData.medications}
                  onChange={handleChange}
                  rows={2}
                  className="w-full mt-2 px-4 py-2.5 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none resize-none"
                  placeholder="List any medications..."
                />
              </div>

              <div>
                <label className="text-sm text-gray-600">• Any other ailments please specify</label>
                <textarea
                  name="ailments"
                  value={formData.ailments}
                  onChange={handleChange}
                  rows={2}
                  className="w-full mt-2 px-4 py-2.5 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none resize-none"
                  placeholder="List any ailments..."
                />
              </div>
            </div>

            {/* Medical History Section (Collapsible) */}
            <div className="border-t border-gray-200">
              <button
                type="button"
                onClick={() => setShowMedicalHistory(!showMedicalHistory)}
                className="w-full p-6 flex items-center justify-between bg-red-50 hover:bg-red-100 transition-colors"
              >
                <h3 className="text-sm font-bold text-red-700 uppercase tracking-wide flex items-center gap-2">
                  <Heart className="w-4 h-4" />
                  Medical History
                </h3>
                {showMedicalHistory ? <ChevronUp className="w-5 h-5 text-red-600" /> : <ChevronDown className="w-5 h-5 text-red-600" />}
              </button>

              {showMedicalHistory && (
                <div className="p-6 bg-red-50/50 space-y-6">
                  <p className="text-xs text-gray-500 italic">
                    This information is confidential. This history will not be shared with anyone without your written consent but if the XL gym is required to disclose information by any statute or by any court or any Govt. Agency the above condition shall not be applicable.
                  </p>

                  {/* Exercised Before */}
                  <div className="flex items-center gap-6">
                    <span className="text-sm">• Did you engage in physical exercise before?</span>
                    <div className="flex gap-4">
                      <label className="flex items-center gap-2">
                        <input
                          type="radio"
                          checked={formData.exercisedBefore === true}
                          onChange={() => setFormData(prev => ({ ...prev, exercisedBefore: true }))}
                          className="w-4 h-4 text-blue-600"
                        />
                        <span className="text-sm">YES</span>
                      </label>
                      <label className="flex items-center gap-2">
                        <input
                          type="radio"
                          checked={formData.exercisedBefore === false}
                          onChange={() => setFormData(prev => ({ ...prev, exercisedBefore: false }))}
                          className="w-4 h-4 text-blue-600"
                        />
                        <span className="text-sm">NO</span>
                      </label>
                    </div>
                  </div>

                  {/* Purpose of Joining */}
                  <div className="flex items-center gap-4">
                    <span className="text-sm">• What is the purpose of joining gym?</span>
                    <input
                      type="text"
                      name="purposeOfJoining"
                      value={formData.purposeOfJoining}
                      onChange={handleChange}
                      className="flex-1 px-3 py-2 border border-gray-300 rounded-lg text-sm"
                      placeholder="Your purpose..."
                    />
                  </div>

                  {/* PAR-Q Questions */}
                  <div className="bg-white rounded-xl p-4 border border-red-200">
                    <div className="grid grid-cols-4 gap-2 text-xs font-medium text-gray-600 mb-3 text-center">
                      <div></div>
                      <div>1st Year<br/><span className="text-[10px]">YES / NO</span></div>
                      <div>2nd Year<br/><span className="text-[10px]">YES / NO</span></div>
                      <div>3rd Year<br/><span className="text-[10px]">YES / NO</span></div>
                    </div>

                    {[
                      { key: 'doctorHeartCondition', label: '1. Has your doctor said that you have a heart condition and you should only do activity recommended by a doctor' },
                      { key: 'chestPainActivity', label: '2. Do you experience chest pain when you do physical activity?' },
                      { key: 'chestPainPastMonth', label: '3. Have you had chest pain while doing physical activity in past 1 month?' },
                      { key: 'dizziness', label: '4. Do you experience unconsciousness or loss of balance due to dizziness?' },
                      { key: 'boneJointProblem', label: '5. Do you have bone or joint problem (e.g. Back, Knee or hip) that could become worse when doing physical activity?' },
                    ].map(question => (
                      <div key={question.key} className="grid grid-cols-4 gap-2 py-2 border-b border-gray-100 items-center">
                        <div className="text-xs text-gray-700">{question.label}</div>
                        {['year1', 'year2', 'year3'].map(year => (
                          <div key={year} className="flex justify-center gap-2">
                            <input
                              type="checkbox"
                              checked={(formData.parQ as any)[question.key][year]}
                              onChange={(e) => {
                                const newParQ = { ...formData.parQ };
                                (newParQ as any)[question.key][year] = e.target.checked;
                                setFormData(prev => ({ ...prev, parQ: newParQ }));
                              }}
                              className="w-4 h-4 text-red-600 rounded"
                            />
                          </div>
                        ))}
                      </div>
                    ))}
                  </div>

                  {/* Warning Message */}
                  {hasParQYes && (
                    <div className="flex items-start gap-3 p-4 bg-amber-50 rounded-xl border border-amber-200">
                      <AlertTriangle className="w-5 h-5 text-amber-600 flex-shrink-0 mt-0.5" />
                      <div>
                        <p className="text-sm font-medium text-amber-800">If you answered yes to any question</p>
                        <p className="text-xs text-amber-700 mt-1">You will have to get a clearance letter from your doctor before you begin an exercise program.</p>
                      </div>
                    </div>
                  )}

                  {/* Health History Form */}
                  <div className="bg-white rounded-xl p-4 border border-red-200">
                    <h4 className="text-sm font-bold text-gray-700 mb-4">HEALTH HISTORY FORM</h4>
                    <p className="text-xs text-gray-500 mb-3">DO YOU NOW OR HAVE YOU HAD IN THE PAST</p>

                    <div className="grid grid-cols-4 gap-2 text-xs font-medium text-gray-600 mb-3 text-center">
                      <div></div>
                      <div>1st Year<br/><span className="text-[10px]">YES / NO</span></div>
                      <div>2nd Year<br/><span className="text-[10px]">YES / NO</span></div>
                      <div>3rd Year<br/><span className="text-[10px]">YES / NO</span></div>
                    </div>

                    {[
                      { key: 'heartProblems', label: '1. History of heart problems.' },
                      { key: 'bloodPressure', label: '2. Increased blood pressure.' },
                      { key: 'diabetes', label: '3. Diabetes.' },
                      { key: 'chronicIllness', label: '4. Any chronic illness or condition.' },
                      { key: 'recentSurgery', label: '5. Recent surgery.' },
                      { key: 'pregnancy', label: '6. Pregnancy.' },
                      { key: 'thyroid', label: '7. Thyroid condition.' },
                      { key: 'pcod', label: '8. P.C.O.D.' },
                      { key: 'cholesterol', label: '9. Increased blood cholesterol.' },
                      { key: 'hernia', label: '10. Hernia.' },
                      { key: 'cancer', label: '11. Do you deal with any cancer disease.' },
                      { key: 'corona', label: '12. Corona.' },
                    ].map(condition => (
                      <div key={condition.key} className="grid grid-cols-4 gap-2 py-2 border-b border-gray-100 items-center">
                        <div className="text-xs text-gray-700">{condition.label}</div>
                        {['year1', 'year2', 'year3'].map(year => (
                          <div key={year} className="flex justify-center gap-2">
                            <label className="flex items-center gap-1 text-[10px]">
                              <input
                                type="checkbox"
                                checked={(formData.healthHistory as any)[condition.key][`${year}Yes`]}
                                onChange={(e) => handleHealthHistoryChange(condition.key, `${year}Yes`, e.target.checked)}
                                className="w-3 h-3 text-green-600 rounded"
                              />
                              Y
                            </label>
                            <label className="flex items-center gap-1 text-[10px]">
                              <input
                                type="checkbox"
                                checked={(formData.healthHistory as any)[condition.key][`${year}No`]}
                                onChange={(e) => handleHealthHistoryChange(condition.key, `${year}No`, e.target.checked)}
                                className="w-3 h-3 text-red-600 rounded"
                              />
                              N
                            </label>
                          </div>
                        ))}
                      </div>
                    ))}

                    {/* Vaccination */}
                    <div className="mt-4 flex items-center gap-4">
                      <span className="text-xs text-gray-700">13. Vaccination Details:</span>
                      <label className="flex items-center gap-1 text-xs">
                        <input
                          type="checkbox"
                          checked={formData.vaccinationFirst}
                          onChange={(e) => setFormData(prev => ({ ...prev, vaccinationFirst: e.target.checked }))}
                          className="w-3 h-3 rounded"
                        />
                        1st
                      </label>
                      <label className="flex items-center gap-1 text-xs">
                        <input
                          type="checkbox"
                          checked={formData.vaccinationSecond}
                          onChange={(e) => setFormData(prev => ({ ...prev, vaccinationSecond: e.target.checked }))}
                          className="w-3 h-3 rounded"
                        />
                        2nd
                      </label>
                      <label className="flex items-center gap-1 text-xs">
                        <input
                          type="checkbox"
                          checked={formData.vaccinationBooster}
                          onChange={(e) => setFormData(prev => ({ ...prev, vaccinationBooster: e.target.checked }))}
                          className="w-3 h-3 rounded"
                        />
                        Booster
                      </label>
                    </div>

                    {/* Habits */}
                    <div className="mt-4 flex items-center gap-2">
                      <span className="text-xs text-gray-700">14. Any Habits:</span>
                      <input
                        type="text"
                        name="habits"
                        value={formData.habits}
                        onChange={handleChange}
                        className="flex-1 px-3 py-1.5 border border-gray-300 rounded-lg text-sm"
                        placeholder="Smoking, drinking, etc."
                      />
                    </div>

                    {/* Other Medical Conditions */}
                    <div className="mt-4">
                      <span className="text-xs text-gray-700">Do you have any other medical conditions that should be known, If Yes:</span>
                      <textarea
                        name="otherMedicalConditions"
                        value={formData.otherMedicalConditions}
                        onChange={handleChange}
                        rows={2}
                        className="w-full mt-2 px-3 py-2 border border-gray-300 rounded-lg text-sm resize-none"
                        placeholder="Please specify..."
                      />
                    </div>
                  </div>
                </div>
              )}
            </div>

            {/* Consent Section */}
            <div className="p-6 space-y-4">
              <div className="p-4 bg-blue-50 rounded-xl border border-blue-200">
                <p className="text-sm text-gray-700">
                  The aforesaid information is true and correct. I allow you to contact me by email, SMS, calls or through any other means for any promotion, offer, scheme and service.
                </p>
                <label className="flex items-center gap-3 mt-4 cursor-pointer">
                  <input
                    type="checkbox"
                    name="consentGiven"
                    checked={formData.consentGiven}
                    onChange={handleChange}
                    className="w-5 h-5 text-blue-600 rounded"
                    required
                  />
                  <span className="text-sm font-medium text-blue-800">I agree to the above statement</span>
                </label>
              </div>

              {/* Signatures */}
              <div className="flex justify-between items-end pt-4 border-t border-gray-200">
                <div>
                  <span className="text-sm text-gray-600">Attendant's Name:</span>
                  <input
                    type="text"
                    name="attendantName"
                    value={formData.attendantName}
                    onChange={handleChange}
                    className="ml-2 px-3 py-1.5 border border-gray-300 rounded-lg text-sm"
                    placeholder={session?.user?.name || 'Staff name'}
                  />
                </div>
                <div className="text-center">
                  <div className="w-48 h-12 border-b-2 border-gray-400 mb-1"></div>
                  <span className="text-sm text-gray-600">Signature</span>
                </div>
                <div className="text-center">
                  <div className="w-48 h-12 border-b-2 border-gray-400 mb-1"></div>
                  <span className="text-sm text-gray-600">Name</span>
                </div>
              </div>
            </div>

            {/* Disclaimer Toggle */}
            <div className="border-t border-gray-200">
              <button
                type="button"
                onClick={() => setShowDisclaimer(!showDisclaimer)}
                className="w-full p-4 flex items-center justify-between bg-gray-50 hover:bg-gray-100 transition-colors"
              >
                <span className="text-sm font-medium text-gray-700 flex items-center gap-2">
                  <FileText className="w-4 h-4" />
                  View Full Consent - Disclaimer
                </span>
                {showDisclaimer ? <ChevronUp className="w-5 h-5" /> : <ChevronDown className="w-5 h-5" />}
              </button>

              {showDisclaimer && (
                <div className="p-6 bg-gray-50 max-h-96 overflow-y-auto">
                  <h4 className="font-bold text-gray-800 mb-4">Consent - Disclaimer</h4>
                  <div className="text-xs text-gray-600 space-y-2">
                    <p><strong>A.</strong> I do hereby give my consent to participate in the physical fitness exercise/program/package conducted at the XL gym club/studios;</p>
                    <p><strong>1.</strong> I know and have been informed about the benefits of exercise, which include increased work capacity, improved cardiovascular efficiency, increased muscular strength, flexibility, power and endurance...</p>
                    <p><strong>2.</strong> Exercise may include aerobic activities (treadmill, walking, running, bicycle riding, rowing machine exercises, group aerobic activity, swimming and other aerobic activities)...</p>
                    <p><strong>3.</strong> I understand that a program of regular exercise for the heart, lungs, muscles and joints, has many benefits associated with it...</p>
                    <p>... (Full disclaimer text continues)</p>
                  </div>
                </div>
              )}
            </div>

            {/* Submit Button */}
            <div className="p-6 bg-gradient-to-r from-blue-600 to-indigo-600 print:hidden">
              <button
                type="submit"
                disabled={isSubmitting || !formData.consentGiven}
                className="w-full flex items-center justify-center gap-3 py-4 bg-white text-blue-600 rounded-xl font-bold text-lg hover:bg-blue-50 transition-all disabled:opacity-50 disabled:cursor-not-allowed shadow-lg"
              >
                {isSubmitting ? (
                  <>
                    <div className="w-5 h-5 border-2 border-blue-600 border-t-transparent rounded-full animate-spin"></div>
                    Submitting Enquiry...
                  </>
                ) : (
                  <>
                    <Save className="w-5 h-5" />
                    Submit Enquiry
                  </>
                )}
              </button>
            </div>
          </div>
        </form>
      </div>

      {/* Print Styles */}
      <style jsx global>{`
        @media print {
          @page {
            size: A4;
            margin: 0.5cm;
          }
          
          html, body {
            background: white !important;
            height: auto !important;
            overflow: visible !important;
            -webkit-print-color-adjust: exact;
            print-color-adjust: exact;
          }
          
          /* Ensure main container is scrollable */
          body > div {
            height: auto !important;
            overflow: visible !important;
            min-height: auto !important;
          }
          
          /* Hide non-printable elements */
          .print\\:hidden {
            display: none !important;
          }
          
          /* Show form content */
          .print\\:shadow-none {
            box-shadow: none !important;
          }
          
          .print\\:border {
            border: 1px solid #333 !important;
          }
          
          .print\\:p-0 {
            padding: 0 !important;
          }
          
          /* Remove sticky positioning for print */
          [class*="sticky"] {
            position: static !important;
          }
          
          /* Ensure form sections can flow across pages */
          form {
            page-break-inside: auto;
            overflow: visible !important;
            height: auto !important;
          }
          
          /* Allow page breaks within sections if needed */
          .p-6 {
            page-break-inside: auto;
            break-inside: auto;
          }
          
          /* Ensure all containers allow content flow */
          div {
            page-break-inside: auto;
            overflow: visible !important;
          }
          
          /* Print all content */
          * {
            -webkit-print-color-adjust: exact;
            print-color-adjust: exact;
          }
          
          /* Remove background gradients for print */
          .bg-gradient-to-br,
          .bg-gradient-to-r {
            background: white !important;
          }
          
          /* Remove max-height restrictions */
          [class*="max-h"] {
            max-height: none !important;
          }
          
          /* Ensure overflow is visible */
          [class*="overflow"] {
            overflow: visible !important;
          }
        }
      `}</style>
    </div>
  );
}
