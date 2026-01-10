"use client";

import { useState, useEffect, useRef } from 'react';
import Link from 'next/link';
import Header from '@/app/components/Header';
import { Button } from '@/components/ui/button';
import { Card, CardContent } from '@/components/ui/card';
import { ArrowRight, Sparkles, Users, TrendingUp, Award, Target, Globe, Heart, Zap } from 'lucide-react';

export default function AboutPage() {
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
      <section className="relative pt-32 pb-20 px-4 sm:px-6 lg:px-8">
        <div className="max-w-4xl mx-auto text-center relative z-10">
          <div className={`transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`}>
            <div className="inline-flex items-center px-6 py-3 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border border-blue-100 rounded-full mb-6 backdrop-blur-sm shadow-sm">
              <Sparkles className="h-5 w-5 text-blue-600 mr-2 animate-pulse" />
              <span className="text-blue-700 text-sm font-semibold tracking-wider">ABOUT US</span>
            </div>
            <h1 className="text-4xl sm:text-5xl md:text-6xl font-black text-gray-900 mb-6">
              About <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">Profile Picasso</span>
            </h1>
            <p className="text-xl text-gray-600 max-w-3xl mx-auto leading-relaxed">
              We turn leaders into digital brands through strategic storytelling and data-driven results.
            </p>
          </div>
        </div>
      </section>

      {/* Enhanced Mission Section */}
      <section className="py-20 px-4 sm:px-6 lg:px-8 bg-white relative">
        <div className="max-w-4xl mx-auto">
          <div 
            ref={(el) => { sectionRefs.current[0] = el; }}
            className="transition-all duration-1000 opacity-0 translate-y-10"
          >
            <Card className="border-gray-200 bg-gradient-to-br from-blue-50/80 to-indigo-50/80 hover:border-blue-300 transition-all duration-500 hover:-translate-y-2 hover:shadow-xl">
              <CardContent className="p-12">
                <h2 className="text-3xl sm:text-4xl font-black text-gray-900 mb-6">
                  Our Mission
                </h2>
                <p className="text-xl text-gray-700 leading-relaxed mb-6">
                  Every engagement is built around two goals: strengthen your personal brand and turn that visibility into business outcomes.
                </p>
                <p className="text-lg text-gray-600 leading-relaxed">
                  We believe that every leader has a unique story and perspective worth sharing. Our mission is to help you 
                  translate your expertise, experience, and insights into a powerful digital presence that drives trust, 
                  engagement, and measurable business growth.
                </p>
              </CardContent>
            </Card>
          </div>
        </div>
      </section>

      {/* Enhanced What We Help You Achieve */}
      <section className="py-20 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-blue-50 to-indigo-50 relative">
        <div className="max-w-7xl mx-auto">
          <div className="text-center mb-16">
            <h2 className="text-4xl sm:text-5xl md:text-6xl font-black text-gray-900 mb-6">
              What We Help You <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">Achieve</span>
            </h2>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-8">
            {[
              {
                title: "Thought Leadership & Personal Brand Building",
                description: "We turn your experience into consistent, credible content on LinkedIn and beyond – posts, long-form articles, and point-of-view pieces that position you as a reference voice in your space.",
                icon: Sparkles
              },
              {
                title: "Lead Generation & Customised Database Creation",
                description: "We build clean, targeted databases and outreach flows so your content and invitations land in front of the right founders, CXOs, investors, and partners.",
                icon: Target
              },
              {
                title: "Personal Website Building",
                description: "We translate your story, work, and proof of impact into a focused personal site that becomes the home for your brand, not just a digital CV.",
                icon: Globe
              },
              {
                title: "Podcast / Video Creation and Editing",
                description: "We help you capture deeper conversations – and repurpose them into clips, posts, and snippets that keep your thinking visible across platforms.",
                icon: Zap
              },
              {
                title: "Blog Article Writing and Newsletters",
                description: "We craft structured, research-backed pieces that go beyond opinion and show how you think about markets, sectors, and leadership.",
                icon: Heart
              }
            ].map((item, index) => {
              const IconComponent = item.icon;
              return (
                <div
                  key={index}
                  ref={(el) => { if (index < 2) sectionRefs.current[index + 1] = el; }}
                  className={`transition-all duration-1000 ${index < 2 ? 'opacity-0 translate-y-10' : isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`}
                  style={{ transitionDelay: `${index * 150}ms` }}
                >
                  <Card className="border-gray-200 hover:border-blue-300 transition-all duration-500 hover:-translate-y-2 hover:shadow-xl bg-white group">
                    <CardContent className="p-8">
                      <div className="w-16 h-16 rounded-2xl bg-gradient-to-br from-blue-500 to-indigo-600 flex items-center justify-center mb-6 group-hover:scale-110 group-hover:rotate-6 transition-all duration-500 shadow-lg">
                        <IconComponent className="h-8 w-8 text-white" />
                      </div>
                      <h3 className="text-2xl font-bold text-gray-900 mb-4 group-hover:text-blue-600 transition-colors">{item.title}</h3>
                      <p className="text-gray-600 leading-relaxed">{item.description}</p>
                    </CardContent>
                  </Card>
                </div>
              );
            })}
          </div>
        </div>
      </section>

      {/* Enhanced You Get Section */}
      <section className="py-20 px-4 sm:px-6 lg:px-8 bg-white relative">
        <div className="max-w-4xl mx-auto">
          <div 
            ref={(el) => { sectionRefs.current[3] = el; }}
            className="transition-all duration-1000 opacity-0 translate-y-10"
          >
            <div className="text-center mb-12">
              <h2 className="text-4xl sm:text-5xl font-black text-gray-900 mb-6">
                You Get
              </h2>
              <p className="text-xl text-gray-600">
                Our value promise, aligned to you:
              </p>
            </div>

            <div className="space-y-6">
              {[
                "A clear positioning strategy for your personal brand.",
                "Content built from conversations, not templates.",
                "Research-backed posts that reference real data, reports, and market signals.",
                "A partner who understands LinkedIn, but speaks your language as a leader."
              ].map((item, index) => (
                <Card key={index} className="border-gray-200 hover:border-blue-300 transition-all duration-500 hover:-translate-x-2 hover:shadow-xl bg-gradient-to-r from-white to-blue-50/30">
                  <CardContent className="p-6">
                    <div className="flex items-start">
                      <div className="w-8 h-8 rounded-full bg-gradient-to-br from-blue-500 to-indigo-600 flex items-center justify-center mr-4 flex-shrink-0 hover:scale-110 transition-transform duration-300 shadow-lg">
                        <span className="text-white font-bold text-sm">{index + 1}</span>
                      </div>
                      <p className="text-lg text-gray-700 leading-relaxed pt-1">{item}</p>
                    </div>
                  </CardContent>
                </Card>
              ))}
            </div>
          </div>
        </div>
      </section>

      {/* Enhanced Meet the Founder CTA */}
      <section className="py-20 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-blue-600 via-indigo-600 to-purple-700 text-white relative overflow-hidden">
        <div className="absolute inset-0 bg-gradient-to-r from-blue-500/10 to-indigo-500/10"></div>
        <div className="max-w-4xl mx-auto text-center relative z-10">
          <h2 className="text-4xl sm:text-5xl font-black mb-6">
            Meet the Founder
          </h2>
          <p className="text-xl text-blue-100 mb-8 max-w-2xl mx-auto leading-relaxed">
            Learn about who Profile Picasso resonates with and discover the story behind our mission.
          </p>
          <Link href="/about/founder">
            <div className="relative inline-block group">
              <div className="absolute inset-0 bg-gray-800 rounded-lg translate-y-1 group-hover:translate-y-1.5 transition-transform duration-300"></div>
              <Button 
                size="lg"
                className="relative bg-white text-gray-900 font-semibold text-lg px-8 py-6 rounded-lg hover:bg-gray-100 transform transition-all duration-300 hover:-translate-y-0.5 active:translate-y-0 shadow-md hover:shadow-lg"
              >
                Learn About Our Founder
                <ArrowRight className="ml-3 h-5 w-5 transition-transform duration-300 group-hover:translate-x-1" />
              </Button>
            </div>
          </Link>
        </div>
      </section>
    </div>
  );
}
