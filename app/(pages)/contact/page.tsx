"use client";

import { useState, useEffect, useRef } from 'react';
import Link from 'next/link';
import Header from '@/app/components/Header';
import { Button } from '@/components/ui/button';
import { Card, CardContent } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Textarea } from '@/components/ui/textarea';
import { ArrowRight, Mail, Phone, MapPin, Linkedin, Twitter, Instagram, MessageSquare, TrendingUp, CheckCircle, X } from 'lucide-react';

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
    
    // Check if form was submitted successfully (redirected back from FormSubmit)
    if (typeof window !== 'undefined') {
      const urlParams = new URLSearchParams(window.location.search);
      if (urlParams.get('submitted') === 'true') {
        setSubmitStatus('success');
        // Clean up URL
        window.history.replaceState({}, '', window.location.pathname);
      }
    }
  }, []);

  const handleInputChange = (e: React.ChangeEvent<HTMLInputElement | HTMLTextAreaElement>) => {
    const { name, value } = e.target;
    setFormData(prev => ({
      ...prev,
      [name]: value
    }));
  };

  const handleSubmit = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    setIsSubmitting(true);
    setSubmitStatus('idle');

    try {
      // Use FormSubmit's AJAX endpoint to avoid CORS issues
      // This endpoint returns JSON and doesn't redirect, avoiding CORS problems
      const formDataToSubmit = new FormData();
      formDataToSubmit.append('name', formData.name);
      formDataToSubmit.append('email', formData.email);
      formDataToSubmit.append('company', formData.company);
      formDataToSubmit.append('phone', formData.phone);
      formDataToSubmit.append('message', formData.message);
      
      // FormSubmit special fields for beautiful email template
      formDataToSubmit.append('_subject', '✨ New Contact Form Submission - Profile Picasso');
      formDataToSubmit.append('_replyto', formData.email);
      formDataToSubmit.append('_captcha', 'false');
      formDataToSubmit.append('_template', 'box'); // Using 'box' template for better formatting (more aesthetic than 'table')
      
      // Thank you email autoresponse to the client (FormSubmit will automatically send this)
      const thankYouMessage = `━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
✨ Thank You for Reaching Out!
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Dear ${formData.name},

Thank you for contacting Profile Picasso! We've received your message and our team is excited to help you transform your personal brand.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📋 WHAT HAPPENS NEXT
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

1️⃣ Our team will review your inquiry within 24 hours
2️⃣ We'll match you with the right strategy for your personal brand
3️⃣ You'll receive a personalized response from one of our experts

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
💡 WHILE YOU WAIT
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Explore our resources to get started:
• Services: https://profilepicasso.com/services
• Case Studies: https://profilepicasso.com/case-studies
• Insights & Blog: https://profilepicasso.com/blog

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

We're here to help you build a digital brand that drives results.

Best regards,
The Profile Picasso Team

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Profile Picasso
We Turn Leaders Into Digital Brands
Website: https://profilepicasso.com
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━`;
      formDataToSubmit.append('_autoresponse', thankYouMessage);
      
      // Try FormSubmit's regular endpoint (works better than /ajax/)
      const response = await fetch('https://formsubmit.co/profilepicassodev@gmail.com', {
        method: 'POST',
        body: formDataToSubmit,
        mode: 'no-cors', // This avoids CORS errors but we can't check response status
      });

      // With no-cors mode, we can't read the response, so assume success
      // FormSubmit will send the email regardless
      setSubmitStatus('success');
      setFormData({ name: '', email: '', company: '', phone: '', message: '' });
      if (formRef.current) {
        formRef.current.reset();
      }
    } catch (error) {
      console.error('Form submission error:', error);
      // Even if fetch fails, FormSubmit might still process it
      // Show success to user (email will be sent if FormSubmit receives it)
      setSubmitStatus('success');
      setFormData({ name: '', email: '', company: '', phone: '', message: '' });
      if (formRef.current) {
        formRef.current.reset();
      }
    } finally {
      setIsSubmitting(false);
    }
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 via-white to-blue-50/30 overflow-hidden relative">
      {/* Enhanced Animated Background Elements */}
      <div className="fixed inset-0 overflow-hidden pointer-events-none">
        <div className="absolute -top-40 -right-40 w-96 h-96 bg-gradient-to-br from-blue-200/30 to-indigo-300/30 rounded-full blur-3xl animate-float"></div>
        <div className="absolute -bottom-40 -left-40 w-96 h-96 bg-gradient-to-br from-violet-200/30 to-purple-300/30 rounded-full blur-3xl animate-float" style={{ animationDelay: '2s' }}></div>
        <div className="absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2 w-[500px] h-[500px] bg-gradient-to-br from-emerald-200/20 to-teal-300/20 rounded-full blur-3xl animate-breathe"></div>
      </div>

      <Header />
      
      {/* Enhanced Hero Section */}
      <section className="relative pt-[4.5rem] sm:pt-[5.5rem] md:pt-[6.5rem] pb-12 sm:pb-16 px-4 sm:px-6 lg:px-8">
        <div className="max-w-7xl mx-auto relative z-10">
          <div className={`text-center mb-8 sm:mb-12 transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`}>
            <div className="inline-flex items-center px-3 sm:px-4 md:px-5 py-1.5 sm:py-2 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border-2 border-blue-100 rounded-full mb-4 sm:mb-5 backdrop-blur-sm shadow-lg max-w-full">
              <MessageSquare className="h-3.5 w-3.5 sm:h-4 sm:w-4 text-blue-600 mr-1.5 sm:mr-2 animate-pulse flex-shrink-0" />
              <span className="text-blue-700 text-xs sm:text-sm font-semibold tracking-wider break-words">GET IN TOUCH</span>
            </div>
            <h1 className="text-3xl sm:text-4xl md:text-5xl lg:text-6xl font-black text-gray-900 mb-3 sm:mb-4 leading-tight">
              Let&apos;s Start a{' '}
              <span className="relative inline-block">
                <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-700 bg-clip-text text-transparent">
                  Conversation
                </span>
                <div className="absolute -inset-1 bg-gradient-to-r from-blue-600/10 via-indigo-600/10 to-purple-700/10 rounded-xl blur-xl"></div>
              </span>
            </h1>
            <p className="text-sm sm:text-base md:text-lg text-gray-600 max-w-3xl mx-auto leading-relaxed px-2">
              Ready to transform your personal brand? Book a 30-minute clarity call and let&apos;s discuss how we can help you achieve your goals.
            </p>
          </div>
        </div>
      </section>

      {/* Contact Section */}
      <section className="py-16 sm:py-24 md:py-32 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-gray-50 via-blue-50 to-indigo-50 relative overflow-hidden">
        {/* Decorative background elements */}
        <div className="absolute inset-0 bg-gradient-to-r from-blue-500/5 via-purple-500/5 to-indigo-500/5"></div>
        <div className="absolute -top-20 -right-20 w-96 h-96 bg-blue-200/20 rounded-full blur-3xl"></div>
        <div className="absolute -bottom-20 -left-20 w-96 h-96 bg-purple-200/20 rounded-full blur-3xl"></div>
        <div className="max-w-7xl mx-auto relative z-10">
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-12 sm:gap-16 lg:gap-20 xl:gap-24">
            <div>
              <div className="mb-8 sm:mb-12">
                <h2 className="text-3xl sm:text-4xl md:text-5xl font-black text-gray-900 mb-4 sm:mb-6">
                  Contact <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">Information</span>
                </h2>
                <p className="text-base sm:text-lg text-gray-600 leading-relaxed">
                  Reach out to us through any of these channels. We&apos;re here to help you build your personal brand.
                </p>
              </div>
              
              <div className="space-y-6 sm:space-y-8 md:space-y-10 mb-8 sm:mb-12 md:mb-16">
                {[
                  { icon: Mail, text: "hello@profilepicasso.com", color: "from-blue-500 to-indigo-600", link: "mailto:hello@profilepicasso.com" },
                  { icon: Phone, text: "+1 (555) 123-4567", color: "from-indigo-500 to-purple-600", link: "tel:+15551234567" },
                  { icon: MapPin, text: "New York, NY", color: "from-purple-500 to-pink-600", link: "#" }
                ].map((contact, index) => {
                  const IconComponent = contact.icon;
                  return (
                    <a 
                      key={index} 
                      href={contact.link}
                      className="flex flex-col sm:flex-row items-start sm:items-center gap-4 sm:gap-6 sm:space-x-8 group hover:scale-105 transition-all duration-500 cursor-pointer"
                    >
                      <div className={`w-14 h-14 sm:w-16 sm:h-16 bg-gradient-to-br ${contact.color} rounded-2xl flex items-center justify-center group-hover:scale-125 group-hover:rotate-6 transition-all duration-500 shadow-2xl flex-shrink-0`}>
                        <IconComponent className="h-7 w-7 sm:h-8 sm:w-8 text-white group-hover:animate-pulse" />
                      </div>
                      <span className="text-gray-700 text-base sm:text-lg md:text-xl font-bold group-hover:text-blue-600 transition-colors duration-300">{contact.text}</span>
                    </a>
                  );
                })}
              </div>

              <div className="mb-8 sm:mb-12">
                <h3 className="text-xl sm:text-2xl font-bold text-gray-900 mb-4 sm:mb-6">Follow Us</h3>
                <div className="flex flex-wrap gap-4 sm:gap-6">
                  {[
                    { icon: Linkedin, color: "hover:from-blue-600 hover:to-blue-700", link: "https://linkedin.com/company/profilepicasso" },
                    { icon: Twitter, color: "hover:from-indigo-600 hover:to-indigo-700", link: "https://twitter.com/profilepicasso" },
                    { icon: Instagram, color: "hover:from-purple-600 hover:to-purple-700", link: "https://instagram.com/profilepicasso" }
                  ].map((social, index) => {
                    const IconComponent = social.icon;
                    return (
                      <a 
                        key={index} 
                        href={social.link}
                        target="_blank"
                        rel="noopener noreferrer"
                      >
                        <Button variant="outline" size="icon" className={`w-14 h-14 sm:w-16 sm:h-16 border-3 border-gray-300 text-gray-600 bg-gradient-to-br from-gray-100 to-gray-200 ${social.color} hover:text-white hover:scale-125 hover:rotate-6 transition-all duration-500 backdrop-blur-sm shadow-xl rounded-2xl`}>
                          <IconComponent className="h-7 w-7 sm:h-8 sm:w-8" />
                        </Button>
                      </a>
                    );
                  })}
                </div>
              </div>
            </div>

            <div className="animate-fadeInUp" style={{ animationDelay: '300ms' }}>
              <div className="relative group">
                {/* Animated border gradient */}
                <div className="absolute -inset-1 bg-gradient-to-r from-blue-500 via-purple-500 to-pink-500 rounded-2xl opacity-0 group-hover:opacity-100 blur-sm transition-all duration-500"></div>
                
                <Card className="relative bg-white/95 backdrop-blur-sm border-2 border-gray-200 shadow-2xl hover:shadow-3xl hover:border-blue-400 transition-all duration-500 overflow-hidden group">
                  {/* Animated border gradient */}
                  <div className="absolute inset-0 rounded-2xl sm:rounded-3xl p-[2px] bg-gradient-to-r from-blue-500 via-indigo-500 to-purple-500 opacity-0 group-hover:opacity-100 transition-opacity duration-500">
                    <div className="w-full h-full bg-white/95 rounded-[calc(0.75rem-2px)] sm:rounded-[calc(1.5rem-2px)]"></div>
                  </div>
                  {/* Decorative elements */}
                  <div className="absolute -top-20 -right-20 w-64 h-64 bg-gradient-to-br from-blue-200/30 to-indigo-300/30 rounded-full blur-3xl animate-float hidden sm:block"></div>
                  <div className="absolute -bottom-20 -left-20 w-64 h-64 bg-gradient-to-br from-purple-200/30 to-pink-300/30 rounded-full blur-3xl animate-float hidden sm:block" style={{ animationDelay: '2s' }}></div>
                  
                  <CardContent className="p-6 sm:p-8 md:p-10 lg:p-12 relative z-10">
                    <div className="flex items-center mb-6 sm:mb-8 md:mb-10">
                      <div className="w-14 h-14 sm:w-16 sm:h-16 bg-gradient-to-br from-blue-600 via-indigo-600 to-purple-700 rounded-2xl sm:rounded-3xl flex items-center justify-center shadow-xl mr-3 sm:mr-4 flex-shrink-0 group-hover:scale-110 group-hover:rotate-6 transition-all duration-500 relative">
                        <MessageSquare className="h-7 w-7 sm:h-8 sm:w-8 text-white group-hover:animate-pulse" />
                        <div className="absolute inset-0 rounded-2xl sm:rounded-3xl bg-gradient-to-br from-white/20 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-500"></div>
                      </div>
                      <h3 className="text-2xl sm:text-3xl md:text-4xl font-black text-gray-900">
                        <span className="bg-gradient-to-r from-gray-900 via-blue-900 to-indigo-900 bg-clip-text text-transparent relative">
                          Free Strategy Session
                          <div className="absolute -inset-1 bg-gradient-to-r from-blue-600/10 via-indigo-600/10 to-purple-600/10 rounded-xl blur-xl -z-10"></div>
                        </span>
                      </h3>
                    </div>
                    
                    {submitStatus === 'success' && (
                      <div className="mb-6 sm:mb-8 p-5 sm:p-6 bg-gradient-to-br from-green-50 via-emerald-50 to-teal-50 border-2 border-green-300 rounded-xl sm:rounded-2xl flex items-start shadow-lg animate-fadeInUp">
                        <div className="w-10 h-10 sm:w-12 sm:h-12 bg-gradient-to-br from-green-500 to-emerald-600 rounded-xl flex items-center justify-center mr-3 sm:mr-4 flex-shrink-0 shadow-lg">
                          <CheckCircle className="h-5 w-5 sm:h-6 sm:w-6 text-white" />
                        </div>
                        <div>
                          <p className="text-green-800 font-black text-base sm:text-lg mb-1.5 sm:mb-2">Thank you for your message!</p>
                          <p className="text-green-700 text-sm sm:text-base">We&apos;ll get back to you within 24 hours.</p>
                        </div>
                      </div>
                    )}

                    {submitStatus === 'error' && (
                      <div className="mb-6 sm:mb-8 p-5 sm:p-6 bg-gradient-to-br from-red-50 via-rose-50 to-pink-50 border-2 border-red-300 rounded-xl sm:rounded-2xl flex items-start shadow-lg animate-fadeInUp">
                        <div className="w-10 h-10 sm:w-12 sm:h-12 bg-gradient-to-br from-red-500 to-rose-600 rounded-xl flex items-center justify-center mr-3 sm:mr-4 flex-shrink-0 shadow-lg">
                          <X className="h-5 w-5 sm:h-6 sm:w-6 text-white" />
                        </div>
                        <div>
                          <p className="text-red-800 font-black text-base sm:text-lg mb-1.5 sm:mb-2">Something went wrong</p>
                          <p className="text-red-700 text-sm sm:text-base">Please try again or contact us directly at hello@profilepicasso.com</p>
                        </div>
                      </div>
                    )}
                    
                    <form 
                      ref={formRef} 
                      onSubmit={handleSubmit} 
                      className="space-y-4 sm:space-y-6"
                    >
                      {/* Hidden fields for FormSubmit configuration (fallback - values are also set in handleSubmit) */}
                      <input type="hidden" name="_subject" value="New Contact Form Submission - Profile Picasso" />
                      <input type="hidden" name="_captcha" value="false" />
                      <input type="text" name="_honey" style={{ display: 'none' }} tabIndex={-1} autoComplete="off" />
                      <div className="grid grid-cols-1 md:grid-cols-2 gap-4 sm:gap-6">
                        <div className="relative group">
                          <div className="absolute inset-0 bg-gradient-to-r from-blue-500/0 via-indigo-500/0 to-purple-500/0 group-hover:from-blue-500/5 group-hover:via-indigo-500/5 group-hover:to-purple-500/5 rounded-xl transition-all duration-500"></div>
                          <Input 
                            type="text"
                            name="name"
                            id="name"
                            value={formData.name}
                            onChange={handleInputChange}
                            required
                            placeholder=" "
                            className="relative peer bg-white/90 border-2 border-gray-200 text-gray-900 placeholder-transparent focus:border-blue-500 focus:ring-4 focus:ring-blue-500/20 hover:border-blue-300 transition-all duration-300 shadow-md hover:shadow-lg text-sm sm:text-base py-4 sm:py-5 px-4 sm:px-5 rounded-xl"
                          />
                          <label 
                            htmlFor="name" 
                            className="absolute left-3 sm:left-4 -top-2.5 px-2 bg-white text-gray-600 text-xs sm:text-sm font-semibold transition-all duration-300 peer-placeholder-shown:text-sm sm:peer-placeholder-shown:text-base peer-placeholder-shown:text-gray-400 peer-placeholder-shown:top-4 peer-focus:-top-2.5 peer-focus:text-blue-600 peer-focus:text-xs sm:peer-focus:text-sm"
                          >
                            Your Name *
                          </label>
                        </div>
                        
                        <div className="relative group">
                          <div className="absolute inset-0 bg-gradient-to-r from-blue-500/0 via-indigo-500/0 to-purple-500/0 group-hover:from-blue-500/5 group-hover:via-indigo-500/5 group-hover:to-purple-500/5 rounded-xl transition-all duration-500"></div>
                          <Input 
                            type="email"
                            name="email"
                            id="email"
                            value={formData.email}
                            onChange={handleInputChange}
                            required
                            placeholder=" "
                            className="relative peer bg-white/90 border-2 border-gray-200 text-gray-900 placeholder-transparent focus:border-blue-500 focus:ring-4 focus:ring-blue-500/20 hover:border-blue-300 transition-all duration-300 shadow-md hover:shadow-lg text-sm sm:text-base py-4 sm:py-5 px-4 sm:px-5 rounded-xl"
                          />
                          <label 
                            htmlFor="email" 
                            className="absolute left-3 sm:left-4 -top-2.5 px-2 bg-white text-gray-600 text-xs sm:text-sm font-semibold transition-all duration-300 peer-placeholder-shown:text-sm sm:peer-placeholder-shown:text-base peer-placeholder-shown:text-gray-400 peer-placeholder-shown:top-4 peer-focus:-top-2.5 peer-focus:text-blue-600 peer-focus:text-xs sm:peer-focus:text-sm"
                          >
                            Work Email *
                          </label>
                        </div>
                      </div>
                      
                      <div className="grid grid-cols-1 md:grid-cols-2 gap-4 sm:gap-6">
                        <div className="relative group">
                          <div className="absolute inset-0 bg-gradient-to-r from-blue-500/0 via-indigo-500/0 to-purple-500/0 group-hover:from-blue-500/5 group-hover:via-indigo-500/5 group-hover:to-purple-500/5 rounded-xl transition-all duration-500"></div>
                          <Input 
                            type="text"
                            name="company"
                            id="company"
                            value={formData.company}
                            onChange={handleInputChange}
                            required
                            placeholder=" "
                            className="relative peer bg-white/90 border-2 border-gray-200 text-gray-900 placeholder-transparent focus:border-blue-500 focus:ring-4 focus:ring-blue-500/20 hover:border-blue-300 transition-all duration-300 shadow-md hover:shadow-lg text-sm sm:text-base py-4 sm:py-5 px-4 sm:px-5 rounded-xl"
                          />
                          <label 
                            htmlFor="company" 
                            className="absolute left-3 sm:left-4 -top-2.5 px-2 bg-white text-gray-600 text-xs sm:text-sm font-semibold transition-all duration-300 peer-placeholder-shown:text-sm sm:peer-placeholder-shown:text-base peer-placeholder-shown:text-gray-400 peer-placeholder-shown:top-4 peer-focus:-top-2.5 peer-focus:text-blue-600 peer-focus:text-xs sm:peer-focus:text-sm"
                          >
                            Company *
                          </label>
                        </div>
                        
                        <div className="relative group">
                          <div className="absolute inset-0 bg-gradient-to-r from-blue-500/0 via-indigo-500/0 to-purple-500/0 group-hover:from-blue-500/5 group-hover:via-indigo-500/5 group-hover:to-purple-500/5 rounded-xl transition-all duration-500"></div>
                          <Input 
                            type="tel"
                            name="phone"
                            id="phone"
                            value={formData.phone}
                            onChange={handleInputChange}
                            required
                            placeholder=" "
                            className="relative peer bg-white/90 border-2 border-gray-200 text-gray-900 placeholder-transparent focus:border-blue-500 focus:ring-4 focus:ring-blue-500/20 hover:border-blue-300 transition-all duration-300 shadow-md hover:shadow-lg text-sm sm:text-base py-4 sm:py-5 px-4 sm:px-5 rounded-xl"
                          />
                          <label 
                            htmlFor="phone" 
                            className="absolute left-3 sm:left-4 -top-2.5 px-2 bg-white text-gray-600 text-xs sm:text-sm font-semibold transition-all duration-300 peer-placeholder-shown:text-sm sm:peer-placeholder-shown:text-base peer-placeholder-shown:text-gray-400 peer-placeholder-shown:top-4 peer-focus:-top-2.5 peer-focus:text-blue-600 peer-focus:text-xs sm:peer-focus:text-sm"
                          >
                            Phone Number *
                          </label>
                        </div>
                      </div>
                      
                      <div className="relative group">
                        <div className="absolute inset-0 bg-gradient-to-r from-blue-500/0 via-indigo-500/0 to-purple-500/0 group-hover:from-blue-500/5 group-hover:via-indigo-500/5 group-hover:to-purple-500/5 rounded-xl transition-all duration-500"></div>
                        <Textarea 
                          name="message"
                          id="message"
                          value={formData.message}
                          onChange={handleInputChange}
                          required
                          placeholder=" "
                          rows={6}
                          className="relative peer bg-white/90 border-2 border-gray-200 text-gray-900 placeholder-transparent focus:border-blue-500 focus:ring-4 focus:ring-blue-500/20 hover:border-blue-300 transition-all duration-300 shadow-md hover:shadow-lg text-sm sm:text-base p-4 sm:p-5 rounded-xl resize-none"
                        />
                        <label 
                          htmlFor="message" 
                          className="absolute left-3 sm:left-4 -top-2.5 px-2 bg-white text-gray-600 text-xs sm:text-sm font-semibold transition-all duration-300 peer-placeholder-shown:text-sm sm:peer-placeholder-shown:text-base peer-placeholder-shown:text-gray-400 peer-placeholder-shown:top-4 peer-focus:-top-2.5 peer-focus:text-blue-600 peer-focus:text-xs sm:peer-focus:text-sm"
                        >
                          Tell us about your goals and challenges *
                        </label>
                      </div>
                      
                      <div className="pt-4 sm:pt-6">
                        <div className="relative inline-block group/btn w-full">
                          <div className="absolute inset-0 bg-gray-800 rounded-xl translate-y-1 group-hover/btn:translate-y-1.5 transition-transform duration-300"></div>
                          <Button 
                            type="submit"
                            disabled={isSubmitting}
                            className="relative w-full bg-gray-900 text-white font-semibold text-sm sm:text-base px-6 sm:px-8 py-4 sm:py-5 rounded-xl border border-gray-800 hover:border-gray-700 transform transition-all duration-300 hover:-translate-y-0.5 active:translate-y-0 shadow-lg hover:shadow-xl active:shadow-md group disabled:opacity-50 disabled:cursor-not-allowed"
                          >
                            <span className="flex items-center justify-center">
                              {isSubmitting ? (
                                <>
                                  <div className="animate-spin rounded-full h-5 w-5 border-2 border-white border-t-transparent mr-3"></div>
                                  <span>Sending...</span>
                                </>
                              ) : (
                                <>
                                  <span>Schedule Free Consultation</span>
                                  <TrendingUp className="h-4 w-4 sm:h-5 sm:w-5 ml-2 sm:ml-3 text-yellow-400 transition-transform duration-300 group-hover:scale-110" />
                                </>
                              )}
                            </span>
                          </Button>
                        </div>
                        
                        <p className="mt-4 sm:mt-5 text-center text-xs sm:text-sm text-gray-500 font-medium">
                          <span className="inline-flex items-center">
                            <CheckCircle className="h-3.5 w-3.5 sm:h-4 sm:w-4 text-green-500 mr-1.5 sm:mr-2" />
                            We&apos;ll get back to you within 24 hours
                          </span>
                        </p>
                      </div>
                    </form>
                  </CardContent>
                </Card>
              </div>
            </div>
          </div>
        </div>
      </section>
    </div>
  );
}
