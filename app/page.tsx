"use client";

import { useState, useEffect, useRef } from 'react';
import Image from 'next/image';
import { ArrowRight, CheckCircle, Star, Users, TrendingUp, Award, Mail, Phone, MapPin, Linkedin, Twitter, Instagram, Play, ChevronDown, Sparkles, Zap, Target, Globe, PenTool, Video, BarChart3, MessageSquare, Shield, Clock, Lightbulb, Eye, Rocket, Crown } from 'lucide-react';
import Header from '@/components/Header';
import Testimonials from '@/components/Testimonials';
import { Button } from '@/components/ui/button';
import { Card, CardContent } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Textarea } from '@/components/ui/textarea';

export default function Home() {
  const [isVisible, setIsVisible] = useState(false);
  const [mousePosition, setMousePosition] = useState({ x: 0, y: 0 });
  const [scrollY, setScrollY] = useState(0);
  const [activeSection, setActiveSection] = useState('');
  const heroRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    setIsVisible(true);
    
    const handleMouseMove = (e: MouseEvent) => {
      setMousePosition({ x: e.clientX, y: e.clientY });
    };

    const handleScroll = () => {
      setScrollY(window.scrollY);
      
      // Update active section based on scroll position
      const sections = ['hero', 'services', 'about', 'testimonials', 'contact'];
      const currentSection = sections.find(section => {
        const element = document.getElementById(section);
        if (element) {
          const rect = element.getBoundingClientRect();
          return rect.top <= 100 && rect.bottom >= 100;
        }
        return false;
      });
      if (currentSection) setActiveSection(currentSection);
    };

    window.addEventListener('mousemove', handleMouseMove);
    window.addEventListener('scroll', handleScroll);
    
    return () => {
      window.removeEventListener('mousemove', handleMouseMove);
      window.removeEventListener('scroll', handleScroll);
    };
  }, []);

  const services = [
    {
      title: "LinkedIn Personal Branding",
      description: "Position CXOs and founders as industry authorities with consistent, high-signal content that drives executive presence",
      stat: "Executive presence on LinkedIn drives 2x more trust in company messaging",
      icon: Linkedin,
      color: "from-blue-500 via-blue-600 to-indigo-700",
      delay: "0ms",
      features: ["Executive Content Strategy", "Thought Leadership Posts", "Network Growth", "Engagement Analytics"]
    },
    {
      title: "Cross-Platform Social Media", 
      description: "Build top-of-mind awareness through tailored content strategies across Instagram, X, and emerging platforms",
      stat: "Brands active on multiple platforms see 23% higher engagement and recall",
      icon: Globe,
      color: "from-purple-500 via-violet-600 to-indigo-700",
      delay: "100ms",
      features: ["Multi-Platform Strategy", "Content Calendar", "Brand Consistency", "Audience Growth"]
    },
    {
      title: "Lead Generation & Outreach",
      description: "Drive qualified leads through targeted messaging, strategic relationship building, and conversion optimization",
      stat: "78% of social sellers outsell peers who don't use social media",
      icon: Target,
      color: "from-orange-500 via-red-500 to-pink-600",
      delay: "200ms",
      features: ["Targeted Campaigns", "CRM Integration", "Lead Scoring", "Conversion Tracking"]
    },
    {
      title: "Executive & Brand Newsletters",
      description: "Convert attention into loyalty through value-driven, insight-led newsletters that position you as an industry authority",
      stat: "Email delivers an average ROI of 3600%, highest among all channels",
      icon: MessageSquare,
      color: "from-emerald-500 via-teal-600 to-cyan-700",
      delay: "300ms",
      features: ["Content Strategy", "Design Templates", "Automation", "Performance Analytics"]
    },
    {
      title: "Website Design & Development",
      description: "Build credible digital homes for leaders and brands that convert visitors into clients and opportunities",
      stat: "75% of users judge a company's credibility based on website design",
      icon: Globe,
      color: "from-indigo-500 via-blue-600 to-cyan-700",
      delay: "400ms",
      features: ["Custom Development", "Mobile Optimization", "SEO Integration", "Performance Monitoring"]
    },
    {
      title: "Blog Writing & Content Strategy",
      description: "Grow organic traffic and domain authority with high-quality, keyword-optimized content that establishes expertise",
      stat: "Quality content drives 3x more leads than paid advertising",
      icon: PenTool,
      color: "from-pink-500 via-rose-600 to-red-700",
      delay: "500ms",
      features: ["SEO Optimization", "Content Calendar", "Topic Research", "Performance Tracking"]
    },
    {
      title: "Podcasting & Video Creation",
      description: "Transform leadership insights into engaging audio and visual formats that amplify your message and reach",
      stat: "74% of B2B buyers say video content influences purchase decisions",
      icon: Video,
      color: "from-green-500 via-emerald-600 to-teal-700",
      delay: "600ms",
      features: ["Production Support", "Distribution Strategy", "Editing Services", "Analytics Tracking"]
    },
    {
      title: "Performance Marketing (PPC)",
      description: "Use precision-targeted ads to amplify high-impact stories, drive conversions, and maximize ROI across platforms",
      stat: "Retargeted users are 70% more likely to convert",
      icon: BarChart3,
      color: "from-violet-500 via-purple-600 to-indigo-700",
      delay: "700ms",
      features: ["Campaign Management", "A/B Testing", "Conversion Optimization", "ROI Tracking"]
    }
  ];

  const testimonials = [
    {
      name: "Sarah Chen",
      role: "CEO, TechVision Inc.",
      company: "Fortune 500 Technology",
      content: "Profile Picasso transformed my LinkedIn presence completely. My engagement increased 300% in just 3 months, and I'm now recognized as a thought leader in my industry. The ROI has been exceptional.",
      rating: 5,
      image: "https://images.pexels.com/photos/3756679/pexels-photo-3756679.jpeg?auto=compress&cs=tinysrgb&w=150&h=150&fit=crop",
      results: "+300% Engagement"
    },
    {
      name: "Michael Rodriguez",
      role: "Founder & CEO, GrowthLab",
      company: "B2B SaaS Startup",
      content: "Their content strategy doubled our lead generation within 6 months. The team understands executive positioning like no other agency. We've seen a 400% increase in qualified prospects.",
      rating: 5,
      image: "https://images.pexels.com/photos/2379004/pexels-photo-2379004.jpeg?auto=compress&cs=tinysrgb&w=150&h=150&fit=crop",
      results: "+400% Leads"
    },
    {
      name: "Emily Parker",
      role: "CMO, InnovateCorp",
      company: "Enterprise Software",
      content: "The team's expertise in personal branding is unmatched. They truly understand executive positioning and delivered results beyond our expectations. Our brand authority has skyrocketed.",
      rating: 5,
      image: "https://images.pexels.com/photos/3785077/pexels-photo-3785077.jpeg?auto=compress&cs=tinysrgb&w=150&h=150&fit=crop",
      results: "+250% Authority"
    }
  ];

  const features = [
    {
      icon: Shield,
      title: "Proven Results",
      description: "Track record of transforming 500+ executives into industry authorities with measurable outcomes",
      stat: "500+"
    },
    {
      icon: Clock,
      title: "Fast Turnaround",
      description: "See measurable results within 30 days of campaign launch with our accelerated methodology",
      stat: "30 Days"
    },
    {
      icon: Lightbulb,
      title: "Strategic Approach",
      description: "Data-driven strategies tailored to your industry, audience, and business objectives",
      stat: "100% Custom"
    }
  ];

  const stats = [
    { number: "500+", label: "Leaders Transformed", color: "text-blue-600", icon: Crown },
    { number: "300%", label: "Average Engagement Increase", color: "text-indigo-600", icon: TrendingUp },
    { number: "2M+", label: "Content Impressions Generated", color: "text-purple-600", icon: Eye },
    { number: "36x", label: "Average ROI Delivered", color: "text-emerald-600", icon: Rocket }
  ];

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 via-white to-blue-50/30 overflow-hidden relative">
      {/* Enhanced Animated Background Elements */}
      <div className="fixed inset-0 overflow-hidden pointer-events-none">
        <div className="absolute -top-40 -right-40 w-96 h-96 bg-gradient-to-br from-blue-200/30 to-indigo-300/30 rounded-full blur-3xl animate-float"></div>
        <div className="absolute -bottom-40 -left-40 w-96 h-96 bg-gradient-to-br from-violet-200/30 to-purple-300/30 rounded-full blur-3xl animate-float" style={{ animationDelay: '2s' }}></div>
        <div className="absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2 w-[500px] h-[500px] bg-gradient-to-br from-emerald-200/20 to-teal-300/20 rounded-full blur-3xl animate-breathe"></div>
        
        {/* Floating particles */}
        <div className="absolute top-20 left-20 w-2 h-2 bg-blue-400/40 rounded-full animate-float"></div>
        <div className="absolute top-40 right-32 w-3 h-3 bg-purple-400/40 rounded-full animate-float" style={{ animationDelay: '1s' }}></div>
        <div className="absolute bottom-32 left-1/4 w-2 h-2 bg-emerald-400/40 rounded-full animate-float" style={{ animationDelay: '3s' }}></div>
      </div>

      {/* Enhanced Mouse Follower */}
      <div 
        className="fixed w-6 h-6 bg-gradient-to-r from-blue-500 to-indigo-600 rounded-full pointer-events-none z-50 mix-blend-multiply transition-all duration-300 ease-out opacity-70 animate-pulse"
        style={{
          left: mousePosition.x - 12,
          top: mousePosition.y - 12,
          transform: `scale(${mousePosition.x > 0 ? 1 : 0})`,
        }}
      >
        <div className="absolute inset-0 bg-gradient-to-r from-blue-400 to-indigo-500 rounded-full animate-ping opacity-30"></div>
      </div>

      <Header />

      {/* Enhanced Hero Section */}
      <section id="hero" ref={heroRef} className="relative pt-32 pb-20 px-6 lg:px-8 min-h-screen flex items-center">
        <div className="max-w-7xl mx-auto w-full">
          <div className="grid lg:grid-cols-2 gap-12 items-center">
            <div className={`text-center lg:text-left transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-20'}`}>
              <div className="inline-flex items-center px-4 py-2 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border border-blue-200/50 rounded-full mb-8 backdrop-blur-sm shadow-lg hover:scale-105 transition-all duration-500 group">
                <Zap className="h-5 w-5 text-blue-600 mr-2 group-hover:animate-pulse" />
                <span className="text-blue-700 text-sm font-bold">Transform Your Digital Presence</span>
                <div className="ml-2 w-2 h-2 bg-blue-500 rounded-full animate-pulse"></div>
              </div>
              
              <h1 className="text-5xl md:text-6xl lg:text-7xl font-black text-gray-900 mb-6 leading-tight tracking-tight">
                We Turn Leaders Into{' '}
                <span className="relative inline-block">
                  <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-700 bg-clip-text text-transparent animate-gradient-text">
                    Digital Brands
                  </span>
                  <div className="absolute -inset-2 bg-gradient-to-r from-blue-600/20 via-indigo-600/20 to-purple-700/20 rounded-2xl blur-lg opacity-50 animate-pulse"></div>
                </span>
              </h1>
              
              <p className="text-xl text-blue-700 mb-6 font-light tracking-wide">
                Where Your Story Meets Strategy
              </p>
              
              <p className="text-lg text-gray-600 mb-10 max-w-2xl lg:max-w-none mx-auto lg:mx-0 leading-relaxed font-light">
                Transform your executive presence into a powerful digital brand that drives trust, engagement, and measurable business growth through data-driven storytelling and strategic positioning.
              </p>
              
              <div className="flex flex-col sm:flex-row gap-6 justify-center lg:justify-start items-center mb-12">
                <div className="relative group w-full sm:w-auto">
                  <div className="absolute inset-0 bg-gray-800 rounded-xl translate-y-1 group-hover:translate-y-1.5 transition-transform duration-300"></div>
                  <Button 
                    size="lg" 
                    className="relative flex items-center bg-gray-900 text-white font-semibold text-lg px-8 py-6 rounded-xl border border-gray-800 hover:border-gray-700 transform transition-all duration-300 hover:-translate-y-0.5 active:translate-y-0 shadow-md hover:shadow-lg active:shadow-sm w-full sm:w-auto h-16"
                  >
                    Start Your Transformation
                    <TrendingUp className="ml-3 h-5 w-5 text-yellow-400 transition-transform duration-300 group-hover:scale-110" />
                  </Button>
                </div>
                <Button 
                  variant="outline" 
                  size="lg" 
                  className="relative flex items-center text-lg px-8 py-6 border-2 border-gray-300 text-gray-700 hover:border-blue-500 hover:text-blue-600 hover:scale-105 transition-all duration-300 group font-bold rounded-xl hover:bg-blue-50 w-full sm:w-auto h-16"
                >
                  <Play className="mr-3 h-5 w-5 group-hover:scale-110 transition-transform duration-300" />
                  Watch Our Story
                </Button>
              </div>
            </div>
            <div className="hidden lg:block">
              <Testimonials />
            </div>
          </div>
        </div>
      </section>

      {/* Enhanced Stats Section */}
      <section className="py-32 px-6 lg:px-8 bg-gradient-to-br from-slate-50 via-blue-50 to-indigo-50 relative overflow-hidden">
        {/* Animated background elements */}
        <div className="absolute inset-0 bg-gradient-to-r from-blue-500/5 via-purple-500/5 to-indigo-500/5">
          <div className="absolute -top-20 -right-20 w-96 h-96 bg-blue-400/10 rounded-full blur-3xl animate-float"></div>
          <div className="absolute -bottom-20 -left-20 w-96 h-96 bg-indigo-400/10 rounded-full blur-3xl animate-float" style={{ animationDelay: '2s' }}></div>
        </div>
        
        <div className="max-w-7xl mx-auto relative z-10">
          {/* Section Header */}
          <div className="text-center mb-20">
            <div className="inline-flex items-center px-6 py-3 bg-white/80 backdrop-blur-sm border border-blue-100 rounded-full mb-6 shadow-lg">
              <Sparkles className="h-5 w-5 text-blue-600 mr-2 animate-pulse" />
              <span className="text-blue-700 font-semibold">By The Numbers</span>
            </div>
            <h2 className="text-5xl md:text-7xl font-black text-gray-900 mb-6">
              Our <span className="bg-gradient-to-r from-blue-600 to-indigo-600 bg-clip-text text-transparent">Impact</span>
            </h2>
            <p className="text-xl text-gray-600 max-w-3xl mx-auto">
              Quantifying success through measurable outcomes and client achievements
            </p>
          </div>
          
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-8">
            {stats.map((stat, index) => {
              const IconComponent = stat.icon;
              return (
                <div 
                  key={index} 
                  className="group relative bg-white/80 backdrop-blur-sm rounded-2xl p-8 shadow-lg hover:shadow-2xl transition-all duration-500 hover:-translate-y-2 border border-gray-100 overflow-hidden"
                  style={{ 
                    animationDelay: `${index * 150}ms`,
                    background: 'linear-gradient(135deg, rgba(255,255,255,0.8) 0%, rgba(249,250,251,0.8) 100%)'
                  }}
                >
                  {/* Animated border on hover */}
                  <div className="absolute inset-0 rounded-2xl p-0.5 bg-gradient-to-r from-blue-500 to-indigo-600 opacity-0 group-hover:opacity-100 transition-opacity duration-500">
                    <div className="w-full h-full bg-white rounded-[15px]"></div>
                  </div>
                  
                  <div className="relative z-10">
                    {/* Animated icon */}
                    <div className={`w-20 h-20 rounded-2xl bg-gradient-to-br ${stat.color.replace('text-', 'from-').replace('text-', 'to-')} bg-opacity-10 flex items-center justify-center mb-6 mx-auto transition-all duration-500 group-hover:rotate-6 group-hover:scale-110`}>
                      <IconComponent className={`h-10 w-10 ${stat.color} transition-transform duration-500 group-hover:scale-110`} />
                    </div>
                    
                    {/* Animated number */}
                    <div className={`text-5xl md:text-6xl font-black ${stat.color} mb-4 transition-all duration-500 group-hover:bg-gradient-to-r group-hover:from-blue-600 group-hover:to-indigo-600 group-hover:bg-clip-text group-hover:text-transparent`}>
                      {stat.number}
                    </div>
                    
                    {/* Label with animated underline */}
                    <div className="relative inline-block">
                      <h3 className="text-xl font-bold text-gray-800 group-hover:text-gray-900 transition-colors duration-500">
                        {stat.label}
                      </h3>
                      <div className="absolute -bottom-1 left-0 w-0 h-0.5 bg-gradient-to-r from-blue-500 to-indigo-600 transition-all duration-500 group-hover:w-full"></div>
                    </div>
                    
                    {/* Subtle pulse effect */}
                    <div className="absolute -z-10 -inset-2 bg-gradient-to-br from-blue-100/50 to-indigo-100/50 rounded-3xl opacity-0 group-hover:opacity-100 group-hover:animate-pulse-slow transition-opacity duration-500"></div>
                  </div>
                </div>
              );
            })}
          </div>
          
          {/* Animated CTA */}
          <div className="mt-20 text-center">
            <div className="relative inline-block group">
              {/* 3D shadow effect */}
              <div className="absolute inset-0 bg-gray-800 rounded-lg translate-y-1 group-hover:translate-y-1.5 transition-transform duration-300"></div>
              
              {/* Main button */}
              <button 
                className="relative flex items-center bg-gray-900 text-white font-semibold text-base px-8 py-4 rounded-lg 
                          border border-gray-800 hover:border-gray-700 mx-auto
                          transform transition-all duration-300 hover:-translate-y-0.5 active:translate-y-0
                          shadow-md hover:shadow-lg active:shadow-sm"
              >
                <span className="mr-3">Start Your Journey</span>
                <TrendingUp className="h-5 w-5 text-yellow-400 transition-transform duration-300 group-hover:scale-110" />
              </button>
            </div>
          </div>
        </div>
      </section>

      {/* Enhanced Services Section */}
      <section id="services" className="py-32 px-6 lg:px-8 relative bg-white">
        <div className="max-w-7xl mx-auto">
          <div className="text-center mb-24">
            <div className="inline-flex items-center px-8 py-4 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border border-blue-200/50 rounded-full mb-12 backdrop-blur-sm shadow-xl hover:scale-105 transition-all duration-500 group">
              <Star className="h-5 w-5 text-blue-600 mr-3 group-hover:animate-spin" />
              <span className="text-blue-700 text-base font-bold">Premium Services</span>
            </div>
            <h2 className="text-6xl md:text-8xl font-black text-gray-900 mb-12 tracking-tight">
              Our <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-700 bg-clip-text text-transparent">Services</span>
            </h2>
            <p className="text-2xl text-gray-600 max-w-4xl mx-auto leading-relaxed font-light">
              Comprehensive digital branding solutions that transform leaders into industry authorities through strategic storytelling and measurable results
            </p>
          </div>
          
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
            {services.map((service, index) => {
              const IconComponent = service.icon;
              return (
                <div 
                  key={index} 
                  className="group relative h-full overflow-hidden rounded-3xl bg-white shadow-xl hover:shadow-2xl transition-all duration-500 hover:-translate-y-1 hover:scale-[1.02]"
                  style={{ animationDelay: service.delay }}
                >
                  {/* Background gradient */}
                  <div className="absolute inset-0 bg-gradient-to-br from-white to-gray-50 opacity-100 group-hover:opacity-0 transition-opacity duration-500"></div>
                  
                  {/* Hover gradient */}
                  <div className="absolute inset-0 bg-gradient-to-br from-blue-50/30 via-indigo-50/30 to-purple-50/30 opacity-0 group-hover:opacity-100 transition-opacity duration-500"></div>
                  
                  {/* Shine effect */}
                  <div className="absolute inset-0 bg-gradient-to-r from-transparent via-white/50 to-transparent opacity-0 group-hover:opacity-100 group-hover:animate-shine pointer-events-none"></div>
                  
                  <div className="relative z-10 h-full p-8 flex flex-col">
                    {/* Icon with floating animation */}
                    <div 
                      className={`w-16 h-16 rounded-2xl bg-gradient-to-br ${service.color} flex items-center justify-center mb-6 
                      shadow-lg group-hover:shadow-xl group-hover:shadow-blue-500/20 transition-all duration-500
                      group-hover:animate-float`}
                    >
                      {IconComponent && <IconComponent className="h-8 w-8 text-white" />}
                    </div>
                    
                    <h3 className="text-xl font-bold text-gray-900 mb-4 group-hover:bg-gradient-to-r group-hover:from-blue-600 group-hover:to-indigo-600 group-hover:bg-clip-text group-hover:text-transparent transition-all duration-500">
                      {service.title}
                    </h3>
                    
                    <p className="text-gray-600 mb-6 leading-relaxed text-sm">
                      {service.description}
                    </p>
                    
                    <div className="space-y-2.5 mb-6">
                      {service.features.map((feature, idx) => (
                        <div key={idx} className="flex items-center text-sm text-gray-600 group-hover:text-gray-700 transition-colors duration-300">
                          <div className="flex-shrink-0 mr-3 w-5 h-5 rounded-full bg-green-50 flex items-center justify-center">
                            <CheckCircle className="h-3 w-3 text-green-500" />
                          </div>
                          <span className="font-medium">{feature}</span>
                        </div>
                      ))}
                    </div>
                    
                    <div className="mt-auto">
                      <div className="text-sm text-blue-700 font-medium bg-white/80 backdrop-blur-sm p-3 rounded-lg border border-blue-100 shadow-sm group-hover:shadow-md group-hover:border-blue-200 transition-all duration-300">
                        <div className="flex items-center">
                          <span className="text-blue-600">📊</span>
                          <span className="ml-2">{service.stat}</span>
                          <ArrowRight className="ml-auto h-3.5 w-3.5 text-blue-400 group-hover:translate-x-1 transition-transform duration-300" />
                        </div>
                      </div>
                      
                      <button className="mt-4 flex items-center text-blue-600 font-medium text-sm group-hover:text-blue-700 transition-colors duration-300">
                        Learn more
                        <ArrowRight className="ml-2 h-3.5 w-3.5 transition-transform duration-300 group-hover:translate-x-1" />
                      </button>
                    </div>
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      </section>

      {/* Enhanced About Section */}
      <section id="about" className="py-32 px-6 lg:px-8 bg-gradient-to-br from-gray-50 to-blue-50 relative">
        <div className="absolute inset-0 bg-gradient-to-r from-blue-500/5 to-indigo-500/5"></div>
        <div className="max-w-7xl mx-auto relative">
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-24 items-center">
            <div className="animate-fadeInUp">
              <div className="inline-flex items-center px-8 py-4 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border border-blue-200/50 rounded-full mb-12 backdrop-blur-sm shadow-xl hover:scale-105 transition-all duration-500 group">
                <Award className="h-5 w-5 text-blue-600 mr-3 group-hover:animate-bounce" />
                <span className="text-blue-700 text-base font-bold">Why Choose Us</span>
              </div>
              <h2 className="text-6xl md:text-7xl font-black text-gray-900 mb-12 leading-tight">
                Why Choose <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-700 bg-clip-text text-transparent">Profile Picasso?</span>
              </h2>
              <p className="text-2xl text-gray-600 mb-12 leading-relaxed font-light">
                We don&apos;t just create content—we craft compelling narratives that position leaders as industry authorities and drive measurable business results through strategic storytelling.
              </p>
              <div className="space-y-12">
                {[
                  {
                    title: "Data-Driven Strategy",
                    description: "Every campaign is backed by comprehensive market research, competitor analysis, and performance analytics to ensure maximum impact and ROI.",
                    icon: BarChart3,
                    color: "from-blue-500 to-indigo-600"
                  },
                  {
                    title: "Executive-Level Expertise",
                    description: "Our team understands C-suite communication, industry dynamics, and the nuances of executive personal branding at the highest level.",
                    icon: Users,
                    color: "from-indigo-500 to-purple-600"
                  },
                  {
                    title: "Measurable Results",
                    description: "Track ROI with detailed reporting, performance metrics, and transparent analytics that show real business impact and growth.",
                    icon: TrendingUp,
                    color: "from-emerald-500 to-teal-600"
                  }
                ].map((item, index) => {
                  const IconComponent = item.icon;
                  return (
                    <div key={index} className="flex items-start space-x-8 group hover:scale-105 transition-all duration-500 cursor-pointer">
                      <div className="flex-shrink-0">
                        <div className={`w-16 h-16 bg-gradient-to-br ${item.color} rounded-2xl flex items-center justify-center group-hover:scale-125 group-hover:rotate-6 transition-all duration-500 shadow-2xl`}>
                          <IconComponent className="h-8 w-8 text-white group-hover:animate-pulse" />
                        </div>
                      </div>
                      <div>
                        <h3 className="font-black text-gray-900 mb-4 text-2xl group-hover:text-blue-600 transition-colors duration-500">{item.title}</h3>
                        <p className="text-gray-600 leading-relaxed text-lg">{item.description}</p>
                      </div>
                    </div>
                  );
                })}
              </div>
            </div>
            <div className="relative animate-fadeInUp" style={{ animationDelay: '300ms' }}>
              <div className="bg-gradient-to-br from-blue-600 via-indigo-600 to-purple-700 rounded-3xl p-16 text-white relative overflow-hidden shadow-2xl">
                <div className="absolute inset-0 bg-gradient-to-br from-blue-500/20 to-indigo-500/20 animate-pulse"></div>
                <div className="grid grid-cols-2 gap-12 relative z-10">
                  {[
                    { icon: Users, number: "98%", label: "Client Satisfaction", color: "text-blue-100" },
                    { icon: TrendingUp, number: "5x", label: "Growth Average", color: "text-indigo-100" },
                    { icon: Award, number: "15+", label: "Industry Awards", color: "text-purple-100" },
                    { icon: Star, number: "4.9", label: "Average Rating", color: "text-yellow-200" }
                  ].map((stat, index) => {
                    const IconComponent = stat.icon;
                    return (
                      <div key={index} className="text-center group hover:scale-125 transition-transform duration-500 cursor-pointer">
                        <IconComponent className={`h-16 w-16 mx-auto mb-6 ${stat.color} group-hover:animate-bounce`} />
                        <div className="text-5xl font-black mb-4">{stat.number}</div>
                        <div className={`${stat.color} text-lg font-bold`}>{stat.label}</div>
                      </div>
                    );
                  })}
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* Enhanced Testimonials */}
      <section id="testimonials" className="py-32 px-6 lg:px-8 relative bg-white">
        <div className="max-w-7xl mx-auto">
          <div className="text-center mb-24">
            <div className="inline-flex items-center px-8 py-4 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border border-blue-200/50 rounded-full mb-12 backdrop-blur-sm shadow-xl hover:scale-105 transition-all duration-500 group">
              <Star className="h-5 w-5 text-blue-600 mr-3 group-hover:animate-spin" />
              <span className="text-blue-700 text-base font-bold">Client Success Stories</span>
            </div>
            <h2 className="text-6xl md:text-8xl font-black text-gray-900 mb-12 tracking-tight">
              What Leaders <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-700 bg-clip-text text-transparent">Say</span>
            </h2>
            <p className="text-2xl text-gray-600 max-w-4xl mx-auto leading-relaxed font-light">
              Hear from executives who&apos;ve transformed their digital presence and achieved remarkable results with Profile Picasso
            </p>
          </div>
          
          <div className="grid grid-cols-1 md:grid-cols-3 gap-12">
            {testimonials.map((testimonial, index) => (
              <Card key={index} className="bg-white/80 backdrop-blur-sm border-gray-200 hover:border-blue-300 transition-all duration-700 hover:scale-105 hover:shadow-2xl hover:shadow-blue-500/20 animate-fadeInUp cursor-pointer" style={{ animationDelay: `${index * 200}ms` }}>
                <CardContent className="p-12 relative overflow-hidden">
                  <div className="absolute inset-0 bg-gradient-to-br from-blue-50/50 via-indigo-50/50 to-purple-50/50 opacity-0 hover:opacity-100 transition-opacity duration-700"></div>
                  
                  <div className="relative z-10">
                    <div className="flex mb-8">
                      {[...Array(testimonial.rating)].map((_, i) => (
                        <Star key={i} className="h-6 w-6 text-yellow-400 fill-current animate-pulse" style={{ animationDelay: `${i * 100}ms` }} />
                      ))}
                    </div>
                    
                    <p className="text-gray-700 mb-10 leading-relaxed italic text-xl font-light">
                      &ldquo;{testimonial.content}&rdquo;
                    </p>
                    
                    <div className="flex items-center justify-between">
                      <div className="flex items-center">
                        <div className="relative w-16 h-16 rounded-full mr-6 border-3 border-blue-200 shadow-lg hover:scale-110 transition-transform duration-300 overflow-hidden">
                          <Image
                            src={testimonial.image}
                            alt={testimonial.name}
                            fill
                            sizes="64px"
                            className="object-cover"
                            priority={index < 3} // Only preload first 3 images
                          />
                        </div>
                        <div>
                          <div className="font-black text-gray-900 text-lg">{testimonial.name}</div>
                          <div className="text-gray-600 text-base font-medium">{testimonial.role}</div>
                          <div className="text-gray-500 text-sm">{testimonial.company}</div>
                        </div>
                      </div>
                      <div className="bg-gradient-to-r from-green-100 to-emerald-100 px-4 py-2 rounded-full">
                        <span className="text-green-700 font-bold text-sm">{testimonial.results}</span>
                      </div>
                    </div>
                  </div>
                </CardContent>
              </Card>
            ))}
          </div>
        </div>
      </section>

      {/* Enhanced Contact Section */}
      <section id="contact" className="relative py-32 px-6 lg:px-8 overflow-hidden">
        {/* Animated background elements */}
        <div className="absolute inset-0 bg-gradient-to-br from-blue-50 via-indigo-50 to-purple-50">
          <div className="absolute inset-0 bg-[url('https://www.transparenttextures.com/patterns/cubes.png')] opacity-5"></div>
          <div className="absolute -top-40 -right-40 w-96 h-96 bg-blue-400/10 rounded-full blur-3xl animate-float"></div>
          <div className="absolute -bottom-40 -left-40 w-96 h-96 bg-purple-400/10 rounded-full blur-3xl animate-float" style={{ animationDelay: '2s' }}></div>
        </div>
        
        <div className="max-w-7xl mx-auto relative z-10">
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-16 lg:gap-24 items-center">
            <div className="animate-fadeInUp">
              <div className="inline-flex items-center px-6 py-3 bg-white/80 backdrop-blur-sm border border-blue-200/50 rounded-full mb-8 shadow-lg hover:shadow-xl hover:scale-105 transition-all duration-500 group">
                <div className="w-8 h-8 rounded-full bg-gradient-to-r from-blue-500 to-indigo-600 flex items-center justify-center mr-3 group-hover:rotate-12 transition-transform duration-500">
                  <Mail className="h-4 w-4 text-white" />
                </div>
                <span className="text-blue-700 text-base font-semibold tracking-wide">GET IN TOUCH</span>
              </div>
              
              <h2 className="text-5xl sm:text-6xl md:text-7xl font-black text-gray-900 mb-8 leading-tight">
                Ready to Transform Your <span className="relative inline-block">
                  <span className="relative z-10">Digital Brand?</span>
                  <span className="absolute bottom-2 left-0 w-full h-4 bg-gradient-to-r from-blue-200 via-indigo-200 to-purple-200 -z-0 opacity-70"></span>
                </span>
              </h2>
              
              <p className="text-xl text-gray-600 mb-10 leading-relaxed max-w-2xl">
                Let&apos;s discuss how we can position you as an industry authority and drive measurable business growth through strategic digital branding. Schedule your free consultation today.
              </p>
              
              <div className="space-y-10 mb-16">
                {[
                  { icon: Mail, text: "hello@profilepicasso.com", color: "from-blue-500 to-indigo-600" },
                  { icon: Phone, text: "+1 (555) 123-4567", color: "from-indigo-500 to-purple-600" },
                  { icon: MapPin, text: "New York, NY", color: "from-purple-500 to-pink-600" }
                ].map((contact, index) => {
                  const IconComponent = contact.icon;
                  return (
                    <div key={index} className="flex items-center space-x-8 group hover:scale-105 transition-all duration-500 cursor-pointer">
                      <div className={`w-16 h-16 bg-gradient-to-br ${contact.color} rounded-2xl flex items-center justify-center group-hover:scale-125 group-hover:rotate-6 transition-all duration-500 shadow-2xl`}>
                        <IconComponent className="h-8 w-8 text-white group-hover:animate-pulse" />
                      </div>
                      <span className="text-gray-700 text-xl font-bold group-hover:text-blue-600 transition-colors duration-300">{contact.text}</span>
                    </div>
                  );
                })}
              </div>

              <div className="flex space-x-6">
                {[
                  { icon: Linkedin, color: "hover:from-blue-600 hover:to-blue-700" },
                  { icon: Twitter, color: "hover:from-indigo-600 hover:to-indigo-700" },
                  { icon: Instagram, color: "hover:from-purple-600 hover:to-purple-700" }
                ].map((social, index) => {
                  const IconComponent = social.icon;
                  return (
                    <Button key={index} variant="outline" size="icon" className={`w-16 h-16 border-3 border-gray-300 text-gray-600 bg-gradient-to-br from-gray-100 to-gray-200 ${social.color} hover:text-white hover:scale-125 hover:rotate-6 transition-all duration-500 backdrop-blur-sm shadow-xl rounded-2xl`}>
                      <IconComponent className="h-8 w-8" />
                    </Button>
                  );
                })}
              </div>
            </div>

            <div className="animate-fadeInUp" style={{ animationDelay: '300ms' }}>
              <Card className="bg-white/90 backdrop-blur-sm border-gray-200 shadow-2xl hover:shadow-3xl transition-all duration-500">
                <CardContent className="p-12">
                  <h3 className="text-4xl font-black text-gray-900 mb-12">Get Your Free Strategy Session</h3>
                  <form className="space-y-8">
                    <div className="grid grid-cols-1 md:grid-cols-2 gap-8">
                      <Input 
                        placeholder="Your Name" 
                        className="bg-white border-2 border-gray-300 text-gray-900 placeholder-gray-500 focus:border-blue-500 focus:ring-4 focus:ring-blue-500/20 transition-all duration-300 shadow-lg text-lg py-4 rounded-xl"
                      />
                      <Input 
                        type="email" 
                        placeholder="Your Email" 
                        className="bg-white border-2 border-gray-300 text-gray-900 placeholder-gray-500 focus:border-blue-500 focus:ring-4 focus:ring-blue-500/20 transition-all duration-300 shadow-lg text-lg py-4 rounded-xl"
                      />
                    </div>
                    <Input 
                      placeholder="Company" 
                      className="bg-white border-2 border-gray-300 text-gray-900 placeholder-gray-500 focus:border-blue-500 focus:ring-4 focus:ring-blue-500/20 transition-all duration-300 shadow-lg text-lg py-4 rounded-xl"
                    />
                    <Textarea 
                      placeholder="Tell us about your goals and challenges" 
                      rows={6}
                      className="bg-white border-2 border-gray-300 text-gray-900 placeholder-gray-500 focus:border-blue-500 focus:ring-4 focus:ring-blue-500/20 transition-all duration-300 shadow-lg text-lg rounded-xl"
                    />
                    <Button className="w-full bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-700 hover:from-blue-700 hover:via-indigo-700 hover:to-purple-800 hover:scale-105 transition-all duration-500 py-8 text-xl shadow-2xl hover:shadow-blue-500/30 text-white font-bold rounded-2xl">
                      Schedule Free Consultation
                      <ArrowRight className="ml-4 h-7 w-7" />
                    </Button>
                  </form>
                </CardContent>
              </Card>
            </div>
          </div>
        </div>
      </section>

      {/* Enhanced Footer */}
      <footer className="bg-gradient-to-br from-gray-900 via-slate-900 to-black text-white py-24 px-6 lg:px-8 border-t border-gray-800 relative overflow-hidden">
        <div className="absolute inset-0 bg-gradient-to-r from-blue-900/10 to-indigo-900/10"></div>
        <div className="max-w-7xl mx-auto relative">
          <div className="grid grid-cols-1 md:grid-cols-4 gap-16">
            <div>
              <div className="flex items-center mb-8">
                <div className="w-12 h-12 bg-gradient-to-br from-blue-600 via-indigo-600 to-purple-700 rounded-2xl flex items-center justify-center mr-4 hover:scale-110 transition-transform duration-300">
                  <Sparkles className="h-6 w-6 text-white animate-pulse" />
                </div>
                <span className="text-3xl font-black bg-gradient-to-r from-blue-400 via-indigo-400 to-purple-400 bg-clip-text text-transparent">
                  Profile Picasso
                </span>
              </div>
              <p className="text-gray-400 leading-relaxed text-lg mb-8">
                Transforming leaders into digital brands through strategic storytelling and data-driven results.
              </p>
              <div className="flex space-x-4">
                {[Linkedin, Twitter, Instagram].map((Icon, index) => (
                  <div key={index} className="w-12 h-12 bg-gray-800 hover:bg-gradient-to-r hover:from-blue-600 hover:to-indigo-600 rounded-xl flex items-center justify-center hover:scale-110 transition-all duration-300 cursor-pointer">
                    <Icon className="h-6 w-6 text-gray-400 hover:text-white transition-colors duration-300" />
                  </div>
                ))}
              </div>
            </div>
            {[
              {
                title: "Services",
                items: ["LinkedIn Personal Branding", "Social Media Marketing", "Lead Generation", "Content Strategy"]
              },
              {
                title: "Company", 
                items: ["About Us", "Case Studies", "Blog", "Careers"]
              },
              {
                title: "Connect",
                items: ["LinkedIn", "Twitter", "Instagram", "Newsletter"]
              }
            ].map((section, index) => (
              <div key={index}>
                <h4 className="font-black mb-8 text-2xl text-white">{section.title}</h4>
                <ul className="space-y-4 text-gray-400">
                  {section.items.map((item, idx) => (
                    <li key={idx} className="hover:text-blue-400 transition-colors duration-300 cursor-pointer text-lg hover:translate-x-2 transition-transform duration-300">
                      {item}
                    </li>
                  ))}
                </ul>
              </div>
            ))}
          </div>
          <div className="border-t border-gray-800 mt-20 pt-12 text-center text-gray-400">
            <p className="text-lg">&copy; 2025 Profile Picasso. All rights reserved. Crafted with ❤️ for digital leaders.</p>
          </div>
        </div>
      </footer>
    </div>
  );
}