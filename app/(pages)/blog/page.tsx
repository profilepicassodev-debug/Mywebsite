"use client";

import { useState, useEffect, useRef } from 'react';
import Link from 'next/link';
import Image from 'next/image';
import Header from '@/app/components/Header';
import { blogs } from '@/app/data/blogs';
import { Button } from '@/components/ui/button';
import { Card, CardContent } from '@/components/ui/card';
import { ArrowRight, Calendar, User, Sparkles, TrendingUp } from 'lucide-react';

export default function BlogPage() {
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
      
      {/* Enhanced Hero Section */}
      <section className="relative pt-[7rem] sm:pt-[6.5rem] md:pt-[7rem] lg:pt-[7.5rem] pb-12 sm:pb-16 px-4 sm:px-6 lg:px-8">
        <div className="max-w-7xl mx-auto relative z-10">
          <div className={`text-center mb-10 sm:mb-12 transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`}>
            <div className="inline-flex items-center px-3 sm:px-4 md:px-5 py-1.5 sm:py-2 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border-2 border-blue-100 rounded-full mb-4 sm:mb-5 backdrop-blur-sm shadow-lg max-w-full">
              <Sparkles className="h-3.5 w-3.5 sm:h-4 sm:w-4 text-blue-600 mr-1.5 sm:mr-2 animate-pulse flex-shrink-0" />
              <span className="text-blue-700 text-xs sm:text-sm font-semibold tracking-wider break-words">OUR BLOG</span>
            </div>
            <h1 className="text-3xl sm:text-4xl md:text-5xl lg:text-6xl font-black text-gray-900 mb-3 sm:mb-4 break-words px-2 sm:px-0">
              Insights & <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">Thought Leadership</span>
            </h1>
            <p className="text-sm sm:text-base md:text-lg text-gray-600 max-w-3xl mx-auto leading-relaxed px-2">
              Explore strategies, insights, and frameworks to build your personal brand and drive business growth.
            </p>
          </div>

          {/* Enhanced Blog Grid */}
          <div ref={sectionRef} className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-6">
            {blogs.map((blog, index) => (
              <div
                key={blog.slug}
                className={`transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`}
                style={{ transitionDelay: `${index * 150}ms` }}
              >
                <Link href={`/blog/${blog.slug}`}>
                  <Card className="group relative bg-white/80 backdrop-blur-sm border-gray-200 hover:border-blue-300 transition-all duration-500 hover:-translate-y-2 shadow-lg hover:shadow-2xl hover:shadow-blue-500/20 overflow-hidden h-full cursor-pointer">
                    {/* Animated border gradient */}
                    <div className="absolute inset-0 rounded-2xl p-0.5 bg-gradient-to-r from-blue-500 via-indigo-500 to-purple-500 opacity-0 group-hover:opacity-100 transition-opacity duration-500">
                      <div className="w-full h-full bg-white rounded-[15px]"></div>
                    </div>
                    
                    <div className="relative z-10">
                      {blog.image && (
                        <div className="relative h-48 w-full overflow-hidden">
                          <Image
                            src={blog.image}
                            alt={blog.title}
                            fill
                            className="object-cover group-hover:scale-110 transition-transform duration-700"
                          />
                          <div className="absolute inset-0 bg-gradient-to-t from-black/20 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-500"></div>
                        </div>
                      )}
                      <CardContent className="p-8">
                        <div className="mb-4">
                          <span className="inline-block px-3 py-1 bg-gradient-to-r from-blue-100 to-indigo-100 text-blue-700 text-xs sm:text-sm font-semibold rounded-full group-hover:scale-105 transition-transform duration-300 break-words max-w-full">
                            {blog.category}
                          </span>
                        </div>
                        
                        <h3 className="text-base sm:text-lg md:text-xl font-black text-gray-900 mb-3 sm:mb-4 group-hover:text-blue-600 transition-colors duration-300 break-words leading-tight">
                          {blog.title}
                        </h3>
                        
                        <p className="text-xs sm:text-sm md:text-base text-gray-600 mb-5 sm:mb-6 leading-relaxed line-clamp-3">
                          {blog.excerpt}
                        </p>
                        
                        <div className="flex items-center justify-between text-sm text-gray-500 mb-4">
                          <div className="flex items-center">
                            <User className="h-4 w-4 mr-2" />
                            {blog.author}
                          </div>
                          <div className="flex items-center">
                            <Calendar className="h-4 w-4 mr-2" />
                            {new Date(blog.date).toLocaleDateString('en-US', { 
                              year: 'numeric', 
                              month: 'long', 
                              day: 'numeric' 
                            })}
                          </div>
                        </div>
                        
                        <div className="flex items-center text-blue-600 font-semibold group-hover:text-blue-700 transition-colors">
                          Read More
                          <ArrowRight className="ml-2 h-4 w-4 group-hover:translate-x-1 transition-transform duration-300" />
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
              <h2 className="text-2xl sm:text-3xl md:text-4xl font-black text-gray-900 mb-3 sm:mb-4">
                Ready to Build Your Personal Brand?
              </h2>
              <p className="text-sm sm:text-base md:text-lg text-gray-600 mb-8 max-w-2xl mx-auto leading-relaxed">
                Book a 30 min clarity call to discuss how we can help you achieve your goals.
              </p>
              <Link href="/contact">
                <div className="relative inline-block group/btn">
                  <div className="absolute inset-0 bg-gray-800 rounded-lg translate-y-1 group-hover/btn:translate-y-1.5 transition-transform duration-300"></div>
                  <Button 
                    size="lg"
                    className="relative bg-gray-900 text-white font-semibold text-sm sm:text-base px-5 sm:px-6 py-3.5 sm:py-4 rounded-lg border border-gray-800 hover:border-gray-700 transform transition-all duration-300 hover:-translate-y-0.5 active:translate-y-0 shadow-md hover:shadow-lg"
                  >
                    Book a 30 min Clarity Call
                    <TrendingUp className="ml-3 h-5 w-5 text-yellow-400 transition-transform duration-300 group-hover/btn:scale-110" />
                  </Button>
                </div>
              </Link>
            </div>
          </div>
        </div>
      </section>
    </div>
  );
}
