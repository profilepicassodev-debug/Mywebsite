"use client";

import { useState, useEffect, useRef } from 'react';
import Link from 'next/link';
import Header from '@/app/components/Header';
import { Button } from '@/components/ui/button';
import { Card, CardContent } from '@/components/ui/card';
import { Sparkles, TrendingUp, Target, Globe, Heart, Zap } from 'lucide-react';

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
    <div className="min-h-screen bg-gradient-to-br from-slate-50 via-white to-blue-50/30">
      <Header />
      
      {/* Hero Section */}
      <section className="pt-24 pb-2 px-4 sm:px-6 lg:px-8">
        <div className="max-w-4xl mx-auto text-center">
          <div className={`transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`}>
            <div className="inline-flex items-center px-5 py-2 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border border-blue-100 rounded-full mb-6 backdrop-blur-sm shadow-sm">
              <Sparkles className="h-4 w-4 text-blue-600 mr-2 animate-pulse" />
              <span className="text-blue-700 text-sm font-semibold tracking-wider">ABOUT US</span>
            </div>
            <h1 className="text-4xl sm:text-5xl md:text-6xl font-black text-gray-900 mb-6">
              About <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">Profile Picasso</span>
            </h1>
            <p className="text-lg text-gray-600 max-w-3xl mx-auto leading-relaxed">
              We turn leaders into digital brands through strategic storytelling and data-driven results.
            </p>
          </div>
        </div>
      </section>

      {/* Mission Section */}
      <section className="pt-2 pb-12 px-4 sm:px-6 lg:px-8 bg-white">
        <div className="max-w-4xl mx-auto">
          <div 
            ref={(el) => { sectionRefs.current[0] = el; }}
            className="transition-all duration-1000 opacity-0 translate-y-10"
          >
            <Card className="border-2 border-gray-200 bg-gradient-to-br from-blue-50/90 via-indigo-50/90 to-purple-50/90 hover:border-blue-400 transition-all duration-500 hover:shadow-xl">
              <CardContent className="p-8 md:p-10">
                <h2 className="text-3xl sm:text-4xl md:text-5xl font-black text-gray-900 mb-6">
                  Our Mission
                </h2>
                <p className="text-lg md:text-xl text-gray-700 leading-relaxed mb-6 font-medium">
                  Every engagement is built around two goals: strengthen your personal brand and turn that visibility into business outcomes.
                </p>
                <p className="text-base md:text-lg text-gray-600 leading-relaxed">
                  We believe that every leader has a unique story and perspective worth sharing. Our mission is to help you 
                  translate your expertise, experience, and insights into a powerful digital presence that drives trust, 
                  engagement, and measurable business growth.
                </p>
              </CardContent>
            </Card>
          </div>
        </div>
      </section>

      {/* Services Section */}
      <section className="py-12 px-4 sm:px-6 lg:px-8">
        <div className="max-w-7xl mx-auto">
          <div className="text-center mb-12">
            <div className="inline-flex items-center px-5 py-2 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border border-blue-100 rounded-full mb-6 backdrop-blur-sm shadow-lg">
              <Sparkles className="h-4 w-4 text-blue-600 mr-2 animate-pulse" />
              <span className="text-blue-700 text-sm font-bold tracking-wider uppercase">Our Services</span>
            </div>
            <h2 className="text-4xl sm:text-5xl md:text-6xl font-black text-gray-900 mb-6">
              What We Help You{' '}
              <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">
                Achieve
              </span>
            </h2>
            <p className="text-lg text-gray-600 max-w-3xl mx-auto leading-relaxed">
              Every engagement is built around two goals: strengthen your personal brand and turn that visibility into business outcomes.
            </p>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-12 lg:gap-16">
            {[
              {
                title: "Thought Leadership & Personal Brand Building",
                description: "We turn your experience into consistent, credible content on LinkedIn and beyond – posts, long-form articles, and point-of-view pieces that position you as a reference voice in your space.",
                icon: Sparkles,
                color: "from-blue-500 via-indigo-500 to-purple-600"
              },
              {
                title: "Lead Generation & Customised Database Creation",
                description: "We build clean, targeted databases and outreach flows so your content and invitations land in front of the right founders, CXOs, investors, and partners.",
                icon: Target,
                color: "from-orange-500 via-red-500 to-pink-600"
              },
              {
                title: "Personal Website Building",
                description: "We translate your story, work, and proof of impact into a focused personal site that becomes the home for your brand, not just a digital CV.",
                icon: Globe,
                color: "from-indigo-500 via-purple-500 to-violet-600"
              },
              {
                title: "Podcast / Video Creation and Editing",
                description: "We help you capture deeper conversations – and repurpose them into clips, posts, and snippets that keep your thinking visible across platforms.",
                icon: Zap,
                color: "from-emerald-500 via-teal-500 to-cyan-600"
              },
              {
                title: "Blog Article Writing and Newsletters",
                description: "We craft structured, research-backed pieces that go beyond opinion and show how you think about markets, sectors, and leadership.",
                icon: Heart,
                color: "from-pink-500 via-rose-500 to-red-600"
              }
            ].map((item, index) => {
              const IconComponent = item.icon;
              return (
                <div
                  key={index}
                  ref={(el) => { if (index < 2) sectionRefs.current[index + 1] = el; }}
                  className={`transition-all duration-1000 ${index < 2 ? 'opacity-0 translate-y-10' : isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'} ${index === 4 ? 'md:-mt-8' : ''}`}
                  style={{ transitionDelay: `${index * 150}ms` }}
                >
                  <Card className="h-full bg-white border-2 border-gray-200 hover:border-blue-400 transition-all duration-300 hover:shadow-xl group">
                    <CardContent className="p-8 h-full flex flex-col">
                      <div className={`w-16 h-16 rounded-2xl bg-gradient-to-br ${item.color} flex items-center justify-center mb-6 group-hover:scale-110 transition-all duration-300 shadow-lg`}>
                        <IconComponent className="h-8 w-8 text-white" />
                      </div>
                      <h3 className="text-xl md:text-2xl font-black text-gray-900 mb-4 group-hover:text-blue-600 transition-colors leading-tight">
                        {item.title}
                      </h3>
                      <p className="text-base md:text-lg text-gray-600 leading-relaxed flex-grow">
                        {item.description}
                      </p>
                      <div className={`mt-6 h-1 w-0 group-hover:w-full bg-gradient-to-r ${item.color} transition-all duration-500 rounded-full`}></div>
                    </CardContent>
                  </Card>
                </div>
              );
            })}
          </div>
        </div>
      </section>

      {/* CTA Section */}
      <section className="py-12 px-4 sm:px-6 lg:px-8 bg-white">
        <div className="max-w-4xl mx-auto text-center">
          <div className="bg-gradient-to-br from-blue-50/50 via-indigo-50/50 to-purple-50/50 rounded-3xl p-10 md:p-12 shadow-xl border-2 border-gray-200">
            <h2 className="text-3xl sm:text-4xl md:text-5xl font-black text-gray-900 mb-6">
              Ready to Build Your Personal Brand?
            </h2>
            <p className="text-lg md:text-xl text-gray-600 mb-8 max-w-2xl mx-auto leading-relaxed">
              Book a 30 min clarity call to discuss how we can help you achieve your goals.
            </p>
            <Link href="/contact">
              <Button 
                size="lg"
                className="bg-gray-900 hover:bg-gray-800 text-white font-semibold text-lg px-8 py-6 rounded-lg shadow-lg hover:shadow-xl transition-all duration-300 group"
              >
                Book a 30 min Clarity Call
                <TrendingUp className="ml-3 h-5 w-5 text-yellow-400 group-hover:scale-110 transition-transform" />
              </Button>
            </Link>
          </div>
        </div>
      </section>
    </div>
  );
}
