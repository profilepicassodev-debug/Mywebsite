'use client';

import React, { useState, useRef, useEffect } from 'react';
import { useRouter, useSearchParams } from 'next/navigation';
import { useSession } from 'next-auth/react';
import Image from 'next/image';
import { toast } from 'sonner';
import { membersApi, paymentsApi, enquiriesApi } from '@/lib/services/api.service';
import { compressProfilePicture, compressImage } from '@/lib/utils/imageCompression';
import { generateMemberIdentifiers } from '@/lib/utils/memberIdGenerator';
import { 
  User, Phone, Mail, MapPin, Calendar, Heart, Shield, 
  Camera, FileText, CheckSquare, Users, Dumbbell, 
  Utensils, Waves, Sparkles, Save, X, Printer
} from 'lucide-react';
import SignaturePad from '@/components/signature/SignaturePad';

interface MemberFormData {
  // Membership Type
  membershipType: 'gold' | 'platinum' | 'diamond' | '';
  
  // Personal Information
  srNo: string;
  membershipId: string;
  fullName: string;
  address: string;
  pinCode: string;
  phone: string;
  mobile: string;
  email: string;
  dateOfBirth: string;
  occupation: string;
  instaId: string;
  maritalStatus: 'single' | 'married';
  anniversary: string;
  gender: 'male' | 'female' | 'other';
  photo: File | null;
  
  // Membership Details
  membershipDuration1From: string;
  membershipDuration1To: string;
  membershipDuration2From: string;
  membershipDuration2To: string;
  membershipDuration3From: string;
  membershipDuration3To: string;
  
  // Emergency Contact
  emergencyName: string;
  emergencyContact1: string;
  emergencyRelation1: string;
  emergencyContact2: string;
  emergencyRelation2: string;
  
  // Physician Details
  physicianName: string;
  physicianPhone: string;
  
  // Package Includes (checkboxes) - Based on membership type
  packageInitialFormalities: boolean;
  packageInbodyMeasurement: boolean;
  packageNutritionCounselling: boolean;
  packageCardPlanning: boolean;
  packageGymAccesses: boolean;
  packageCrossFitTraining: boolean;
  packageSpiviTraining: boolean;
  packageNutritionPlan: boolean;
  packageReassessment: boolean;
  
  // Legacy Package Includes (keep for backward compatibility)
  packageGymActivity: boolean;
  packageCrossFit: boolean;
  packageKickBoxing: boolean;
  packageSpeedLadder: boolean;
  
  // VIP Locker Section
  vipLockerTshirt: boolean;
  vipLockerKits: boolean;
  vipLockerWaterBottle: boolean;
  vipLockerAllocated: string; // Locker number
  
  // Interested In (checkboxes)
  interestedPT: boolean;
  interestedMassage: boolean;
  interestedNutricafe: boolean;
  interestedSwimming: boolean;
  interestedAerialYoga: boolean;
  
  // References
  reference1Name: string;
  reference1Contact: string;
  reference2Name: string;
  reference2Contact: string;
  
  // Terms Accepted
  termsAccepted: boolean;
  disclaimerAccepted: boolean;
  memberSignature: string;
  signatureDate: string;
  
  // Medical History - PAR-Q
  exercisedBefore: boolean;
  purposeOfJoining: string;
  parQHeartCondition: { year1: boolean; year2: boolean; year3: boolean };
  parQChestPainActivity: { year1: boolean; year2: boolean; year3: boolean };
  parQChestPainPastMonth: { year1: boolean; year2: boolean; year3: boolean };
  parQDizziness: { year1: boolean; year2: boolean; year3: boolean };
  parQBoneJointProblem: { year1: boolean; year2: boolean; year3: boolean };
  
  // Health History
  healthHistoryHeartProblems: { year1: boolean; year2: boolean; year3: boolean };
  healthHistoryBloodPressure: { year1: boolean; year2: boolean; year3: boolean };
  healthHistoryDiabetes: { year1: boolean; year2: boolean; year3: boolean };
  healthHistoryChronicIllness: { year1: boolean; year2: boolean; year3: boolean };
  healthHistoryRecentSurgery: { year1: boolean; year2: boolean; year3: boolean };
  healthHistoryPregnancy: { year1: boolean; year2: boolean; year3: boolean };
  healthHistoryThyroid: { year1: boolean; year2: boolean; year3: boolean };
  healthHistoryPCOD: { year1: boolean; year2: boolean; year3: boolean };
  healthHistoryCholesterol: { year1: boolean; year2: boolean; year3: boolean };
  healthHistoryHernia: { year1: boolean; year2: boolean; year3: boolean };
  healthHistoryCancer: { year1: boolean; year2: boolean; year3: boolean };
  healthHistoryCorona: { year1: boolean; year2: boolean; year3: boolean };
  vaccinationFirst: boolean;
  vaccinationSecond: boolean;
  vaccinationBooster: boolean;
  habits: string;
  otherMedicalConditions: string;
  
  // Consent-Disclaimer
  consentAccepted: boolean;
  
  // Service-Specific Consents
  massageConsentAccepted: boolean;
  massageExcludedAreas: string;
  ptConsentAccepted: boolean;
  ptDailyTraining: boolean;
  swimmingConsentAccepted: boolean;
  swimmingSkinAllergy: boolean;
  nutricafeConsentAccepted: boolean;
  
  // Additional Terms
  declarationAccepted: boolean;
  serviceDetails: string;
  feesAmount: string;
  feesPaidDate: string;
  courseDetails: string;
  receiptNumber: string;
  balanceAmount: string;
  balanceDate: string;
  parentGuardianSignature: string;
  parentGuardianName: string;
  counselorSignature: string;
  counselorName: string;
  frontDeskOfficerName: string;
  frontDeskOfficerSignature: string;
}

const initialFormData: MemberFormData = {
  membershipType: '',
  srNo: '',
  membershipId: '',
  fullName: '',
  address: '',
  pinCode: '',
  phone: '',
  mobile: '',
  email: '',
  dateOfBirth: '',
  occupation: '',
  instaId: '',
  maritalStatus: 'single',
  anniversary: '',
  gender: 'male',
  photo: null,
  membershipDuration1From: '',
  membershipDuration1To: '',
  membershipDuration2From: '',
  membershipDuration2To: '',
  membershipDuration3From: '',
  membershipDuration3To: '',
  emergencyName: '',
  emergencyContact1: '',
  emergencyRelation1: '',
  emergencyContact2: '',
  emergencyRelation2: '',
  physicianName: '',
  physicianPhone: '',
  // New Package Includes
  packageInitialFormalities: false,
  packageInbodyMeasurement: false,
  packageNutritionCounselling: false,
  packageCardPlanning: false,
  packageGymAccesses: false,
  packageCrossFitTraining: false,
  packageSpiviTraining: false,
  packageNutritionPlan: false,
  packageReassessment: false,
  
  // Legacy Package Includes
  packageGymActivity: false,
  packageCrossFit: false,
  packageKickBoxing: false,
  packageSpeedLadder: false,
  
  // VIP Locker
  vipLockerTshirt: false,
  vipLockerKits: false,
  vipLockerWaterBottle: false,
  vipLockerAllocated: '',
  
  interestedPT: false,
  interestedMassage: false,
  interestedNutricafe: false,
  interestedSwimming: false,
  interestedAerialYoga: false,
  reference1Name: '',
  reference1Contact: '',
  reference2Name: '',
  reference2Contact: '',
  termsAccepted: false,
  disclaimerAccepted: false,
  memberSignature: '',
  signatureDate: new Date().toISOString().split('T')[0],
  
  // Medical History - PAR-Q
  exercisedBefore: false,
  purposeOfJoining: '',
  parQHeartCondition: { year1: false, year2: false, year3: false },
  parQChestPainActivity: { year1: false, year2: false, year3: false },
  parQChestPainPastMonth: { year1: false, year2: false, year3: false },
  parQDizziness: { year1: false, year2: false, year3: false },
  parQBoneJointProblem: { year1: false, year2: false, year3: false },
  
  // Health History
  healthHistoryHeartProblems: { year1: false, year2: false, year3: false },
  healthHistoryBloodPressure: { year1: false, year2: false, year3: false },
  healthHistoryDiabetes: { year1: false, year2: false, year3: false },
  healthHistoryChronicIllness: { year1: false, year2: false, year3: false },
  healthHistoryRecentSurgery: { year1: false, year2: false, year3: false },
  healthHistoryPregnancy: { year1: false, year2: false, year3: false },
  healthHistoryThyroid: { year1: false, year2: false, year3: false },
  healthHistoryPCOD: { year1: false, year2: false, year3: false },
  healthHistoryCholesterol: { year1: false, year2: false, year3: false },
  healthHistoryHernia: { year1: false, year2: false, year3: false },
  healthHistoryCancer: { year1: false, year2: false, year3: false },
  healthHistoryCorona: { year1: false, year2: false, year3: false },
  vaccinationFirst: false,
  vaccinationSecond: false,
  vaccinationBooster: false,
  habits: '',
  otherMedicalConditions: '',
  
  // Consent-Disclaimer
  consentAccepted: false,
  
  // Service-Specific Consents
  massageConsentAccepted: false,
  massageExcludedAreas: '',
  ptConsentAccepted: false,
  ptDailyTraining: false,
  swimmingConsentAccepted: false,
  swimmingSkinAllergy: false,
  nutricafeConsentAccepted: false,
  
  // Additional Terms
  declarationAccepted: false,
  serviceDetails: '',
  feesAmount: '',
  feesPaidDate: '',
  courseDetails: '',
  receiptNumber: '',
  balanceAmount: '',
  balanceDate: '',
  parentGuardianSignature: '',
  parentGuardianName: '',
  counselorSignature: '',
  counselorName: '',
  frontDeskOfficerName: '',
  frontDeskOfficerSignature: '',
};

