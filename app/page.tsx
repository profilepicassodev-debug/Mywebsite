"use client";

import { useState, useEffect, useRef } from 'react';
import Image from 'next/image';
import Link from 'next/link';
import { ArrowRight, CheckCircle, Star, Users, TrendingUp, Award, Linkedin, ChevronDown, Sparkles, Zap, Target, Globe, PenTool, Video, BarChart3, MessageSquare, Shield, Clock, Lightbulb, Eye, Rocket, Crown, Calendar } from 'lucide-react';
import { HiLightBulb, HiChartBar, HiGlobeAlt, HiVideoCamera, HiDocumentText, HiOutlineSparkles, HiAcademicCap, HiUserGroup, HiArrowTrendingUp, HiStar } from 'react-icons/hi2';
import ClarityCallCTA from './components/ClarityCallCTA';
import Header from './components/Header';
import TrustedByMarquee from './components/TrustedByMarquee';
import Testimonials from './components/Testimonials';
import Impact from './components/Impact';
import { blogs } from './data/blogs';
import { caseStudies } from './data/case-studies';
import { Button } from '@/components/ui/button';
import { Card, CardContent } from '@/components/ui/card';

export default function Home() {
  const [isVisible, setIsVisible] = useState(false);
  const [scrollY, setScrollY] = useState(0);
  const [activeSection, setActiveSection] = useState('');
  const heroRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    setIsVisible(true);
    
    const handleScroll = () => {
      setScrollY(window.scrollY);
      
      // Update active section based on scroll position
      const sections = ['hero', 'about', 'testimonials', 'contact'];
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
    <div className="min-h-screen bg-gradient-to-br from-slate-50 via-white to-blue-50/30 overflow-x-hidden relative w-full max-w-full">
      {/* Enhanced Animated Background Elements */}
      <div className="fixed inset-0 overflow-hidden pointer-events-none">
        <div className="absolute -top-40 -right-40 w-96 h-96 bg-gradient-to-br from-blue-200/30 to-indigo-300/30 rounded-full blur-3xl"></div>
        <div className="absolute -bottom-40 -left-40 w-96 h-96 bg-gradient-to-br from-violet-200/30 to-purple-300/30 rounded-full blur-3xl"></div>
        <div className="absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2 w-[500px] h-[500px] bg-gradient-to-br from-emerald-200/20 to-teal-300/20 rounded-full blur-3xl"></div>
        
        {/* Floating particles */}
        <div className="absolute top-20 left-20 w-2 h-2 bg-blue-400/40 rounded-full"></div>
        <div className="absolute top-40 right-32 w-3 h-3 bg-purple-400/40 rounded-full"></div>
        <div className="absolute bottom-32 left-1/4 w-2 h-2 bg-emerald-400/40 rounded-full"></div>
      </div>

      <Header />

      {/* Enhanced Hero Section - Responsive */}
      <section id="hero" ref={heroRef} className="relative pt-[7rem] sm:pt-[6.5rem] md:pt-[7rem] lg:pt-[7.5rem] pb-12 sm:pb-16 px-4 sm:px-6 lg:px-8 min-h-screen flex flex-col lg:flex-row items-center">
        <div className="max-w-7xl mx-auto w-full px-2 sm:px-4">
          <div className="flex flex-col lg:grid lg:grid-cols-2 gap-6 sm:gap-8 lg:gap-10 items-center w-full">
            <div className={`text-center lg:text-left w-full transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`}>
              <div className="inline-flex items-center justify-center lg:justify-start px-3 sm:px-4 md:px-4 lg:px-5 py-1.5 sm:py-2 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border-2 border-blue-100 rounded-full mb-4 sm:mb-5 backdrop-blur-sm shadow-lg mx-auto lg:mx-0">
                <Zap className="h-3 w-3 sm:h-3.5 sm:w-3.5 md:h-4 md:w-4 text-blue-600 mr-1.5 sm:mr-2 flex-shrink-0" />
                <span className="text-blue-700 text-[9px] xs:text-[10px] sm:text-[11px] md:text-xs lg:text-sm font-semibold tracking-wider whitespace-nowrap">TRANSFORM YOUR DIGITAL PRESENCE</span>
              </div>
              
              <h1 className="text-3xl sm:text-4xl md:text-5xl lg:text-6xl font-black text-gray-900 mb-4 sm:mb-5 md:mb-6 leading-tight tracking-tight">
                We Turn Leaders Into{' '}
                <span className="relative inline-block">
                  <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-700 bg-clip-text text-transparent animate-gradient-text">
                    Digital Brands
                  </span>
                  <div className="absolute -inset-1 bg-gradient-to-r from-blue-600/20 via-indigo-600/20 to-purple-700/20 rounded-xl blur-lg opacity-50 animate-pulse"></div>
                </span>
                {' '}and Drive Opportunities.
              </h1>
              
              <p className="text-sm sm:text-base md:text-lg text-blue-700 mb-4 sm:mb-5 font-light tracking-wide px-2">
                Ready to transform your personal brand and drive conversations.
              </p>
              
              <p className="text-sm sm:text-base md:text-lg text-gray-600 mb-6 sm:mb-8 md:mb-10 max-w-2xl lg:max-w-none mx-auto lg:mx-0 leading-relaxed font-light px-2">
                Transform your executive presence into a powerful digital brand that drives trust, engagement, and measurable business growth through data-driven storytelling and strategic positioning.
              </p>
              
              <div className="flex flex-col sm:flex-row gap-4 sm:gap-6 justify-center lg:justify-start items-center mb-8 sm:mb-12">
                <div className="cta-btn-wrap relative group w-full sm:w-auto">
                  <div className="absolute inset-0 bg-gray-800 rounded-xl translate-y-1"></div>
                  <a href="https://calendly.com/yatharth-profilepicasso" target="_blank" rel="noopener noreferrer" className="block w-full sm:w-auto">
                    <Button 
                      className="btn-cta relative flex items-center justify-center bg-gray-900 text-white font-semibold text-base sm:text-lg px-6 sm:px-8 py-5 sm:py-6 rounded-xl border border-gray-800 hover:border-gray-700 transition-colors shadow-md hover:shadow-lg active:shadow-sm w-full sm:w-auto h-14 sm:h-16"
                    >
                      Book a 30 min clarity call
                      <TrendingUp className="ml-2 sm:ml-3 h-4 w-4 sm:h-5 sm:w-5 text-yellow-400 transition-transform duration-300 group-hover:scale-110" />
                    </Button>
                  </a>
                </div>
                <Link href="/about" className="w-full sm:w-auto">
                <Button 
                  variant="outline" 
                  className="relative flex items-center justify-center text-base sm:text-lg px-6 sm:px-8 py-5 sm:py-6 border-2 border-gray-300 text-gray-700 hover:border-blue-500 hover:text-blue-600 hover:scale-105 transition-all duration-300 group font-bold rounded-xl hover:bg-blue-50 w-full sm:w-auto h-14 sm:h-16"
                >
                  <Users className="mr-2 sm:mr-3 h-4 w-4 sm:h-5 sm:w-5 group-hover:scale-110 transition-transform duration-300" />
                  Know About Us
                </Button>
                </Link>
              </div>
              
              <div className="flex flex-wrap justify-center lg:justify-start items-center gap-3 sm:gap-4 text-xs sm:text-sm text-gray-500">
                <div className="flex items-center">
                  <div className="flex -space-x-1.5 sm:-space-x-2 mr-2">
                    {[1, 2, 3].map((i) => (
                      <div key={i} className="h-7 w-7 sm:h-8 sm:w-8 rounded-full bg-gradient-to-br from-blue-500 to-indigo-600 border-2 border-white shadow-md" />
                    ))}
                  </div>
                  <span>Trusted by 100+ Executives</span>
                </div>
              </div>
            </div>
            
            <div className="hidden lg:block">
              <Testimonials />
            </div>
          </div>
        </div>
        
        {/* Mobile Testimonials */}
        <div className="lg:hidden w-full mt-12 sm:mt-16 px-2 sm:px-4">
          <Testimonials />
        </div>
      </section>

      {/* What We Help You Achieve Section — premium icons, refined design */}
      <section className="py-20 sm:py-24 md:py-28 px-4 sm:px-6 lg:px-8 bg-slate-50 relative">
        <div className="max-w-6xl mx-auto relative z-10">
          <header className="text-center mb-14 sm:mb-16 md:mb-20">
            <div className="inline-flex items-center px-4 sm:px-6 py-2 sm:py-3 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border-2 border-blue-100 rounded-full mb-4 sm:mb-6 md:mb-8 backdrop-blur-sm shadow-lg">
              <Sparkles className="h-4 w-4 sm:h-5 sm:w-5 text-blue-600 mr-2" />
              <span className="text-blue-700 text-xs sm:text-sm font-bold tracking-wider uppercase">Our Services</span>
            </div>
            <h2 className="text-2xl sm:text-3xl md:text-4xl lg:text-5xl font-black text-gray-900 mb-3 sm:mb-4 leading-tight px-2">
              What We Help You{' '}
              <span className="relative inline-block">
                <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">
                  Achieve
                </span>
                <div className="absolute -inset-1 bg-gradient-to-r from-blue-600/10 via-indigo-600/10 to-purple-600/10 rounded-xl blur-xl" />
              </span>
            </h2>
            <p className="text-sm sm:text-base md:text-lg text-gray-600 max-w-xl mx-auto leading-relaxed px-2">
              Every engagement is built around two goals: strengthen your personal brand and turn that visibility into business outcomes.
            </p>
          </header>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-8 md:gap-10">
            {[
              {
                title: "Thought Leadership & Personal Brand Building",
                description: "We turn your experience into consistent, credible content on LinkedIn and beyond – posts, long-form articles, and point-of-view pieces that position you as a reference voice in your space.",
                icon: HiLightBulb,
                accent: "bg-indigo-600",
                label: "01"
              },
              {
                title: "Lead Generation & Customised Database Creation",
                description: "We build clean, targeted databases and outreach flows so start relevant conversations with your target audience, leading to business outcomes.",
                icon: HiChartBar,
                accent: "bg-amber-500",
                label: "02"
              },
              {
                title: "Personal Website Building",
                description: "We translate your story, work, and proof of impact into a focused personal site that becomes the home for your brand, not just a digital CV.",
                icon: HiGlobeAlt,
                accent: "bg-slate-700",
                label: "03"
              },
              {
                title: "Podcast / Video Creation and Editing",
                description: "We help you capture deeper conversations – and repurpose them into clips, posts, and snippets that keep your thinking visible across platforms.",
                icon: HiVideoCamera,
                accent: "bg-emerald-600",
                label: "04"
              },
              {
                title: "Blog Article Writing and Newsletters",
                description: "We craft structured, research-backed pieces that go beyond opinion and show how you think about markets, sectors, and leadership.",
                icon: HiDocumentText,
                accent: "bg-rose-600",
                label: "05"
              }
            ].map((item, index) => {
              const IconComponent = item.icon;
              return (
                <Card
                  key={index}
                  className="relative bg-white border border-slate-200/80 overflow-hidden h-full rounded-2xl -translate-y-1 hover:-translate-y-2 hover:shadow-[0_24px_48px_-12px_rgba(0,0,0,0.18),0_12px_24px_-8px_rgba(0,0,0,0.1)] transition-all duration-300"
                  style={{ boxShadow: '0 20px 40px -12px rgba(0, 0, 0, 0.12), 0 8px 16px -8px rgba(0, 0, 0, 0.06)' }}
                >
                  <div className={`absolute left-0 top-0 bottom-0 w-1 rounded-l-2xl ${item.accent}`} aria-hidden />
                  <CardContent className="p-8 sm:p-10 md:p-11 pl-10">
                    <div className="flex items-start justify-between gap-4 mb-6">
                      <div className={`w-14 h-14 rounded-2xl ${item.accent} flex items-center justify-center flex-shrink-0`}>
                        <IconComponent className="h-7 w-7 text-white" />
                      </div>
                      <span className="text-slate-300 font-semibold text-lg tabular-nums">{item.label}</span>
                    </div>
                    <h3 className="text-lg sm:text-xl font-bold text-slate-900 mb-3 leading-snug">
                      {item.title}
                    </h3>
                    <p className="text-sm sm:text-base text-slate-600 leading-relaxed">
                      {item.description}
                    </p>
                  </CardContent>
                </Card>
              );
            })}
          </div>
        </div>
      </section>

      {/* Brands & Logos — Trusted by Leaders & Teams at (running animation) */}
      <section className="py-16 sm:py-20 md:py-24 px-4 sm:px-6 lg:px-8 bg-white">
        <div className="max-w-7xl mx-auto">
          <div className="text-center mb-10 sm:mb-12 md:mb-14">
            <div className="inline-flex items-center px-4 sm:px-6 py-2 sm:py-3 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border-2 border-blue-100 rounded-full mb-4 sm:mb-6 md:mb-8 backdrop-blur-sm shadow-lg">
              <Award className="h-4 w-4 sm:h-5 sm:w-5 text-blue-600 mr-2" />
              <span className="text-blue-700 text-xs sm:text-sm font-bold tracking-wider uppercase">Trusted by Leading Brands</span>
            </div>
            <h2 className="text-2xl sm:text-3xl md:text-4xl lg:text-5xl font-black text-gray-900 mb-3 sm:mb-4 leading-tight px-2">
              Trusted by{' '}
              <span className="relative inline-block">
                <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">
                  Leaders & Teams at
                </span>
                <div className="absolute -inset-1 bg-gradient-to-r from-blue-600/10 via-indigo-600/10 to-purple-600/10 rounded-xl blur-xl" />
              </span>
            </h2>
          </div>
          <TrustedByMarquee />
        </div>
      </section>

      {/* Premium Real Impact, Measurable Results Section */}
      <section className="py-16 sm:py-24 md:py-32 px-4 sm:px-6 lg:px-8 bg-slate-50/80">
        <div className="max-w-7xl mx-auto">
          <div className="text-center mb-8 sm:mb-12">
            <div className="inline-flex items-center px-4 sm:px-6 py-2 sm:py-3 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border-2 border-blue-100 rounded-full mb-4 sm:mb-6 md:mb-8 backdrop-blur-sm shadow-lg">
              <TrendingUp className="h-4 w-4 sm:h-5 sm:w-5 text-blue-600 mr-2 animate-pulse" />
              <span className="text-blue-700 text-xs sm:text-sm font-bold tracking-wider uppercase">Proven Results</span>
            </div>
            <h2 className="text-2xl sm:text-3xl md:text-4xl lg:text-5xl font-black text-gray-900 mb-3 sm:mb-4 leading-tight px-2">
              Real Impact,{' '}
              <span className="relative inline-block">
                <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-700 bg-clip-text text-transparent">
                  Measurable Results
                </span>
                <div className="absolute -inset-1 bg-gradient-to-r from-blue-600/10 via-indigo-600/10 to-purple-700/10 rounded-xl blur-xl"></div>
              </span>
            </h2>
            <p className="text-sm sm:text-base md:text-lg text-gray-600 max-w-3xl mx-auto leading-relaxed px-2">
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
                    
                    <div className="relative z-10 flex flex-col h-full">
                      {study.image && (
                        <div className="relative h-48 sm:h-56 w-full overflow-hidden rounded-t-2xl flex-shrink-0">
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
                      <CardContent className="p-6 sm:p-8 flex-1 min-h-0 overflow-visible flex flex-col">
                        <h3 className="text-xl sm:text-2xl font-black text-gray-900 mb-4 sm:mb-6 group-hover:text-blue-600 transition-colors duration-300 leading-tight break-words">
                          {study.title}
                        </h3>
                        
                        <div className="space-y-3 sm:space-y-4 mb-4 sm:mb-6">
                          {study.results.slice(0, 3).map((result, statIndex) => (
                            <div 
                              key={statIndex} 
                              className="bg-gradient-to-br from-blue-50 to-indigo-50 p-3 sm:p-4 rounded-xl border border-blue-100 group-hover:border-blue-200 transition-colors duration-300"
                            >
                              <p className="text-xs font-bold text-blue-600 uppercase tracking-wider mb-1 break-words">
                                {result.label}
                              </p>
                              <p className="text-lg sm:text-xl font-black bg-gradient-to-r from-blue-600 to-indigo-600 bg-clip-text text-transparent break-words">
                                {result.value}
                              </p>
                            </div>
                          ))}
                        </div>
                        
                        <div className="flex items-center justify-between pt-4 mt-auto border-t border-gray-100 group-hover:border-blue-200 transition-colors">
                          <div className="flex items-center text-blue-600 font-bold text-sm group-hover:text-blue-700">
                            View Case Study
                            <ArrowRight className="ml-2 h-4 w-4 group-hover:translate-x-1 transition-transform duration-300 flex-shrink-0" />
                          </div>
                          <div className="w-8 h-8 rounded-full bg-gradient-to-br from-blue-500 to-indigo-600 flex items-center justify-center group-hover:scale-110 transition-transform duration-300 shadow-lg flex-shrink-0">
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

          <div className="mt-12 sm:mt-16 md:mt-20 flex justify-center">
            <div className="cta-btn-wrap relative group inline-block">
              <div className="absolute inset-0 bg-gray-800 rounded-xl translate-y-1" />
              <Link href="/case-studies" className="block">
                <Button
                  className="btn-cta relative flex items-center justify-center bg-gray-900 text-white font-semibold text-base sm:text-lg px-6 sm:px-8 py-5 sm:py-6 rounded-xl border border-gray-800 hover:border-gray-700 transition-colors shadow-md hover:shadow-lg active:shadow-sm h-14 sm:h-16"
                >
                  View all case studies
                  <ArrowRight className="ml-2 h-4 w-4 transition-transform duration-300 group-hover:translate-x-1" />
                </Button>
              </Link>
            </div>
          </div>
        </div>
      </section>

      {/* Enhanced About Section */}
      <section id="about" className="py-16 sm:py-24 md:py-32 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-gray-50 to-blue-50 relative">
        <div className="absolute inset-0 bg-gradient-to-r from-blue-500/5 to-indigo-500/5"></div>
        <div className="max-w-7xl mx-auto relative">
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-12 sm:gap-16 lg:gap-24 items-center">
            <div className="animate-fadeInUp">
              <div className="inline-flex items-center px-4 sm:px-6 py-2 sm:py-3 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border-2 border-blue-100 rounded-full mb-4 sm:mb-6 backdrop-blur-sm shadow-lg">
                <Award className="h-4 w-4 sm:h-5 sm:w-5 text-blue-600 mr-2" />
                <span className="text-blue-700 text-xs sm:text-sm font-semibold tracking-wider">WHY CHOOSE US</span>
              </div>
              <h2 className="text-2xl sm:text-3xl md:text-4xl lg:text-5xl font-black text-gray-900 mb-3 sm:mb-4">
                Why Choose <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">Profile Picasso?</span>
              </h2>
              <p className="text-sm sm:text-base md:text-lg text-gray-600 max-w-3xl mb-8 sm:mb-12 leading-relaxed">
                We don&apos;t just create content. We are your strategic partners in your personal brand building
              </p>
              <div className="space-y-6 sm:space-y-8">
                {[
                  {
                    title: "Measurable Results and Transparency",
                    description: "We are results driven. We measure success by achieving your personal branding KPIs and actual business outcomes.",
                    icon: HiChartBar,
                    accent: "bg-indigo-600",
                    label: "01"
                  },
                  {
                    title: "Executive-Level Expertise",
                    description: "Our team understands C-suite communication, industry dynamics, and the nuances of executive personal branding at the highest level.",
                    icon: Users,
                    accent: "bg-purple-600",
                    label: "02"
                  },
                  {
                    title: "Authentic Content",
                    description: "We believe that any successful personal branding exercise in incomplete without understanding the individual. We develop deep understanding of your expertise, mindset and journey, that ultimately leads to authentic narratives.",
                    icon: HiOutlineSparkles,
                    accent: "bg-emerald-600",
                    label: "03"
                  }
                ].map((item, index) => {
                  const IconComponent = item.icon;
                  return (
                    <Card
                      key={index}
                      className="relative bg-white border border-slate-200/80 overflow-hidden rounded-2xl shadow-sm hover:shadow-md transition-all duration-300"
                    >
                      <div className={`absolute left-0 top-0 bottom-0 w-1 rounded-l-2xl ${item.accent}`} aria-hidden />
                      <CardContent className="p-6 sm:p-8 md:p-10 pl-8 sm:pl-10">
                        <div className="flex items-start justify-between gap-4 mb-4 sm:mb-5">
                          <div className={`w-14 h-14 rounded-2xl ${item.accent} flex items-center justify-center flex-shrink-0`}>
                            <IconComponent className="h-7 w-7 text-white" />
                          </div>
                          <span className="text-slate-300 font-semibold text-lg tabular-nums">{item.label}</span>
                        </div>
                        <h3 className="text-lg sm:text-xl font-bold text-slate-900 mb-3 leading-snug">
                          {item.title}
                        </h3>
                        <p className="text-sm sm:text-base text-slate-600 leading-relaxed">
                          {item.description}
                        </p>
                      </CardContent>
                    </Card>
                  );
                })}
              </div>
            </div>
            <div className="relative animate-fadeInUp mt-8 lg:mt-0" style={{ animationDelay: '300ms' }}>
              <div
                className="bg-gradient-to-br from-blue-600 via-indigo-600 to-purple-700 rounded-2xl sm:rounded-3xl p-8 sm:p-12 md:p-16 text-white relative overflow-hidden -translate-y-1 hover:-translate-y-1.5 hover:shadow-[0_30px_60px_-12px_rgba(79,70,229,0.35),0_18px_36px_-18px_rgba(0,0,0,0.2)] transition-all duration-300"
                style={{ boxShadow: '0 25px 50px -12px rgba(79, 70, 229, 0.35), 0 12px 24px -10px rgba(0, 0, 0, 0.15)' }}
              >
                <div className="absolute inset-0 bg-gradient-to-br from-blue-500/20 to-indigo-500/20 animate-pulse"></div>
                <div className="grid grid-cols-2 gap-6 sm:gap-8 md:gap-12 relative z-10">
                  {[
                    { icon: HiAcademicCap, number: "80%", label: "of Clients Rank in the top 1% of their respective industries", color: "text-blue-100" },
                    { icon: HiUserGroup, number: "100+", label: "Executives Partnered with", color: "text-indigo-100" },
                    { icon: HiArrowTrendingUp, number: "9+", label: "years of experience", color: "text-purple-100" },
                    { icon: HiStar, number: "100%", label: "Done-for-you LinkedIn Engine", color: "text-yellow-200" }
                  ].map((stat, index) => {
                    const IconComponent = stat.icon;
                    return (
                      <div key={index} className="text-center group hover:scale-105 transition-transform duration-500 cursor-pointer">
                        <div className="inline-flex items-center justify-center w-14 h-14 sm:w-16 sm:h-16 rounded-2xl bg-white/15 backdrop-blur-sm border border-white/20 mb-3 sm:mb-4 md:mb-6 group-hover:bg-white/25 transition-colors duration-300">
                          <IconComponent className={`h-7 w-7 sm:h-8 sm:w-8 ${stat.color} group-hover:animate-bounce`} />
                        </div>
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
          <div className="absolute top-32 left-32 w-48 h-48 sm:w-80 sm:h-80 bg-purple-300/15 rounded-full blur-3xl hidden sm:block"></div>
          <div className="absolute bottom-32 right-32 w-48 h-48 sm:w-80 sm:h-80 bg-blue-300/15 rounded-full blur-3xl hidden sm:block"></div>
            </div>
        
        <div className="max-w-7xl mx-auto relative z-10">
          <div className="text-center mb-8 sm:mb-12">
            <div className="inline-flex items-center px-4 sm:px-6 py-2 sm:py-3 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border-2 border-blue-100 rounded-full mb-4 sm:mb-6 md:mb-8 backdrop-blur-sm shadow-lg">
              <Users className="h-4 w-4 sm:h-5 sm:w-5 text-blue-600 mr-2 animate-pulse" />
              <span className="text-blue-700 text-xs sm:text-sm font-bold tracking-wider uppercase">Client Testimonials</span>
            </div>
            <h2 className="text-2xl sm:text-3xl md:text-4xl lg:text-5xl font-black text-gray-900 mb-3 sm:mb-4 leading-tight px-2">
              What Our Leaders{' '}
              <span className="relative inline-block">
                <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-700 bg-clip-text text-transparent">
                  Say
                </span>
                <div className="absolute -inset-1 bg-gradient-to-r from-blue-600/10 via-indigo-600/10 to-purple-700/10 rounded-xl blur-xl"></div>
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

      {/* Premium Blog Section */}
      <section className="py-16 sm:py-24 md:py-32 px-4 sm:px-6 lg:px-8 bg-white">
        <div className="max-w-7xl mx-auto">
          <div className="text-center mb-8 sm:mb-12">
            <div className="inline-flex items-center px-4 sm:px-6 py-2 sm:py-3 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border-2 border-blue-100 rounded-full mb-4 sm:mb-6 md:mb-8 backdrop-blur-sm shadow-lg">
              <PenTool className="h-4 w-4 sm:h-5 sm:w-5 text-blue-600 mr-2 animate-pulse" />
              <span className="text-blue-700 text-xs sm:text-sm font-bold tracking-wider uppercase">INSIGHTS & THOUGHT LEADERSHIP</span>
            </div>
            <h2 className="text-2xl sm:text-3xl md:text-4xl lg:text-5xl font-black text-gray-900 mb-3 sm:mb-4 leading-tight px-2">
              Latest from Our{' '}
              <span className="relative inline-block">
                <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-700 bg-clip-text text-transparent">
                  Blog
                </span>
                <div className="absolute -inset-1 bg-gradient-to-r from-blue-600/10 via-indigo-600/10 to-purple-700/10 rounded-xl blur-xl"></div>
              </span>
            </h2>
            <p className="text-sm sm:text-base md:text-lg text-gray-600 max-w-3xl mx-auto leading-relaxed px-2">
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
                      
                        <h3 className="text-xl sm:text-2xl font-black text-gray-900 mb-3 sm:mb-4 group-hover:text-blue-600 transition-colors duration-300 leading-tight break-words">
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

          <div className="flex justify-center px-2">
            <div className="cta-btn-wrap relative group inline-block">
              <div className="absolute inset-0 bg-gray-800 rounded-xl translate-y-1" />
              <Link href="/blog" className="block">
                <Button
                  className="btn-cta relative flex items-center justify-center bg-gray-900 text-white font-semibold text-base sm:text-lg px-6 sm:px-8 py-5 sm:py-6 rounded-xl border border-gray-800 hover:border-gray-700 transition-colors shadow-md hover:shadow-lg active:shadow-sm h-14 sm:h-16"
                >
                  View all blog posts
                  <ArrowRight className="ml-2 h-4 w-4 transition-transform duration-300 group-hover:translate-x-1" />
                </Button>
              </Link>
            </div>
          </div>
        </div>
      </section>

      <ClarityCallCTA />
    </div>
  );
}