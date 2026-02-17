"use client";

import { useState, useEffect, useRef } from 'react';
import { notFound } from 'next/navigation';
import Link from 'next/link';
import Image from 'next/image';
import Header from '@/app/components/Header';
import ClarityCallCTA from '@/app/components/ClarityCallCTA';
import { caseStudies } from '@/app/data/case-studies';
import { Button } from '@/components/ui/button';
import { Card, CardContent } from '@/components/ui/card';
import { ArrowRight, TrendingUp, CheckCircle, Target, Sparkles } from 'lucide-react';
import StructuredData from '@/app/components/StructuredData';

export default function CaseStudyPageClient({ slug }: { slug: string }) {
  const [isVisible, setIsVisible] = useState(false);
  const sectionRefs = useRef<(HTMLDivElement | null)[]>([]);
  
  const study = caseStudies.find(s => s.slug === slug);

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

  if (!study) {
    notFound();
  }

  // Structured data for case study
  const caseStudyStructuredData = {
    '@context': 'https://schema.org',
    '@type': 'Article',
    headline: study.title,
    description: study.description,
    image: study.image || 'https://profilepicasso.com/Profile_picasso%20black.png',
    author: {
      '@type': 'Organization',
      name: 'Profile Picasso',
      url: 'https://profilepicasso.com'
    },
    publisher: {
      '@type': 'Organization',
      name: 'Profile Picasso',
      logo: {
        '@type': 'ImageObject',
        url: 'https://profilepicasso.com/logo.png'
      }
    },
    mainEntityOfPage: {
      '@type': 'WebPage',
      '@id': `https://profilepicasso.com/case-studies/${slug}`
    }
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 via-white to-blue-50/30 overflow-hidden relative">
      <StructuredData data={caseStudyStructuredData} />
      {/* Enhanced Animated Background Elements */}
      <div className="fixed inset-0 overflow-hidden pointer-events-none">
        <div className="absolute -top-40 -right-40 w-96 h-96 bg-gradient-to-br from-blue-200/30 to-indigo-300/30 rounded-full blur-3xl"></div>
        <div className="absolute -bottom-40 -left-40 w-96 h-96 bg-gradient-to-br from-violet-200/30 to-purple-300/30 rounded-full blur-3xl"></div>
        <div className="absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2 w-[500px] h-[500px] bg-gradient-to-br from-emerald-200/20 to-teal-300/20 rounded-full blur-3xl"></div>
      </div>

      <Header />
      
      {/* Enhanced Hero Section */}
      <section className="relative pt-[7rem] sm:pt-[6.5rem] md:pt-[7rem] lg:pt-[7.5rem] pb-12 sm:pb-16 px-4 sm:px-6 lg:px-8">
        <div className="max-w-5xl mx-auto relative z-10">
          <div className={`mb-4 sm:mb-6 transition-all duration-1000 ${isVisible ? 'opacity-100 translate-x-0' : 'opacity-0 -translate-x-10'}`}>
            <Link 
              href="/case-studies" 
              className="inline-flex items-center text-blue-600 hover:text-blue-700 font-semibold group transition-all duration-300 px-3 sm:px-4 py-1.5 sm:py-2 rounded-lg hover:bg-blue-50 text-xs sm:text-sm"
            >
              <ArrowRight className="h-3.5 w-3.5 sm:h-4 sm:w-4 mr-1.5 sm:mr-2 rotate-180 group-hover:-translate-x-1 transition-transform duration-300" />
              <span>Back to Case Studies</span>
            </Link>
          </div>

          <div className={`mb-4 sm:mb-5 transition-all duration-1000 px-2 sm:px-0 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`} style={{ transitionDelay: '100ms' }}>
            <span className="inline-block px-3 sm:px-4 py-1.5 sm:py-2 bg-gradient-to-r from-blue-100 to-indigo-100 text-blue-700 text-xs sm:text-sm font-semibold rounded-full shadow-lg break-words max-w-full">
              {study.clientType}
            </span>
          </div>

          {study.image && (
            <div className={`relative h-48 sm:h-64 md:h-80 lg:h-96 w-full rounded-xl sm:rounded-2xl overflow-hidden mb-6 sm:mb-8 shadow-2xl group transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`} style={{ transitionDelay: '200ms' }}>
              <Image
                src={study.image}
                alt={study.title}
                fill
                className="object-cover group-hover:scale-110 transition-transform duration-700"
              />
              <div className="absolute inset-0 bg-gradient-to-t from-black/50 via-black/20 to-transparent"></div>
            </div>
          )}

          <h1 className={`text-3xl sm:text-4xl md:text-5xl lg:text-6xl font-black text-gray-900 mb-4 sm:mb-5 leading-tight break-words px-2 sm:px-0 transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`} style={{ transitionDelay: '300ms' }}>
            <span className="bg-gradient-to-r from-gray-900 via-blue-900 to-indigo-900 bg-clip-text text-transparent relative inline-block w-full">
              {study.title}
              <div className="absolute -inset-3 bg-gradient-to-r from-blue-600/10 via-indigo-600/10 to-purple-600/10 rounded-xl blur-xl -z-10"></div>
            </span>
          </h1>

          <p className={`text-sm sm:text-base md:text-lg text-gray-600 mb-8 sm:mb-10 leading-relaxed transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`} style={{ transitionDelay: '400ms' }}>
            {study.description}
          </p>
        </div>
      </section>

      {/* Enhanced Content Sections */}
      <section className="py-12 sm:py-16 md:py-20 px-4 sm:px-6 lg:px-8 bg-white relative">
        <div className="max-w-5xl mx-auto">
          <div className="space-y-16 sm:space-y-20">
            {/* Challenge */}
            <div 
              ref={(el) => { sectionRefs.current[0] = el; }}
              className="transition-all duration-1000 opacity-0 translate-y-10"
            >
              <div className="mb-10 sm:mb-12 md:mb-16">
                <h2 className="text-2xl sm:text-3xl md:text-4xl lg:text-5xl font-black text-gray-900 mb-3 sm:mb-4 flex items-center">
                  <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent relative">
                    The Challenge
                    <div className="absolute -bottom-1.5 left-0 w-20 h-0.5 sm:h-1 bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 rounded-full"></div>
                  </span>
                </h2>
                <p className="text-sm sm:text-base md:text-lg text-gray-600 mt-2">Understanding the problem</p>
              </div>
              <Card className="border-2 border-gray-200 hover:border-red-400 transition-all duration-500 hover:-translate-y-1 hover:shadow-2xl bg-gradient-to-r from-white via-red-50/30 to-orange-50/20 relative overflow-hidden group">
                <div className="absolute inset-0 bg-gradient-to-r from-red-500/0 via-orange-500/0 to-yellow-500/0 group-hover:from-red-500/5 group-hover:via-orange-500/5 group-hover:to-yellow-500/5 transition-all duration-500"></div>
                <CardContent className="p-8 sm:p-10 md:p-12 relative z-10">
                  <p className="text-gray-700 text-base sm:text-lg md:text-xl leading-relaxed font-medium">{study.challenge}</p>
                </CardContent>
              </Card>
            </div>

            {/* Solution */}
            <div 
              ref={(el) => { sectionRefs.current[1] = el; }}
              className="transition-all duration-1000 opacity-0 translate-y-10"
            >
              <div className="mb-10 sm:mb-12 md:mb-16">
                <h2 className="text-2xl sm:text-3xl md:text-4xl lg:text-5xl font-black text-gray-900 mb-3 sm:mb-4 flex items-center">
                  <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent relative">
                    The Solution
                    <div className="absolute -bottom-1.5 left-0 w-20 h-0.5 sm:h-1 bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 rounded-full"></div>
                  </span>
                </h2>
                <p className="text-sm sm:text-base md:text-lg text-gray-600 mt-2">Our strategic approach</p>
              </div>
              <Card className="border-2 border-gray-200 hover:border-blue-400 transition-all duration-500 hover:-translate-y-1 hover:shadow-2xl bg-gradient-to-br from-blue-50/80 via-indigo-50/80 to-purple-50/60 relative overflow-hidden group">
                <div className="absolute inset-0 bg-gradient-to-r from-blue-500/0 via-indigo-500/0 to-purple-500/0 group-hover:from-blue-500/10 group-hover:via-indigo-500/10 group-hover:to-purple-500/10 transition-all duration-500"></div>
                <CardContent className="p-8 sm:p-10 md:p-12 relative z-10">
                  <p className="text-gray-700 text-base sm:text-lg md:text-xl leading-relaxed font-medium">{study.solution}</p>
                </CardContent>
              </Card>
            </div>

            {/* Results */}
            <div 
              ref={(el) => { sectionRefs.current[2] = el; }}
              className="transition-all duration-1000 opacity-0 translate-y-10"
            >
              <div className="mb-10 sm:mb-12 md:mb-16">
                <h2 className="text-2xl sm:text-3xl md:text-4xl lg:text-5xl font-black text-gray-900 mb-3 sm:mb-4 flex items-center">
                  <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent relative">
                    The Results
                    <div className="absolute -bottom-1.5 left-0 w-20 h-0.5 sm:h-1 bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 rounded-full"></div>
                  </span>
                </h2>
                <p className="text-sm sm:text-base md:text-lg text-gray-600 mt-2">Measurable impact and outcomes</p>
              </div>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-6 sm:gap-8">
                {study.results.map((result, index) => (
                  <Card 
                    key={index} 
                    className="border-2 border-gray-200 hover:border-blue-400 transition-all duration-500 hover:-translate-y-2 hover:shadow-2xl bg-gradient-to-br from-blue-50 via-indigo-50 to-purple-50 group relative overflow-hidden"
                    style={{ transitionDelay: `${index * 50}ms` }}
                  >
                    <div className="absolute inset-0 bg-gradient-to-r from-blue-500/0 via-indigo-500/0 to-purple-500/0 group-hover:from-blue-500/10 group-hover:via-indigo-500/10 group-hover:to-purple-500/10 transition-all duration-500"></div>
                    <CardContent className="p-8 sm:p-10 relative z-10">
                      <div className="mb-4">
                        <p className="text-xs sm:text-sm font-semibold text-blue-600 uppercase tracking-wider mb-3">
                          {result.label}
                        </p>
                        <p className="text-4xl sm:text-5xl md:text-6xl font-black bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent mb-4 group-hover:scale-105 transition-transform duration-300">
                          {result.value}
                        </p>
                        <p className="text-gray-700 text-base sm:text-lg leading-relaxed font-medium">
                          {result.description}
                        </p>
                      </div>
                    </CardContent>
                  </Card>
                ))}
              </div>
            </div>
          </div>
        </div>
      </section>

      <ClarityCallCTA />
    </div>
  );
}
