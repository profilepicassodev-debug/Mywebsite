"use client";

import { useState, useEffect, useRef } from 'react';
import Image from 'next/image';
import Link from 'next/link';
import { ArrowRight, CheckCircle, Star, Users, TrendingUp, Award, Mail, Phone, MapPin, Linkedin, Twitter, Instagram, Play, ChevronDown, Sparkles, Zap, Target, Globe, PenTool, Video, BarChart3, MessageSquare, Shield, Clock, Lightbulb, Eye, Rocket, Crown, Calendar, X } from 'lucide-react';
import AnimatedServices from './components/AnimatedServices';
import ContactHeader from './components/ContactHeader';
import Header from './components/Header';
import Testimonials from './components/Testimonials';
import Impact from './components/Impact';
import { blogs } from './data/blogs';
import { caseStudies } from './data/case-studies';
import { Button } from '@/components/ui/button';
import { Card, CardContent } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Textarea } from '@/components/ui/textarea';

export default function Home() {
  const [isVisible, setIsVisible] = useState(false);
  const [scrollY, setScrollY] = useState(0);
  const [activeSection, setActiveSection] = useState('');
  const [formData, setFormData] = useState({
    name: '',
    email: '',
    company: '',
    message: ''
  });
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [submitStatus, setSubmitStatus] = useState<'idle' | 'success' | 'error'>('idle');
  const heroRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    setIsVisible(true);
    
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

    window.addEventListener('scroll', handleScroll);
    
    return () => {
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

      <Header />

      {/* Enhanced Hero Section - Responsive */}
      <section id="hero" ref={heroRef} className="relative pt-24 sm:pt-28 md:pt-32 pb-16 sm:pb-20 px-4 sm:px-6 lg:px-8 min-h-screen flex items-center">
        <div className="max-w-7xl mx-auto w-full px-2 sm:px-4">
          <div className="grid lg:grid-cols-2 gap-8 sm:gap-12 items-center">
            <div className={`text-center lg:text-left transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`}>
              <div className="inline-flex items-center px-6 py-3 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border border-blue-100 rounded-full mb-6 backdrop-blur-sm shadow-sm">
                <Zap className="h-5 w-5 text-blue-600 mr-2" />
                <span className="text-blue-700 text-sm font-semibold tracking-wider">TRANSFORM YOUR DIGITAL PRESENCE</span>
              </div>
              
              <h1 className="text-4xl xs:text-5xl sm:text-6xl lg:text-7xl font-black text-gray-900 mb-4 sm:mb-6 leading-tight tracking-tight">
                We Turn Leaders Into{' '}
                <span className="relative inline-block">
                  <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-700 bg-clip-text text-transparent animate-gradient-text">
                    Digital Brands
                  </span>
                  <div className="absolute -inset-1 sm:-inset-2 bg-gradient-to-r from-blue-600/20 via-indigo-600/20 to-purple-700/20 rounded-2xl blur-lg opacity-50 animate-pulse"></div>
                </span>
                {' '}and Grow their business.
              </h1>
              
              <p className="text-base sm:text-lg md:text-xl text-blue-700 mb-4 sm:mb-6 font-light tracking-wide px-2">
                Ready to transform your personal brand and drive conversations.
              </p>
              
              <p className="text-sm sm:text-base md:text-lg text-gray-600 mb-6 sm:mb-8 md:mb-10 max-w-2xl lg:max-w-none mx-auto lg:mx-0 leading-relaxed font-light px-2">
                Transform your executive presence into a powerful digital brand that drives trust, engagement, and measurable business growth through data-driven storytelling and strategic positioning.
              </p>
              
              <div className="flex flex-col sm:flex-row gap-4 sm:gap-6 justify-center lg:justify-start items-center mb-8 sm:mb-12">
                <div className="relative group w-full sm:w-auto">
                  <div className="absolute inset-0 bg-gray-800 rounded-xl translate-y-1 group-hover:translate-y-1.5 transition-transform duration-300"></div>
                  <Link href="/contact">
                    <Button 
                      size="lg" 
                      className="relative flex items-center justify-center bg-gray-900 text-white font-semibold text-base sm:text-lg px-6 sm:px-8 py-5 sm:py-6 rounded-xl border border-gray-800 hover:border-gray-700 transform transition-all duration-300 hover:-translate-y-0.5 active:translate-y-0 shadow-md hover:shadow-lg active:shadow-sm w-full sm:w-auto h-14 sm:h-16"
                    >
                      Book a 30 min clarity call
                      <TrendingUp className="ml-2 sm:ml-3 h-4 w-4 sm:h-5 sm:w-5 text-yellow-400 transition-transform duration-300 group-hover:scale-110" />
                    </Button>
                  </Link>
                </div>
                <Button 
                  variant="outline" 
                  size="lg" 
                  className="relative flex items-center justify-center text-base sm:text-lg px-6 sm:px-8 py-5 sm:py-6 border-2 border-gray-300 text-gray-700 hover:border-blue-500 hover:text-blue-600 hover:scale-105 transition-all duration-300 group font-bold rounded-xl hover:bg-blue-50 w-full sm:w-auto h-14 sm:h-16"
                >
                  <Play className="mr-2 sm:mr-3 h-4 w-4 sm:h-5 sm:w-5 group-hover:scale-110 transition-transform duration-300" />
                  Watch Our Story
                </Button>
              </div>
              
              <div className="flex flex-wrap justify-center lg:justify-start items-center gap-4 sm:gap-6 text-sm sm:text-base text-gray-500">
                <div className="flex items-center">
                  <div className="flex -space-x-2 mr-2">
                    {[1, 2, 3].map((i) => (
                      <div key={i} className="h-8 w-8 sm:h-10 sm:w-10 rounded-full bg-gradient-to-br from-blue-500 to-indigo-600 border-2 border-white shadow-md" />
                    ))}
                  </div>
                  <span>Trusted by 500+ executives</span>
                </div>
              </div>
            </div>
            
            <div className="hidden lg:block">
              <Testimonials />
            </div>
          </div>
        </div>
        
        {/* Mobile Testimonials */}
        <div className="lg:hidden w-full mt-12 px-4">
          <Testimonials />
        </div>
      </section>

      {/* Impact First Section - The Numbers Behind Our Work */}
      <section className="py-16 sm:py-24 md:py-32 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-slate-50 via-blue-50 to-indigo-50 relative overflow-hidden">
        <div className="absolute inset-0 bg-gradient-to-r from-blue-500/5 via-purple-500/5 to-indigo-500/5">
          <div className="absolute -top-20 -right-20 w-64 h-64 sm:w-96 sm:h-96 bg-blue-400/10 rounded-full blur-3xl animate-float hidden sm:block"></div>
          <div className="absolute -bottom-20 -left-20 w-64 h-64 sm:w-96 sm:h-96 bg-indigo-400/10 rounded-full blur-3xl animate-float hidden sm:block" style={{ animationDelay: '2s' }}></div>
        </div>
        
        <div className="max-w-7xl mx-auto relative z-10">
          <div className="text-center mb-12 sm:mb-16">
            <div className="inline-flex items-center px-4 sm:px-6 py-2 sm:py-3 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border border-blue-100 rounded-full mb-4 sm:mb-6 backdrop-blur-sm shadow-sm">
              <TrendingUp className="h-4 w-4 sm:h-5 sm:w-5 text-blue-600 mr-2" />
              <span className="text-blue-700 text-xs sm:text-sm font-semibold tracking-wider">IMPACT FIRST</span>
            </div>
            <h2 className="text-3xl sm:text-4xl md:text-5xl lg:text-6xl font-black text-gray-900 mb-4 sm:mb-6 px-2">
              The Numbers Behind <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">Our Work</span>
            </h2>
            <p className="text-base sm:text-lg md:text-xl text-gray-600 max-w-3xl mx-auto leading-relaxed px-2">
              We build brands that senior decision-makers actually notice, remember, and respond to.
            </p>
          </div>
          
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6 sm:gap-8">
            {[
              { label: "CISO", value: "228–300%+", description: "increase in impressions for senior leaders in cyber, HR, and finance.", link: "/case-studies" },
              { label: "C-Suite & Founders", value: "180–240%", description: "increase in engagements across C-suite and founder profiles.", link: "/case-studies" },
              { label: "CHRO", value: "Up to 1000%", description: "growth in profile views for a CHRO moving into a Fortune 500 C-level role.", link: "/case-studies" },
              { label: "Senior Leaders", value: "180–350", description: "new senior decision-maker connections per leader, all organic.", link: "/case-studies" },
              { label: "Founders", value: "Up to 1000", description: "new followers/month for a founder-led brand in the startup ecosystem.", link: "/case-studies" }
            ].map((stat, index) => (
              <Link key={index} href={stat.link}>
                <div className="group relative bg-white/80 backdrop-blur-sm rounded-2xl p-6 sm:p-8 shadow-lg hover:shadow-2xl transition-all duration-500 hover:-translate-y-2 border border-gray-100 overflow-hidden cursor-pointer">
                  <div className="absolute inset-0 rounded-2xl p-0.5 bg-gradient-to-r from-blue-500 to-indigo-600 opacity-0 group-hover:opacity-100 transition-opacity duration-500">
                    <div className="w-full h-full bg-white rounded-[15px]"></div>
                  </div>
                  
                  <div className="relative z-10">
                    <div className="mb-3 sm:mb-4">
                      <span className="inline-block px-3 py-1 bg-blue-100 text-blue-700 text-xs font-bold uppercase tracking-wider rounded-full">
                        {stat.label}
                      </span>
                    </div>
                    
                    <div className="text-3xl sm:text-4xl md:text-5xl font-black bg-gradient-to-r from-blue-600 to-indigo-600 bg-clip-text text-transparent mb-3 sm:mb-4">
                      {stat.value}
                    </div>
                    
                    <p className="text-gray-700 text-base sm:text-lg leading-relaxed font-medium mb-4">
                      {stat.description}
                    </p>
                    
                    <div className="flex items-center text-blue-600 font-semibold text-sm group-hover:text-blue-700">
                      View Case Studies
                      <ArrowRight className="ml-2 h-4 w-4 group-hover:translate-x-1 transition-transform" />
                    </div>
                  </div>
                </div>
              </Link>
            ))}
          </div>
        </div>
      </section>

      {/* Premium What We Help You Achieve Section */}
      <section className="py-16 sm:py-24 md:py-32 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-blue-50/50 to-indigo-50/50 relative overflow-hidden">
        {/* Animated background elements */}
        <div className="absolute inset-0 bg-gradient-to-r from-blue-500/2 via-purple-500/2 to-indigo-500/2">
          <div className="absolute top-32 left-32 w-48 h-48 sm:w-72 sm:h-72 bg-indigo-300/15 rounded-full blur-3xl animate-float hidden sm:block"></div>
          <div className="absolute bottom-32 right-32 w-48 h-48 sm:w-72 sm:h-72 bg-purple-300/15 rounded-full blur-3xl animate-float hidden sm:block" style={{ animationDelay: '1.5s' }}></div>
        </div>
        
        <div className="max-w-7xl mx-auto relative z-10">
          <div className="text-center mb-12 sm:mb-16 md:mb-20">
            <div className="inline-flex items-center px-4 sm:px-6 py-2 sm:py-3 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border border-blue-100 rounded-full mb-4 sm:mb-6 md:mb-8 backdrop-blur-sm shadow-lg">
              <Sparkles className="h-4 w-4 sm:h-5 sm:w-5 text-blue-600 mr-2 animate-pulse" />
              <span className="text-blue-700 text-xs sm:text-sm font-bold tracking-wider uppercase">Our Services</span>
            </div>
            <h2 className="text-3xl sm:text-4xl md:text-5xl lg:text-6xl xl:text-7xl font-black text-gray-900 mb-4 sm:mb-6 md:mb-8 leading-tight px-2">
              What We Help You{' '}
              <span className="relative inline-block">
                <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-700 bg-clip-text text-transparent">
                  Achieve
                </span>
                <div className="absolute -inset-1 sm:-inset-2 bg-gradient-to-r from-blue-600/10 via-indigo-600/10 to-purple-700/10 rounded-2xl blur-xl"></div>
              </span>
            </h2>
            <p className="text-base sm:text-lg md:text-xl lg:text-2xl text-gray-600 max-w-3xl mx-auto leading-relaxed font-light mb-4 px-2">
              Every engagement is built around two goals: strengthen your personal brand and turn that visibility into business outcomes.
            </p>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-6 sm:gap-8">
            {[
              {
                title: "Thought Leadership & Personal Brand Building",
                description: "We turn your experience into consistent, credible content on LinkedIn and beyond – posts, long-form articles, and point-of-view pieces that position you as a reference voice in your space.",
                icon: PenTool,
                color: "from-blue-500 to-indigo-600"
              },
              {
                title: "Lead Generation & Customised Database Creation",
                description: "We build clean, targeted databases and outreach flows so your content and invitations land in front of the right founders, CXOs, investors, and partners.",
                icon: Target,
                color: "from-orange-500 to-red-600"
              },
              {
                title: "Personal Website Building",
                description: "We translate your story, work, and proof of impact into a focused personal site that becomes the home for your brand, not just a digital CV.",
                icon: Globe,
                color: "from-indigo-500 to-purple-600"
              },
              {
                title: "Podcast / Video Creation and Editing",
                description: "We help you capture deeper conversations – and repurpose them into clips, posts, and snippets that keep your thinking visible across platforms.",
                icon: Video,
                color: "from-green-500 to-emerald-600"
              },
              {
                title: "Blog Article Writing and Newsletters",
                description: "We craft structured, research-backed pieces that go beyond opinion and show how you think about markets, sectors, and leadership.",
                icon: MessageSquare,
                color: "from-pink-500 to-rose-600"
              }
            ].map((item, index) => {
              const IconComponent = item.icon;
              return (
                <div
                  key={index}
                  className="group transition-all duration-1000"
                  style={{ 
                    animationDelay: `${index * 100}ms`,
                    opacity: isVisible ? 1 : 0,
                    transform: isVisible ? 'translateY(0)' : 'translateY(30px)'
                  }}
                >
                  <Card className="relative border-2 border-gray-200 hover:border-blue-400 transition-all duration-500 hover:-translate-y-2 hover:shadow-2xl bg-white/95 backdrop-blur-sm cursor-pointer h-full overflow-hidden">
                    {/* Animated gradient border */}
                    <div className="absolute inset-0 rounded-2xl p-[2px] bg-gradient-to-r from-blue-500 via-indigo-500 to-purple-500 opacity-0 group-hover:opacity-100 transition-opacity duration-500">
                      <div className="w-full h-full bg-white rounded-[14px]"></div>
                    </div>
                    
                    <CardContent className="p-6 sm:p-8 relative z-10">
                      <div className="flex flex-col sm:flex-row items-start gap-4 sm:gap-6">
                        <div className={`w-16 h-16 sm:w-20 sm:h-20 rounded-2xl bg-gradient-to-br ${item.color} flex items-center justify-center group-hover:scale-110 group-hover:rotate-6 transition-all duration-500 shadow-xl flex-shrink-0`}>
                          <IconComponent className="h-8 w-8 sm:h-10 sm:w-10 text-white group-hover:animate-pulse" />
                        </div>
                        <div className="flex-1">
                          <h3 className="text-xl sm:text-2xl font-black text-gray-900 mb-3 sm:mb-4 group-hover:text-blue-600 transition-colors duration-300 leading-tight">
                            {item.title}
                          </h3>
                          <p className="text-gray-600 leading-relaxed text-sm sm:text-base">
                            {item.description}
                          </p>
                        </div>
                      </div>
                      
                      {/* Decorative bottom accent */}
                      <div className={`mt-4 sm:mt-6 h-1 w-0 group-hover:w-full bg-gradient-to-r ${item.color} transition-all duration-500 rounded-full`}></div>
                    </CardContent>
                  </Card>
                </div>
              );
            })}
          </div>
        </div>
      </section>

      {/* Animated Services Section */}
      <AnimatedServices />

      {/* Premium Real Impact, Measurable Results Section */}
      <section className="py-16 sm:py-24 md:py-32 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-white via-blue-50/20 to-indigo-50/20 relative overflow-hidden">
        {/* Animated background elements */}
        <div className="absolute inset-0 bg-gradient-to-r from-blue-500/2 via-purple-500/2 to-indigo-500/2">
          <div className="absolute top-40 right-40 w-64 h-64 sm:w-96 sm:h-96 bg-blue-300/15 rounded-full blur-3xl animate-float hidden sm:block"></div>
          <div className="absolute bottom-40 left-40 w-64 h-64 sm:w-96 sm:h-96 bg-purple-300/15 rounded-full blur-3xl animate-float hidden sm:block" style={{ animationDelay: '3s' }}></div>
        </div>
        
        <div className="max-w-7xl mx-auto relative z-10">
          <div className="text-center mb-12 sm:mb-16 md:mb-20">
            <div className="inline-flex items-center px-4 sm:px-6 py-2 sm:py-3 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border border-blue-100 rounded-full mb-4 sm:mb-6 md:mb-8 backdrop-blur-sm shadow-lg">
              <TrendingUp className="h-4 w-4 sm:h-5 sm:w-5 text-blue-600 mr-2 animate-pulse" />
              <span className="text-blue-700 text-xs sm:text-sm font-bold tracking-wider uppercase">Proven Results</span>
            </div>
            <h2 className="text-3xl sm:text-4xl md:text-5xl lg:text-6xl xl:text-7xl font-black text-gray-900 mb-4 sm:mb-6 md:mb-8 leading-tight px-2">
              Real Impact,{' '}
              <span className="relative inline-block">
                <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-700 bg-clip-text text-transparent">
                  Measurable Results
                </span>
                <div className="absolute -inset-1 sm:-inset-2 bg-gradient-to-r from-blue-600/10 via-indigo-600/10 to-purple-700/10 rounded-2xl blur-xl"></div>
              </span>
            </h2>
            <p className="text-base sm:text-lg md:text-xl lg:text-2xl text-gray-600 max-w-3xl mx-auto leading-relaxed font-light px-2">
              See how we've helped professionals and businesses transform their online presence.
            </p>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6 sm:gap-8">
            {caseStudies.map((study, index) => (
              <div
                key={study.slug}
                className="group transition-all duration-1000"
                style={{ 
                  animationDelay: `${index * 100}ms`,
                  opacity: isVisible ? 1 : 0,
                  transform: isVisible ? 'translateY(0)' : 'translateY(30px)'
                }}
              >
                <Link href={`/case-studies/${study.slug}`}>
                  <Card className="relative bg-white/95 backdrop-blur-sm border-2 border-gray-200 hover:border-blue-400 transition-all duration-500 hover:-translate-y-3 shadow-xl hover:shadow-2xl hover:shadow-blue-500/30 cursor-pointer h-full overflow-hidden">
                    {/* Animated gradient border */}
                    <div className="absolute inset-0 rounded-2xl p-[2px] bg-gradient-to-r from-blue-500 via-indigo-500 to-purple-500 opacity-0 group-hover:opacity-100 transition-opacity duration-500">
                      <div className="w-full h-full bg-white rounded-[14px]"></div>
                    </div>
                    
                    <div className="relative z-10">
                      {study.image && (
                        <div className="relative h-48 sm:h-56 w-full overflow-hidden rounded-t-2xl">
                          <Image
                            src={study.image}
                            alt={study.title}
                            fill
                            className="object-cover group-hover:scale-110 transition-transform duration-700"
                          />
                          <div className="absolute inset-0 bg-gradient-to-t from-black/60 via-black/20 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-500"></div>
                          <div className="absolute top-3 left-3 sm:top-4 sm:left-4">
                            <span className="inline-block px-3 py-1 sm:px-4 sm:py-1.5 bg-white/95 backdrop-blur-sm text-blue-700 text-xs font-bold rounded-full shadow-lg">
                              {study.clientType}
                            </span>
                          </div>
                        </div>
                      )}
                      <CardContent className="p-6 sm:p-8">
                        <h3 className="text-xl sm:text-2xl font-black text-gray-900 mb-4 sm:mb-6 group-hover:text-blue-600 transition-colors duration-300 line-clamp-2 leading-tight min-h-[56px] sm:min-h-[64px]">
                          {study.title}
                        </h3>
                        
                        <div className="space-y-3 sm:space-y-4 mb-4 sm:mb-6">
                          {study.results.slice(0, 3).map((result, statIndex) => (
                            <div 
                              key={statIndex} 
                              className="bg-gradient-to-br from-blue-50 to-indigo-50 p-3 sm:p-4 rounded-xl border border-blue-100 group-hover:border-blue-200 transition-colors duration-300"
                            >
                              <p className="text-xs font-bold text-blue-600 uppercase tracking-wider mb-1">
                                {result.label}
                              </p>
                              <p className="text-lg sm:text-xl font-black bg-gradient-to-r from-blue-600 to-indigo-600 bg-clip-text text-transparent">
                                {result.value}
                              </p>
                            </div>
                          ))}
                        </div>
                        
                        <div className="flex items-center justify-between pt-4 border-t border-gray-100 group-hover:border-blue-200 transition-colors">
                          <div className="flex items-center text-blue-600 font-bold text-sm group-hover:text-blue-700">
                            View Case Study
                            <ArrowRight className="ml-2 h-4 w-4 group-hover:translate-x-1 transition-transform duration-300" />
                          </div>
                          <div className="w-8 h-8 rounded-full bg-gradient-to-br from-blue-500 to-indigo-600 flex items-center justify-center group-hover:scale-110 transition-transform duration-300 shadow-lg">
                            <ArrowRight className="h-4 w-4 text-white" />
                          </div>
                        </div>
                      </CardContent>
                    </div>
                  </Card>
                </Link>
              </div>
            ))}
          </div>

          <div className="mt-12 sm:mt-16 md:mt-20 text-center px-2">
            <p className="text-lg sm:text-xl md:text-2xl text-gray-600 mb-6 sm:mb-8 md:mb-10 font-light">
              Ready to build similar momentum?
            </p>
            <Link href="/contact">
              <div className="relative inline-block group w-full sm:w-auto">
                <div className="absolute inset-0 bg-gray-800 rounded-xl translate-y-1 group-hover:translate-y-1.5 transition-transform duration-300"></div>
                <Button 
                  size="lg"
                  className="relative bg-gray-900 text-white font-semibold text-base sm:text-lg px-6 sm:px-8 py-5 sm:py-6 rounded-xl border border-gray-800 hover:border-gray-700 transform transition-all duration-300 hover:-translate-y-0.5 active:translate-y-0 shadow-lg hover:shadow-xl w-full sm:w-auto"
                >
                  Book a 30 min Clarity Call
                  <TrendingUp className="ml-2 sm:ml-3 h-4 w-4 sm:h-5 sm:w-5 text-yellow-400 transition-transform duration-300 group-hover:scale-110" />
                </Button>
              </div>
            </Link>
          </div>
        </div>
      </section>

      {/* Enhanced About Section */}
      <section id="about" className="py-16 sm:py-24 md:py-32 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-gray-50 to-blue-50 relative">
        <div className="absolute inset-0 bg-gradient-to-r from-blue-500/5 to-indigo-500/5"></div>
        <div className="max-w-7xl mx-auto relative">
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-12 sm:gap-16 lg:gap-24 items-center">
            <div className="animate-fadeInUp">
              <div className="inline-flex items-center px-4 sm:px-6 py-2 sm:py-3 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border border-blue-100 rounded-full mb-4 sm:mb-6 backdrop-blur-sm shadow-sm">
                <Award className="h-4 w-4 sm:h-5 sm:w-5 text-blue-600 mr-2" />
                <span className="text-blue-700 text-xs sm:text-sm font-semibold tracking-wider">WHY CHOOSE US</span>
              </div>
              <h2 className="text-3xl sm:text-4xl md:text-5xl lg:text-6xl font-black text-gray-900 mb-4 sm:mb-6">
                Why Choose <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">Profile Picasso?</span>
              </h2>
              <p className="text-base sm:text-lg md:text-xl text-gray-600 max-w-3xl mb-8 sm:mb-12 leading-relaxed">
                We don&apos;t just create content—we craft compelling narratives that position leaders as industry authorities and drive measurable business results through strategic storytelling.
              </p>
              <div className="space-y-8 sm:space-y-12">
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
                    <div key={index} className="flex flex-col sm:flex-row items-start gap-4 sm:gap-6 sm:space-x-8 group hover:scale-105 transition-all duration-500 cursor-pointer">
                      <div className="flex-shrink-0">
                        <div className={`w-14 h-14 sm:w-16 sm:h-16 bg-gradient-to-br ${item.color} rounded-2xl flex items-center justify-center group-hover:scale-125 group-hover:rotate-6 transition-all duration-500 shadow-2xl`}>
                          <IconComponent className="h-7 w-7 sm:h-8 sm:w-8 text-white group-hover:animate-pulse" />
                        </div>
                      </div>
                      <div>
                        <h3 className="font-black text-gray-900 mb-3 sm:mb-4 text-xl sm:text-2xl group-hover:text-blue-600 transition-colors duration-500">{item.title}</h3>
                        <p className="text-gray-600 leading-relaxed text-base sm:text-lg">{item.description}</p>
                      </div>
                    </div>
                  );
                })}
              </div>
            </div>
            <div className="relative animate-fadeInUp mt-8 lg:mt-0" style={{ animationDelay: '300ms' }}>
              <div className="bg-gradient-to-br from-blue-600 via-indigo-600 to-purple-700 rounded-2xl sm:rounded-3xl p-8 sm:p-12 md:p-16 text-white relative overflow-hidden shadow-2xl">
                <div className="absolute inset-0 bg-gradient-to-br from-blue-500/20 to-indigo-500/20 animate-pulse"></div>
                <div className="grid grid-cols-2 gap-6 sm:gap-8 md:gap-12 relative z-10">
                  {[
                    { icon: Users, number: "98%", label: "Client Satisfaction", color: "text-blue-100" },
                    { icon: TrendingUp, number: "5x", label: "Growth Average", color: "text-indigo-100" },
                    { icon: Award, number: "15+", label: "Industry Awards", color: "text-purple-100" },
                    { icon: Star, number: "4.9", label: "Average Rating", color: "text-yellow-200" }
                  ].map((stat, index) => {
                    const IconComponent = stat.icon;
                    return (
                      <div key={index} className="text-center group hover:scale-125 transition-transform duration-500 cursor-pointer">
                        <IconComponent className={`h-12 w-12 sm:h-14 sm:w-14 md:h-16 md:w-16 mx-auto mb-3 sm:mb-4 md:mb-6 ${stat.color} group-hover:animate-bounce`} />
                        <div className="text-3xl sm:text-4xl md:text-5xl font-black mb-2 sm:mb-3 md:mb-4">{stat.number}</div>
                        <div className={`${stat.color} text-sm sm:text-base md:text-lg font-bold`}>{stat.label}</div>
                      </div>
                    );
                  })}
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* Premium What Our Leaders Say Section */}
      <section id="testimonials" className="py-16 sm:py-24 md:py-32 px-4 sm:px-6 lg:px-8 relative bg-gradient-to-br from-white via-blue-50/30 to-indigo-50/30 overflow-hidden">
        {/* Animated background elements */}
        <div className="absolute inset-0 bg-gradient-to-r from-blue-500/3 via-purple-500/3 to-indigo-500/3">
          <div className="absolute top-32 left-32 w-48 h-48 sm:w-80 sm:h-80 bg-purple-300/15 rounded-full blur-3xl animate-float hidden sm:block"></div>
          <div className="absolute bottom-32 right-32 w-48 h-48 sm:w-80 sm:h-80 bg-blue-300/15 rounded-full blur-3xl animate-float hidden sm:block" style={{ animationDelay: '2s' }}></div>
        </div>
        
        <div className="max-w-7xl mx-auto relative z-10">
          <div className="text-center mb-12 sm:mb-16 md:mb-20">
            <div className="inline-flex items-center px-4 sm:px-6 py-2 sm:py-3 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border border-blue-100 rounded-full mb-4 sm:mb-6 md:mb-8 backdrop-blur-sm shadow-lg">
              <Users className="h-4 w-4 sm:h-5 sm:w-5 text-blue-600 mr-2 animate-pulse" />
              <span className="text-blue-700 text-xs sm:text-sm font-bold tracking-wider uppercase">Client Testimonials</span>
            </div>
            <h2 className="text-3xl sm:text-4xl md:text-5xl lg:text-6xl xl:text-7xl font-black text-gray-900 mb-4 sm:mb-6 md:mb-8 leading-tight px-2">
              What Our Leaders{' '}
              <span className="relative inline-block">
                <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-700 bg-clip-text text-transparent">
                  Say
                </span>
                <div className="absolute -inset-1 sm:-inset-2 bg-gradient-to-r from-blue-600/10 via-indigo-600/10 to-purple-700/10 rounded-2xl blur-xl"></div>
              </span>
            </h2>
          </div>
          
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6 sm:gap-8">
            {[
              {
                content: "Profile Picasso helped me elevate my personal brand on LinkedIn. The team understood the nuances of my field and built a strategy that was both professional and engaging. My profile views have skyrocketed, and I've connected with senior professionals I would not have reached otherwise.",
                author: "Senior Executive",
                role: "C-Level Professional",
                link: "/case-studies"
              },
              {
                content: "They went above and beyond for our firm. The content resonated with our target audience and helped us position ourselves as leaders in the startup growth space. We've seen a remarkable increase in brand awareness and inbound opportunities.",
                author: "Founder",
                role: "Consulting Firm",
                link: "/case-studies"
              },
              {
                content: "The team amplified my brand message with a personalised content strategy, connected me with senior leaders in my industry, and played a key role in my transition into a new C-level role.",
                author: "CHRO",
                role: "Fortune 500 Leader",
                link: "/case-studies"
              }
            ].map((testimonial, index) => (
              <div
                key={index}
                className="group transition-all duration-1000"
                style={{ 
                  animationDelay: `${index * 150}ms`,
                  opacity: isVisible ? 1 : 0,
                  transform: isVisible ? 'translateY(0)' : 'translateY(30px)'
                }}
              >
                <Link href={testimonial.link}>
                  <Card className="relative bg-white/95 backdrop-blur-sm border-2 border-gray-200 hover:border-blue-400 transition-all duration-500 hover:-translate-y-3 hover:shadow-2xl hover:shadow-blue-500/30 cursor-pointer h-full overflow-hidden">
                    {/* Animated gradient border */}
                    <div className="absolute inset-0 rounded-2xl p-[2px] bg-gradient-to-r from-blue-500 via-indigo-500 to-purple-500 opacity-0 group-hover:opacity-100 transition-opacity duration-500">
                      <div className="w-full h-full bg-white rounded-[14px]"></div>
                    </div>
                    
                    <CardContent className="p-6 sm:p-8 md:p-10 relative z-10 h-full flex flex-col">
                      {/* Quote icon */}
                      <div className="absolute top-4 right-4 sm:top-6 sm:right-6 text-blue-100 group-hover:text-blue-200 transition-colors duration-300">
                        <svg className="w-12 h-12 sm:w-14 sm:h-14 md:w-16 md:h-16" fill="currentColor" viewBox="0 0 24 24">
                          <path d="M14.017 21v-7.391c0-5.704 3.731-9.57 8.983-10.609l.996 2.151c-2.432.917-3.995 3.638-3.995 5.849h4v10h-9.984zm-14.017 0v-7.391c0-5.704 3.748-9.57 9-10.609l.996 2.151c-2.433.917-3.996 3.638-3.996 5.849h3.983v10h-9.983z"/>
                        </svg>
                      </div>
                      
                      <div className="flex-1 flex flex-col">
                        <p className="text-gray-700 mb-6 sm:mb-8 leading-relaxed text-base sm:text-lg font-light flex-1 italic relative z-10">
                          &ldquo;{testimonial.content}&rdquo;
                        </p>
                        
                        <div className="mt-auto pt-4 sm:pt-6 border-t border-gray-200 group-hover:border-blue-200 transition-colors duration-300">
                          <div className="font-black text-gray-900 text-lg sm:text-xl mb-2">{testimonial.author}</div>
                          <div className="text-gray-600 text-sm sm:text-base font-medium mb-3 sm:mb-4">{testimonial.role}</div>
                          <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-3 sm:gap-0">
                            <div className="flex items-center text-blue-600 font-bold text-xs sm:text-sm group-hover:text-blue-700">
                              View Case Study
                              <ArrowRight className="ml-2 h-3 w-3 sm:h-4 sm:w-4 group-hover:translate-x-1 transition-transform duration-300" />
                            </div>
                            <div className="flex gap-0.5 sm:gap-1">
                              {[1, 2, 3, 4, 5].map((star) => (
                                <Star key={star} className="h-3 w-3 sm:h-4 sm:w-4 fill-yellow-400 text-yellow-400" />
                              ))}
                            </div>
                          </div>
                        </div>
                      </div>
                    </CardContent>
                  </Card>
                </Link>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* You Get Block Section */}
      <section className="py-16 sm:py-24 md:py-32 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-blue-50 to-indigo-50 relative">
        <div className="max-w-4xl mx-auto">
          <div className="text-center mb-8 sm:mb-12">
            <h2 className="text-3xl sm:text-4xl md:text-5xl font-black text-gray-900 mb-4 sm:mb-6">
              You Get
            </h2>
            <p className="text-base sm:text-lg md:text-xl text-gray-600">
              Our value promise, aligned to you:
            </p>
          </div>

          <div className="bg-white rounded-2xl sm:rounded-3xl p-6 sm:p-8 md:p-12 shadow-xl border border-gray-100">
            <div className="space-y-4 sm:space-y-6">
              {[
                "A clear positioning strategy for your personal brand.",
                "Content built from conversations, not templates.",
                "Research-backed posts that reference real data, reports, and market signals.",
                "A partner who understands LinkedIn, but speaks your language as a leader."
              ].map((item, index) => (
                <div key={index} className="flex items-start">
                  <CheckCircle className="h-5 w-5 sm:h-6 sm:w-6 text-blue-600 mr-3 sm:mr-4 flex-shrink-0 mt-0.5 sm:mt-1" />
                  <p className="text-base sm:text-lg text-gray-700 leading-relaxed">{item}</p>
                </div>
              ))}
            </div>
          </div>
        </div>
      </section>

      {/* Premium Blog Section */}
      <section className="py-16 sm:py-24 md:py-32 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-white via-blue-50/30 to-indigo-50/30 relative overflow-hidden">
        {/* Animated background elements */}
        <div className="absolute inset-0 bg-gradient-to-r from-blue-500/3 via-purple-500/3 to-indigo-500/3">
          <div className="absolute top-20 right-20 w-48 h-48 sm:w-64 sm:h-64 bg-purple-300/20 rounded-full blur-3xl animate-float hidden sm:block"></div>
          <div className="absolute bottom-20 left-20 w-48 h-48 sm:w-64 sm:h-64 bg-blue-300/20 rounded-full blur-3xl animate-float hidden sm:block" style={{ animationDelay: '2s' }}></div>
        </div>
        
        <div className="max-w-7xl mx-auto relative z-10">
          <div className="text-center mb-12 sm:mb-16 md:mb-20">
            <div className="inline-flex items-center px-4 sm:px-6 py-2 sm:py-3 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border border-blue-100 rounded-full mb-4 sm:mb-6 md:mb-8 backdrop-blur-sm shadow-lg">
              <PenTool className="h-4 w-4 sm:h-5 sm:w-5 text-blue-600 mr-2 animate-pulse" />
              <span className="text-blue-700 text-xs sm:text-sm font-bold tracking-wider uppercase">INSIGHTS & THOUGHT LEADERSHIP</span>
            </div>
            <h2 className="text-3xl sm:text-4xl md:text-5xl lg:text-6xl xl:text-7xl font-black text-gray-900 mb-4 sm:mb-6 md:mb-8 leading-tight px-2">
              Latest from Our{' '}
              <span className="relative inline-block">
                <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-700 bg-clip-text text-transparent">
                  Blog
                </span>
                <div className="absolute -inset-1 sm:-inset-2 bg-gradient-to-r from-blue-600/10 via-indigo-600/10 to-purple-700/10 rounded-2xl blur-xl"></div>
              </span>
            </h2>
            <p className="text-base sm:text-lg md:text-xl lg:text-2xl text-gray-600 max-w-3xl mx-auto leading-relaxed font-light px-2">
              Explore strategies, insights, and frameworks to build your personal brand and drive business growth.
            </p>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6 sm:gap-8 mb-12 sm:mb-16">
            {blogs.slice(0, 3).map((blog, index) => (
              <div
                key={blog.slug}
                className="group transition-all duration-1000"
                style={{ 
                  animationDelay: `${index * 150}ms`,
                  opacity: isVisible ? 1 : 0,
                  transform: isVisible ? 'translateY(0)' : 'translateY(30px)'
                }}
              >
                <Link href={`/blog/${blog.slug}`}>
                  <Card className="relative bg-white/90 backdrop-blur-sm border-2 border-gray-200 hover:border-blue-400 transition-all duration-500 hover:-translate-y-3 shadow-xl hover:shadow-2xl hover:shadow-blue-500/30 cursor-pointer h-full overflow-hidden">
                    {/* Animated gradient border */}
                    <div className="absolute inset-0 rounded-2xl p-[2px] bg-gradient-to-r from-blue-500 via-indigo-500 to-purple-500 opacity-0 group-hover:opacity-100 transition-opacity duration-500">
                      <div className="w-full h-full bg-white rounded-[14px]"></div>
                    </div>
                    
                    <div className="relative z-10">
                      {blog.image && (
                        <div className="relative h-48 sm:h-56 w-full overflow-hidden rounded-t-2xl">
                          <Image
                            src={blog.image}
                            alt={blog.title}
                            fill
                            className="object-cover group-hover:scale-110 transition-transform duration-700"
                          />
                          <div className="absolute inset-0 bg-gradient-to-t from-black/60 via-black/20 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-500"></div>
                          <div className="absolute top-3 left-3 sm:top-4 sm:left-4">
                            <span className="inline-block px-3 py-1 sm:px-4 sm:py-1.5 bg-white/95 backdrop-blur-sm text-blue-700 text-xs font-bold rounded-full shadow-lg">
                              {blog.category}
                            </span>
                          </div>
                        </div>
                      )}
                      <CardContent className="p-6 sm:p-8">
                        <div className="flex items-center text-xs text-gray-500 mb-3 sm:mb-4">
                          <Calendar className="h-3 w-3 sm:h-3.5 sm:w-3.5 mr-2" />
                          {new Date(blog.date).toLocaleDateString('en-US', { 
                            month: 'short', 
                            day: 'numeric',
                            year: 'numeric'
                          })}
                        </div>
                        
                        <h3 className="text-xl sm:text-2xl font-black text-gray-900 mb-3 sm:mb-4 group-hover:text-blue-600 transition-colors duration-300 line-clamp-2 leading-tight min-h-[56px] sm:min-h-[64px]">
                          {blog.title}
                        </h3>
                        
                        <p className="text-gray-600 mb-4 sm:mb-6 leading-relaxed line-clamp-3 text-sm sm:text-base">
                          {blog.excerpt}
                        </p>
                        
                        <div className="flex items-center justify-between pt-3 sm:pt-4 border-t border-gray-100 group-hover:border-blue-200 transition-colors">
                          <div className="flex items-center text-blue-600 font-bold text-xs sm:text-sm group-hover:text-blue-700">
                            Read Article
                            <ArrowRight className="ml-2 h-3 w-3 sm:h-4 sm:w-4 group-hover:translate-x-1 transition-transform duration-300" />
                          </div>
                          <div className="w-7 h-7 sm:w-8 sm:h-8 rounded-full bg-gradient-to-br from-blue-500 to-indigo-600 flex items-center justify-center group-hover:scale-110 transition-transform duration-300 shadow-lg">
                            <ArrowRight className="h-3 w-3 sm:h-4 sm:w-4 text-white" />
                          </div>
                        </div>
                      </CardContent>
                    </div>
                  </Card>
                </Link>
              </div>
            ))}
          </div>

          <div className="text-center px-2">
            <Link href="/blog">
              <div className="relative inline-block group w-full sm:w-auto">
                <div className="absolute inset-0 bg-gradient-to-r from-blue-500 to-indigo-600 rounded-2xl blur-lg opacity-0 group-hover:opacity-50 transition-opacity duration-500"></div>
                <Button 
                  size="lg" 
                  className="relative border-2 border-blue-600 bg-white hover:bg-blue-50 text-blue-600 hover:text-blue-700 font-bold text-base sm:text-lg px-6 sm:px-8 py-5 sm:py-6 rounded-2xl hover:scale-105 transition-all duration-300 shadow-lg hover:shadow-xl w-full sm:w-auto"
                >
                  View All Blog Posts
                  <ArrowRight className="ml-2 sm:ml-3 h-4 w-4 sm:h-5 sm:w-5 group-hover:translate-x-1 transition-transform duration-300" />
                </Button>
              </div>
            </Link>
          </div>
        </div>
      </section>

      {/* Premium Case Studies Section */}
      <section className="py-16 sm:py-24 md:py-32 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-white via-slate-50 to-blue-50/40 relative overflow-hidden">
        {/* Animated background elements */}
        <div className="absolute inset-0 bg-gradient-to-r from-indigo-500/3 via-purple-500/3 to-blue-500/3">
          <div className="absolute top-32 right-32 w-48 h-48 sm:w-80 sm:h-80 bg-indigo-300/20 rounded-full blur-3xl animate-float hidden sm:block"></div>
          <div className="absolute bottom-32 left-32 w-48 h-48 sm:w-80 sm:h-80 bg-purple-300/20 rounded-full blur-3xl animate-float hidden sm:block" style={{ animationDelay: '2.5s' }}></div>
        </div>
        
        <div className="max-w-7xl mx-auto relative z-10">
          <div className="text-center mb-12 sm:mb-16 md:mb-20">
            <div className="inline-flex items-center px-4 sm:px-6 py-2 sm:py-3 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border border-blue-100 rounded-full mb-4 sm:mb-6 md:mb-8 backdrop-blur-sm shadow-lg">
              <TrendingUp className="h-4 w-4 sm:h-5 sm:w-5 text-blue-600 mr-2 animate-pulse" />
              <span className="text-blue-700 text-xs sm:text-sm font-bold tracking-wider uppercase">Real Results</span>
            </div>
            <h2 className="text-3xl sm:text-4xl md:text-5xl lg:text-6xl xl:text-7xl font-black text-gray-900 mb-4 sm:mb-6 md:mb-8 leading-tight px-2">
              Real Impact,{' '}
              <span className="relative inline-block">
                <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-700 bg-clip-text text-transparent">
                  Measurable Results
                </span>
                <div className="absolute -inset-1 sm:-inset-2 bg-gradient-to-r from-blue-600/10 via-indigo-600/10 to-purple-700/10 rounded-2xl blur-xl"></div>
              </span>
            </h2>
            <p className="text-base sm:text-lg md:text-xl lg:text-2xl text-gray-600 max-w-3xl mx-auto leading-relaxed font-light px-2">
              See how we've helped professionals and businesses transform their online presence.
            </p>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6 sm:gap-8 mb-12 sm:mb-16">
            {caseStudies.slice(0, 3).map((study, index) => (
              <div
                key={study.slug}
                className="group transition-all duration-1000"
                style={{ 
                  animationDelay: `${index * 150}ms`,
                  opacity: isVisible ? 1 : 0,
                  transform: isVisible ? 'translateY(0)' : 'translateY(30px)'
                }}
              >
                <Link href={`/case-studies/${study.slug}`}>
                  <Card className="relative bg-white/95 backdrop-blur-sm border-2 border-gray-200 hover:border-blue-400 transition-all duration-500 hover:-translate-y-3 shadow-xl hover:shadow-2xl hover:shadow-blue-500/30 cursor-pointer h-full overflow-hidden">
                    {/* Animated gradient border */}
                    <div className="absolute inset-0 rounded-2xl p-[2px] bg-gradient-to-r from-blue-500 via-indigo-500 to-purple-500 opacity-0 group-hover:opacity-100 transition-opacity duration-500">
                      <div className="w-full h-full bg-white rounded-[14px]"></div>
                    </div>
                    
                    <div className="relative z-10">
                      {study.image && (
                        <div className="relative h-56 w-full overflow-hidden rounded-t-2xl">
                          <Image
                            src={study.image}
                            alt={study.title}
                            fill
                            className="object-cover group-hover:scale-110 transition-transform duration-700"
                          />
                          <div className="absolute inset-0 bg-gradient-to-t from-black/60 via-black/20 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-500"></div>
                          <div className="absolute top-4 left-4">
                            <span className="inline-block px-4 py-1.5 bg-white/95 backdrop-blur-sm text-blue-700 text-xs font-bold rounded-full shadow-lg">
                              {study.clientType}
                            </span>
                          </div>
                        </div>
                      )}
                      <CardContent className="p-8">
                        <h3 className="text-2xl font-black text-gray-900 mb-6 group-hover:text-blue-600 transition-colors duration-300 line-clamp-2 leading-tight min-h-[64px]">
                          {study.title}
                        </h3>
                        
                        <div className="space-y-4 mb-6">
                          {study.results.slice(0, 2).map((result, statIndex) => (
                            <div 
                              key={statIndex} 
                              className="bg-gradient-to-br from-blue-50 to-indigo-50 p-4 rounded-xl border border-blue-100 group-hover:border-blue-200 transition-colors duration-300"
                            >
                              <p className="text-3xl font-black bg-gradient-to-r from-blue-600 to-indigo-600 bg-clip-text text-transparent mb-1">
                                {result.value}
                              </p>
                              <p className="text-xs font-bold text-blue-600 uppercase tracking-wider">
                                {result.label}
                              </p>
                            </div>
                          ))}
                        </div>
                        
                        <div className="flex items-center justify-between pt-4 border-t border-gray-100 group-hover:border-blue-200 transition-colors">
                          <div className="flex items-center text-blue-600 font-bold text-sm group-hover:text-blue-700">
                            View Case Study
                            <ArrowRight className="ml-2 h-4 w-4 group-hover:translate-x-1 transition-transform duration-300" />
                          </div>
                          <div className="w-8 h-8 rounded-full bg-gradient-to-br from-blue-500 to-indigo-600 flex items-center justify-center group-hover:scale-110 transition-transform duration-300 shadow-lg">
                            <ArrowRight className="h-4 w-4 text-white" />
                          </div>
                        </div>
                      </CardContent>
                    </div>
                  </Card>
                </Link>
              </div>
            ))}
          </div>

          <div className="text-center px-2">
            <Link href="/case-studies">
              <div className="relative inline-block group w-full sm:w-auto">
                <div className="absolute inset-0 bg-gradient-to-r from-blue-500 to-indigo-600 rounded-2xl blur-lg opacity-0 group-hover:opacity-50 transition-opacity duration-500"></div>
                <Button 
                  size="lg" 
                  className="relative border-2 border-blue-600 bg-white hover:bg-blue-50 text-blue-600 hover:text-blue-700 font-bold text-base sm:text-lg px-6 sm:px-8 py-5 sm:py-6 rounded-2xl hover:scale-105 transition-all duration-300 shadow-lg hover:shadow-xl w-full sm:w-auto"
                >
                  View All Case Studies
                  <ArrowRight className="ml-2 sm:ml-3 h-4 w-4 sm:h-5 sm:w-5 group-hover:translate-x-1 transition-transform duration-300" />
                </Button>
              </div>
            </Link>
          </div>
        </div>
      </section>

      {/* Enhanced Contact Section */}
      <section id="contact" className="py-16 sm:py-24 md:py-32 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-gray-50 to-blue-50 relative">
        <div className="absolute inset-0 bg-gradient-to-r from-blue-500/5 to-indigo-500/5"></div>
        <div className="max-w-7xl mx-auto relative">
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-12 sm:gap-16 lg:gap-20 xl:gap-24">
            <div>
              <ContactHeader />
              
              <div className="space-y-6 sm:space-y-8 md:space-y-10 mb-8 sm:mb-12 md:mb-16">
                {[
                  { icon: Mail, text: "hello@profilepicasso.com", color: "from-blue-500 to-indigo-600" },
                  { icon: Phone, text: "+1 (555) 123-4567", color: "from-indigo-500 to-purple-600" },
                  { icon: MapPin, text: "New York, NY", color: "from-purple-500 to-pink-600" }
                ].map((contact, index) => {
                  const IconComponent = contact.icon;
                  return (
                    <div key={index} className="flex flex-col sm:flex-row items-start sm:items-center gap-4 sm:gap-6 sm:space-x-8 group hover:scale-105 transition-all duration-500 cursor-pointer">
                      <div className={`w-14 h-14 sm:w-16 sm:h-16 bg-gradient-to-br ${contact.color} rounded-2xl flex items-center justify-center group-hover:scale-125 group-hover:rotate-6 transition-all duration-500 shadow-2xl flex-shrink-0`}>
                        <IconComponent className="h-7 w-7 sm:h-8 sm:w-8 text-white group-hover:animate-pulse" />
                      </div>
                      <span className="text-gray-700 text-base sm:text-lg md:text-xl font-bold group-hover:text-blue-600 transition-colors duration-300">{contact.text}</span>
                    </div>
                  );
                })}
              </div>

              <div className="flex flex-wrap gap-4 sm:gap-6">
                {[
                  { icon: Linkedin, color: "hover:from-blue-600 hover:to-blue-700" },
                  { icon: Twitter, color: "hover:from-indigo-600 hover:to-indigo-700" },
                  { icon: Instagram, color: "hover:from-purple-600 hover:to-purple-700" }
                ].map((social, index) => {
                  const IconComponent = social.icon;
                  return (
                    <Button key={index} variant="outline" size="icon" className={`w-14 h-14 sm:w-16 sm:h-16 border-3 border-gray-300 text-gray-600 bg-gradient-to-br from-gray-100 to-gray-200 ${social.color} hover:text-white hover:scale-125 hover:rotate-6 transition-all duration-500 backdrop-blur-sm shadow-xl rounded-2xl`}>
                      <IconComponent className="h-7 w-7 sm:h-8 sm:w-8" />
                    </Button>
                  );
                })}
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
                    
                    <form 
                      onSubmit={async (e) => {
                        e.preventDefault();
                        setIsSubmitting(true);
                        setSubmitStatus('idle');
                        try {
                          // TODO: Replace 'YOUR_FORMSPREE_ID' with your actual Formspree endpoint
                          // Get your Formspree ID from https://formspree.io/forms
                          const response = await fetch('https://formspree.io/f/YOUR_FORMSPREE_ID', {
                            method: 'POST',
                            headers: { 'Content-Type': 'application/json' },
                            body: JSON.stringify({
                              name: formData.name,
                              email: formData.email,
                              company: formData.company,
                              message: formData.message,
                              _subject: 'New Contact Form Submission - Profile Picasso'
                            }),
                          });
                          if (response.ok) {
                            setSubmitStatus('success');
                            setFormData({ name: '', email: '', company: '', message: '' });
                          } else {
                            setSubmitStatus('error');
                          }
                        } catch (error) {
                          setSubmitStatus('error');
                        } finally {
                          setIsSubmitting(false);
                        }
                      }}
                      className="space-y-4 sm:space-y-6"
                    >
                      <div className="grid grid-cols-1 md:grid-cols-2 gap-4 sm:gap-6">
                        <div className="relative group">
                          <Input 
                            type="text"
                            name="name"
                            id="name"
                            value={formData.name}
                            onChange={(e) => setFormData(prev => ({ ...prev, name: e.target.value }))}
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
                            onChange={(e) => setFormData(prev => ({ ...prev, email: e.target.value }))}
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
                      
                      <div className="relative group">
                        <Input 
                          type="text"
                          name="company"
                          id="company"
                          value={formData.company}
                          onChange={(e) => setFormData(prev => ({ ...prev, company: e.target.value }))}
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
                        <Textarea 
                          name="message"
                          id="message"
                          value={formData.message}
                          onChange={(e) => setFormData(prev => ({ ...prev, message: e.target.value }))}
                          required
                          placeholder=" "
                          rows={5}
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

      {/* Enhanced Footer */}
      <footer className="bg-gradient-to-br from-gray-900 via-slate-900 to-black text-white py-24 px-6 lg:px-8 border-t border-gray-800 relative overflow-hidden">
        <div className="absolute inset-0 bg-gradient-to-r from-blue-900/10 to-indigo-900/10"></div>
        <div className="max-w-7xl mx-auto relative">
          <div className="grid grid-cols-1 md:grid-cols-4 gap-16">
            <div>
              <div className="flex items-center mb-6 sm:mb-8">
                <div className="w-10 h-10 sm:w-12 sm:h-12 bg-gradient-to-br from-blue-600 via-indigo-600 to-purple-700 rounded-2xl flex items-center justify-center mr-3 sm:mr-4 hover:scale-110 transition-transform duration-300 flex-shrink-0">
                  <Sparkles className="h-5 w-5 sm:h-6 sm:w-6 text-white animate-pulse" />
                </div>
                <span className="text-2xl sm:text-3xl font-black bg-gradient-to-r from-blue-400 via-indigo-400 to-purple-400 bg-clip-text text-transparent">
                  Profile Picasso
                </span>
              </div>
              <p className="text-gray-400 leading-relaxed text-base sm:text-lg mb-6 sm:mb-8">
                Transforming leaders into digital brands through strategic storytelling and data-driven results.
              </p>
              <div className="flex flex-wrap gap-3 sm:gap-4">
                {[Linkedin, Twitter, Instagram].map((Icon, index) => (
                  <div key={index} className="w-10 h-10 sm:w-12 sm:h-12 bg-gray-800 hover:bg-gradient-to-r hover:from-blue-600 hover:to-indigo-600 rounded-xl flex items-center justify-center hover:scale-110 transition-all duration-300 cursor-pointer">
                    <Icon className="h-5 w-5 sm:h-6 sm:w-6 text-gray-400 hover:text-white transition-colors duration-300" />
                  </div>
                ))}
              </div>
            </div>
            {[
              {
                title: "Services",
                items: [
                  { label: "Thought Leadership & Personal Brand", href: "/services/thought-leadership-personal-brand-building" },
                  { label: "Lead Generation & Database Creation", href: "/services/lead-generation-database-creation" },
                  { label: "Personal Website Building", href: "/services/personal-website-building" },
                  { label: "Podcast / Video Creation", href: "/services/podcast-video-creation-editing" },
                  { label: "Blog Writing & Newsletter", href: "/services/blog-article-writing-newsletter" }
                ]
              },
              {
                title: "Company", 
                items: [
                  { label: "About Us", href: "/about" },
                  { label: "Meet the Founder", href: "/about/founder" },
                  { label: "Case Studies", href: "/case-studies" },
                  { label: "Blog", href: "/blog" },
                  { label: "Legal", href: "/legal" }
                ]
              },
              {
                title: "Connect",
                items: [
                  { label: "Contact Us", href: "/contact" },
                  { label: "LinkedIn", href: "#" },
                  { label: "Twitter", href: "#" },
                  { label: "Instagram", href: "#" },
                  { label: "Newsletter", href: "#" }
                ]
              }
            ].map((section, index) => (
              <div key={index} className="mb-8 sm:mb-0">
                <h4 className="font-black mb-6 text-xl sm:text-2xl text-white">{section.title}</h4>
                <ul className="space-y-3 sm:space-y-4 text-gray-400">
                  {section.items.map((item, idx) => (
                    <li key={idx}>
                      <Link 
                        href={item.href}
                        className="hover:text-blue-400 transition-colors duration-300 cursor-pointer text-base sm:text-lg hover:translate-x-2 transition-transform duration-300 block"
                      >
                        {item.label}
                      </Link>
                    </li>
                  ))}
                </ul>
              </div>
            ))}
          </div>
          <div className="border-t border-gray-800 mt-12 sm:mt-20 pt-8 sm:pt-12 text-center text-gray-400 text-sm sm:text-base">
            <p className="text-lg">&copy; 2025 Profile Picasso. All rights reserved. Crafted with ❤️ for digital leaders.</p>
          </div>
        </div>
      </footer>
    </div>
  );
}