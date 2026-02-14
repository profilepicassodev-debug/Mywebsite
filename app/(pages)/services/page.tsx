"use client";

import { useState, useEffect, useRef } from 'react';
import Link from 'next/link';
import Image from 'next/image';
import { ArrowRight, PenTool, Target, Globe, Video, FileText, CheckCircle, Sparkles, TrendingUp } from 'lucide-react';
import Header from '@/app/components/Header';
import { services } from '@/app/data/services';
import { Button } from '@/components/ui/button';
import { Card, CardContent } from '@/components/ui/card';

const iconMap: Record<string, React.ComponentType<{ className?: string }>> = {
  PenTool,
  Target,
  Globe,
  Video,
  FileText,
};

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
        <div className="absolute -top-40 -right-40 w-96 h-96 bg-gradient-to-br from-blue-200/30 to-indigo-300/30 rounded-full blur-3xl animate-float"></div>
        <div className="absolute -bottom-40 -left-40 w-96 h-96 bg-gradient-to-br from-violet-200/30 to-purple-300/30 rounded-full blur-3xl animate-float" style={{ animationDelay: '2s' }}></div>
        <div className="absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2 w-[500px] h-[500px] bg-gradient-to-br from-emerald-200/20 to-teal-300/20 rounded-full blur-3xl animate-breathe"></div>
        
        {/* Floating particles */}
        <div className="absolute top-20 left-20 w-2 h-2 bg-blue-400/40 rounded-full animate-float"></div>
        <div className="absolute top-40 right-32 w-3 h-3 bg-purple-400/40 rounded-full animate-float" style={{ animationDelay: '1s' }}></div>
        <div className="absolute bottom-32 left-1/4 w-2 h-2 bg-emerald-400/40 rounded-full animate-float" style={{ animationDelay: '3s' }}></div>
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

          {/* Enhanced Services Grid */}
          <div ref={sectionRef} className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6 sm:gap-6 md:gap-8">
            {services.map((service, index) => {
              const IconComponent = iconMap[service.icon] || PenTool;
              return (
                <div
                  key={service.slug}
                  className={`transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`}
                  style={{ transitionDelay: `${index * 100}ms` }}
                >
                  <Card className="group relative bg-white/95 backdrop-blur-sm border-2 border-gray-200 hover:border-blue-400 transition-all duration-500 hover:-translate-y-3 hover:shadow-2xl hover:shadow-blue-500/30 overflow-hidden h-full cursor-pointer flex flex-col">
                    {/* Animated border gradient on hover */}
                    <div className="absolute inset-0 rounded-2xl p-[2px] bg-gradient-to-r from-blue-500 via-indigo-500 to-purple-500 opacity-0 group-hover:opacity-100 transition-opacity duration-500">
                      <div className="w-full h-full bg-white rounded-[14px]"></div>
                    </div>
                    
                    {/* Subtle background gradient on hover */}
                    <div className="absolute inset-0 bg-gradient-to-br from-blue-50/0 via-indigo-50/0 to-purple-50/0 group-hover:from-blue-50/30 group-hover:via-indigo-50/30 group-hover:to-purple-50/30 transition-all duration-500 rounded-2xl"></div>
                    
                    <CardContent className="p-6 sm:p-8 relative z-10 flex flex-col flex-grow">
                      <div className={`w-14 h-14 sm:w-16 sm:h-16 rounded-2xl bg-gradient-to-br ${service.color} flex items-center justify-center mb-5 sm:mb-6 group-hover:scale-110 group-hover:rotate-6 transition-all duration-500 shadow-xl group-hover:shadow-2xl`}>
                        <IconComponent className="h-7 w-7 sm:h-8 sm:w-8 text-white group-hover:animate-pulse" />
                      </div>
                      
                      <h3 className="text-lg sm:text-xl md:text-2xl font-black text-gray-900 mb-3 sm:mb-4 group-hover:text-blue-600 transition-colors duration-300 break-words leading-tight">
                        {service.title}
                      </h3>
                      
                      <p className="text-sm sm:text-base md:text-lg text-gray-600 mb-5 sm:mb-6 leading-relaxed line-clamp-4 flex-grow">
                        {service.description}
                      </p>
                      
                      {/* Decorative accent line */}
                      <div className={`mb-5 sm:mb-6 h-1 w-0 group-hover:w-full bg-gradient-to-r ${service.color} transition-all duration-500 rounded-full`}></div>
                      
                      <Link href={`/services/${service.slug}`} className="mt-auto">
                        <div className="relative inline-block group/btn w-full">
                          <div className="absolute inset-0 bg-gray-800 rounded-lg translate-y-1 group-hover/btn:translate-y-1.5 transition-transform duration-300"></div>
                          <Button 
                            className="relative w-full bg-gray-900 text-white font-semibold text-sm sm:text-base px-5 sm:px-6 py-3 sm:py-3.5 rounded-lg border border-gray-800 hover:border-gray-700 transform transition-all duration-300 hover:-translate-y-0.5 active:translate-y-0 shadow-md hover:shadow-lg"
                          >
                            Learn More
                            <ArrowRight className="ml-2 h-4 w-4 transition-transform duration-300 group-hover/btn:translate-x-1" />
                          </Button>
                        </div>
                      </Link>
                    </CardContent>
                  </Card>
                </div>
              );
            })}
          </div>

          {/* Enhanced CTA Section */}
          <div className={`mt-12 sm:mt-16 md:mt-20 transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`} style={{ transitionDelay: '600ms' }}>
            <section className="py-8 sm:py-10 md:py-12 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-blue-50 via-indigo-50/50 to-purple-50 relative overflow-hidden">
              <div className="absolute inset-0 bg-gradient-to-r from-blue-500/5 via-purple-500/5 to-indigo-500/5 pointer-events-none">
                <div className="absolute top-10 right-10 w-48 h-48 sm:w-64 sm:h-64 bg-blue-400/10 rounded-full blur-3xl animate-float hidden sm:block"></div>
                <div className="absolute bottom-10 left-10 w-48 h-48 sm:w-64 sm:h-64 bg-indigo-400/10 rounded-full blur-3xl animate-float hidden sm:block" style={{ animationDelay: '2s' }}></div>
              </div>
              <div className="max-w-4xl mx-auto text-center relative z-10">
                <div className="bg-white/95 backdrop-blur-sm rounded-3xl p-6 sm:p-8 md:p-10 shadow-2xl border-2 border-gray-100 relative overflow-hidden group">
                  {/* Animated border gradient */}
                  <div className="absolute inset-0 rounded-3xl p-[2px] bg-gradient-to-r from-blue-500 via-indigo-500 to-purple-500 opacity-0 group-hover:opacity-100 transition-opacity duration-500">
                    <div className="w-full h-full bg-white rounded-[23px]"></div>
                  </div>
                  
                  <div className="relative z-10">
                    <h2 className="text-2xl sm:text-3xl md:text-4xl lg:text-5xl font-black text-gray-900 mb-4 sm:mb-5">
                      Ready to Build Your Personal Brand?
                    </h2>
                    <p className="text-base sm:text-lg md:text-xl text-gray-600 mb-6 sm:mb-7 max-w-2xl mx-auto leading-relaxed">
                      Book a 30 min clarity call to discuss how we can help you achieve your goals.
                    </p>
                    <a href="https://calendly.com/yatharth-profilepicasso" target="_blank" rel="noopener noreferrer">
                      <div className="relative inline-block group/btn">
                        <div className="absolute inset-0 bg-gray-800 rounded-lg translate-y-1 group-hover/btn:translate-y-1.5 transition-transform duration-300"></div>
                        <Button 
                          size="lg"
                          className="relative bg-gray-900 text-white font-semibold text-base sm:text-lg px-6 sm:px-8 py-4 sm:py-5 rounded-lg border border-gray-800 hover:border-gray-700 transform transition-all duration-300 hover:-translate-y-0.5 active:translate-y-0 shadow-md hover:shadow-lg"
                        >
                          Book a 30 min Clarity Call
                          <TrendingUp className="ml-3 h-5 w-5 text-yellow-400 transition-transform duration-300 group-hover/btn:scale-110" />
                        </Button>
                      </div>
                    </a>
                  </div>
                </div>
              </div>
            </section>
          </div>
        </div>
      </section>
    </div>
  );
}