export default function NewMemberPage() {
  const router = useRouter();
  const searchParams = useSearchParams();
  const { data: session } = useSession();
  const [formData, setFormData] = useState<MemberFormData>(initialFormData);
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [photoPreview, setPhotoPreview] = useState<string | null>(null);
  const fileInputRef = useRef<HTMLInputElement>(null);
  const formRef = useRef<HTMLDivElement>(null);
  const [isGeneratingIds, setIsGeneratingIds] = useState(true);
  const [memberId, setMemberId] = useState<string | null>(null);
  const [isEditing, setIsEditing] = useState(false);
  
  // Get return URL from query params or default to members page
  const returnUrl = searchParams?.get('return') || '/admin/members';

  // Load enquiry data from query params if present
  useEffect(() => {
    if (typeof window !== 'undefined' && searchParams) {
      const enquiryParam = searchParams.get('enquiry');
      if (enquiryParam) {
        try {
          const enquiryData = JSON.parse(decodeURIComponent(enquiryParam));
          console.log('📋 [MEMBER FORM] Loading enquiry data:', enquiryData);
          
          // Pre-fill form with enquiry data
          setFormData(prev => ({
            ...prev,
            fullName: enquiryData.fullName || `${enquiryData.firstName || ''} ${enquiryData.middleName || ''} ${enquiryData.surname || ''}`.trim() || '',
            firstName: enquiryData.firstName || '',
            middleName: enquiryData.middleName || '',
            surname: enquiryData.surname || '',
            email: enquiryData.email || '',
            phone: enquiryData.phone || '',
            mobile: enquiryData.mobile || enquiryData.phone || '',
            address: enquiryData.address || '',
            pinCode: enquiryData.pinCode || '',
            dateOfBirth: enquiryData.dateOfBirth || '',
            gender: (enquiryData.gender || 'male') as 'male' | 'female' | 'other',
            occupation: enquiryData.occupation || '',
            height: enquiryData.height || '',
            weight: enquiryData.weight || '',
            bmi: enquiryData.bmi || '',
            maritalStatus: (enquiryData.maritalStatus || 'single') as 'single' | 'married',
          }));
          
          toast.success('Enquiry data loaded successfully');
        } catch (e) {
          console.error('Failed to parse enquiry data:', e);
          toast.error('Failed to load enquiry data');
        }
      }
    }
  }, [searchParams]);

  // Load member data if editing (id and edit=true in query params)
  useEffect(() => {
    const id = searchParams?.get('id');
    const editMode = searchParams?.get('edit') === 'true';
    
    if (id && editMode && session) {
      setMemberId(id);
      setIsEditing(true);
      
      const fetchMemberData = async () => {
        try {
          setIsGeneratingIds(true);
          const memberData = await membersApi.getById(id);
          console.log('📋 [MEMBER FORM] Loading member data for edit:', memberData);
          
          // Map member data to form data
          const registrationData = memberData.registration_form_data || memberData.documents || {};
          
          setFormData(prev => ({
            ...prev,
            // Use existing IDs when editing
            srNo: memberData.sr_no || prev.srNo,
            membershipId: memberData.membership_id || prev.membershipId,
            // Membership type
            membershipType: (memberData.membership_type || registrationData?.membershipType || '') as 'gold' | 'platinum' | 'diamond' | '',
            // Basic info
            fullName: memberData.full_name || `${memberData.first_name || ''} ${memberData.last_name || ''}`.trim() || '',
            email: memberData.email || '',
            phone: memberData.phone || '',
            mobile: memberData.phone || '',
            address: memberData.address || '',
            pinCode: memberData.pin_code || '',
            dateOfBirth: memberData.date_of_birth || '',
            gender: (memberData.gender || 'male') as 'male' | 'female' | 'other',
            occupation: memberData.occupation || '',
            maritalStatus: (memberData.marital_status || 'single') as 'single' | 'married',
            // Physical info
            height: memberData.height?.toString() || '',
            weight: memberData.weight?.toString() || '',
            bmi: memberData.bmi?.toString() || '',
            // Membership dates
            membershipDuration1From: memberData.membership_start || memberData.start_date || '',
            membershipDuration1To: memberData.membership_end || memberData.end_date || '',
            // Emergency contacts
            emergencyName: memberData.emergency_contact_name || '',
            emergencyContact1: memberData.emergency_contact_phone || memberData.emergency_phone || '',
            emergencyRelation1: memberData.emergency_contact_relation || '',
            // Physician
            physicianName: memberData.physician_name || '',
            physicianPhone: memberData.physician_phone || '',
            // Other fields from registration_form_data if available
            ...(registrationData && typeof registrationData === 'object' ? {
              instaId: registrationData.instaId || registrationData.instagram_id || '',
              anniversary: registrationData.anniversary || '',
              // New Package Includes
              packageInitialFormalities: registrationData.packageInitialFormalities || registrationData.package_includes?.initial_formalities || memberData.package_includes?.initial_formalities || false,
              packageInbodyMeasurement: registrationData.packageInbodyMeasurement || registrationData.package_includes?.inbody_measurement || memberData.package_includes?.inbody_measurement || false,
              packageNutritionCounselling: registrationData.packageNutritionCounselling || registrationData.package_includes?.nutrition_counselling || memberData.package_includes?.nutrition_counselling || false,
              packageCardPlanning: registrationData.packageCardPlanning || registrationData.package_includes?.card_planning || memberData.package_includes?.card_planning || false,
              packageGymAccesses: registrationData.packageGymAccesses || registrationData.package_includes?.gym_accesses || memberData.package_includes?.gym_accesses || false,
              packageCrossFitTraining: registrationData.packageCrossFitTraining || registrationData.package_includes?.crossfit_training || memberData.package_includes?.crossfit_training || false,
              packageSpiviTraining: registrationData.packageSpiviTraining || registrationData.package_includes?.spivi_training || memberData.package_includes?.spivi_training || false,
              packageNutritionPlan: registrationData.packageNutritionPlan || registrationData.package_includes?.nutrition_plan || memberData.package_includes?.nutrition_plan || false,
              packageReassessment: registrationData.packageReassessment || registrationData.package_includes?.reassessment || memberData.package_includes?.reassessment || false,
              // Legacy Package Includes
              packageGymActivity: registrationData.packageGymActivity || registrationData.package_includes?.gym_activity || memberData.package_includes?.gym_activity || false,
              packageCrossFit: registrationData.packageCrossFit || registrationData.package_includes?.crossfit_spinning || memberData.package_includes?.crossfit_spinning || false,
              packageKickBoxing: registrationData.packageKickBoxing || registrationData.package_includes?.kickboxing || memberData.package_includes?.kickboxing || false,
              packageSpeedLadder: registrationData.packageSpeedLadder || registrationData.package_includes?.speed_ladder || memberData.package_includes?.speed_ladder || false,
              // VIP Locker
              vipLockerTshirt: registrationData.vipLockerTshirt || memberData.vip_locker?.tshirt || false,
              vipLockerKits: registrationData.vipLockerKits || memberData.vip_locker?.kits || false,
              vipLockerWaterBottle: registrationData.vipLockerWaterBottle || memberData.vip_locker?.water_bottle || false,
              vipLockerAllocated: registrationData.vipLockerAllocated || memberData.vip_locker?.locker_allocated || '',
              interestedPT: registrationData.interestedPT || registrationData.interested_in?.personal_training || false,
              interestedMassage: registrationData.interestedMassage || registrationData.interested_in?.massage_steam || false,
              interestedNutricafe: registrationData.interestedNutricafe || registrationData.interested_in?.nutricafe || false,
              interestedSwimming: registrationData.interestedSwimming || registrationData.interested_in?.swimming || false,
              interestedAerialYoga: registrationData.interestedAerialYoga || registrationData.interested_in?.aerial_yoga || false,
              reference1Name: registrationData.reference1Name || registrationData.references?.[0]?.name || '',
              reference1Contact: registrationData.reference1Contact || registrationData.references?.[0]?.contact || '',
              reference2Name: registrationData.reference2Name || registrationData.references?.[1]?.name || '',
              reference2Contact: registrationData.reference2Contact || registrationData.references?.[1]?.contact || '',
              termsAccepted: memberData.terms_accepted || false,
              disclaimerAccepted: memberData.disclaimer_accepted || false,
              consentAccepted: memberData.consent_accepted || false,
              declarationAccepted: memberData.declaration_accepted || false,
              // Medical history
              exercisedBefore: registrationData.exercisedBefore || registrationData.medical_history?.exercised_before || '',
              purposeOfJoining: registrationData.purposeOfJoining || registrationData.medical_history?.purpose_of_joining || '',
              parQHeartCondition: registrationData.parQHeartCondition || registrationData.medical_history?.par_q?.heart_condition || false,
              parQChestPainActivity: registrationData.parQChestPainActivity || registrationData.medical_history?.par_q?.chest_pain_activity || false,
              parQChestPainPastMonth: registrationData.parQChestPainPastMonth || registrationData.medical_history?.par_q?.chest_pain_past_month || false,
              parQDizziness: registrationData.parQDizziness || registrationData.medical_history?.par_q?.dizziness || false,
              parQBoneJointProblem: registrationData.parQBoneJointProblem || registrationData.medical_history?.par_q?.bone_joint_problem || false,
              healthHistoryHeartProblems: registrationData.healthHistoryHeartProblems || registrationData.medical_history?.health_history?.heart_problems || false,
              healthHistoryBloodPressure: registrationData.healthHistoryBloodPressure || registrationData.medical_history?.health_history?.blood_pressure || false,
              healthHistoryDiabetes: registrationData.healthHistoryDiabetes || registrationData.medical_history?.health_history?.diabetes || false,
              healthHistoryChronicIllness: registrationData.healthHistoryChronicIllness || registrationData.medical_history?.health_history?.chronic_illness || false,
              healthHistoryRecentSurgery: registrationData.healthHistoryRecentSurgery || registrationData.medical_history?.health_history?.recent_surgery || false,
              healthHistoryPregnancy: registrationData.healthHistoryPregnancy || registrationData.medical_history?.health_history?.pregnancy || false,
              healthHistoryThyroid: registrationData.healthHistoryThyroid || registrationData.medical_history?.health_history?.thyroid || false,
              healthHistoryPCOD: registrationData.healthHistoryPCOD || registrationData.medical_history?.health_history?.pcod || false,
              healthHistoryCholesterol: registrationData.healthHistoryCholesterol || registrationData.medical_history?.health_history?.cholesterol || false,
              healthHistoryHernia: registrationData.healthHistoryHernia || registrationData.medical_history?.health_history?.hernia || false,
              healthHistoryCancer: registrationData.healthHistoryCancer || registrationData.medical_history?.health_history?.cancer || false,
              healthHistoryCorona: registrationData.healthHistoryCorona || registrationData.medical_history?.health_history?.corona || false,
              vaccinationFirst: registrationData.vaccinationFirst || registrationData.medical_history?.vaccination?.first || false,
              vaccinationSecond: registrationData.vaccinationSecond || registrationData.medical_history?.vaccination?.second || false,
              vaccinationBooster: registrationData.vaccinationBooster || registrationData.medical_history?.vaccination?.booster || false,
              habits: registrationData.habits || registrationData.medical_history?.habits || '',
              otherMedicalConditions: registrationData.otherMedicalConditions || registrationData.medical_history?.other_medical_conditions || '',
              // Signatures
              memberSignature: registrationData.memberSignature || registrationData.member_signature || memberData.member_signature || '',
              parentGuardianSignature: registrationData.parentGuardianSignature || registrationData.parent_guardian_signature || memberData.parent_guardian_signature || '',
              counselorSignature: registrationData.counselorSignature || registrationData.counselor_signature || memberData.counselor_signature || '',
              frontDeskOfficerSignature: registrationData.frontDeskOfficerSignature || registrationData.front_desk_officer_signature || memberData.front_desk_officer_signature || '',
              signatureDate: registrationData.signatureDate || registrationData.signature_date || memberData.signature_date || new Date().toISOString().split('T')[0],
            } : {}),
          }));
          
          // Load photo if available
          if (memberData.profile_picture) {
            setPhotoPreview(memberData.profile_picture);
          }
          
          toast.success('Member data loaded successfully');
        } catch (error: any) {
          console.error('Failed to load member data:', error);
          toast.error('Failed to load member data for editing');
          setIsEditing(false);
          setMemberId(null);
        } finally {
          setIsGeneratingIds(false);
        }
      };
      
      fetchMemberData();
    } else if (session && !editMode) {
      // Only auto-generate IDs if not editing
      const generateIds = async () => {
        try {
          setIsGeneratingIds(true);
          const locationId = (session?.user as any)?.location_id;
          const identifiers = await generateMemberIdentifiers(locationId);
          setFormData(prev => ({
            ...prev,
            srNo: identifiers.srNo,
            membershipId: identifiers.membershipId,
          }));
        } catch (error) {
          console.error('Error generating member identifiers:', error);
          // Fallback to basic generation
          const fallbackId = `TG0000${Math.floor(Math.random() * 10000).toString().padStart(4, '0')}`;
          const fallbackSrNo = `${new Date().toISOString().split('T')[0].replace(/-/g, '')}-${Math.floor(Math.random() * 10000).toString().padStart(4, '0')}`;
          setFormData(prev => ({
            ...prev,
            srNo: fallbackSrNo,
            membershipId: fallbackId,
          }));
        } finally {
          setIsGeneratingIds(false);
        }
      };
      generateIds();
    }
  }, [searchParams, session]);

  // Handle membership type change - auto-select package includes
  const handleMembershipTypeChange = (membershipType: 'gold' | 'platinum' | 'diamond' | '') => {
    setFormData(prev => {
      const newData = { ...prev, membershipType };
      
      // Reset all package includes
      newData.packageInitialFormalities = false;
      newData.packageInbodyMeasurement = false;
      newData.packageNutritionCounselling = false;
      newData.packageCardPlanning = false;
      newData.packageGymAccesses = false;
      newData.packageCrossFitTraining = false;
      newData.packageSpiviTraining = false;
      newData.packageNutritionPlan = false;
      newData.packageReassessment = false;
      
      // Auto-select based on membership type
      if (membershipType === 'gold') {
        newData.packageInitialFormalities = true;
        newData.packageInbodyMeasurement = true;
        newData.packageNutritionCounselling = true;
        newData.packageCardPlanning = true;
        newData.packageGymAccesses = true;
        newData.packageReassessment = true;
      } else if (membershipType === 'platinum') {
        newData.packageInitialFormalities = true;
        newData.packageInbodyMeasurement = true;
        newData.packageNutritionCounselling = true;
        newData.packageCardPlanning = true;
        newData.packageGymAccesses = true;
        newData.packageCrossFitTraining = true;
        newData.packageSpiviTraining = true;
        newData.packageNutritionPlan = true;
        newData.packageReassessment = true;
      } else if (membershipType === 'diamond') {
        // Diamond/FYFJ - same as Platinum for now, can be customized
        newData.packageInitialFormalities = true;
        newData.packageInbodyMeasurement = true;
        newData.packageNutritionCounselling = true;
        newData.packageCardPlanning = true;
        newData.packageGymAccesses = true;
        newData.packageCrossFitTraining = true;
        newData.packageSpiviTraining = true;
        newData.packageNutritionPlan = true;
        newData.packageReassessment = true;
      }
      
      return newData;
    });
  };

  const handleChange = (e: React.ChangeEvent<HTMLInputElement | HTMLTextAreaElement | HTMLSelectElement>) => {
    const { name, value, type } = e.target;
    
    // Handle membership type change separately
    if (name === 'membershipType') {
      handleMembershipTypeChange(value as 'gold' | 'platinum' | 'diamond' | '');
      return;
    }
    
    if (type === 'checkbox') {
      const checked = (e.target as HTMLInputElement).checked;
      setFormData(prev => ({ ...prev, [name]: checked }));
    } else {
      setFormData(prev => ({ ...prev, [name]: value }));
    }
  };

  const handlePhotoChange = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (file) {
      // Validate file type
      if (!file.type.startsWith('image/')) {
        toast.error('Please select an image file');
        return;
      }
      
      // Validate file size (max 5MB before compression)
      if (file.size > 5 * 1024 * 1024) {
        toast.error('Image is too large. Maximum size is 5MB');
        return;
      }
      
      try {
        setIsSubmitting(true);
        // Compress the image for storage (400x400, 100KB)
        const compressedFile = await compressProfilePicture(file);
        
        // Also create a smaller preview version for display (224x256 for 2x retina)
        const previewFile = await compressImage(file, {
          maxWidth: 224, // 112px * 2 for retina
          maxHeight: 256, // 128px * 2 for retina
          quality: 0.8,
          maxSizeKB: 50,
        });
        
        // Update form data with compressed file (for upload)
        setFormData(prev => ({ ...prev, photo: compressedFile }));
        
        // Create preview from smaller preview file
        const reader = new FileReader();
        reader.onloadend = () => {
          setPhotoPreview(reader.result as string);
        };
        reader.readAsDataURL(previewFile);
        
        toast.success(`Image compressed from ${(file.size / 1024).toFixed(0)}KB to ${(compressedFile.size / 1024).toFixed(0)}KB`);
      } catch (error: any) {
        console.error('Error compressing image:', error);
        toast.error('Failed to compress image. Using original file.');
        // Fallback to original file
        setFormData(prev => ({ ...prev, photo: file }));
        const reader = new FileReader();
        reader.onloadend = () => {
          setPhotoPreview(reader.result as string);
        };
        reader.readAsDataURL(file);
      } finally {
        setIsSubmitting(false);
      }
    }
  };

  // generateMembershipId is now handled by generateMemberIdentifiers utility

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    
    if (!formData.termsAccepted || !formData.disclaimerAccepted || !formData.consentAccepted || !formData.declarationAccepted) {
      toast.error('Please accept all required terms, disclaimers, and declarations to proceed');
      return;
    }
    
    // Check service-specific consents if services are selected
    if (formData.interestedMassage && !formData.massageConsentAccepted) {
      toast.error('Please accept the Massage consent terms');
      return;
    }
    if (formData.interestedPT && !formData.ptConsentAccepted) {
      toast.error('Please accept the Personal Training consent terms');
      return;
    }
    if (formData.interestedSwimming && !formData.swimmingConsentAccepted) {
      toast.error('Please accept the Swimming consent terms');
      return;
    }
    if (formData.interestedNutricafe && !formData.nutricafeConsentAccepted) {
      toast.error('Please accept the Nutricafe consent terms');
      return;
    }

    setIsSubmitting(true);
    try {
      // Ensure membership ID is set (should already be auto-generated)
      // Use TG format to match database (TG0000XXXX)
      const membershipId = formData.membershipId || `TG0000${Math.floor(Math.random() * 10000).toString().padStart(4, '0')}`;
      
      // Get enquiry ID if converting from enquiry
      const enquiryParam = searchParams?.get('enquiry');
      let enquiryId = null;
      if (enquiryParam) {
        try {
          const enquiryData = JSON.parse(decodeURIComponent(enquiryParam));
          enquiryId = enquiryData.enquiryId || null;
        } catch (e) {
          console.error('Failed to parse enquiry param:', e);
        }
      }

      const payload = {
        sr_no: formData.srNo,
        membership_id: membershipId,
        membership_type: formData.membershipType || null,
        first_name: formData.fullName.split(' ')[0],
        last_name: formData.fullName.split(' ').slice(1).join(' ') || '',
        full_name: formData.fullName,
        email: formData.email,
        phone: formData.mobile || formData.phone,
        address: formData.address,
        pin_code: formData.pinCode,
        date_of_birth: formData.dateOfBirth,
        gender: formData.gender,
        marital_status: formData.maritalStatus,
        anniversary: formData.anniversary || null,
        occupation: formData.occupation,
        instagram_id: formData.instaId,
        emergency_contact_name: formData.emergencyName,
        emergency_contact_phone: formData.emergencyContact1,
        emergency_contact_relation: formData.emergencyRelation1,
        physician_name: formData.physicianName,
        physician_phone: formData.physicianPhone,
        membership_start: formData.membershipDuration1From,
        membership_end: formData.membershipDuration1To,
        package_includes: {
          // New package includes
          initial_formalities: formData.packageInitialFormalities,
          inbody_measurement: formData.packageInbodyMeasurement,
          nutrition_counselling: formData.packageNutritionCounselling,
          card_planning: formData.packageCardPlanning,
          gym_accesses: formData.packageGymAccesses,
          crossfit_training: formData.packageCrossFitTraining,
          spivi_training: formData.packageSpiviTraining,
          nutrition_plan: formData.packageNutritionPlan,
          reassessment: formData.packageReassessment,
          // Legacy fields (for backward compatibility)
          gym_activity: formData.packageGymActivity,
          crossfit_spinning: formData.packageCrossFit,
          kickboxing: formData.packageKickBoxing,
          speed_ladder: formData.packageSpeedLadder,
        },
        vip_locker: {
          tshirt: formData.vipLockerTshirt,
          kits: formData.vipLockerKits,
          water_bottle: formData.vipLockerWaterBottle,
          locker_allocated: formData.vipLockerAllocated || null,
        },
        interested_in: {
          personal_training: formData.interestedPT,
          massage_steam: formData.interestedMassage,
          nutricafe: formData.interestedNutricafe,
          swimming: formData.interestedSwimming,
          aerial_yoga: formData.interestedAerialYoga,
        },
        references: [
          { name: formData.reference1Name, contact: formData.reference1Contact },
          { name: formData.reference2Name, contact: formData.reference2Contact },
        ],
        terms_accepted: formData.termsAccepted,
        disclaimer_accepted: formData.disclaimerAccepted,
        consent_accepted: formData.consentAccepted,
        declaration_accepted: formData.declarationAccepted,
        
        // Medical History
        medical_history: {
          exercised_before: formData.exercisedBefore,
          purpose_of_joining: formData.purposeOfJoining,
          par_q: {
            heart_condition: formData.parQHeartCondition,
            chest_pain_activity: formData.parQChestPainActivity,
            chest_pain_past_month: formData.parQChestPainPastMonth,
            dizziness: formData.parQDizziness,
            bone_joint_problem: formData.parQBoneJointProblem,
          },
          health_history: {
            heart_problems: formData.healthHistoryHeartProblems,
            blood_pressure: formData.healthHistoryBloodPressure,
            diabetes: formData.healthHistoryDiabetes,
            chronic_illness: formData.healthHistoryChronicIllness,
            recent_surgery: formData.healthHistoryRecentSurgery,
            pregnancy: formData.healthHistoryPregnancy,
            thyroid: formData.healthHistoryThyroid,
            pcod: formData.healthHistoryPCOD,
            cholesterol: formData.healthHistoryCholesterol,
            hernia: formData.healthHistoryHernia,
            cancer: formData.healthHistoryCancer,
            corona: formData.healthHistoryCorona,
          },
          vaccination: {
            first: formData.vaccinationFirst,
            second: formData.vaccinationSecond,
            booster: formData.vaccinationBooster,
          },
          habits: formData.habits,
          other_medical_conditions: formData.otherMedicalConditions,
        },
        
        // Service-Specific Consents
        service_consents: {
          massage: {
            accepted: formData.massageConsentAccepted,
            excluded_areas: formData.massageExcludedAreas,
          },
          personal_training: {
            accepted: formData.ptConsentAccepted,
            daily_training: formData.ptDailyTraining,
          },
          swimming: {
            accepted: formData.swimmingConsentAccepted,
            skin_allergy: formData.swimmingSkinAllergy,
          },
          nutricafe: {
            accepted: formData.nutricafeConsentAccepted,
          },
        },
        
        // Additional Terms
        additional_details: {
          service_details: formData.serviceDetails,
          fees: {
            amount: formData.feesAmount,
            paid_date: formData.feesPaidDate,
          },
          course: {
            details: formData.courseDetails,
            receipt_number: formData.receiptNumber,
          },
          balance: {
            amount: formData.balanceAmount,
            date: formData.balanceDate,
          },
          parent_guardian: {
            name: formData.parentGuardianName,
            signature: formData.parentGuardianSignature,
          },
          counselor: {
            name: formData.counselorName,
            signature: formData.counselorSignature,
          },
          front_desk_officer: {
            name: formData.frontDeskOfficerName,
            signature: formData.frontDeskOfficerSignature,
          },
        },
        
        registered_by: session?.user?.id,
        created_by: session?.user?.id, // Also set created_by for backend compatibility
        status: 'active',
        
        // Add location_id from session
        location_id: (session?.user as any)?.location_id || null,
        
        // Link to enquiry if converting from enquiry
        enquiry_id: enquiryId || null,
        registration_source: enquiryId ? 'enquiry' : 'walk-in',
        
        // Store complete form data as sample
        registration_form_data: formData,
      };

      // Only set these fields when creating a new member (not when editing)
      if (!isEditing) {
        (payload as any).new_member_checklist = [
          { id: 'bc', label: 'BC (Body Composition)', completed: false },
          { id: 'nutrition', label: 'Nutrition Counselling', completed: false },
          { id: 'workout_card', label: 'Workout Card', completed: false },
          { id: 'diet_plan', label: 'Diet Plan', completed: false },
        ];
        (payload as any).join_date = formData.membershipDuration1From || new Date().toISOString().split('T')[0];
      }

      // Handle photo upload if present
      if (formData.photo) {
        try {
          // Convert photo to base64 for upload
          const base64Photo = await new Promise<string>((resolve, reject) => {
            const reader = new FileReader();
            reader.onloadend = () => {
              resolve(reader.result as string);
            };
            reader.onerror = reject;
            reader.readAsDataURL(formData.photo!);
          });
          (payload as any).profile_picture = base64Photo;
        } catch (photoError: any) {
          console.error('Error processing photo:', photoError);
          toast.warning('Photo upload failed, but continuing with registration...');
        }
      }

      console.log('📝 [MEMBER FORM] Submitting payload:', { 
        isEditing,
        memberId,
        ...payload, 
        membership_id: payload.membership_id,
        enquiry_id: payload.enquiry_id,
        location_id: payload.location_id,
        userLocationId: (session?.user as any)?.location_id,
        userRole: session?.user?.role
      });
      
      if (isEditing && memberId) {
        // Update existing member
        console.log('🔄 [MEMBER FORM] Updating member with ID:', memberId);
        try {
          const updateResponse = await membersApi.update(memberId, payload);
          console.log('✅ [MEMBER FORM] Member updated successfully:', updateResponse);
          toast.success('Member updated successfully!');
        } catch (updateError: any) {
          console.error('❌ [MEMBER FORM] Error updating member:', updateError);
          throw updateError; // Re-throw to be caught by outer catch
        }
      } else {
        // Create new member
        console.log('📝 [MEMBER FORM] Creating new member with payload:', payload);
        const response = await membersApi.create(payload);
        console.log('✅ [MEMBER FORM] API Response:', response);
        
        const newMemberId = response?.id || response?.data?.id || response?._id;
        
        if (!newMemberId) {
          console.error('❌ [MEMBER FORM] No member ID in response:', response);
          throw new Error('Failed to get member ID from server response. Please check the console for details.');
        }
        
        // If converting from enquiry, update enquiry status
        if (enquiryId && newMemberId) {
          try {
            await enquiriesApi.update(enquiryId, {
              converted_to_member_id: newMemberId,
              converted_at: new Date().toISOString(),
              status: 'resolved'
            });
            console.log('✅ [MEMBER FORM] Enquiry converted successfully');
          } catch (error: any) {
            console.error('Failed to update enquiry:', error);
            toast.warning('Member registered but failed to update enquiry status');
          }
        }
        
        toast.success('Member registered successfully!');
      }
      
      router.push(returnUrl);
    } catch (error: any) {
      console.error(`❌ [MEMBER FORM] Error ${isEditing ? 'updating' : 'registering'} member:`, error);
      console.error('Error details:', {
        message: error?.message,
        response: error?.response,
        status: error?.response?.status,
        statusText: error?.response?.statusText,
        data: error?.response?.data,
        stack: error?.stack,
      });
      
      let errorMessage = `Failed to ${isEditing ? 'update' : 'register'} member. Please try again.`;
      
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

  const handlePrint = () => {
    window.print();
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 via-blue-50 to-indigo-50 print:bg-white">
      {/* Header Actions */}
      <div className="sticky top-0 z-10 bg-white/80 backdrop-blur-lg border-b border-gray-200 px-4 sm:px-6 py-3 sm:py-4 print:hidden">
        <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 max-w-5xl mx-auto">
          <div className="flex-1 min-w-0">
            <h1 className="text-xl sm:text-2xl lg:text-3xl font-black text-gray-900 tracking-tight leading-tight truncate">
              {isEditing ? 'Edit Member Registration' : 'Membership Registration'}
            </h1>
            <p className="text-xs sm:text-sm text-gray-600 font-medium">
              {isEditing ? 'Edit member registration form' : 'Fill in the membership form for new member'}
            </p>
          </div>
          <div className="flex items-center gap-2 sm:gap-3 w-full sm:w-auto">
            <button
              type="button"
              onClick={handlePrint}
              className="flex items-center gap-2 px-4 py-2.5 bg-gray-100 hover:bg-gray-200 text-gray-700 rounded-xl font-semibold transition-all"
            >
              <Printer className="w-4 h-4" />
              Print Form
            </button>
            <button
              type="button"
              onClick={() => router.push(returnUrl)}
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
          {/* Official Form Header */}
          <div className="bg-white rounded-2xl shadow-xl border border-gray-100 overflow-hidden print:shadow-none print:border print:border-gray-300">
            {/* Form Title */}
            <div className="bg-gradient-to-r from-[#1a365d] to-[#2563eb] px-8 py-4 text-center">
              <h2 className="text-xl font-bold text-white tracking-wide">MEMBERSHIP FORM</h2>
            </div>

            {/* Gym Header with Logo */}
            <div className="p-6 border-b border-gray-200">
              <div className="flex items-start justify-between">
                <div className="flex items-start gap-2">
                  <div className="flex flex-col items-start gap-1">
                    <span className="text-xs text-gray-500 font-medium">Sr. No.</span>
                    <input
                      type="text"
                      name="srNo"
                      value={formData.srNo}
                      onChange={handleChange}
                      className="w-32 px-3 py-1.5 border-b-2 border-gray-300 focus:border-blue-500 outline-none text-sm font-medium"
                      placeholder={isGeneratingIds ? "Generating..." : "Auto"}
                      disabled={isGeneratingIds}
                      readOnly
                    />
                  </div>
                </div>

                <div className="flex items-center gap-6">
                  <div className="flex flex-col items-center gap-2">
                    <div className="relative w-20 h-20">
                      <Image
                        src="/TheXlGymlogo.png"
                        alt="TheXL Gym Logo"
                        fill
                        sizes="80px"
                        className="object-contain"
                      />
                    </div>
                    <p className="text-xs font-bold text-gray-900">theXL gym®</p>
                  </div>
                  <div className="text-left">
                    <p className="text-sm text-gray-600">Kisan Chowk, Market Yard,</p>
                    <p className="text-sm text-gray-600">South Shivaji Nagar 2,</p>
                    <p className="text-sm text-gray-600">Sangli 416 416</p>
                    <p className="text-sm text-gray-600">E-mail: thexlgym@gmail.com</p>
                  </div>
                </div>

                <div className="flex flex-col items-end gap-1">
                  <span className="text-xs text-gray-500 font-medium">Membership ID</span>
              <input 
                    type="text"
                    name="membershipId"
                    value={formData.membershipId}
                onChange={handleChange}
                    className="w-32 px-3 py-1.5 border-b-2 border-gray-300 focus:border-blue-500 outline-none text-sm font-medium text-right"
                    placeholder={isGeneratingIds ? "Generating..." : "Auto"}
                    disabled={isGeneratingIds}
                    readOnly
                  />
                </div>
              </div>

              {/* Photo Upload */}
              <div className="flex justify-end mt-4">
                <div 
                  onClick={() => fileInputRef.current?.click()}
                  className="relative w-28 h-32 border-2 border-dashed border-gray-300 rounded-lg flex flex-col items-center justify-center cursor-pointer hover:border-blue-400 hover:bg-blue-50 transition-all overflow-hidden"
                >
                  {photoPreview ? (
                    <Image 
                      src={photoPreview} 
                      alt="Member photo" 
                      fill 
                      className="object-cover rounded-lg"
                      sizes="112px"
                      style={{ objectFit: 'cover', width: '100%', height: '100%' }}
                    />
                  ) : (
                    <>
                      <Camera className="w-8 h-8 text-gray-400 mb-1" />
                      <span className="text-xs text-gray-500 font-medium">PHOTO</span>
                    </>
                  )}
                </div>
                <input
                  ref={fileInputRef}
                  type="file"
                  accept="image/*"
                  onChange={handlePhotoChange}
                  className="hidden"
              />
              </div>
            
            {/* Membership Type Selection - At the top */}
            <div className="p-6 border-b border-gray-200 bg-gradient-to-r from-blue-50 to-indigo-50">
              <div className="max-w-md">
                <label className="block text-sm font-bold text-gray-700 mb-2">
                  Membership Type <span className="text-red-500">*</span>
                </label>
                <select
                  name="membershipType"
                  value={formData.membershipType}
                  onChange={handleChange}
                  className="w-full px-4 py-3 border-2 border-gray-300 rounded-xl focus:border-blue-500 focus:ring-2 focus:ring-blue-200 outline-none text-sm font-semibold bg-white"
                  required
                >
                  <option value="">Select Membership Type</option>
                  <option value="gold">Gold Membership</option>
                  <option value="platinum">Platinum Membership</option>
                  <option value="diamond">Diamond (FYFJ) Membership</option>
                </select>
                {formData.membershipType && (
                  <p className="mt-2 text-xs text-gray-600">
                    {formData.membershipType === 'gold' && 'Basic/Standard membership with core gym services'}
                    {formData.membershipType === 'platinum' && 'Premium membership with additional training options'}
                    {formData.membershipType === 'diamond' && 'Five Year Fitness Journey (FYFJ) - Ultimate membership'}
                  </p>
                )}
              </div>
            </div>
            
              {/* Date */}
              <div className="flex justify-end mt-4">
                <div className="flex items-center gap-2">
                  <span className="text-sm text-gray-600 font-medium">Date:</span>
              <input 
                    type="date"
                    name="signatureDate"
                    value={formData.signatureDate}
                onChange={handleChange}
                    className="px-3 py-1.5 border border-gray-300 rounded-lg text-sm"
              />
                </div>
              </div>
            </div>

            {/* Personal Information Section */}
            <div className="p-6 space-y-4">
              <h3 className="text-sm font-bold text-gray-700 uppercase tracking-wide flex items-center gap-2 pb-2 border-b border-gray-200">
                <User className="w-4 h-4 text-blue-600" />
                Personal Information
              </h3>

              <div className="grid grid-cols-1 gap-4">
                {/* Full Name */}
                <div className="flex items-center gap-4">
                  <label className="w-36 text-sm font-medium text-gray-600 flex-shrink-0">Name in full:</label>
              <input 
                    type="text"
                    name="fullName"
                    value={formData.fullName}
                onChange={handleChange}
                required
                    className="flex-1 min-w-0 px-4 py-2.5 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 focus:border-blue-500 outline-none transition-all"
                    placeholder="Enter full name"
              />
            </div>

                {/* Address */}
                <div className="flex items-start gap-4">
                  <label className="w-36 text-sm font-medium text-gray-600 pt-2 flex-shrink-0">Address:</label>
                  <div className="flex-1 min-w-0 space-y-2">
                    <textarea
                      name="address"
                      value={formData.address}
                      onChange={handleChange}
                      required
                      rows={2}
                      className="w-full px-4 py-2.5 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 focus:border-blue-500 outline-none transition-all resize-none"
                      placeholder="Enter complete address"
                    />
                    <div className="flex gap-4">
                      <input
                        type="text"
                        name="pinCode"
                        value={formData.pinCode}
                        onChange={handleChange}
                        className="w-32 px-4 py-2 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                        placeholder="Pin code"
                      />
                    </div>
                  </div>
                </div>

                {/* Contact Details */}
                <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
                  <div className="flex items-center gap-2 min-w-0">
                    <label className="w-20 text-sm font-medium text-gray-600 flex-shrink-0">Phone:</label>
              <input 
                      type="tel"
                name="phone"
                value={formData.phone}
                onChange={handleChange}
                      className="flex-1 min-w-0 px-3 py-2 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                      placeholder="Landline"
                    />
                  </div>
                  <div className="flex items-center gap-2 min-w-0">
                    <label className="w-20 text-sm font-medium text-gray-600 flex-shrink-0">Mobile:</label>
                    <input
                      type="tel"
                      name="mobile"
                      value={formData.mobile}
                      onChange={handleChange}
                required
                      className="flex-1 min-w-0 px-3 py-2 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                      placeholder="Mobile number"
                    />
                  </div>
                  <div className="flex items-center gap-2 min-w-0">
                    <label className="w-20 text-sm font-medium text-gray-600 flex-shrink-0">Email:</label>
                    <input
                      type="email"
                      name="email"
                      value={formData.email}
                      onChange={handleChange}
                      className="flex-1 min-w-0 px-3 py-2 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                      placeholder="Email address"
                    />
                  </div>
                </div>

                {/* DOB, Occupation, Insta */}
                <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
                  <div className="flex items-center gap-2 min-w-0">
                    <label className="w-28 text-sm font-medium text-gray-600 flex-shrink-0">Date of Birth:</label>
                    <input
                      type="date"
                      name="dateOfBirth"
                      value={formData.dateOfBirth}
                      onChange={handleChange}
                      className="flex-1 min-w-0 px-3 py-2 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                    />
                  </div>
                  <div className="flex items-center gap-2 min-w-0">
                    <label className="w-28 text-sm font-medium text-gray-600 flex-shrink-0">Occupation:</label>
                    <input
                      type="text"
                      name="occupation"
                      value={formData.occupation}
                      onChange={handleChange}
                      className="flex-1 min-w-0 px-3 py-2 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                      placeholder="Occupation"
                    />
                  </div>
                  <div className="flex items-center gap-2 min-w-0">
                    <label className="w-28 text-sm font-medium text-gray-600 flex-shrink-0">Insta ID:</label>
                    <input
                      type="text"
                      name="instaId"
                      value={formData.instaId}
                      onChange={handleChange}
                      className="flex-1 min-w-0 px-3 py-2 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                      placeholder="@username"
                    />
                  </div>
                </div>

                {/* Marital Status, Anniversary, Gender */}
                <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
                  <div className="flex items-center gap-3 min-w-0">
                    <label className="w-28 text-sm font-medium text-gray-600 flex-shrink-0">Marital Status:</label>
                    <div className="flex items-center gap-3 flex-wrap">
                      <label className="flex items-center gap-1.5 cursor-pointer">
                        <input
                          type="radio"
                          name="maritalStatus"
                          value="married"
                          checked={formData.maritalStatus === 'married'}
                          onChange={handleChange}
                          className="w-4 h-4 text-blue-600"
                        />
                        <span className="text-sm whitespace-nowrap">Married</span>
                      </label>
                      <label className="flex items-center gap-1.5 cursor-pointer">
                        <input
                          type="radio"
                          name="maritalStatus"
                          value="single"
                          checked={formData.maritalStatus === 'single'}
                          onChange={handleChange}
                          className="w-4 h-4 text-blue-600"
                        />
                        <span className="text-sm whitespace-nowrap">Unmarried</span>
                      </label>
                    </div>
                  </div>
                  <div className="flex items-center gap-2 min-w-0">
                    <label className="w-28 text-sm font-medium text-gray-600 flex-shrink-0">Anniversary:</label>
                    <input
                      type="date"
                      name="anniversary"
                      value={formData.anniversary}
                      onChange={handleChange}
                      disabled={formData.maritalStatus !== 'married'}
                      className="flex-1 min-w-0 px-3 py-2 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none disabled:bg-gray-100"
                    />
                  </div>
                  <div className="flex items-center gap-3 min-w-0">
                    <label className="w-28 text-sm font-medium text-gray-600 flex-shrink-0">Gender:</label>
                    <div className="flex items-center gap-3 flex-wrap">
                      <label className="flex items-center gap-1.5 cursor-pointer">
                        <input
                          type="radio"
                          name="gender"
                          value="male"
                          checked={formData.gender === 'male'}
                          onChange={handleChange}
                          className="w-4 h-4 text-blue-600"
                        />
                        <span className="text-sm whitespace-nowrap">Male</span>
                      </label>
                      <label className="flex items-center gap-1.5 cursor-pointer">
                        <input
                          type="radio"
                          name="gender"
                          value="female"
                          checked={formData.gender === 'female'}
                          onChange={handleChange}
                          className="w-4 h-4 text-blue-600"
                        />
                        <span className="text-sm whitespace-nowrap">Female</span>
                      </label>
                    </div>
                  </div>
                </div>
              </div>
            </div>

            {/* Membership Duration Section */}
            <div className="p-6 bg-gray-50 space-y-4">
              <h3 className="text-sm font-bold text-gray-700 uppercase tracking-wide flex items-center gap-2 pb-2 border-b border-gray-200">
                <Calendar className="w-4 h-4 text-blue-600" />
                Membership Duration
              </h3>

              <div className="space-y-3">
                {[1, 2, 3].map((num) => (
                  <div key={num} className="flex items-center gap-4">
                    <span className="text-sm font-medium text-gray-600 w-4">{num})</span>
                    <div className="flex items-center gap-2">
                      <input
                        type="date"
                        name={`membershipDuration${num}From`}
                        value={(formData as any)[`membershipDuration${num}From`]}
                        onChange={handleChange}
                        className="px-3 py-2 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                      />
                      <span className="text-sm text-gray-500">to</span>
                      <input
                        type="date"
                        name={`membershipDuration${num}To`}
                        value={(formData as any)[`membershipDuration${num}To`]}
                        onChange={handleChange}
                        className="px-3 py-2 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                      />
                    </div>
                  </div>
                ))}
              </div>
            </div>

            {/* Emergency Contact Section */}
            <div className="p-6 space-y-4">
              <h3 className="text-sm font-bold text-gray-700 uppercase tracking-wide flex items-center gap-2 pb-2 border-b border-gray-200">
                <Heart className="w-4 h-4 text-red-500" />
                Person to Contact in Case of Emergency
              </h3>

              <div className="space-y-3">
                <div className="flex items-center gap-4">
                  <label className="w-36 text-sm font-medium text-gray-600 flex-shrink-0">Name:</label>
                  <input
                    type="text"
                    name="emergencyName"
                    value={formData.emergencyName}
                    onChange={handleChange}
                    className="flex-1 min-w-0 px-4 py-2 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                    placeholder="Emergency contact name"
                  />
                </div>

                <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                  <div className="flex items-center gap-2 min-w-0">
                    <label className="w-28 text-sm font-medium text-gray-600 flex-shrink-0">Contact No.:</label>
                    <input
                      type="tel"
                      name="emergencyContact1"
                      value={formData.emergencyContact1}
                      onChange={handleChange}
                      className="flex-1 min-w-0 px-3 py-2 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                    />
                    <label className="w-16 text-sm font-medium text-gray-600 flex-shrink-0">Rel:</label>
                    <input
                      type="text"
                      name="emergencyRelation1"
                      value={formData.emergencyRelation1}
                      onChange={handleChange}
                      className="w-24 flex-shrink-0 px-3 py-2 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                      placeholder="Relation"
                    />
                  </div>
                  <div className="flex items-center gap-2 min-w-0">
                    <label className="w-28 text-sm font-medium text-gray-600 flex-shrink-0">Contact No.:</label>
                    <input
                      type="tel"
                      name="emergencyContact2"
                      value={formData.emergencyContact2}
                      onChange={handleChange}
                      className="flex-1 min-w-0 px-3 py-2 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                    />
                    <label className="w-16 text-sm font-medium text-gray-600 flex-shrink-0">Rel:</label>
              <input
                      type="text"
                      name="emergencyRelation2"
                      value={formData.emergencyRelation2}
                      onChange={handleChange}
                      className="w-24 flex-shrink-0 px-3 py-2 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                      placeholder="Relation"
                    />
                  </div>
                </div>
              </div>
            </div>

            {/* Physician Details Section */}
            <div className="p-6 bg-gray-50 space-y-4">
              <h3 className="text-sm font-bold text-gray-700 uppercase tracking-wide flex items-center gap-2 pb-2 border-b border-gray-200">
                <Shield className="w-4 h-4 text-green-600" />
                Physician's Details
              </h3>

              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div className="flex items-center gap-2 min-w-0">
                  <label className="w-36 text-sm font-medium text-gray-600 flex-shrink-0">Physician's Name:</label>
                  <input
                    type="text"
                    name="physicianName"
                    value={formData.physicianName}
                    onChange={handleChange}
                    className="flex-1 min-w-0 px-4 py-2 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                  />
                </div>
                <div className="flex items-center gap-2 min-w-0">
                  <label className="w-36 text-sm font-medium text-gray-600 flex-shrink-0">Phone No.:</label>
                  <input
                    type="tel"
                    name="physicianPhone"
                    value={formData.physicianPhone}
                onChange={handleChange}
                    className="flex-1 min-w-0 px-4 py-2 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
              />
                </div>
              </div>
            </div>

            {/* Package & Interests Section */}
            <div className="p-6 space-y-6">
                {/* Package Includes */}
                <div>
                <h3 className="text-sm font-bold text-gray-700 uppercase tracking-wide flex items-center gap-2 pb-2 border-b border-gray-200 mb-4">
                    <Dumbbell className="w-4 h-4 text-blue-600" />
                    Package Includes:
                  </h3>
                <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
                  <label className="flex items-center gap-3 cursor-pointer p-3 rounded-lg hover:bg-gray-50 border border-gray-200">
                      <input
                        type="checkbox"
                      name="packageInitialFormalities"
                      checked={formData.packageInitialFormalities}
                        onChange={handleChange}
                        className="w-5 h-5 text-blue-600 rounded"
                      />
                    <span className="text-sm font-medium">Initial Formalities</span>
                    </label>
                  <label className="flex items-center gap-3 cursor-pointer p-3 rounded-lg hover:bg-gray-50 border border-gray-200">
                      <input
                        type="checkbox"
                      name="packageInbodyMeasurement"
                      checked={formData.packageInbodyMeasurement}
                        onChange={handleChange}
                        className="w-5 h-5 text-blue-600 rounded"
                      />
                    <span className="text-sm font-medium">Inbody + Measurement</span>
                    </label>
                  <label className="flex items-center gap-3 cursor-pointer p-3 rounded-lg hover:bg-gray-50 border border-gray-200">
                      <input
                        type="checkbox"
                      name="packageNutritionCounselling"
                      checked={formData.packageNutritionCounselling}
                        onChange={handleChange}
                        className="w-5 h-5 text-blue-600 rounded"
                      />
                    <span className="text-sm font-medium">Nutrition Counselling</span>
                    </label>
                  <label className="flex items-center gap-3 cursor-pointer p-3 rounded-lg hover:bg-gray-50 border border-gray-200">
                      <input
                        type="checkbox"
                      name="packageCardPlanning"
                      checked={formData.packageCardPlanning}
                        onChange={handleChange}
                        className="w-5 h-5 text-blue-600 rounded"
                      />
                    <span className="text-sm font-medium">Card Planning</span>
                  </label>
                  <label className="flex items-center gap-3 cursor-pointer p-3 rounded-lg hover:bg-gray-50 border border-gray-200">
                    <input
                      type="checkbox"
                      name="packageGymAccesses"
                      checked={formData.packageGymAccesses}
                      onChange={handleChange}
                      className="w-5 h-5 text-blue-600 rounded"
                    />
                    <span className="text-sm font-medium">Gym Accesses (Gym Training + Cardio Training + General Trainers)</span>
                  </label>
                  <label className="flex items-center gap-3 cursor-pointer p-3 rounded-lg hover:bg-gray-50 border border-gray-200">
                    <input
                      type="checkbox"
                      name="packageCrossFitTraining"
                      checked={formData.packageCrossFitTraining}
                      onChange={handleChange}
                      disabled={formData.membershipType === 'gold'}
                      className="w-5 h-5 text-blue-600 rounded disabled:opacity-50 disabled:cursor-not-allowed"
                    />
                    <span className="text-sm font-medium">CrossFit Training {formData.membershipType === 'gold' && '(Platinum/Diamond only)'}</span>
                  </label>
                  <label className="flex items-center gap-3 cursor-pointer p-3 rounded-lg hover:bg-gray-50 border border-gray-200">
                    <input
                      type="checkbox"
                      name="packageSpiviTraining"
                      checked={formData.packageSpiviTraining}
                      onChange={handleChange}
                      disabled={formData.membershipType === 'gold'}
                      className="w-5 h-5 text-blue-600 rounded disabled:opacity-50 disabled:cursor-not-allowed"
                    />
                    <span className="text-sm font-medium">Spivi – Spinning Training {formData.membershipType === 'gold' && '(Platinum/Diamond only)'}</span>
                  </label>
                  <label className="flex items-center gap-3 cursor-pointer p-3 rounded-lg hover:bg-gray-50 border border-gray-200">
                    <input
                      type="checkbox"
                      name="packageNutritionPlan"
                      checked={formData.packageNutritionPlan}
                      onChange={handleChange}
                      disabled={formData.membershipType === 'gold'}
                      className="w-5 h-5 text-blue-600 rounded disabled:opacity-50 disabled:cursor-not-allowed"
                    />
                    <span className="text-sm font-medium">Nutrition Plan (For Yearly Membership) {formData.membershipType === 'gold' && '(Platinum/Diamond only)'}</span>
                  </label>
                  <label className="flex items-center gap-3 cursor-pointer p-3 rounded-lg hover:bg-gray-50 border border-gray-200">
                    <input
                      type="checkbox"
                      name="packageReassessment"
                      checked={formData.packageReassessment}
                      onChange={handleChange}
                      className="w-5 h-5 text-blue-600 rounded"
                    />
                    <span className="text-sm font-medium">After every 45 days Reassessment</span>
                    </label>
                  </div>
                </div>

              {/* VIP Locker Section */}
              <div className="border-t border-gray-200 pt-6">
                <h3 className="text-sm font-bold text-gray-700 uppercase tracking-wide flex items-center gap-2 pb-2 border-b border-gray-200 mb-4">
                  <Shield className="w-4 h-4 text-purple-600" />
                  VIP Locker:
                </h3>
                <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                  <label className="flex items-center gap-3 cursor-pointer p-3 rounded-lg hover:bg-gray-50 border border-gray-200">
                    <input
                      type="checkbox"
                      name="vipLockerTshirt"
                      checked={formData.vipLockerTshirt}
                      onChange={handleChange}
                      className="w-5 h-5 text-purple-600 rounded"
                    />
                    <span className="text-sm font-medium">T-shirt</span>
                  </label>
                  <label className="flex items-center gap-3 cursor-pointer p-3 rounded-lg hover:bg-gray-50 border border-gray-200">
                    <input
                      type="checkbox"
                      name="vipLockerKits"
                      checked={formData.vipLockerKits}
                      onChange={handleChange}
                      className="w-5 h-5 text-purple-600 rounded"
                    />
                    <span className="text-sm font-medium">Kits</span>
                  </label>
                  <label className="flex items-center gap-3 cursor-pointer p-3 rounded-lg hover:bg-gray-50 border border-gray-200">
                    <input
                      type="checkbox"
                      name="vipLockerWaterBottle"
                      checked={formData.vipLockerWaterBottle}
                      onChange={handleChange}
                      className="w-5 h-5 text-purple-600 rounded"
                    />
                    <span className="text-sm font-medium">Water Bottle</span>
                  </label>
                  <div className="flex items-center gap-3 p-3 rounded-lg border border-gray-200 min-w-0">
                    <label className="text-sm font-medium whitespace-nowrap flex-shrink-0">Locker Allocated:</label>
                    <input
                      type="text"
                      name="vipLockerAllocated"
                      value={formData.vipLockerAllocated}
                      onChange={handleChange}
                      placeholder="Enter locker number"
                      className="flex-1 min-w-0 px-3 py-2 border border-gray-300 rounded-lg focus:border-purple-500 focus:ring-2 focus:ring-purple-200 outline-none text-sm"
                    />
                  </div>
                </div>
              </div>

              <div className="grid grid-cols-2 gap-8">

                {/* Interested In */}
            <div>
                  <h3 className="text-sm font-bold text-gray-700 uppercase tracking-wide flex items-center gap-2 pb-2 border-b border-gray-200 mb-3">
                    <Sparkles className="w-4 h-4 text-purple-600" />
                    Interested In:
                  </h3>
                  <div className="space-y-2">
                    <label className="flex items-center gap-3 cursor-pointer p-2 rounded-lg hover:bg-gray-50">
                      <input
                        type="checkbox"
                        name="interestedPT"
                        checked={formData.interestedPT}
                        onChange={handleChange}
                        className="w-5 h-5 text-purple-600 rounded"
                      />
                      <span className="text-sm">Personal Training</span>
                    </label>
                    <label className="flex items-center gap-3 cursor-pointer p-2 rounded-lg hover:bg-gray-50">
                      <input
                        type="checkbox"
                        name="interestedMassage"
                        checked={formData.interestedMassage}
                        onChange={handleChange}
                        className="w-5 h-5 text-purple-600 rounded"
                      />
                      <span className="text-sm">Massage and Steam</span>
                    </label>
                    <label className="flex items-center gap-3 cursor-pointer p-2 rounded-lg hover:bg-gray-50">
                      <input
                        type="checkbox"
                        name="interestedNutricafe"
                        checked={formData.interestedNutricafe}
                        onChange={handleChange}
                        className="w-5 h-5 text-purple-600 rounded"
                      />
                      <span className="text-sm">Nutricafe</span>
                    </label>
                    <label className="flex items-center gap-3 cursor-pointer p-2 rounded-lg hover:bg-gray-50">
                      <input
                        type="checkbox"
                        name="interestedSwimming"
                        checked={formData.interestedSwimming}
                        onChange={handleChange}
                        className="w-5 h-5 text-purple-600 rounded"
                      />
                      <span className="text-sm">Swimming</span>
                    </label>
                    <label className="flex items-center gap-3 cursor-pointer p-2 rounded-lg hover:bg-gray-50">
              <input 
                        type="checkbox"
                        name="interestedAerialYoga"
                        checked={formData.interestedAerialYoga}
                onChange={handleChange}
                        className="w-5 h-5 text-purple-600 rounded"
                      />
                      <span className="text-sm">Aerial Yoga, Trampoline, Bosu Ball</span>
                    </label>
                  </div>
                </div>
              </div>

              <p className="text-xs text-gray-500 italic mt-4 p-3 bg-amber-50 rounded-lg border border-amber-200">
                *Other than gym Activity all exercises are group exercise & batch wise, so member need to book appointment prior.
              </p>
            </div>

            {/* References Section */}
            <div className="p-6 bg-gray-50 space-y-4">
              <h3 className="text-sm font-bold text-gray-700 uppercase tracking-wide flex items-center gap-2 pb-2 border-b border-gray-200">
                <Users className="w-4 h-4 text-blue-600" />
                Two References
              </h3>

              <div className="space-y-3">
                <div className="flex items-center gap-3 min-w-0">
                  <span className="text-sm font-medium text-gray-600 w-6 flex-shrink-0">1.</span>
                  <label className="w-40 text-sm font-medium text-gray-600 flex-shrink-0">Name and contact:</label>
                  <input
                    type="text"
                    name="reference1Name"
                    value={formData.reference1Name}
                    onChange={handleChange}
                    className="flex-1 min-w-0 px-4 py-2 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                    placeholder="Name"
                  />
                  <input
                    type="tel"
                    name="reference1Contact"
                    value={formData.reference1Contact}
                    onChange={handleChange}
                    className="w-40 flex-shrink-0 px-4 py-2 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                    placeholder="Contact"
                  />
                </div>
                <div className="flex items-center gap-3 min-w-0">
                  <span className="text-sm font-medium text-gray-600 w-6 flex-shrink-0">2.</span>
                  <label className="w-40 text-sm font-medium text-gray-600 flex-shrink-0">Name and contact:</label>
                  <input
                    type="text"
                    name="reference2Name"
                    value={formData.reference2Name}
                    onChange={handleChange}
                    className="flex-1 min-w-0 px-4 py-2 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                    placeholder="Name"
                  />
              <input 
                type="tel"
                    name="reference2Contact"
                    value={formData.reference2Contact}
                onChange={handleChange}
                    className="w-40 flex-shrink-0 px-4 py-2 border border-gray-300 rounded-xl focus:ring-2 focus:ring-blue-500 outline-none"
                    placeholder="Contact"
              />
                </div>
            </div>
          </div>

            {/* Terms & Conditions Section - Always Visible for Printing */}
            <div className="p-6 space-y-4 print:break-before-page">
              <h3 className="text-sm font-bold text-gray-700 uppercase tracking-wide flex items-center gap-2 pb-2 border-b border-gray-200">
                <FileText className="w-4 h-4 text-blue-600" />
                GENERAL TERMS AND CONDITIONS FOR ADMISSION IN THE CLUB
              </h3>

              <div className="p-4 bg-gray-50 rounded-xl text-xs text-gray-600 space-y-2 border border-gray-200 print:bg-white print:border-black">
                <div className="space-y-1.5">
                  <p><strong>1.</strong> Rights of Admission Reserved.</p>
                  <p><strong>2.</strong> The XL gym is open to members of all communities irrespective of their caste or creed.</p>
                  <p><strong>3.</strong> All fees will be received strictly in advance at the time of admission.</p>
                  <p><strong>4.</strong> G.S.T. will be charged as applicable.</p>
                  <p><strong>5.</strong> Fees once paid will not be refunded under any circumstances/ Force majeure, termination.</p>
                  <p><strong>6.</strong> Members shall use the equipment/facilities with due care and caution and keep the same in its proper place after use. Any loses or damage to the equipment resulting from careless handling will have to compensate the losses to the concerned member/s.</p>
                  <p><strong>7.</strong> Members are not allowed to exchange their mobile no's with staff, if anyone exchanged responsibility is their own management will be not responsible of future consequences.</p>
                  <p><strong>8.</strong> Equipment's installed at the XL gym are of high quality and are manufactured & supplied by agencies from outside India. Therefore, servicing (in case of breakdown) & maintenance duration may be affected due to supply of spares/customs clearance etc. or any other reason beyond the control of the XL gym, members will not be entitled to claim compensation or refund.</p>
                  <p><strong>9.</strong> Members shall avail the facilities at their own risk and liability and the XL gym will not be liable for any loss or damage arising from the same.</p>
                  <p><strong>10.</strong> All the ancillary non-paid services being used by a member is at his/her own risk, (including but not limited to shower, valet parking etc.)</p>
                  <p><strong>11.</strong> Valuables/electronic gadgets/belongings brought and given by the members to keep in the locker for safe custody will be accepted strictly at the concerned members' risk. The XL gym will be not responsible for any loss or damage to the same.</p>
                  <p><strong>12.</strong> Medical checkups are advisable from time to time - a no objection certificate from your physician is mandatory at the time of joining and/or subsequently from time to time at the XL gym request.</p>
                  <p><strong>13.</strong> During the program, regular medical check-ups, and/or treatment are recommended for member/s at their own cost.</p>
                  <p><strong>14.</strong> Members enrolling by not disclosing a history of previous illness/ ailments/ operations/prior it/this programs/ post-pregnancy etc. do so at their own risk.</p>
                  <p><strong>15.</strong> Any ailment occurring during the period of membership, after admission, has to be reported to the XL gym immediately.</p>
                  <p><strong>16.</strong> Extension of the program is not permissible if the member is absent, or for any other reason whatsoever, at the XL gym for part/all days missed out during the period of membership, except the medical condition with proper documentation.</p>
                  <p><strong>17.</strong> Names of those members who are in arrears of fees will be struck off from the register and re-admission will be granted only after payment of arrears, and may also be subject to penalties, interest or late fees.</p>
                  <p><strong>18.</strong> If any member is enrolling for three time continuously, after 3rd membership he will not be considered as an old member; he will be considered as a new member of the XL gym. After the expiry of 3 years the XL gym will destroy all the data/C.C.T.V. footage of the member.</p>
                  <p><strong>19.</strong> Members can claim any data/C.C.T.V. footage from the XL gym after making legal compliance with due process of law.</p>
                  <p><strong>20.</strong> The XL gym has the right to enforce rules and regulations from time to time and they are subject to change according to the prevailing condition in the center. A notice put up on the Notice Board will be deemed to have been served on all members.</p>
                  <p><strong>21.</strong> Space available for usage to members may be increased/decreased as per circumstances/availability.</p>
                  <p><strong>22.</strong> Time available for usage/training can be increased/decreased as per circumstances/availability.</p>
                  <p><strong>23.</strong> If any member commits breach of any terms and condition of the club then club shall have the right to terminate the membership without refunding paid fees.</p>
                  <p><strong>24.</strong> Dress Code: i. For Ladies: Slacks/Tights and T-shirts/ Track suits. ii. For gents: Track suits/Shorts and T-shirts.</p>
                  <p><strong>25.</strong> Outside footwear will not be allowed in the gym.</p>
                  <p><strong>26.</strong> Members are requested to carry their own towel and drinking water for hygienic reasons.</p>
                  <p><strong>27.</strong> Results of the various training programs, classes or specialized programs vary from person to person and are not guaranteed.</p>
                  <p><strong>28.</strong> Admission fees of a member will be valid only for 3 months after the expiry of membership.(Non Refundable)</p>
                  <p><strong>29.</strong> If any accidental injury or death occurs to any members in club premises then club will not be responsible for said incident, nor will be liable to pay any compensation.</p>
                  <p><strong>30.</strong> No extra facilities will be provided to any specific member/s other than what the member has enrolled for.</p>
                  <p><strong>31.</strong> Whenever there is a power cut or load shedding, the XL gym is not bound to provide for any alternative source of power (generator etc.).</p>
                  <p><strong>32.</strong> Members should maintain complete silence in the Gym premises.</p>
                  <p><strong>33.</strong> If any member wants to transfer their membership then he/she need to submit E-Mail/ written letter to concerned authority along with transfer charges of RS 2899/-</p>
                  <p><strong>34.</strong> Use of mobile phone inside Gym hall is strictly prohibited and in the other areas of the XL gym it should be kept in silent mode.</p>
                  <p><strong>35.</strong> Members carrying out their own workout pattern do so at their own risk. The XL gym is not responsible for any accidental damage caused due to unadvised exercise schedule and/ or use of exercise equipment.</p>
                  <p><strong>36.</strong> The XL gym can contact members for any kind of promotion/offer/scheme etc. even after he/she ceases to be a member.</p>
                  <p><strong>37.</strong> The member agrees that in the event of any dispute between the XL gym and the member Sangli court shall have exclusive jurisdiction.</p>
                  <p><strong>38.</strong> The XL gym will take photos and videos without individual consent of member for gym promotion purpose.</p>
                  <p><strong>39.</strong> Members shall be bound to take his/ her personal data i.e. measurement, BCA etc. valid after one month after his/ her membership expires, after expiry of one month members will not have any right to claim any type of data from the XL gym.</p>
                  <p><strong>40.</strong> Membership is valid only after signing and/or disclaimer form/s.</p>
                  <p><strong>41.</strong> The XL gym information(data) is on digital format(i.e. Software, App) so if any miscarriage / loss of information (data) occurs due to some technical problem; the club won't be responsible for it.</p>
                  <p><strong>42.</strong> It is responsibility of the member to collect the proper physical payment receipt after making the payment otherwise he/she will not be permitted to use the services.</p>
                  <p><strong>43.</strong> Music & T.V. rights reserved to administration.</p>
                  <p><strong>44.</strong> The member will not provoke/induce any of the the XL gym staff to give him any services for which he has not paid the adequate fees.</p>
                  <p><strong>45.</strong> Members are not allowed to bring and not to accompany any person on the gym floor who is not a member of the gym.</p>
                  <p><strong>46.</strong> Members are not allowed to bring any child or animal/bird etc. in the club.</p>
                </div>
              </div>

              {/* Disclaimer Section */}
              <div className="p-4 bg-red-50 rounded-xl border border-red-200 mb-4">
                <h4 className="font-bold text-red-800 text-sm mb-3 flex items-center gap-2">
                  <Shield className="w-4 h-4" />
                  DISCLAIMER
                </h4>
                <div className="text-xs text-gray-700 space-y-2">
                  <p>I fully understand and acknowledge that (a) exercising includes activities which may be strenuous and are subjective to risk of serious injury, disability, and death; (b) these risks may result not only from my actions, inactions, or negligence, but also the actions, inactions, or negligence of others, or conditions or equipment used; and (c) there may be other risks not known to me or not reasonably foreseeable at the time. I assume all foregoing risks and accept personal responsibility for the damages following such injury, disability, or death. I release and waive of any claim whatsoever against The XL Gym or any of their agents or employees.</p>
                  <p className="font-medium text-red-700">I hereby represent I am in good physical condition and have no disability, impairment or ailment preventing me from engaging in active or passive exercise that would be aggravated by this type of exercise.</p>
                  <p>I have read and understood the above terms and conditions. I have been given the opportunity to ask any questions. I have voluntarily agreed to assume all risks and responsibility. I hereby certify that the information provided by me in this form is true.</p>
                </div>
              </div>

              <div className="space-y-3 p-4 bg-blue-50 rounded-xl border border-blue-200">
                <label className="flex items-start gap-3 cursor-pointer">
                  <input
                    type="checkbox"
                    name="termsAccepted"
                    checked={formData.termsAccepted}
                    onChange={handleChange}
                    className="w-5 h-5 text-blue-600 rounded mt-0.5"
                    required
                  />
                  <span className="text-sm text-gray-700">
                    I have carefully and truly read the above terms and conditions along with disclaimer and/or disclaimer form/s and am signing it of my own free will, with the knowledge that the same are bound on me.
                  </span>
                </label>
                <label className="flex items-start gap-3 cursor-pointer">
                  <input
                    type="checkbox"
                    name="disclaimerAccepted"
                    checked={formData.disclaimerAccepted}
                    onChange={handleChange}
                    className="w-5 h-5 text-blue-600 rounded mt-0.5"
                    required
                  />
                  <span className="text-sm text-gray-700">
                    I accept and acknowledge all the terms, conditions and disclaimers mentioned above.
                  </span>
                </label>
              </div>

              {/* Signature Section */}
              <div className="space-y-4 pt-4 border-t border-gray-200">
                <div className="bg-blue-50 border border-blue-200 rounded-lg p-3 mb-4">
                  <p className="text-xs text-blue-800 font-semibold">
                    💡 <strong>Digital Signature:</strong> Use touchscreen/tablet for best experience, or mouse on desktop. 
                    Works great on mobile devices and tablets!
                  </p>
                </div>
                <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                  <div>
                    <SignaturePad
                      label="Member's Signature"
                      required={true}
                      onSignatureChange={(dataUrl) => setFormData(prev => ({ ...prev, memberSignature: dataUrl || '' }))}
                      initialSignature={formData.memberSignature || null}
                      height={120}
                    />
                  </div>
                  <div>
                    <label className="block text-sm font-bold text-gray-900 mb-2">
                      Signature Date <span className="text-red-500">*</span>
                    </label>
                    <input
                      type="date"
                      name="signatureDate"
                      value={formData.signatureDate}
                      onChange={handleChange}
                      className="w-full px-4 py-2.5 border-2 border-gray-300 rounded-xl text-sm font-medium focus:ring-2 focus:ring-[#87CEEB] focus:border-[#87CEEB]"
                      required
                    />
                  </div>
                </div>
              </div>
            </div>

            {/* Page 3: Medical History Form */}
            <div className="bg-white rounded-2xl shadow-xl border border-gray-100 overflow-hidden print:shadow-none print:border print:border-gray-300 print:break-before-page mt-6">
              <div className="p-6 space-y-6">
                <h2 className="text-xl font-bold text-gray-900 text-center uppercase tracking-wide border-b-2 border-gray-300 pb-3">
                  MEDICAL HISTORY
                </h2>
                
                <div className="text-xs text-gray-600 space-y-2 bg-blue-50 p-4 rounded-lg border border-blue-200">
                  <p className="font-semibold">Confidential Information:</p>
                  <p>The information provided in this form is confidential and will not be shared with any third party without your written consent, except as required by law.</p>
                  <p className="font-semibold mt-2">Your Medical History is very important for both you and for us to understand what exercise regime will suit you. Please devote some time and carefully fill in the details asked for below.</p>
                </div>

                {/* Initial Questions */}
                <div className="space-y-4">
                  <div className="flex items-center gap-4">
                    <span className="text-sm font-medium text-gray-700">Did you engage in physical exercise before?</span>
                    <label className="flex items-center gap-2">
                      <input type="radio" name="exercisedBefore" value="yes" checked={formData.exercisedBefore === true} onChange={() => setFormData(prev => ({ ...prev, exercisedBefore: true }))} className="w-4 h-4" />
                      <span className="text-sm">YES</span>
                    </label>
                    <label className="flex items-center gap-2">
                      <input type="radio" name="exercisedBefore" value="no" checked={formData.exercisedBefore === false} onChange={() => setFormData(prev => ({ ...prev, exercisedBefore: false }))} className="w-4 h-4" />
                      <span className="text-sm">NO</span>
                    </label>
                  </div>
                  
                  <div className="flex items-center gap-4">
                    <span className="text-sm font-medium text-gray-700">What is the purpose of joining gym?</span>
                    <input
                      type="text"
                      name="purposeOfJoining"
                      value={formData.purposeOfJoining}
                      onChange={handleChange}
                      className="flex-1 px-4 py-2 border border-gray-300 rounded-lg text-sm"
                      placeholder="Enter purpose"
                    />
                  </div>
                </div>

                {/* PAR-Q Questions */}
                <div className="space-y-4 border-t border-gray-300 pt-4">
                  <h3 className="text-sm font-bold text-gray-800 uppercase mb-3">Physical Activity Readiness Questionnaire (PAR-Q)</h3>
                  <p className="text-xs text-gray-600 mb-4">Please answer YES or NO for each question for the past 1st Year, 2nd Year, and 3rd Year:</p>
                  
                  {[
                    { key: 'parQHeartCondition', label: 'Has your doctor said that you have a heart condition and you should only do activity recommended by a doctor?' },
                    { key: 'parQChestPainActivity', label: 'Do you experience chest pain when you do physical activity?' },
                    { key: 'parQChestPainPastMonth', label: 'Have you had chest pain while doing physical activity in past 1 month?' },
                    { key: 'parQDizziness', label: 'Do you Experience unconsciousness or loss of balance due to dizziness?' },
                    { key: 'parQBoneJointProblem', label: 'Do you have bone or joint problem (e.g. Back, Knee or hip) that could become worse when doing physical activity?' }
                  ].map((question, idx) => (
                    <div key={idx} className="border-b border-gray-200 pb-3">
                      <p className="text-sm font-medium text-gray-700 mb-2">{idx + 1}. {question.label}</p>
                      <div className="grid grid-cols-4 gap-4 text-xs">
                        <div></div>
                        <div className="text-center font-semibold">1st Year</div>
                        <div className="text-center font-semibold">2nd Year</div>
                        <div className="text-center font-semibold">3rd Year</div>
                        <div className="font-medium">YES</div>
                        {[1, 2, 3].map(year => (
                          <label key={year} className="flex justify-center">
                            <input
                              type="checkbox"
                              checked={(formData[question.key as keyof MemberFormData] as any)?.[`year${year}`] || false}
                              onChange={(e) => {
                                const current = formData[question.key as keyof MemberFormData] as any;
                                setFormData(prev => ({
                                  ...prev,
                                  [question.key]: { ...current, [`year${year}`]: e.target.checked }
                                }));
                              }}
                              className="w-4 h-4"
                            />
                          </label>
                        ))}
                        <div className="font-medium">NO</div>
                        {[1, 2, 3].map(year => (
                          <label key={year} className="flex justify-center">
                            <input
                              type="checkbox"
                              checked={!((formData[question.key as keyof MemberFormData] as any)?.[`year${year}`] || false)}
                              onChange={(e) => {
                                const current = formData[question.key as keyof MemberFormData] as any;
                                setFormData(prev => ({
                                  ...prev,
                                  [question.key]: { ...current, [`year${year}`]: !e.target.checked }
                                }));
                              }}
                              className="w-4 h-4"
                            />
                          </label>
                        ))}
                      </div>
                    </div>
                  ))}
                  
                  <div className="bg-yellow-50 border border-yellow-200 p-3 rounded-lg mt-4">
                    <p className="text-xs font-semibold text-yellow-800">If you answered YES to any question:</p>
                    <p className="text-xs text-gray-700">You will have to get a clearance letter from your doctor before you begin an exercise program.</p>
                    <p className="text-xs font-semibold text-yellow-800 mt-2">If you answered NO to all questions:</p>
                    <p className="text-xs text-gray-700">You can start your workouts.</p>
                  </div>
                </div>

                {/* Health History Form */}
                <div className="space-y-4 border-t border-gray-300 pt-4">
                  <h3 className="text-sm font-bold text-gray-800 uppercase mb-3">HEALTH HISTORY FORM - DO YOU NOW OR HAVE YOU HAD IN THE PAST</h3>
                  
                  {[
                    { key: 'healthHistoryHeartProblems', label: 'History of heart problems.' },
                    { key: 'healthHistoryBloodPressure', label: 'Increased blood pressure.' },
                    { key: 'healthHistoryDiabetes', label: 'Diabetes.' },
                    { key: 'healthHistoryChronicIllness', label: 'Any chronic illness or condition.' },
                    { key: 'healthHistoryRecentSurgery', label: 'Recent surgery.' },
                    { key: 'healthHistoryPregnancy', label: 'Pregnancy.' },
                    { key: 'healthHistoryThyroid', label: 'Thyroid condition.' },
                    { key: 'healthHistoryPCOD', label: 'P.C.O.D.' },
                    { key: 'healthHistoryCholesterol', label: 'Increased blood cholesterol.' },
                    { key: 'healthHistoryHernia', label: 'Hernia.' },
                    { key: 'healthHistoryCancer', label: 'Do you deal with any cancer disease.' },
                    { key: 'healthHistoryCorona', label: 'Corona.' }
                  ].map((condition, idx) => (
                    <div key={idx} className="border-b border-gray-200 pb-2">
                      <p className="text-sm font-medium text-gray-700 mb-2">{idx + 1}. {condition.label}</p>
                      <div className="grid grid-cols-4 gap-4 text-xs">
                        <div></div>
                        <div className="text-center font-semibold">1st Year</div>
                        <div className="text-center font-semibold">2nd Year</div>
                        <div className="text-center font-semibold">3rd Year</div>
                        <div className="font-medium">YES</div>
                        {[1, 2, 3].map(year => (
                          <label key={year} className="flex justify-center">
                            <input
                              type="checkbox"
                              checked={(formData[condition.key as keyof MemberFormData] as any)?.[`year${year}`] || false}
                              onChange={(e) => {
                                const current = formData[condition.key as keyof MemberFormData] as any;
                                setFormData(prev => ({
                                  ...prev,
                                  [condition.key]: { ...current, [`year${year}`]: e.target.checked }
                                }));
                              }}
                              className="w-4 h-4"
                            />
                          </label>
                        ))}
                        <div className="font-medium">NO</div>
                        {[1, 2, 3].map(year => (
                          <label key={year} className="flex justify-center">
                            <input
                              type="checkbox"
                              checked={!((formData[condition.key as keyof MemberFormData] as any)?.[`year${year}`] || false)}
                              onChange={(e) => {
                                const current = formData[condition.key as keyof MemberFormData] as any;
                                setFormData(prev => ({
                                  ...prev,
                                  [condition.key]: { ...current, [`year${year}`]: !e.target.checked }
                                }));
                              }}
                              className="w-4 h-4"
                            />
                          </label>
                        ))}
                      </div>
                    </div>
                  ))}
                  
                  {/* Vaccination Details */}
                  <div className="border-b border-gray-200 pb-3">
                    <p className="text-sm font-medium text-gray-700 mb-2">13. Vaccination Details</p>
                    <div className="flex gap-6">
                      <label className="flex items-center gap-2">
                        <input type="checkbox" name="vaccinationFirst" checked={formData.vaccinationFirst} onChange={handleChange} className="w-4 h-4" />
                        <span className="text-sm">1st</span>
                      </label>
                      <label className="flex items-center gap-2">
                        <input type="checkbox" name="vaccinationSecond" checked={formData.vaccinationSecond} onChange={handleChange} className="w-4 h-4" />
                        <span className="text-sm">2nd</span>
                      </label>
                      <label className="flex items-center gap-2">
                        <input type="checkbox" name="vaccinationBooster" checked={formData.vaccinationBooster} onChange={handleChange} className="w-4 h-4" />
                        <span className="text-sm">Booster</span>
                      </label>
                    </div>
                  </div>
                  
                  {/* Habits */}
                  <div className="border-b border-gray-200 pb-3">
                    <p className="text-sm font-medium text-gray-700 mb-2">14. Any Habits</p>
                    <input
                      type="text"
                      name="habits"
                      value={formData.habits}
                      onChange={handleChange}
                      className="w-full px-4 py-2 border border-gray-300 rounded-lg text-sm"
                      placeholder="Specify habits"
                    />
                  </div>
                  
                  {/* Other Medical Conditions */}
                  <div>
                    <p className="text-sm font-medium text-gray-700 mb-2">Do you have any other medical conditions that should be known, If Yes</p>
                    <textarea
                      name="otherMedicalConditions"
                      value={formData.otherMedicalConditions}
                      onChange={handleChange}
                      rows={3}
                      className="w-full px-4 py-2 border border-gray-300 rounded-lg text-sm"
                      placeholder="Specify other medical conditions"
                    />
                  </div>
                </div>

                {/* Signatures for Medical History */}
                <div className="grid grid-cols-2 gap-6 border-t border-gray-300 pt-4 mt-6">
                  <div>
                    <p className="text-sm font-medium text-gray-700 mb-2">Name of Front Desk Officer</p>
                    <input
                      type="text"
                      name="frontDeskOfficerName"
                      value={formData.frontDeskOfficerName}
                      onChange={handleChange}
                      className="w-full px-4 py-2 border-b-2 border-gray-300 text-sm"
                    />
                  </div>
                  <div>
                    <SignaturePad
                      label="Signature of Front Desk Officer"
                      required={false}
                      onSignatureChange={(dataUrl) => setFormData(prev => ({ ...prev, frontDeskOfficerSignature: dataUrl || '' }))}
                      initialSignature={formData.frontDeskOfficerSignature || null}
                      height={100}
                    />
                  </div>
                  <div>
                    <SignaturePad
                      label="Member's Signature"
                      required={false}
                      onSignatureChange={(dataUrl) => setFormData(prev => ({ ...prev, memberSignature: dataUrl || '' }))}
                      initialSignature={formData.memberSignature || null}
                      height={100}
                    />
                  </div>
                  <div>
                    <p className="text-sm font-medium text-gray-700 mb-2">Members Name</p>
                    <input
                      type="text"
                      value={formData.fullName}
                      readOnly
                      className="w-full px-4 py-2 border-b-2 border-gray-300 text-sm bg-gray-50"
                    />
                  </div>
                </div>
              </div>
            </div>

            {/* Page 4: Consent-Disclaimer Form */}
            <div className="bg-white rounded-2xl shadow-xl border border-gray-100 overflow-hidden print:shadow-none print:border print:border-gray-300 print:break-before-page mt-6">
              <div className="p-6 space-y-4">
                <h2 className="text-xl font-bold text-gray-900 text-center uppercase tracking-wide border-b-2 border-gray-300 pb-3">
                  the XL gym Consent - Disclaimer
                </h2>
                
                <div className="grid grid-cols-2 gap-6 text-xs text-gray-700 space-y-2">
                  <div>
                    <p className="font-semibold mb-2">A. I do hereby give my consent to participate in the physical fitness exercise/program/package conducted at the XL gym club/studios.</p>
                    <p><strong>1.</strong> Benefits of Exercise: Increased work capacity, improved cardiovascular efficiency, strength, flexibility, power, endurance, and body composition.</p>
                    <p><strong>2.</strong> Types of Activities: Aerobic activities (treadmill, walking, running, cycling, rowing, group aerobics, swimming), callisthenics, and weight lifting.</p>
                    <p><strong>3.</strong> General Health Benefits & Disclaimers: Benefits for heart, lungs, muscles, and joints, but such effects cannot be guaranteed.</p>
                    <p><strong>4.</strong> Health Risks and Precautions: Acknowledges that reactions of heart/lung/blood vessel systems to exercise are unpredictable, detailing risks like abnormal changes in blood pressure or heart attacks, and potential injuries from weight lifting or calisthenics if warm-up/procedures are not followed.</p>
                    <p><strong>5.</strong> Gym Liability Waiver (Injuries): States that the XL gym "shall not be liable for any damage arising from injuries sustained by me while and during the exercise program or thereafter."</p>
                    <p><strong>6.</strong> Voluntary Participation & Health Conditions: Recognizes voluntary use of the gym and states that the undersigned has no medical, physical, mental, or emotional health conditions that would hinder participation.</p>
                    <p><strong>7.</strong> Awareness of Risks & Medical Clearance: Warrants physical fitness, acknowledges risks, and emphasizes the member's responsibility to obtain medical clearance.</p>
                    <p><strong>8.</strong> Equipment Use: States that it can be dangerous to use equipment without familiarity and requires obtaining competent instructions.</p>
                    <p><strong>9.</strong> Minor Member Clause & Indemnification: For members under 18, the parent/guardian assumes full responsibility for injury/loss and agrees to indemnify and hold harmless the XL gym and its personnel from negligence, claims, demands, and liabilities.</p>
                  </div>
                  <div>
                    <p><strong>10.</strong> Release and Assumption of Risk: Explicitly states the document serves as a release and assumption of risk for the member's heirs, executors, and family members.</p>
                    <p><strong>11.</strong> Photo Consent: Grants permission for photos of progress to be taken and used by the XL gym for advertising.</p>
                    <p><strong>12.</strong> Medical Testing Disclaimer: Clarifies that gym testing and evaluation are not a replacement for medical tests or physician services.</p>
                    <p><strong>13.</strong> Member Responsibility for Health Care: States the member is "ultimately responsible for my health care" and agrees to comply with gym rules and regulations.</p>
                    <p><strong>14.</strong> Use of Facilities & Non-Member Access: Member acknowledges proper use of facilities. Granting access to non-members incurs full responsibility for claims and risks loss of membership.</p>
                    <p><strong>15.</strong> Valuables & Supplements: Members are responsible for their valuables, fees are non-refundable/non-transferable, and while supplements are recommended, their consumption is at the member's own risk, requiring physician consultation.</p>
                    <p><strong>16.</strong> Clinical/Physical Contact: Mentions that clinical and/or physical contact for purposes like range of motion, stretching, and teaching technique may occur between the trainer, member, and other members.</p>
                    <p><strong>17.</strong> Medical Insurance Recommendation: Strongly recommends participants have medical insurance and submit doctor's clearance.</p>
                    <p><strong>18.</strong> Food/Drinks/Smoking Rules: Restricts food/drink intake before/after exercise and prohibits smoking during workouts.</p>
                    <p><strong>19.</strong> Medical Conditions & Indemnity: Acknowledges that exercise can precipitate or aggravate medical conditions and indemnifies the XL gym against such occurrences.</p>
                    <p><strong>20.</strong> Slippery Surfaces & Indemnity: Understands and accepts risks from slippery surfaces (sweating, water, oil) and agrees to take precautions, indemnifying the gym for incidents arising from such events.</p>
                  </div>
                </div>
                
                <div className="border-t border-gray-300 pt-4 mt-4">
                  <label className="flex items-start gap-3 cursor-pointer">
                    <input
                      type="checkbox"
                      name="consentAccepted"
                      checked={formData.consentAccepted}
                      onChange={handleChange}
                      className="w-5 h-5 text-blue-600 rounded mt-0.5"
                      required
                    />
                    <span className="text-sm text-gray-700">
                      I have read and understood all the above consent and disclaimer clauses (Points 1-20) and agree to be bound by them.
                    </span>
                  </label>
                </div>
                
                <div className="flex justify-end pt-4">
                  <div className="text-center">
                    <div className="w-48 h-12 border-b-2 border-gray-400 mb-2"></div>
                    <p className="text-sm text-gray-600 font-medium">Signature</p>
                  </div>
                </div>
              </div>
            </div>

            {/* Page 5: Service-Specific Consents */}
            <div className="bg-white rounded-2xl shadow-xl border border-gray-100 overflow-hidden print:shadow-none print:border print:border-gray-300 print:break-before-page mt-6">
              <div className="p-6 space-y-6">
                <h2 className="text-xl font-bold text-gray-900 text-center uppercase tracking-wide border-b-2 border-gray-300 pb-3">
                  Service-Specific Consents
                </h2>
                
                {/* Section B: Massage */}
                {(formData.interestedMassage) && (
                  <div className="border border-gray-300 rounded-lg p-4">
                    <h3 className="text-sm font-bold text-gray-800 uppercase mb-3">Section B: In case I am opting for Massage</h3>
                    <div className="text-xs text-gray-700 space-y-2">
                      <p><strong>1.</strong> Member understands that the massage therapist does not diagnose illness, prescribe medicine, or perform bone/joint manipulations.</p>
                      <p><strong>2.</strong> Massage is not a substitute for medical examination/diagnosis, and the member must see a physician for ailments.</p>
                      <p><strong>3.</strong> Member declares known medical conditions in the prescribed form and agrees to keep the therapist updated on their health.</p>
                      <p><strong>4.</strong> Member is informed about the use of various substances (oil, powder, ointments) during massage and potential side effects, absolving the gym/masseur of responsibility.</p>
                      <p><strong>5.</strong> Member is informed about potential slippery conditions or difficulties with equipment and agrees to exercise care, absolving the gym of responsibility for mishaps.</p>
                      <div className="mt-3">
                        <p className="font-semibold mb-2">6. Areas to exclude from massage:</p>
                        <textarea
                          name="massageExcludedAreas"
                          value={formData.massageExcludedAreas}
                          onChange={handleChange}
                          rows={2}
                          className="w-full px-3 py-2 border border-gray-300 rounded text-sm"
                          placeholder="Specify areas (a) and (b)"
                        />
                      </div>
                    </div>
                    <label className="flex items-start gap-2 mt-3 cursor-pointer">
                      <input type="checkbox" name="massageConsentAccepted" checked={formData.massageConsentAccepted} onChange={handleChange} className="w-4 h-4 mt-0.5" />
                      <span className="text-xs text-gray-700">I accept and agree to the above massage consent terms.</span>
                    </label>
                  </div>
                )}
                
                {/* Section C: Personal Training */}
                {(formData.interestedPT) && (
                  <div className="border border-gray-300 rounded-lg p-4">
                    <h3 className="text-sm font-bold text-gray-800 uppercase mb-3">Section C: In case I am opting for Personal Training</h3>
                    <div className="text-xs text-gray-700 space-y-2">
                      <p><strong>1.</strong> Workout time will be finalized before personal training sessions start.</p>
                      <p><strong>2.</strong> Sessions are conducted strictly as per schedule; no extensions for missed sessions. If a member is absent for a scheduled session, they can be marked absent. Acknowledges that results may vary.</p>
                      <p><strong>3.</strong> Personal training is strictly on an alternate day basis, but daily training is optional with an additional fee. Member acknowledges potential physical contact during classes and consents to it, absolving the XL gym and instructors from injury/discomfort liability.</p>
                    </div>
                    <div className="mt-3">
                      <label className="flex items-center gap-2 cursor-pointer">
                        <input type="checkbox" name="ptDailyTraining" checked={formData.ptDailyTraining} onChange={handleChange} className="w-4 h-4" />
                        <span className="text-xs text-gray-700">I opt for daily training (with additional fee)</span>
                      </label>
                    </div>
                    <label className="flex items-start gap-2 mt-3 cursor-pointer">
                      <input type="checkbox" name="ptConsentAccepted" checked={formData.ptConsentAccepted} onChange={handleChange} className="w-4 h-4 mt-0.5" />
                      <span className="text-xs text-gray-700">I accept and agree to the above personal training consent terms.</span>
                    </label>
                  </div>
                )}
                
                {/* Section D: Swimming */}
                {(formData.interestedSwimming) && (
                  <div className="border border-gray-300 rounded-lg p-4">
                    <h3 className="text-sm font-bold text-gray-800 uppercase mb-3">Section D: In case I am opting for Swimming</h3>
                    <div className="text-xs text-gray-700 space-y-2">
                      <p><strong>1.</strong> Member will strictly follow gym rules and not violate rules during swimming.</p>
                      <p><strong>2.</strong> Member is aware of risks and precautions.</p>
                      <p><strong>3.</strong> Member will read and follow instructions on the swimming area/notice board.</p>
                      <p><strong>4.</strong> Member understands the need to wear proper swimming costumes.</p>
                      <div className="mt-2">
                        <p className="font-semibold mb-2">5. Skin allergy to chemicals used in swimming pool:</p>
                        <div className="flex gap-4">
                          <label className="flex items-center gap-2">
                            <input type="radio" name="swimmingSkinAllergy" checked={formData.swimmingSkinAllergy === true} onChange={() => setFormData(prev => ({ ...prev, swimmingSkinAllergy: true }))} className="w-4 h-4" />
                            <span className="text-xs">Yes</span>
                          </label>
                          <label className="flex items-center gap-2">
                            <input type="radio" name="swimmingSkinAllergy" checked={formData.swimmingSkinAllergy === false} onChange={() => setFormData(prev => ({ ...prev, swimmingSkinAllergy: false }))} className="w-4 h-4" />
                            <span className="text-xs">No</span>
                          </label>
                        </div>
                      </div>
                      <p><strong>6.</strong> Member indemnifies the gym against all claims, losses, and damages arising from negligence or recklessness.</p>
                      <p><strong>7.</strong> Member agrees to follow pre & post-treatment instructions, confirms the accuracy of their provided information, and assumes responsibility for their health/wellbeing/nutrition, absolving the gym from liability for adverse effects from the swimming program.</p>
                    </div>
                    <label className="flex items-start gap-2 mt-3 cursor-pointer">
                      <input type="checkbox" name="swimmingConsentAccepted" checked={formData.swimmingConsentAccepted} onChange={handleChange} className="w-4 h-4 mt-0.5" />
                      <span className="text-xs text-gray-700">I accept and agree to the above swimming consent terms.</span>
                    </label>
                  </div>
                )}
                
                {/* Section E: Nutricafe */}
                {(formData.interestedNutricafe) && (
                  <div className="border border-gray-300 rounded-lg p-4">
                    <h3 className="text-sm font-bold text-gray-800 uppercase mb-3">Section E: In case I am opting for Nutricafe</h3>
                    <div className="text-xs text-gray-700 space-y-2">
                      <p><strong>1.</strong> Outlines the general terms and conditions for "Meals" (products).</p>
                      <p><strong>2.</strong> Advises members to read terms carefully before ordering to understand changes, problems, and other information.</p>
                      <p><strong>3.</strong> Describes the service as a premium meal delivery subscription using seasonal, sustainable, nutrient-rich, high-protein foods.</p>
                      <p><strong>4.</strong> Strongly suggests seeking medical advice before starting any nutritional program, stating their information is not medical advice. Disclaims responsibility for disregarding professional medical advice based on their publications or communications.</p>
                      <p><strong>5.</strong> States that if the member has medical conditions affecting dietary requirements (allergies, intolerances, illnesses), they must not use the services or seek medical advice beforehand.</p>
                    </div>
                    <label className="flex items-start gap-2 mt-3 cursor-pointer">
                      <input type="checkbox" name="nutricafeConsentAccepted" checked={formData.nutricafeConsentAccepted} onChange={handleChange} className="w-4 h-4 mt-0.5" />
                      <span className="text-xs text-gray-700">I accept and agree to the above Nutricafe consent terms.</span>
                    </label>
                  </div>
                )}
              </div>
            </div>

            {/* Page 6: Additional Terms & Signatures */}
            <div className="bg-white rounded-2xl shadow-xl border border-gray-100 overflow-hidden print:shadow-none print:border print:border-gray-300 print:break-before-page mt-6">
              <div className="p-6 space-y-6">
                {/* Declaration */}
                <div className="border border-gray-300 rounded-lg p-4 bg-gray-50">
                  <p className="text-sm font-semibold text-gray-800 leading-relaxed">
                    I do hereby declare that with the best of my knowledge I had given all the true and correct information in the Admission form, General Terms and Conditions for admission in health club, health Inventory questionnaire with free consent and have signed the above consent after reading it carefully and fully understanding the meaning thereof.
                  </p>
                  <label className="flex items-start gap-2 mt-3 cursor-pointer">
                    <input type="checkbox" name="declarationAccepted" checked={formData.declarationAccepted} onChange={handleChange} className="w-4 h-4 mt-0.5" required />
                    <span className="text-xs text-gray-700">I accept the above declaration.</span>
                  </label>
                </div>
                
                {/* Service Details */}
                <div>
                  <h3 className="text-sm font-bold text-gray-800 uppercase mb-3">Service Details</h3>
                  <textarea
                    name="serviceDetails"
                    value={formData.serviceDetails}
                    onChange={handleChange}
                    rows={3}
                    className="w-full px-4 py-2 border border-gray-300 rounded-lg text-sm"
                    placeholder="Enter service details"
                  />
                </div>
                
                {/* Interested in Services */}
                <div>
                  <h3 className="text-sm font-bold text-gray-800 uppercase mb-3 text-center">Interested in availing the following services from the XL gym:</h3>
                  <div className="grid grid-cols-3 gap-4 mt-4">
                    {[
                      { key: 'interestedPT', label: 'Personal Training' },
                      { key: 'interestedMassage', label: 'Massage & Steam' },
                      { key: 'interestedNutricafe', label: 'Nutricafe' },
                      { key: 'interestedSwimming', label: 'Swimming' },
                      { key: 'interestedAerialYoga', label: 'Aerial Yoga' }
                    ].map((service) => (
                      <label key={service.key} className="flex items-center gap-2 cursor-pointer p-2 border border-gray-300 rounded hover:bg-gray-50">
                        <input
                          type="checkbox"
                          name={service.key}
                          checked={formData[service.key as keyof MemberFormData] as boolean}
                          onChange={handleChange}
                          className="w-4 h-4"
                        />
                        <span className="text-sm text-gray-700">{service.label}</span>
                      </label>
                    ))}
                  </div>
                </div>
                
                {/* Financial Details */}
                <div className="grid grid-cols-1 md:grid-cols-2 gap-6 border-t border-gray-300 pt-4">
                  <div className="space-y-2">
                    <p className="text-sm font-medium text-gray-700">Fees</p>
                    <div className="flex items-center gap-2 min-w-0">
                      <span className="text-sm flex-shrink-0">Rs.</span>
                      <input
                        type="text"
                        name="feesAmount"
                        value={formData.feesAmount}
                        onChange={handleChange}
                        className="flex-1 min-w-0 px-3 py-2 border-b-2 border-gray-300 text-sm"
                        placeholder="Amount"
                      />
                      <label className="text-sm flex-shrink-0 whitespace-nowrap">Paid Date:</label>
                      <input
                        type="date"
                        name="feesPaidDate"
                        value={formData.feesPaidDate}
                        onChange={handleChange}
                        className="flex-shrink-0 px-3 py-2 border-b-2 border-gray-300 text-sm"
                      />
                    </div>
                  </div>
                  
                  <div className="space-y-2">
                    <p className="text-sm font-medium text-gray-700">Course</p>
                    <div className="flex items-center gap-2 min-w-0">
                      <input
                        type="text"
                        name="courseDetails"
                        value={formData.courseDetails}
                        onChange={handleChange}
                        className="flex-1 min-w-0 px-3 py-2 border-b-2 border-gray-300 text-sm"
                        placeholder="Course details"
                      />
                      <label className="text-sm flex-shrink-0 whitespace-nowrap">Rec. No.:</label>
                      <input
                        type="text"
                        name="receiptNumber"
                        value={formData.receiptNumber}
                        onChange={handleChange}
                        className="w-32 flex-shrink-0 px-3 py-2 border-b-2 border-gray-300 text-sm"
                        placeholder="Receipt No."
                      />
                    </div>
                  </div>
                  
                  <div className="space-y-2 md:col-span-2">
                    <p className="text-sm font-medium text-gray-700">Balance (if any)</p>
                    <div className="flex items-center gap-2 min-w-0">
                      <span className="text-sm flex-shrink-0">Rs.</span>
                      <input
                        type="text"
                        name="balanceAmount"
                        value={formData.balanceAmount}
                        onChange={handleChange}
                        className="flex-1 min-w-0 px-3 py-2 border-b-2 border-gray-300 text-sm"
                        placeholder="Balance amount"
                      />
                      <label className="text-sm flex-shrink-0 whitespace-nowrap">Date:</label>
                      <input
                        type="date"
                        name="balanceDate"
                        value={formData.balanceDate}
                        onChange={handleChange}
                        className="flex-shrink-0 px-3 py-2 border-b-2 border-gray-300 text-sm"
                      />
                    </div>
                  </div>
                </div>
                
                {/* Signatures */}
                <div className="space-y-4 border-t border-gray-300 pt-4">
                  <div className="bg-blue-50 border border-blue-200 rounded-lg p-3 mb-4">
                    <p className="text-xs text-blue-800 font-semibold">
                      💡 <strong>Digital Signature:</strong> Use touchscreen/tablet for best experience, or mouse on desktop.
                    </p>
                  </div>
                  <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <div>
                      <SignaturePad
                        label="Signature of the Member"
                        required={false}
                        onSignatureChange={(dataUrl) => setFormData(prev => ({ ...prev, memberSignature: dataUrl || '' }))}
                        initialSignature={formData.memberSignature || null}
                        height={120}
                      />
                    </div>
                    <div>
                      <SignaturePad
                        label="Signature of Parent or Guardian"
                        required={false}
                        onSignatureChange={(dataUrl) => setFormData(prev => ({ ...prev, parentGuardianSignature: dataUrl || '' }))}
                        initialSignature={formData.parentGuardianSignature || null}
                        height={120}
                      />
                      <p className="text-xs text-gray-500 mt-2">(if Guardian kindly attach proof of legal guardianship)</p>
                    <input
                      type="text"
                      name="parentGuardianName"
                      value={formData.parentGuardianName}
                      onChange={handleChange}
                      className="w-full mt-2 px-3 py-2 border-b-2 border-gray-300 text-sm"
                      placeholder="Name"
                    />
                  </div>
                  <div>
                    <p className="text-sm font-medium text-gray-700 mb-2">Counselor's Sign</p>
                    <div className="w-full h-12 border-b-2 border-gray-300"></div>
                    <input
                      type="text"
                      name="counselorName"
                      value={formData.counselorName}
                      onChange={handleChange}
                      className="w-full mt-2 px-3 py-2 border-b-2 border-gray-300 text-sm"
                      placeholder="Counselor Name"
                    />
                  </div>
                </div>
              </div>
            </div>

            {/* Receipt Section - Show if fees are paid */}
            {formData.feesAmount && parseFloat(formData.feesAmount) > 0 && (
              <div className="p-6 bg-gradient-to-br from-blue-50 to-indigo-50 border-t border-gray-200 print:break-before-page">
                <h3 className="text-lg font-bold text-gray-900 uppercase tracking-wide mb-4 text-center">
                  Payment Receipt
                </h3>
                <div className="bg-white rounded-xl shadow-lg border-2 border-blue-200 p-6 max-w-4xl mx-auto">
                  {/* Receipt Header */}
                  <div className="bg-gradient-to-r from-[#5AB9EA] to-[#87CEEB] text-white p-4 rounded-t-lg mb-4">
                    <div className="flex items-center justify-between">
                      <div>
                        <h2 className="text-2xl font-black tracking-wide">the XL gym</h2>
                        <p className="text-sm italic mt-1">Fitness is life by the gym</p>
                      </div>
                      <div className="text-right text-sm">
                        <p><strong>Address:</strong> Kisan Chowk, Market Yard, South Shivaji Nagar 2, Sangli 416 416</p>
                        <p><strong>Phone:</strong> 8686152777, 8686162777</p>
                        <p><strong>Email:</strong> thexlgym@gmail.com</p>
                        <p><strong>GSTIN:</strong> 27AAMFT8335K1ZI</p>
                      </div>
                    </div>
                  </div>

                  {/* Receipt Title */}
                  <div className="text-center mb-6 pb-4 border-b-3 border-[#87CEEB]">
                    <h2 className="text-3xl font-black text-[#1e40af] mb-2">RECEIPT</h2>
                    <div className="text-[#5AB9EA] font-bold text-sm">
                      Receipt No: {formData.receiptNumber || 'AUTO'} | Member ID: {formData.membershipId || 'AUTO'}
                    </div>
                  </div>

                  {/* Receipt Content */}
                  <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mb-6">
                    <div className="md:col-span-2 space-y-4">
                      <div>
                        <label className="block text-xs font-bold text-gray-600 uppercase mb-1">Receipt No.:</label>
                        <div className="text-base font-bold border-b-2 border-[#87CEEB] pb-1">
                          {formData.receiptNumber || 'AUTO-GENERATED'}
                        </div>
                      </div>
                      <div>
                        <label className="block text-xs font-bold text-gray-600 uppercase mb-1">Date:</label>
                        <div className="text-base font-bold border-b-2 border-[#87CEEB] pb-1">
                          {formData.feesPaidDate ? new Date(formData.feesPaidDate).toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' }) : new Date().toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' })}
                        </div>
                      </div>
                      <div>
                        <label className="block text-xs font-bold text-gray-600 uppercase mb-1">Received with Thanks from:</label>
                        <div className="text-base font-bold border-b-2 border-[#87CEEB] pb-1">
                          {formData.fullName || 'Member Name'}
                        </div>
                      </div>
                      <div>
                        <label className="block text-xs font-bold text-gray-600 uppercase mb-1">A sum of Rupees:</label>
                        <div className="text-xl font-black text-[#10B981] border-b-2 border-[#87CEEB] pb-1">
                          ₹{parseFloat(formData.feesAmount || '0').toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })} /-
                        </div>
                      </div>
                      <div className="grid grid-cols-2 gap-4">
                        <div>
                          <label className="block text-xs font-bold text-gray-600 uppercase mb-1">Payment Mode:</label>
                          <div className="text-base font-bold border-b-2 border-[#87CEEB] pb-1">
                            Cash / Card
                          </div>
                        </div>
                        <div>
                          <label className="block text-xs font-bold text-gray-600 uppercase mb-1">Program / Facility:</label>
                          <div className="text-base font-bold border-b-2 border-[#87CEEB] pb-1">
                            {formData.membershipType ? formData.membershipType.charAt(0).toUpperCase() + formData.membershipType.slice(1) + ' Membership' : 'Membership'}
                          </div>
                        </div>
                      </div>
                    </div>

                    {/* Payment Breakdown */}
                    <div className="bg-gradient-to-br from-gray-50 to-gray-100 rounded-lg p-4 border-2 border-gray-200">
                      <div className="font-black text-sm text-[#1e40af] mb-3 text-center pb-2 border-b-2 border-gray-300">
                        Payment Breakdown
                      </div>
                      <div className="space-y-2">
                        <div className="flex justify-between text-sm font-bold bg-white p-2 rounded">
                          <span>Subtotal:</span>
                          <span>₹{(parseFloat(formData.feesAmount || '0') / 1.18).toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}</span>
                        </div>
                        <div className="flex justify-between text-sm font-bold bg-white p-2 rounded">
                          <span>SGST 9%:</span>
                          <span>₹{((parseFloat(formData.feesAmount || '0') / 1.18) * 0.09).toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}</span>
                        </div>
                        <div className="flex justify-between text-sm font-bold bg-white p-2 rounded">
                          <span>CGST 9%:</span>
                          <span>₹{((parseFloat(formData.feesAmount || '0') / 1.18) * 0.09).toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}</span>
                        </div>
                        <div className="flex justify-between text-base font-black bg-gradient-to-r from-[#1e40af] to-[#3b82f6] text-white p-3 rounded mt-2">
                          <span>TOTAL:</span>
                          <span>₹{parseFloat(formData.feesAmount || '0').toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}</span>
                        </div>
                      </div>
                    </div>
                  </div>

                  {/* Footer Note */}
                  <div className="text-center text-xs text-gray-600 bg-yellow-50 p-2 rounded mb-4">
                    (Subject to Realisation of Cheque)
                  </div>

                  {/* Signature */}
                  <div className="text-right">
                    <div className="w-48 h-12 border-t-2 border-[#1e40af] ml-auto mb-2"></div>
                    <p className="font-black text-[#1e40af] text-sm">Authorized Signature</p>
                    <p className="text-xs text-gray-500">the XL gym</p>
                  </div>
                </div>
              </div>
            )}

            {/* Submit Button */}
            <div className="p-6 bg-gradient-to-r from-blue-600 to-indigo-600 print:hidden">
              <button
                type="submit"
                disabled={isSubmitting || !formData.termsAccepted || !formData.disclaimerAccepted}
                className="w-full flex items-center justify-center gap-3 py-4 bg-white text-blue-600 rounded-xl font-bold text-lg hover:bg-blue-50 transition-all disabled:opacity-50 disabled:cursor-not-allowed shadow-lg"
              >
                {isSubmitting ? (
                  <>
                    <div className="w-5 h-5 border-2 border-blue-600 border-t-transparent rounded-full animate-spin"></div>
                    Registering Member...
                  </>
                ) : (
                  <>
                    <Save className="w-5 h-5" />
                    Register Member
                  </>
                )}
            </button>
            </div>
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
          
          /* Force page break before Terms & Conditions */
          .print\\:break-before-page {
            page-break-before: always;
            break-before: page;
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
          
          /* Ensure proper borders for print */
          .print\\:border-black {
            border-color: #000 !important;
          }
          
          /* Ensure text is black for print */
          .print\\:text-black {
            color: #000 !important;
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
