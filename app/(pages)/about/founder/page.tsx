"use client";

import { useState, useEffect, useRef } from 'react';
import Link from 'next/link';
import Header from '@/app/components/Header';
import { Button } from '@/components/ui/button';
import { Card, CardContent } from '@/components/ui/card';
import { ArrowRight, Sparkles, TrendingUp, Heart, Target, Users, Award, Zap } from 'lucide-react';

export default function FounderPage() {
  const [isVisible, setIsVisible] = useState(false);
  const sectionRefs = useRef<(HTMLDivElement | null)[]>([]);

  useEffect(() => {
    setIsVisible(true);
    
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
  }, []);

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
      <section className="relative pt-[7rem] sm:pt-[6.5rem] md:pt-[7rem] lg:pt-[7.5rem] pb-12 sm:pb-16 px-4 sm:px-6 lg:px-8">
        <div className="max-w-5xl mx-auto relative z-10">
          <div className={`mb-4 sm:mb-6 transition-all duration-1000 ${isVisible ? 'opacity-100 translate-x-0' : 'opacity-0 -translate-x-10'}`}>
            <Link 
              href="/about" 
              className="inline-flex items-center text-blue-600 hover:text-blue-700 font-semibold group transition-all duration-300 px-3 sm:px-4 py-1.5 sm:py-2 rounded-lg hover:bg-blue-50 text-xs sm:text-sm"
            >
              <ArrowRight className="h-3.5 w-3.5 sm:h-4 sm:w-4 mr-1.5 sm:mr-2 rotate-180 group-hover:-translate-x-1 transition-transform duration-300" />
              <span>Back to About</span>
            </Link>
          </div>

          <div className={`text-center mb-10 sm:mb-12 transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`}>
            <div className="inline-flex items-center px-4 sm:px-5 py-1.5 sm:py-2 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border-2 border-blue-100 rounded-full mb-4 sm:mb-5 backdrop-blur-sm shadow-lg">
              <Sparkles className="h-3.5 w-3.5 sm:h-4 sm:w-4 text-blue-600 mr-1.5 sm:mr-2 animate-pulse" />
              <span className="text-blue-700 text-xs sm:text-sm font-semibold tracking-wider">MEET THE FOUNDER</span>
            </div>
            <h1 className="text-3xl sm:text-4xl md:text-5xl lg:text-6xl font-black text-gray-900 mb-4 sm:mb-5 leading-tight break-words px-2 sm:px-0">
              Who Profile Picasso <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent relative inline-block w-full">
                Resonates With
                <div className="absolute -inset-3 bg-gradient-to-r from-blue-600/10 via-indigo-600/10 to-purple-600/10 rounded-xl blur-xl -z-10"></div>
              </span>
            </h1>
            <p className="text-sm sm:text-base md:text-lg text-gray-600 max-w-3xl mx-auto leading-relaxed px-4">
              Discover the story behind Profile Picasso and the vision that drives our mission to transform leaders into digital brands.
            </p>
          </div>
        </div>
      </section>

      {/* Enhanced Founder Story */}
      <section className="py-16 sm:py-24 md:py-32 px-4 sm:px-6 lg:px-8 bg-white relative">
        <div className="max-w-5xl mx-auto">
          <div 
            ref={(el) => { sectionRefs.current[0] = el; }}
            className="transition-all duration-1000 opacity-0 translate-y-10"
          >
            <Card className="border-2 border-gray-200 hover:border-blue-400 transition-all duration-500 hover:-translate-y-1 hover:shadow-2xl relative overflow-hidden group">
              <div className="absolute inset-0 bg-gradient-to-r from-blue-50/0 via-indigo-50/0 to-purple-50/0 group-hover:from-blue-50/30 group-hover:via-indigo-50/30 group-hover:to-purple-50/30 transition-all duration-500"></div>
              <CardContent className="p-8 sm:p-12 md:p-16 relative z-10">
                <div className="prose prose-lg max-w-none">
                  <h2 className="text-3xl sm:text-4xl md:text-5xl font-black text-gray-900 mb-8 sm:mb-10 relative break-words">
                    <span className="bg-gradient-to-r from-gray-900 via-blue-900 to-indigo-900 bg-clip-text text-transparent">
                      Our Story
                    </span>
                    <div className="absolute -bottom-2 left-0 w-24 h-1 bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 rounded-full mt-2"></div>
                  </h2>
                  <div className="space-y-6 sm:space-y-8">
                    <p className="text-base sm:text-lg md:text-xl text-gray-700 leading-relaxed">
                      Profile Picasso was born from a simple observation: leaders with deep expertise and valuable insights 
                      were struggling to translate their knowledge into a powerful digital presence. While they were 
                      recognized authorities in their fields, their online presence didn't reflect their expertise or 
                      attract the right opportunities.
                    </p>
                    <p className="text-base sm:text-lg md:text-xl text-gray-700 leading-relaxed">
                      We saw that the digital landscape was changing. LinkedIn was no longer just a job board—it had become 
                      the primary platform where senior decision-makers discover thought leaders, evaluate potential partners, 
                      and build strategic relationships. But many leaders didn't have the time, structure, or strategy to 
                      build a presence that truly represented their value.
                    </p>
                    <p className="text-base sm:text-lg md:text-xl text-gray-700 leading-relaxed font-semibold">
                      That's why we built Profile Picasso. We believe every leader deserves a digital brand that matches 
                      their expertise and ambition. We believe in content built from real conversations, not templates. 
                      We believe in strategic storytelling backed by data, not guesswork.
                    </p>
                  </div>
                </div>
              </CardContent>
            </Card>
          </div>
        </div>
      </section>

      {/* Enhanced Who We Work With */}
      <section className="py-16 sm:py-24 md:py-32 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-blue-50 via-indigo-50 to-purple-50 relative overflow-hidden">
        {/* Decorative background elements */}
        <div className="absolute -top-20 -right-20 w-96 h-96 bg-blue-200/20 rounded-full blur-3xl"></div>
        <div className="absolute -bottom-20 -left-20 w-96 h-96 bg-purple-200/20 rounded-full blur-3xl"></div>
        
        <div className="max-w-7xl mx-auto relative z-10">
          <div className="text-center mb-12 sm:mb-16 md:mb-20">
            <h2 className="text-4xl sm:text-5xl md:text-6xl font-black text-gray-900 mb-4 sm:mb-6">
              Who We <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">Resonate With</span>
            </h2>
            <p className="text-lg sm:text-xl md:text-2xl text-gray-600 max-w-3xl mx-auto">
              Profile Picasso resonates with leaders who value depth, authenticity, and measurable results.
            </p>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6 sm:gap-8">
            {[
              {
                title: "Founders & CEOs",
                description: "Leaders building companies who want their personal brand to support fundraising, hiring, and sales conversations.",
                icon: Target,
                color: "from-blue-500 to-indigo-600"
              },
              {
                title: "C-Suite Executives",
                description: "Senior leaders preparing for the next role, board position, or market move who need strategic positioning.",
                icon: Award,
                color: "from-indigo-500 to-purple-600"
              },
              {
                title: "Consultants & Advisors",
                description: "Professionals who want their personal brand to translate into qualified conversations and business opportunities.",
                icon: Users,
                color: "from-purple-500 to-pink-600"
              },
              {
                title: "Industry Experts",
                description: "Recognized authorities who want to expand their reach beyond their immediate network and industry.",
                icon: Zap,
                color: "from-pink-500 to-rose-600"
              },
              {
                title: "Emerging Leaders",
                description: "High-potential professionals ready to build their thought leadership and establish industry authority.",
                icon: TrendingUp,
                color: "from-rose-500 to-red-600"
              },
              {
                title: "Brand Builders",
                description: "Leaders who understand that personal brand is business strategy and want a partner who speaks their language.",
                icon: Heart,
                color: "from-blue-500 to-cyan-600"
              }
            ].map((item, index) => {
              const IconComponent = item.icon;
              return (
                <div
                  key={index}
                  ref={(el) => { if (index < 3) sectionRefs.current[index + 1] = el; }}
                  className={`transition-all duration-1000 ${index < 3 ? 'opacity-0 translate-y-10' : isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`}
                  style={{ transitionDelay: `${index * 50}ms` }}
                >
                  <Card className="border-2 border-gray-200 hover:border-blue-400 transition-all duration-500 hover:-translate-y-2 hover:shadow-2xl bg-white group relative overflow-hidden">
                    <div className="absolute inset-0 bg-gradient-to-r from-blue-50/0 via-indigo-50/0 to-purple-50/0 group-hover:from-blue-50/50 group-hover:via-indigo-50/50 group-hover:to-purple-50/50 transition-all duration-500"></div>
                    <CardContent className="p-6 sm:p-8 relative z-10">
                      <div className={`w-16 h-16 sm:w-20 sm:h-20 rounded-2xl bg-gradient-to-br ${item.color} flex items-center justify-center mb-6 group-hover:scale-110 group-hover:rotate-6 transition-all duration-500 shadow-lg`}>
                        <IconComponent className="h-8 w-8 sm:h-10 sm:w-10 text-white" />
                      </div>
                      <h3 className="text-xl sm:text-2xl font-bold text-gray-900 mb-3 sm:mb-4 group-hover:text-blue-600 transition-colors">{item.title}</h3>
                      <p className="text-gray-600 text-sm sm:text-base leading-relaxed">{item.description}</p>
                    </CardContent>
                  </Card>
                </div>
              );
            })}
          </div>
        </div>
      </section>

      {/* Enhanced Our Approach */}
      <section className="py-16 sm:py-24 md:py-32 px-4 sm:px-6 lg:px-8 bg-white relative">
        <div className="max-w-5xl mx-auto">
          <div 
            ref={(el) => { sectionRefs.current[4] = el; }}
            className="transition-all duration-1000 opacity-0 translate-y-10"
          >
            <div className="text-center mb-12 sm:mb-16 md:mb-20">
              <h2 className="text-4xl sm:text-5xl md:text-6xl font-black text-gray-900 mb-4 sm:mb-6">
                Our <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent relative">
                  Approach
                  <div className="absolute -inset-4 bg-gradient-to-r from-blue-600/10 via-indigo-600/10 to-purple-600/10 rounded-2xl blur-2xl -z-10"></div>
                </span>
              </h2>
            </div>

            <Card className="border-2 border-gray-200 bg-gradient-to-br from-blue-50/80 via-indigo-50/80 to-purple-50/60 hover:border-blue-400 transition-all duration-500 hover:-translate-y-1 hover:shadow-2xl relative overflow-hidden group">
              <div className="absolute inset-0 bg-gradient-to-r from-blue-500/0 via-indigo-500/0 to-purple-500/0 group-hover:from-blue-500/5 group-hover:via-indigo-500/5 group-hover:to-purple-500/5 transition-all duration-500"></div>
              <CardContent className="p-8 sm:p-12 md:p-16 relative z-10">
                <div className="space-y-6 sm:space-y-8">
                  {[
                    {
                      title: "Content Built from Conversations",
                      description: "We don't use templates. Every piece of content we create comes from understanding your unique perspective, experience, and voice. We capture your thinking through conversations, then craft it into content that sounds like you—just sharper and more strategic."
                    },
                    {
                      title: "Research-Backed Strategy",
                      description: "Our approach is grounded in data. We reference real reports, market signals, and industry insights. We understand LinkedIn's algorithm, but more importantly, we understand how senior decision-makers actually discover and engage with thought leadership."
                    },
                    {
                      title: "Results That Matter",
                      description: "We measure success by outcomes that matter to you: profile views from your target audience, engagements from senior professionals, new connections with decision-makers, and ultimately, opportunities that turn into business results."
                    }
                  ].map((item, index) => (
                    <div key={index} className="p-6 sm:p-8 rounded-xl sm:rounded-2xl bg-white/90 border-2 border-blue-100 hover:border-blue-300 hover:shadow-lg transition-all duration-300 group/item">
                      <h3 className="text-xl sm:text-2xl md:text-3xl font-bold text-gray-900 mb-3 sm:mb-4 flex items-center">
                        <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">
                          {item.title}
                        </span>
                      </h3>
                      <p className="text-base sm:text-lg text-gray-700 leading-relaxed">{item.description}</p>
                    </div>
                  ))}
                </div>
              </CardContent>
            </Card>
          </div>
        </div>
      </section>

      {/* Enhanced CTA Section */}
      <section className="py-20 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-blue-50 to-indigo-50 relative">
        <div className="absolute inset-0 bg-gradient-to-r from-blue-500/5 via-purple-500/5 to-indigo-500/5"></div>
        <div className="max-w-4xl mx-auto text-center relative z-10">
          <div className="bg-white rounded-3xl p-12 shadow-2xl border border-gray-100 relative overflow-hidden group">
            <div className="absolute inset-0 rounded-3xl p-0.5 bg-gradient-to-r from-blue-500 via-indigo-500 to-purple-500 opacity-0 group-hover:opacity-100 transition-opacity duration-500">
              <div className="w-full h-full bg-white rounded-[23px]"></div>
            </div>
            <div className="relative z-10">
              <h2 className="text-3xl sm:text-4xl font-black text-gray-900 mb-4">
                Ready to Build Your Personal Brand?
              </h2>
              <p className="text-xl text-gray-600 mb-8 max-w-2xl mx-auto leading-relaxed">
                Book a 30 min clarity call to discuss how we can help you achieve your goals.
              </p>
              <Link href="/contact">
                <div className="relative inline-block group/btn">
                  <div className="absolute inset-0 bg-gray-800 rounded-lg translate-y-1 group-hover/btn:translate-y-1.5 transition-transform duration-300"></div>
                  <Button 
                    size="lg"
                    className="relative bg-gray-900 text-white font-semibold text-lg px-8 py-6 rounded-lg border border-gray-800 hover:border-gray-700 transform transition-all duration-300 hover:-translate-y-0.5 active:translate-y-0 shadow-md hover:shadow-lg"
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
