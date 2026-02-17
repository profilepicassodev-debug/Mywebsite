"use client";

import { useState, useEffect, useRef } from 'react';
import Link from 'next/link';
import Image from 'next/image';
import { PenTool, Target, Globe, Video, FileText, Sparkles } from 'lucide-react';
import Header from '@/app/components/Header';
import ClarityCallCTA from '@/app/components/ClarityCallCTA';
import { services } from '@/app/data/services';
import { Card, CardContent } from '@/components/ui/card';

const iconMap: Record<string, React.ComponentType<{ className?: string }>> = {
  PenTool,
  Target,
  Globe,
  Video,
  FileText,
};

const accentMap = ['bg-indigo-600', 'bg-amber-500', 'bg-slate-700', 'bg-emerald-600', 'bg-rose-600'] as const;

export default function ServicesPage() {
  const [isVisible, setIsVisible] = useState(false);
  const sectionRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    setIsVisible(true);
    
    const observer = new IntersectionObserver(
      ([entry]) => {
        if (entry.isIntersecting) {
          setIsVisible(true);
        }
      },
      { threshold: 0.1 }
    );

    if (sectionRef.current) {
      observer.observe(sectionRef.current);
    }

    return () => {
      if (sectionRef.current) {
        observer.unobserve(sectionRef.current);
      }
    };
  }, []);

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
      
      {/* Enhanced Hero Section */}
      <section className="relative pt-[7rem] sm:pt-[6.5rem] md:pt-[7rem] lg:pt-[7.5rem] pb-8 sm:pb-10 md:pb-12 px-4 sm:px-6 lg:px-8">
        <div className="max-w-7xl mx-auto relative z-10">
          <div className={`text-center mb-8 sm:mb-10 transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`}>
            <div className="inline-flex items-center px-3 sm:px-4 md:px-5 py-1.5 sm:py-2 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border-2 border-blue-100 rounded-full mb-4 sm:mb-5 backdrop-blur-sm shadow-lg animate-fadeInUp max-w-full">
              <Sparkles className="h-3.5 w-3.5 sm:h-4 sm:w-4 text-blue-600 mr-1.5 sm:mr-2 animate-pulse flex-shrink-0" />
              <span className="text-blue-700 text-xs sm:text-sm font-semibold tracking-wider break-words">OUR SERVICES</span>
            </div>
            <h1 className="text-3xl sm:text-4xl md:text-5xl lg:text-6xl font-black text-gray-900 mb-4 sm:mb-5 md:mb-6 leading-tight px-2 sm:px-0">
              Personal Brand & <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">Thought Leadership</span>
            </h1>
            <p className="text-sm sm:text-base md:text-lg text-gray-600 max-w-3xl mx-auto leading-relaxed px-2">
              We build clean, targeted databases and outreach flows so start relevant conversations with your target audience, leading to business outcomes.
            </p>
          </div>

          {/* Services Grid — same style as home "What We Help You Achieve" */}
          <div ref={sectionRef} className="grid grid-cols-1 md:grid-cols-2 gap-8 md:gap-10">
            {services.map((service, index) => {
              const IconComponent = iconMap[service.icon] || PenTool;
              const accent = accentMap[index % accentMap.length];
              const label = (index + 1).toString().padStart(2, '0');
              return (
                <div
                  key={service.slug}
                  className={`transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`}
                  style={{ transitionDelay: `${index * 100}ms` }}
                >
                  <Link href={`/services/${service.slug}`}>
                    <Card className="group relative bg-white border border-slate-200/80 overflow-hidden h-full rounded-2xl shadow-sm hover:shadow-md cursor-pointer">
                      <div className={`absolute left-0 top-0 bottom-0 w-1 rounded-l-2xl ${accent}`} aria-hidden />
                      <CardContent className="p-8 sm:p-10 md:p-11 pl-10">
                        <div className="flex items-start justify-between gap-4 mb-6">
                          <div className={`w-14 h-14 rounded-2xl ${accent} flex items-center justify-center flex-shrink-0`}>
                            <IconComponent className="h-7 w-7 text-white" />
                          </div>
                          <span className="text-slate-300 font-semibold text-lg tabular-nums">{label}</span>
                        </div>
                        <h3 className="text-lg sm:text-xl font-bold text-slate-900 mb-3 leading-snug break-words">
                          {service.title}
                        </h3>
                        <p className="text-sm sm:text-base text-slate-600 leading-relaxed break-words">
                          {service.description}
                        </p>
                      </CardContent>
                    </Card>
                  </Link>
                </div>
              );
            })}
          </div>

          <ClarityCallCTA />
        </div>
      </section>
    </div>
  );
}
