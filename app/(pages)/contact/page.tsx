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
      // Using Formspree for form submission (works with static export)
      // TODO: Replace 'YOUR_FORMSPREE_ID' with your actual Formspree endpoint
      // Get your Formspree ID from https://formspree.io/forms
      // Example: 'https://formspree.io/f/xjvqkqyp'
      const response = await fetch('https://formspree.io/f/YOUR_FORMSPREE_ID', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          name: formData.name,
          email: formData.email,
          company: formData.company,
          phone: formData.phone,
          message: formData.message,
          _subject: 'New Contact Form Submission - Profile Picasso'
        }),
      });

      if (response.ok) {
        setSubmitStatus('success');
        setFormData({
          name: '',
          email: '',
          company: '',
          phone: '',
          message: ''
        });
        if (formRef.current) {
          formRef.current.reset();
        }
      } else {
        setSubmitStatus('error');
      }
    } catch (error) {
      console.error('Form submission error:', error);
      setSubmitStatus('error');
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
      <section className="relative pt-24 sm:pt-32 pb-16 sm:pb-20 px-4 sm:px-6 lg:px-8">
        <div className="max-w-7xl mx-auto relative z-10">
          <div className={`text-center mb-12 sm:mb-16 transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`}>
            <div className="inline-flex items-center px-4 sm:px-6 py-2 sm:py-3 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border border-blue-100 rounded-full mb-4 sm:mb-6 backdrop-blur-sm shadow-sm">
              <MessageSquare className="h-4 w-4 sm:h-5 sm:w-5 text-blue-600 mr-2" />
              <span className="text-blue-700 text-xs sm:text-sm font-semibold tracking-wider">GET IN TOUCH</span>
            </div>
            <h1 className="text-4xl sm:text-5xl md:text-6xl lg:text-7xl font-black text-gray-900 mb-4 sm:mb-6 leading-tight">
              Let&apos;s Start a{' '}
              <span className="relative inline-block">
                <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-700 bg-clip-text text-transparent">
                  Conversation
                </span>
                <div className="absolute -inset-1 sm:-inset-2 bg-gradient-to-r from-blue-600/10 via-indigo-600/10 to-purple-700/10 rounded-2xl blur-xl"></div>
              </span>
            </h1>
            <p className="text-base sm:text-lg md:text-xl text-gray-600 max-w-3xl mx-auto leading-relaxed">
              Ready to transform your personal brand? Book a 30-minute clarity call and let&apos;s discuss how we can help you achieve your goals.
            </p>
          </div>
        </div>
      </section>

      {/* Contact Section */}
      <section className="py-16 sm:py-24 md:py-32 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-gray-50 to-blue-50 relative">
        <div className="absolute inset-0 bg-gradient-to-r from-blue-500/5 to-indigo-500/5"></div>
        <div className="max-w-7xl mx-auto relative">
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
                
                <Card className="relative bg-white/95 backdrop-blur-sm border-2 border-gray-100 shadow-2xl hover:shadow-3xl transition-all duration-500 overflow-hidden">
                  {/* Decorative elements */}
                  <div className="absolute -top-10 -right-10 w-40 h-40 bg-blue-100 rounded-full opacity-20 blur-2xl"></div>
                  <div className="absolute -bottom-10 -left-10 w-40 h-40 bg-purple-100 rounded-full opacity-20 blur-2xl"></div>
                  
                  <CardContent className="p-6 sm:p-8 md:p-10 lg:p-12">
                    <div className="flex items-center mb-6 sm:mb-8 md:mb-10">
                      <div className="w-12 h-12 sm:w-14 sm:h-14 bg-gradient-to-br from-blue-600 to-indigo-700 rounded-2xl flex items-center justify-center shadow-lg mr-3 sm:mr-4 flex-shrink-0">
                        <MessageSquare className="h-5 w-5 sm:h-6 sm:w-6 text-white" />
                      </div>
                      <h3 className="text-2xl sm:text-3xl md:text-4xl font-black text-gray-900">Free Strategy Session</h3>
                    </div>
                    
                    {submitStatus === 'success' && (
                      <div className="mb-6 p-4 bg-green-50 border-2 border-green-200 rounded-xl flex items-start">
                        <CheckCircle className="h-5 w-5 text-green-600 mr-3 flex-shrink-0 mt-0.5" />
                        <div>
                          <p className="text-green-800 font-semibold mb-1">Thank you for your message!</p>
                          <p className="text-green-700 text-sm">We&apos;ll get back to you within 24 hours.</p>
                        </div>
                      </div>
                    )}

                    {submitStatus === 'error' && (
                      <div className="mb-6 p-4 bg-red-50 border-2 border-red-200 rounded-xl flex items-start">
                        <X className="h-5 w-5 text-red-600 mr-3 flex-shrink-0 mt-0.5" />
                        <div>
                          <p className="text-red-800 font-semibold mb-1">Something went wrong</p>
                          <p className="text-red-700 text-sm">Please try again or contact us directly at hello@profilepicasso.com</p>
                        </div>
                      </div>
                    )}
                    
                    <form ref={formRef} onSubmit={handleSubmit} className="space-y-4 sm:space-y-6">
                      <div className="grid grid-cols-1 md:grid-cols-2 gap-4 sm:gap-6">
                        <div className="relative group">
                          <Input 
                            type="text"
                            name="name"
                            id="name"
                            value={formData.name}
                            onChange={handleInputChange}
                            required
                            placeholder=" "
                            className="peer bg-white/80 border-2 border-gray-200 text-gray-900 placeholder-transparent focus:border-blue-500 focus:ring-4 focus:ring-blue-500/10 transition-all duration-300 shadow-lg text-base sm:text-lg py-5 sm:py-6 px-4 sm:px-5 rounded-xl"
                          />
                          <label 
                            htmlFor="name" 
                            className="absolute left-3 sm:left-4 -top-2.5 px-2 bg-white text-gray-500 text-xs sm:text-sm font-medium transition-all duration-300 peer-placeholder-shown:text-sm sm:peer-placeholder-shown:text-base peer-placeholder-shown:text-gray-400 peer-placeholder-shown:top-4 peer-focus:-top-2.5 peer-focus:text-blue-600 peer-focus:text-xs sm:peer-focus:text-sm"
                          >
                            Your Name *
                          </label>
                        </div>
                        
                        <div className="relative group">
                          <Input 
                            type="email"
                            name="email"
                            id="email"
                            value={formData.email}
                            onChange={handleInputChange}
                            required
                            placeholder=" "
                            className="peer bg-white/80 border-2 border-gray-200 text-gray-900 placeholder-transparent focus:border-blue-500 focus:ring-4 focus:ring-blue-500/10 transition-all duration-300 shadow-lg text-base sm:text-lg py-5 sm:py-6 px-4 sm:px-5 rounded-xl"
                          />
                          <label 
                            htmlFor="email" 
                            className="absolute left-3 sm:left-4 -top-2.5 px-2 bg-white text-gray-500 text-xs sm:text-sm font-medium transition-all duration-300 peer-placeholder-shown:text-sm sm:peer-placeholder-shown:text-base peer-placeholder-shown:text-gray-400 peer-placeholder-shown:top-4 peer-focus:-top-2.5 peer-focus:text-blue-600 peer-focus:text-xs sm:peer-focus:text-sm"
                          >
                            Work Email *
                          </label>
                        </div>
                      </div>
                      
                      <div className="grid grid-cols-1 md:grid-cols-2 gap-4 sm:gap-6">
                        <div className="relative group">
                          <Input 
                            type="text"
                            name="company"
                            id="company"
                            value={formData.company}
                            onChange={handleInputChange}
                            required
                            placeholder=" "
                            className="peer bg-white/80 border-2 border-gray-200 text-gray-900 placeholder-transparent focus:border-blue-500 focus:ring-4 focus:ring-blue-500/10 transition-all duration-300 shadow-lg text-base sm:text-lg py-5 sm:py-6 px-4 sm:px-5 rounded-xl"
                          />
                          <label 
                            htmlFor="company" 
                            className="absolute left-3 sm:left-4 -top-2.5 px-2 bg-white text-gray-500 text-xs sm:text-sm font-medium transition-all duration-300 peer-placeholder-shown:text-sm sm:peer-placeholder-shown:text-base peer-placeholder-shown:text-gray-400 peer-placeholder-shown:top-4 peer-focus:-top-2.5 peer-focus:text-blue-600 peer-focus:text-xs sm:peer-focus:text-sm"
                          >
                            Company *
                          </label>
                        </div>
                        
                        <div className="relative group">
                          <Input 
                            type="tel"
                            name="phone"
                            id="phone"
                            value={formData.phone}
                            onChange={handleInputChange}
                            placeholder=" "
                            className="peer bg-white/80 border-2 border-gray-200 text-gray-900 placeholder-transparent focus:border-blue-500 focus:ring-4 focus:ring-blue-500/10 transition-all duration-300 shadow-lg text-base sm:text-lg py-5 sm:py-6 px-4 sm:px-5 rounded-xl"
                          />
                          <label 
                            htmlFor="phone" 
                            className="absolute left-3 sm:left-4 -top-2.5 px-2 bg-white text-gray-500 text-xs sm:text-sm font-medium transition-all duration-300 peer-placeholder-shown:text-sm sm:peer-placeholder-shown:text-base peer-placeholder-shown:text-gray-400 peer-placeholder-shown:top-4 peer-focus:-top-2.5 peer-focus:text-blue-600 peer-focus:text-xs sm:peer-focus:text-sm"
                          >
                            Phone (Optional)
                          </label>
                        </div>
                      </div>
                      
                      <div className="relative group">
                        <Textarea 
                          name="message"
                          id="message"
                          value={formData.message}
                          onChange={handleInputChange}
                          required
                          placeholder=" "
                          rows={6}
                          className="peer bg-white/80 border-2 border-gray-200 text-gray-900 placeholder-transparent focus:border-blue-500 focus:ring-4 focus:ring-blue-500/10 transition-all duration-300 shadow-lg text-base sm:text-lg p-4 sm:p-5 rounded-xl"
                        />
                        <label 
                          htmlFor="message" 
                          className="absolute left-3 sm:left-4 -top-2.5 px-2 bg-white text-gray-500 text-xs sm:text-sm font-medium transition-all duration-300 peer-placeholder-shown:text-sm sm:peer-placeholder-shown:text-base peer-placeholder-shown:text-gray-400 peer-placeholder-shown:top-4 peer-focus:-top-2.5 peer-focus:text-blue-600 peer-focus:text-xs sm:peer-focus:text-sm"
                        >
                          Tell us about your goals and challenges *
                        </label>
                      </div>
                      
                      <div className="pt-2 sm:pt-4">
                        <Button 
                          type="submit"
                          disabled={isSubmitting}
                          className="w-full bg-gray-900 text-white font-semibold text-base sm:text-lg py-5 sm:py-6 rounded-full border border-gray-800 hover:border-transparent transform transition-all duration-300 hover:-translate-y-0.5 active:translate-y-0 shadow-md hover:shadow-lg active:shadow-sm group disabled:opacity-50 disabled:cursor-not-allowed"
                        >
                          <span className="flex items-center justify-center">
                            {isSubmitting ? (
                              <>
                                <div className="animate-spin rounded-full h-5 w-5 border-b-2 border-white mr-3"></div>
                                Sending...
                              </>
                            ) : (
                              <>
                                Schedule Free Consultation
                                <TrendingUp className="h-4 w-4 sm:h-5 sm:w-5 ml-2 sm:ml-3 text-yellow-400" />
                              </>
                            )}
                          </span>
                        </Button>
                        
                        <p className="mt-3 sm:mt-4 text-center text-xs sm:text-sm text-gray-500">
                          We&apos;ll get back to you within 24 hours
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
