"use client";

import { useState, useEffect, useRef } from 'react';
import { notFound } from 'next/navigation';
import Link from 'next/link';
import Header from '@/app/components/Header';
import { services } from '@/app/data/services';
import { Button } from '@/components/ui/button';
import { Card, CardContent } from '@/components/ui/card';
import { ArrowRight, CheckCircle, Sparkles, TrendingUp, PenTool, Target, Globe, Video, FileText } from 'lucide-react';
import StructuredData from '@/app/components/StructuredData';

const iconMap: Record<string, React.ComponentType<{ className?: string }>> = {
  PenTool,
  Target,
  Globe,
  Video,
  FileText,
};

export default function ServicePageClient({ slug }: { slug: string }) {
  const [isVisible, setIsVisible] = useState(false);
  const sectionRefs = useRef<(HTMLDivElement | null)[]>([]);
  
  const service = services.find(s => s.slug === slug);

  useEffect(() => {
    if (slug) {
      setIsVisible(true);
    }
  }, [slug]);

  useEffect(() => {
    if (!slug) return;
    
    const observers = sectionRefs.current.map((ref) => {
      if (!ref) return null;
      const observer = new IntersectionObserver(
        ([entry]) => {
          if (entry.isIntersecting) {
            entry.target.classList.add('opacity-100', 'translate-y-0');
          }
        },
        { threshold: 0.1 }
      );
      observer.observe(ref);
      return observer;
    });

    return () => {
      observers.forEach((observer, index) => {
        if (observer && sectionRefs.current[index]) {
          observer.unobserve(sectionRefs.current[index]!);
        }
      });
    };
  }, [slug]);

  if (!service) {
    notFound();
  }

  // Structured data for service page
  const serviceStructuredData = {
    '@context': 'https://schema.org',
    '@type': 'Service',
    name: service.title,
    description: service.description,
    provider: {
      '@type': 'Organization',
      name: 'Profile Picasso',
      url: 'https://profilepicasso.com'
    },
    areaServed: {
      '@type': 'Place',
      name: 'Worldwide'
    },
    serviceType: 'Personal Branding Service'
  };

  const IconComponent = iconMap[service.icon] || PenTool;

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 via-white to-blue-50/30 overflow-hidden relative">
      <StructuredData data={serviceStructuredData} />
      {/* Enhanced Animated Background Elements */}
      <div className="fixed inset-0 overflow-hidden pointer-events-none">
        <div className="absolute -top-40 -right-40 w-96 h-96 bg-gradient-to-br from-blue-200/30 to-indigo-300/30 rounded-full blur-3xl animate-float"></div>
        <div className="absolute -bottom-40 -left-40 w-96 h-96 bg-gradient-to-br from-violet-200/30 to-purple-300/30 rounded-full blur-3xl animate-float" style={{ animationDelay: '2s' }}></div>
        <div className="absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2 w-[500px] h-[500px] bg-gradient-to-br from-emerald-200/20 to-teal-300/20 rounded-full blur-3xl animate-breathe"></div>
      </div>

      <Header />
      
      {/* Enhanced Hero Section */}
      <section className="relative pt-[7rem] sm:pt-[6.5rem] md:pt-[7rem] lg:pt-[7.5rem] pb-12 sm:pb-16 px-4 sm:px-6 lg:px-8">
        <div className="max-w-5xl mx-auto relative z-10">
          <div className={`mb-4 sm:mb-6 transition-all duration-1000 ${isVisible ? 'opacity-100 translate-x-0' : 'opacity-0 -translate-x-10'}`}>
            <Link 
              href="/services" 
              className="inline-flex items-center text-blue-600 hover:text-blue-700 font-semibold group transition-all duration-300 px-3 sm:px-4 py-1.5 sm:py-2 rounded-lg hover:bg-blue-50 text-xs sm:text-sm"
            >
              <ArrowRight className="h-3.5 w-3.5 sm:h-4 sm:w-4 mr-1.5 sm:mr-2 rotate-180 group-hover:-translate-x-1 transition-transform duration-300" />
              <span>Back to Services</span>
            </Link>
          </div>

          <div className={`text-center mb-10 sm:mb-12 transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`}>
            <div className={`inline-flex items-center justify-center w-16 h-16 sm:w-20 sm:h-20 md:w-24 md:h-24 rounded-2xl sm:rounded-3xl bg-gradient-to-br ${service.color} mb-5 sm:mb-6 shadow-2xl hover:scale-110 hover:rotate-6 transition-all duration-500 group relative`}>
              <IconComponent className="h-8 w-8 sm:h-10 sm:w-10 md:h-12 md:w-12 text-white group-hover:scale-110 transition-transform duration-300" />
              <div className="absolute inset-0 rounded-2xl sm:rounded-3xl bg-gradient-to-br from-white/20 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-500"></div>
            </div>
            
            <h1 className="text-3xl sm:text-4xl md:text-5xl lg:text-6xl font-black text-gray-900 mb-4 sm:mb-5 leading-tight break-words px-2 sm:px-0">
              <span className="bg-gradient-to-r from-gray-900 via-blue-900 to-indigo-900 bg-clip-text text-transparent relative inline-block w-full">
                {service.title}
                <div className="absolute -inset-3 bg-gradient-to-r from-blue-600/10 via-indigo-600/10 to-purple-600/10 rounded-xl blur-xl -z-10"></div>
              </span>
            </h1>
            
            <p className="text-sm sm:text-base md:text-lg text-gray-600 max-w-3xl mx-auto leading-relaxed px-4">
              {service.description}
            </p>
          </div>
        </div>
      </section>

      {/* Enhanced Content Sections */}
      <section className="py-12 sm:py-16 md:py-20 px-4 sm:px-6 lg:px-8 bg-white relative">
        <div className="max-w-5xl mx-auto">
          <div className="space-y-16 sm:space-y-20">
            {/* Who This Is For */}
            <div 
              ref={(el) => { sectionRefs.current[0] = el; }}
              className="transition-all duration-1000 opacity-0 translate-y-10"
            >
              <div className="mb-6 sm:mb-8">
                <h2 className="text-2xl sm:text-3xl md:text-4xl font-black text-gray-900 mb-3 flex items-center">
                  <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent relative">
                    Who This Is For
                    <div className="absolute -bottom-1.5 left-0 w-20 h-0.5 sm:h-1 bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 rounded-full"></div>
                  </span>
                </h2>
                <p className="text-gray-600 text-sm sm:text-base mt-2">Understanding your ideal audience</p>
              </div>
              <div className="space-y-4 sm:space-y-5">
                {service.whoThisIsFor.map((item, index) => (
                  <Card 
                    key={index} 
                    className="group border-2 border-gray-200 hover:border-blue-400 transition-all duration-500 hover:-translate-y-1 hover:shadow-2xl bg-white relative overflow-hidden"
                    style={{ transitionDelay: `${index * 50}ms` }}
                  >
                    {/* Animated background gradient */}
                    <div className="absolute inset-0 bg-gradient-to-r from-blue-50/0 via-indigo-50/0 to-purple-50/0 group-hover:from-blue-50/50 group-hover:via-indigo-50/50 group-hover:to-purple-50/50 transition-all duration-500"></div>
                    <CardContent className="p-6 sm:p-8 relative z-10">
                      <div className="flex items-start gap-4 sm:gap-6">
                        <div className="flex-shrink-0">
                          <div className="w-10 h-10 sm:w-12 sm:h-12 rounded-xl bg-gradient-to-br from-blue-500 to-indigo-600 flex items-center justify-center group-hover:scale-110 group-hover:rotate-6 transition-all duration-300 shadow-lg">
                            <CheckCircle className="h-5 w-5 sm:h-6 sm:w-6 text-white" />
                          </div>
                        </div>
                        <p className="text-gray-700 text-base sm:text-lg md:text-xl leading-relaxed pt-2 group-hover:text-gray-900 transition-colors font-medium">{item}</p>
                      </div>
                    </CardContent>
                  </Card>
                ))}
              </div>
            </div>

            {/* What We Do */}
            <div 
              ref={(el) => { sectionRefs.current[1] = el; }}
              className="transition-all duration-1000 opacity-0 translate-y-10"
            >
              <div className="mb-10 sm:mb-12 md:mb-16">
                <h2 className="text-2xl sm:text-3xl md:text-4xl lg:text-5xl font-black text-gray-900 mb-3 sm:mb-4 flex items-center">
                  <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent relative">
                    What We Do
                    <div className="absolute -bottom-1.5 left-0 w-20 h-0.5 sm:h-1 bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 rounded-full"></div>
                  </span>
                </h2>
                <p className="text-sm sm:text-base md:text-lg text-gray-600 mt-2">Our comprehensive approach</p>
              </div>
              <div className="space-y-4 sm:space-y-5">
                {service.whatWeDo.map((item, index) => (
                  <Card 
                    key={index} 
                    className="group border-2 border-gray-200 hover:border-blue-400 transition-all duration-500 hover:-translate-y-1 hover:shadow-2xl bg-gradient-to-r from-white via-blue-50/30 to-indigo-50/20 relative overflow-hidden"
                    style={{ transitionDelay: `${index * 50}ms` }}
                  >
                    {/* Animated gradient overlay */}
                    <div className="absolute inset-0 bg-gradient-to-r from-blue-500/0 via-indigo-500/0 to-purple-500/0 group-hover:from-blue-500/5 group-hover:via-indigo-500/5 group-hover:to-purple-500/5 transition-all duration-500"></div>
                    <CardContent className="p-6 sm:p-8 relative z-10">
                      <div className="flex items-start gap-4 sm:gap-6">
                        <div className={`w-12 h-12 sm:w-14 sm:h-14 rounded-xl bg-gradient-to-br ${service.color} flex items-center justify-center flex-shrink-0 group-hover:scale-110 group-hover:rotate-6 transition-all duration-300 shadow-lg relative`}>
                          <span className="text-white font-bold text-lg sm:text-xl relative z-10">{index + 1}</span>
                          <div className="absolute inset-0 rounded-xl bg-white/20 opacity-0 group-hover:opacity-100 transition-opacity duration-300"></div>
                        </div>
                        <p className="text-gray-700 text-base sm:text-lg md:text-xl leading-relaxed pt-2 group-hover:text-gray-900 transition-colors font-medium">{item}</p>
                      </div>
                    </CardContent>
                  </Card>
                ))}
              </div>
            </div>

            {/* What You Get */}
            <div 
              ref={(el) => { sectionRefs.current[2] = el; }}
              className="transition-all duration-1000 opacity-0 translate-y-10"
            >
              <div className="mb-10 sm:mb-12 md:mb-16">
                <h2 className="text-2xl sm:text-3xl md:text-4xl lg:text-5xl font-black text-gray-900 mb-3 sm:mb-4 flex items-center">
                  <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent relative">
                    What You Get
                    <div className="absolute -bottom-1.5 left-0 w-20 h-0.5 sm:h-1 bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 rounded-full"></div>
                  </span>
                </h2>
                <p className="text-sm sm:text-base md:text-lg text-gray-600 mt-2">Tangible outcomes and value</p>
              </div>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4 sm:gap-5">
                {service.whatYouGet.map((item, index) => (
                  <Card 
                    key={index} 
                    className="group border-2 border-gray-200 hover:border-blue-400 transition-all duration-500 hover:-translate-y-2 hover:shadow-2xl bg-gradient-to-br from-blue-50/80 via-indigo-50/80 to-purple-50/60 relative overflow-hidden"
                    style={{ transitionDelay: `${index * 50}ms` }}
                  >
                    {/* Animated gradient overlay */}
                    <div className="absolute inset-0 bg-gradient-to-r from-blue-500/0 via-indigo-500/0 to-purple-500/0 group-hover:from-blue-500/10 group-hover:via-indigo-500/10 group-hover:to-purple-500/10 transition-all duration-500"></div>
                    
                    <CardContent className="p-6 sm:p-8 relative z-10">
                      <div className="flex items-start gap-4">
                        <div className="flex-shrink-0">
                          <div className="w-10 h-10 sm:w-12 sm:h-12 rounded-xl bg-gradient-to-br from-blue-600 via-indigo-600 to-purple-600 flex items-center justify-center group-hover:scale-110 group-hover:rotate-12 transition-all duration-300 shadow-lg">
                            <Sparkles className="h-5 w-5 sm:h-6 sm:w-6 text-white" />
                          </div>
                        </div>
                        <p className="text-gray-700 text-base sm:text-lg leading-relaxed pt-2 font-semibold group-hover:text-gray-900 transition-colors">{item}</p>
                      </div>
                    </CardContent>
                  </Card>
                ))}
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* Enhanced CTA Section */}
      <section className="py-16 sm:py-24 md:py-32 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-blue-50 via-indigo-50 to-purple-50 relative overflow-hidden">
        {/* Decorative background elements */}
        <div className="absolute inset-0 bg-gradient-to-r from-blue-500/5 via-purple-500/5 to-indigo-500/5"></div>
        <div className="absolute -top-20 -right-20 w-96 h-96 bg-blue-200/20 rounded-full blur-3xl"></div>
        <div className="absolute -bottom-20 -left-20 w-96 h-96 bg-purple-200/20 rounded-full blur-3xl"></div>
        
        <div className="max-w-4xl mx-auto text-center relative z-10">
          <div className="bg-white rounded-3xl sm:rounded-[2rem] p-8 sm:p-12 md:p-16 shadow-2xl border-2 border-gray-100 relative overflow-hidden group">
            {/* Animated border gradient */}
            <div className="absolute inset-0 rounded-3xl sm:rounded-[2rem] p-0.5 bg-gradient-to-r from-blue-500 via-indigo-500 to-purple-500 opacity-0 group-hover:opacity-100 transition-opacity duration-500">
              <div className="w-full h-full bg-white rounded-[calc(1.5rem-2px)] sm:rounded-[calc(2rem-2px)]"></div>
            </div>
            
            {/* Decorative elements */}
            <div className="absolute top-0 right-0 w-64 h-64 bg-gradient-to-br from-blue-100/30 to-transparent rounded-full blur-2xl"></div>
            <div className="absolute bottom-0 left-0 w-64 h-64 bg-gradient-to-tr from-purple-100/30 to-transparent rounded-full blur-2xl"></div>
            
            <div className="relative z-10">
              <div className="inline-flex items-center justify-center w-16 h-16 sm:w-20 sm:h-20 rounded-2xl bg-gradient-to-br from-blue-500 to-indigo-600 mb-6 sm:mb-8 shadow-lg">
                <Sparkles className="h-8 w-8 sm:h-10 sm:w-10 text-white" />
              </div>
              <h2 className="text-2xl sm:text-3xl md:text-4xl font-black text-gray-900 mb-3 sm:mb-4 leading-tight">
                Ready to Get Started?
              </h2>
              <p className="text-sm sm:text-base md:text-lg text-gray-600 mb-8 max-w-2xl mx-auto leading-relaxed">
                Book a 30 min clarity call to discuss how we can help you achieve your goals.
              </p>
              <div className="relative inline-block group/btn">
                <div className="absolute inset-0 bg-gray-800 rounded-xl translate-y-1 group-hover/btn:translate-y-1.5 transition-transform duration-300"></div>
                <Link href="/contact">
                  <Button 
                    size="lg"
                    className="relative bg-gray-900 text-white font-semibold text-base sm:text-lg px-8 sm:px-10 py-6 sm:py-7 rounded-xl border-2 border-gray-800 hover:border-gray-700 transform transition-all duration-300 hover:-translate-y-0.5 active:translate-y-0 shadow-lg hover:shadow-xl"
                  >
                    Book a 30 min Clarity Call
                    <TrendingUp className="ml-3 h-5 w-5 text-yellow-400 transition-transform duration-300 group-hover/btn:scale-110 group-hover/btn:rotate-12" />
                  </Button>
                </Link>
              </div>
            </div>
          </div>
        </div>
      </section>
    </div>
  );
}
