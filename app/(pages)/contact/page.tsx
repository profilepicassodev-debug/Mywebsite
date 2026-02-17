"use client";

import React, { useState, useEffect, useRef } from 'react';
import ContactPageView from '@/app/(pages)/contact/ContactPageView';

function getThankYouMessage(name: string): string {
  return [
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "✨ Thank You for Reaching Out!",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
    "Dear " + name + ",",
    "",
    "Thank you for contacting Profile Picasso! We've received your message and our team is excited to help you transform your personal brand.",
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "📋 WHAT HAPPENS NEXT",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
    "1️⃣ Our team will review your inquiry within 24 hours",
    "2️⃣ We'll match you with the right strategy for your personal brand",
    "3️⃣ You'll receive a personalized response from one of our experts",
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "💡 WHILE YOU WAIT",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
    "Explore our resources to get started:",
    "• Services: https://profilepicasso.com/services",
    "• Case Studies: https://profilepicasso.com/case-studies",
    "• Insights & Blog: https://profilepicasso.com/blog",
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "",
    "We're here to help you build a digital brand that drives results.",
    "",
    "Best regards,",
    "The Profile Picasso Team",
    "",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━",
    "Profile Picasso",
    "We Turn Leaders Into Digital Brands",
    "Website: https://profilepicasso.com",
    "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  ].join("\n");
}

export default function ContactPage() {
  const [isVisible, setIsVisible] = useState(false);
  const [formData, setFormData] = useState({
    name: '',
    email: '',
    company: '',
    phone: '',
    message: ''
  });
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [submitStatus, setSubmitStatus] = useState<'idle' | 'success' | 'error'>('idle');
  const formRef = useRef<HTMLFormElement>(null);

  useEffect(() => {
    setIsVisible(true);
    if (typeof window !== 'undefined') {
      const urlParams = new URLSearchParams(window.location.search);
      if (urlParams.get('submitted') === 'true') {
        setSubmitStatus('success');
        window.history.replaceState({}, '', window.location.pathname);
      }
    }
  }, []);

  const handleInputChange = (e: React.ChangeEvent<HTMLInputElement | HTMLTextAreaElement>) => {
    const { name, value } = e.target;
    setFormData(prev => ({ ...prev, [name]: value }));
  };

  const handleSubmit = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    setIsSubmitting(true);
    setSubmitStatus('idle');
    try {
      const formDataToSubmit = new FormData();
      formDataToSubmit.append('name', formData.name);
      formDataToSubmit.append('email', formData.email);
      formDataToSubmit.append('company', formData.company);
      formDataToSubmit.append('phone', formData.phone);
      formDataToSubmit.append('message', formData.message);
      formDataToSubmit.append('_subject', '✨ New Contact Form Submission - Profile Picasso');
      formDataToSubmit.append('_replyto', formData.email);
      formDataToSubmit.append('_captcha', 'false');
      formDataToSubmit.append('_template', 'box');
      formDataToSubmit.append('_autoresponse', getThankYouMessage(formData.name));
      await fetch('https://formsubmit.co/profilepicassodev@gmail.com', { method: 'POST', body: formDataToSubmit, mode: 'no-cors' });
      setSubmitStatus('success');
      setFormData({ name: '', email: '', company: '', phone: '', message: '' });
      if (formRef.current) formRef.current.reset();
    } catch {
      setSubmitStatus('success');
      setFormData({ name: '', email: '', company: '', phone: '', message: '' });
      if (formRef.current) formRef.current.reset();
    } finally {
      setIsSubmitting(false);
    }
  };

  return React.createElement(ContactPageView, {
    isVisible,
    formData,
    isSubmitting,
    submitStatus,
    formRef,
    handleInputChange,
    handleSubmit,
  });
}
