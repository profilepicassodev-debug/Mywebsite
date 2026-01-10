"use client";

import { useState, useEffect, useRef } from 'react';
import { notFound } from 'next/navigation';
import Link from 'next/link';
import Header from '@/app/components/Header';
import { services } from '@/app/data/services';
import { Button } from '@/components/ui/button';
import { Card, CardContent } from '@/components/ui/card';
import { ArrowRight, CheckCircle, Sparkles, TrendingUp, PenTool, Target, Globe, Video, FileText } from 'lucide-react';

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

  const IconComponent = iconMap[service.icon] || PenTool;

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
      <section className="relative pt-32 pb-20 px-4 sm:px-6 lg:px-8">
        <div className="max-w-4xl mx-auto relative z-10">
          <div className={`mb-8 transition-all duration-1000 ${isVisible ? 'opacity-100 translate-x-0' : 'opacity-0 -translate-x-10'}`}>
            <Link 
              href="/services" 
              className="inline-flex items-center text-blue-600 hover:text-blue-700 font-semibold mb-6 group transition-all duration-300"
            >
              <ArrowRight className="h-4 w-4 mr-2 rotate-180 group-hover:-translate-x-1 transition-transform duration-300" />
              Back to Services
            </Link>
          </div>

          <div className={`text-center mb-12 transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`}>
            <div className={`inline-flex items-center justify-center w-20 h-20 rounded-2xl bg-gradient-to-br ${service.color} mb-6 shadow-xl hover:scale-110 transition-transform duration-500 animate-pulse-slow`}>
              <IconComponent className="h-10 w-10 text-white" />
            </div>
            
            <h1 className="text-4xl sm:text-5xl md:text-6xl font-black text-gray-900 mb-6 leading-tight">
              <span className="bg-gradient-to-r from-gray-900 via-blue-900 to-indigo-900 bg-clip-text text-transparent">
                {service.title}
              </span>
            </h1>
            
            <p className="text-xl text-gray-600 max-w-3xl mx-auto leading-relaxed">
              {service.description}
            </p>
          </div>
        </div>
      </section>

      {/* Enhanced Content Sections */}
      <section className="py-20 px-4 sm:px-6 lg:px-8 bg-white relative">
        <div className="max-w-4xl mx-auto">
          <div className="space-y-20">
            {/* Who This Is For */}
            <div 
              ref={(el) => { sectionRefs.current[0] = el; }}
              className="transition-all duration-1000 opacity-0 translate-y-10"
            >
              <h2 className="text-3xl sm:text-4xl font-black text-gray-900 mb-8 flex items-center">
                <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">
                  Who This Is For
                </span>
              </h2>
              <div className="space-y-4">
                {service.whoThisIsFor.map((item, index) => (
                  <Card 
                    key={index} 
                    className="group border-gray-200 hover:border-blue-300 transition-all duration-500 hover:-translate-x-2 hover:shadow-xl"
                    style={{ transitionDelay: `${index * 100}ms` }}
                  >
                    <CardContent className="p-6">
                      <div className="flex items-start">
                        <div className="flex-shrink-0 mr-4">
                          <div className="w-8 h-8 rounded-full bg-gradient-to-br from-blue-500 to-indigo-600 flex items-center justify-center group-hover:scale-110 transition-transform duration-300">
                            <CheckCircle className="h-5 w-5 text-white" />
                          </div>
                        </div>
                        <p className="text-gray-700 text-lg leading-relaxed pt-1 group-hover:text-gray-900 transition-colors">{item}</p>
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
              <h2 className="text-3xl sm:text-4xl font-black text-gray-900 mb-8 flex items-center">
                <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">
                  What We Do
                </span>
              </h2>
              <div className="space-y-4">
                {service.whatWeDo.map((item, index) => (
                  <Card 
                    key={index} 
                    className="group border-gray-200 hover:border-blue-300 transition-all duration-500 hover:-translate-x-2 hover:shadow-xl bg-gradient-to-r from-white to-blue-50/30"
                    style={{ transitionDelay: `${index * 100}ms` }}
                  >
                    <CardContent className="p-6">
                      <div className="flex items-start">
                        <div className={`w-10 h-10 rounded-xl bg-gradient-to-br ${service.color} flex items-center justify-center mr-4 flex-shrink-0 group-hover:scale-110 group-hover:rotate-6 transition-all duration-300 shadow-lg`}>
                          <span className="text-white font-bold text-lg">{index + 1}</span>
                        </div>
                        <p className="text-gray-700 text-lg leading-relaxed pt-2 group-hover:text-gray-900 transition-colors">{item}</p>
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
              <h2 className="text-3xl sm:text-4xl font-black text-gray-900 mb-8 flex items-center">
                <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">
                  What You Get
                </span>
              </h2>
              <div className="space-y-4">
                {service.whatYouGet.map((item, index) => (
                  <Card 
                    key={index} 
                    className="group border-gray-200 hover:border-blue-300 transition-all duration-500 hover:-translate-x-2 hover:shadow-xl bg-gradient-to-br from-blue-50/80 to-indigo-50/80 relative overflow-hidden"
                    style={{ transitionDelay: `${index * 100}ms` }}
                  >
                    {/* Animated gradient overlay */}
                    <div className="absolute inset-0 bg-gradient-to-r from-blue-500/0 via-indigo-500/0 to-purple-500/0 group-hover:from-blue-500/5 group-hover:via-indigo-500/5 group-hover:to-purple-500/5 transition-all duration-500"></div>
                    
                    <CardContent className="p-6 relative z-10">
                      <div className="flex items-start">
                        <div className="flex-shrink-0 mr-4">
                          <div className="w-8 h-8 rounded-full bg-gradient-to-br from-blue-600 to-indigo-600 flex items-center justify-center group-hover:scale-110 group-hover:rotate-12 transition-all duration-300 shadow-lg">
                            <Sparkles className="h-5 w-5 text-white animate-pulse" />
                          </div>
                        </div>
                        <p className="text-gray-700 text-lg leading-relaxed pt-1 font-medium group-hover:text-gray-900 transition-colors">{item}</p>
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
      <section className="py-20 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-blue-50 to-indigo-50 relative">
        <div className="absolute inset-0 bg-gradient-to-r from-blue-500/5 via-purple-500/5 to-indigo-500/5"></div>
        <div className="max-w-4xl mx-auto text-center relative z-10">
          <div className="bg-white rounded-3xl p-12 shadow-2xl border border-gray-100 relative overflow-hidden group">
            {/* Animated border gradient */}
            <div className="absolute inset-0 rounded-3xl p-0.5 bg-gradient-to-r from-blue-500 via-indigo-500 to-purple-500 opacity-0 group-hover:opacity-100 transition-opacity duration-500">
              <div className="w-full h-full bg-white rounded-[23px]"></div>
            </div>
            
            <div className="relative z-10">
              <h2 className="text-3xl sm:text-4xl font-black text-gray-900 mb-4">
                Ready to Get Started?
              </h2>
              <p className="text-xl text-gray-600 mb-8 max-w-2xl mx-auto leading-relaxed">
                Book a 30 min clarity call to discuss how we can help you achieve your goals.
              </p>
              <div className="relative inline-block group/btn">
                <div className="absolute inset-0 bg-gray-800 rounded-lg translate-y-1 group-hover/btn:translate-y-1.5 transition-transform duration-300"></div>
                <Link href="/contact">
                  <Button 
                    size="lg"
                    className="relative bg-gray-900 text-white font-semibold text-lg px-8 py-6 rounded-lg border border-gray-800 hover:border-gray-700 transform transition-all duration-300 hover:-translate-y-0.5 active:translate-y-0 shadow-md hover:shadow-lg"
                  >
                    Book a 30 min Clarity Call
                    <TrendingUp className="ml-3 h-5 w-5 text-yellow-400 transition-transform duration-300 group-hover/btn:scale-110" />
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
