"use client";

import { useState, useEffect, useRef } from 'react';
import Link from 'next/link';
import Image from 'next/image';
import Header from '@/app/components/Header';
import ClarityCallCTA from '@/app/components/ClarityCallCTA';
import { caseStudies } from '@/app/data/case-studies';
import { Button } from '@/components/ui/button';
import { Card, CardContent } from '@/components/ui/card';
import { ArrowRight, TrendingUp, Sparkles, Target, Users, Award } from 'lucide-react';

export default function CaseStudiesPage() {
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
      <section className="relative pt-[7rem] sm:pt-[6.5rem] md:pt-[7rem] lg:pt-[7.5rem] pb-12 sm:pb-16 px-4 sm:px-6 lg:px-8">
        <div className="max-w-7xl mx-auto relative z-10">
          <div className={`text-center mb-10 sm:mb-12 transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`}>
            <div className="inline-flex items-center px-3 sm:px-4 md:px-5 py-1.5 sm:py-2 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border-2 border-blue-100 rounded-full mb-4 sm:mb-5 backdrop-blur-sm shadow-lg max-w-full">
              <TrendingUp className="h-3.5 w-3.5 sm:h-4 sm:w-4 text-blue-600 mr-1.5 sm:mr-2 animate-pulse flex-shrink-0" />
              <span className="text-blue-700 text-xs sm:text-sm font-semibold tracking-wider break-words">CASE STUDIES</span>
            </div>
            <h1 className="text-3xl sm:text-4xl md:text-5xl lg:text-6xl font-black text-gray-900 mb-4 sm:mb-5 md:mb-6 leading-tight px-2 sm:px-0">
              Real Impact, <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">Measurable Results</span>
            </h1>
            <p className="text-sm sm:text-base md:text-lg text-gray-600 max-w-3xl mx-auto leading-relaxed px-2">
              See how we've helped professionals and businesses transform their online presence and achieve remarkable results.
            </p>
          </div>

          {/* Enhanced Case Studies Grid */}
          <div ref={sectionRef} className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-6">
            {caseStudies.map((study, index) => (
              <div
                key={study.slug}
                className={`transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`}
                style={{ transitionDelay: `${index * 100}ms` }}
              >
                <Link href={`/case-studies/${study.slug}`}>
                  <Card className="group relative bg-white/95 backdrop-blur-sm border-2 border-gray-200 hover:border-blue-400 transition-all duration-500 hover:-translate-y-2 shadow-lg hover:shadow-2xl hover:shadow-blue-500/20 overflow-hidden h-full cursor-pointer">
                    {/* Animated border gradient */}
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
                          <div className="absolute inset-0 bg-gradient-to-t from-black/40 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-500"></div>
                          <div className="absolute top-3 left-3 sm:top-4 sm:left-4">
                            <span className="inline-block px-3 py-1 sm:px-4 sm:py-1.5 bg-white/95 backdrop-blur-sm text-blue-700 text-xs font-bold rounded-full shadow-lg break-words max-w-full">
                              {study.clientType}
                            </span>
                          </div>
                        </div>
                      )}
                      <CardContent className="p-6 sm:p-8 flex-1 min-h-0 overflow-visible flex flex-col">
                        {!study.image && (
                          <div className="mb-3 sm:mb-4">
                            <span className="inline-block px-3 py-1 bg-gradient-to-r from-blue-100 to-indigo-100 text-blue-700 text-xs sm:text-sm font-semibold rounded-full break-words max-w-full">
                              {study.clientType}
                            </span>
                          </div>
                        )}
                        <h3 className="text-base sm:text-lg md:text-xl font-black text-gray-900 mb-3 sm:mb-4 group-hover:text-blue-600 transition-colors duration-300 break-words leading-tight">
                          {study.title}
                        </h3>
                        
                        <p className="text-xs sm:text-sm md:text-base text-gray-600 mb-4 sm:mb-5 leading-relaxed line-clamp-3 break-words">
                          {study.excerpt}
                        </p>
                        
                        <div className="grid grid-cols-2 gap-3 sm:gap-4 mb-4 sm:mb-6 min-w-0">
                          {study.results.slice(0, 2).map((result, resultIndex) => (
                            <div 
                              key={resultIndex} 
                              className="bg-gradient-to-br from-blue-50 to-indigo-50 p-3 sm:p-4 rounded-xl border border-blue-100 group-hover:border-blue-200 transition-colors duration-300 min-w-0"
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
                          <div className="flex items-center text-blue-600 font-bold text-sm group-hover:text-blue-700 min-w-0">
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
        </div>
      </section>

      <ClarityCallCTA />
    </div>
  );
}
