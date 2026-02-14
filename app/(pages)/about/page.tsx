"use client";

import Link from 'next/link';
import Header from '@/app/components/Header';
import { Button } from '@/components/ui/button';
import { Card, CardContent } from '@/components/ui/card';
import { Sparkles, TrendingUp, Target, Globe, Heart, Zap, Award, Users, Calendar, CheckCircle2, GraduationCap, Briefcase, Rocket } from 'lucide-react';
import Image from 'next/image';

export default function AboutPage() {

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 via-white to-blue-50/30 overflow-x-hidden w-full max-w-full box-border">
      <Header />
      
      {/* Hero Section */}
      <section className="pt-[7rem] sm:pt-[6.5rem] md:pt-[7rem] lg:pt-[7.5rem] pb-8 sm:pb-12 px-4 sm:px-6 lg:px-8">
        <div className="max-w-4xl mx-auto text-center">
          <div>
            <div className="inline-flex items-center px-5 py-2 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border-2 border-blue-100 rounded-full mb-6 backdrop-blur-sm shadow-lg">
              <Sparkles className="h-4 w-4 text-blue-600 mr-2 animate-pulse" />
              <span className="text-blue-700 text-sm font-semibold tracking-wider">ABOUT US</span>
            </div>
            <h1 className="text-3xl sm:text-4xl md:text-5xl lg:text-6xl font-black text-gray-900 mb-4 sm:mb-5 md:mb-6 leading-tight">
              About <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">Profile Picasso</span>
            </h1>
            <p className="text-sm sm:text-base md:text-lg text-gray-600 max-w-3xl mx-auto leading-relaxed px-2">
              We turn leaders into digital brands through strategic storytelling and data-driven results.
            </p>
          </div>
        </div>
      </section>

      {/* Stats Section */}
      <section className="py-12 sm:py-16 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-blue-50 via-indigo-50/30 to-purple-50/30">
        <div className="max-w-7xl mx-auto">
          <div>
            <div className="grid grid-cols-2 md:grid-cols-4 gap-4 sm:gap-6 w-full">
              <Card className="bg-white/80 backdrop-blur-sm border-2 border-blue-100 hover:border-blue-300 transition-all duration-300 hover:shadow-xl hover:-translate-y-1 overflow-hidden w-full">
                <CardContent className="p-4 sm:p-6 text-center w-full box-border">
                  <div className="inline-flex items-center justify-center w-12 h-12 sm:w-16 sm:h-16 rounded-full bg-gradient-to-br from-blue-500 to-indigo-600 mb-3 sm:mb-4 shadow-lg mx-auto">
                    <Award className="h-6 w-6 sm:h-8 sm:w-8 text-white" />
                  </div>
                  <div className="text-2xl sm:text-3xl md:text-4xl lg:text-5xl font-black bg-gradient-to-r from-blue-600 to-indigo-600 bg-clip-text text-transparent mb-2 break-words">
                    80%
                  </div>
                  <p className="text-xs sm:text-sm font-semibold text-gray-700 uppercase tracking-wide break-words">
                    Top 1% Ranking
                  </p>
                  <p className="text-xs text-gray-500 mt-1 break-words">In their industries</p>
                </CardContent>
              </Card>

              <Card className="bg-white/80 backdrop-blur-sm border-2 border-blue-100 hover:border-blue-300 transition-all duration-300 hover:shadow-xl hover:-translate-y-1 overflow-hidden w-full">
                <CardContent className="p-4 sm:p-6 text-center w-full box-border">
                  <div className="inline-flex items-center justify-center w-12 h-12 sm:w-16 sm:h-16 rounded-full bg-gradient-to-br from-indigo-500 to-purple-600 mb-3 sm:mb-4 shadow-lg mx-auto">
                    <Users className="h-6 w-6 sm:h-8 sm:w-8 text-white" />
                  </div>
                  <div className="text-2xl sm:text-3xl md:text-4xl lg:text-5xl font-black bg-gradient-to-r from-indigo-600 to-purple-600 bg-clip-text text-transparent mb-2 break-words">
                    100+
                  </div>
                  <p className="text-xs sm:text-sm font-semibold text-gray-700 uppercase tracking-wide break-words">
                    Executives
                  </p>
                  <p className="text-xs text-gray-500 mt-1 break-words">Partnered with</p>
                </CardContent>
              </Card>

              <Card className="bg-white/80 backdrop-blur-sm border-2 border-blue-100 hover:border-blue-300 transition-all duration-300 hover:shadow-xl hover:-translate-y-1 overflow-hidden w-full">
                <CardContent className="p-4 sm:p-6 text-center w-full box-border">
                  <div className="inline-flex items-center justify-center w-12 h-12 sm:w-16 sm:h-16 rounded-full bg-gradient-to-br from-purple-500 to-pink-600 mb-3 sm:mb-4 shadow-lg mx-auto">
                    <Calendar className="h-6 w-6 sm:h-8 sm:w-8 text-white" />
                  </div>
                  <div className="text-2xl sm:text-3xl md:text-4xl lg:text-5xl font-black bg-gradient-to-r from-purple-600 to-pink-600 bg-clip-text text-transparent mb-2 break-words">
                    9+
                  </div>
                  <p className="text-xs sm:text-sm font-semibold text-gray-700 uppercase tracking-wide break-words">
                    Years
                  </p>
                  <p className="text-xs text-gray-500 mt-1 break-words">Of experience</p>
                </CardContent>
              </Card>

              <Card className="bg-white/80 backdrop-blur-sm border-2 border-blue-100 hover:border-blue-300 transition-all duration-300 hover:shadow-xl hover:-translate-y-1 overflow-hidden w-full">
                <CardContent className="p-4 sm:p-6 text-center w-full box-border">
                  <div className="inline-flex items-center justify-center w-12 h-12 sm:w-16 sm:h-16 rounded-full bg-gradient-to-br from-green-500 to-emerald-600 mb-3 sm:mb-4 shadow-lg mx-auto">
                    <CheckCircle2 className="h-6 w-6 sm:h-8 sm:w-8 text-white" />
                  </div>
                  <div className="text-2xl sm:text-3xl md:text-4xl lg:text-5xl font-black bg-gradient-to-r from-green-600 to-emerald-600 bg-clip-text text-transparent mb-2 break-words">
                    100%
                  </div>
                  <p className="text-xs sm:text-sm font-semibold text-gray-700 uppercase tracking-wide break-words">
                    Done-for-you
                  </p>
                  <p className="text-xs text-gray-500 mt-1 break-words">LinkedIn Engine</p>
                </CardContent>
              </Card>
            </div>
          </div>
        </div>
      </section>

      {/* Mission Section */}
      <section className="py-12 sm:py-16 px-4 sm:px-6 lg:px-8 bg-white">
        <div className="max-w-5xl mx-auto">
          <div>
            <div className="bg-gradient-to-br from-blue-50 via-indigo-50/30 to-purple-50/30 rounded-2xl p-6 sm:p-8 md:p-12 shadow-lg border-2 border-blue-100 overflow-hidden w-full box-border">
              <div className="inline-flex items-center px-4 py-2 bg-white border-2 border-blue-200 rounded-full mb-6 backdrop-blur-sm shadow-lg">
                <Target className="h-4 w-4 text-blue-600 mr-2 animate-pulse" />
                <span className="text-blue-700 text-sm font-semibold tracking-wider">OUR MISSION</span>
              </div>
              <h2 className="text-3xl sm:text-4xl md:text-5xl font-black text-gray-900 mb-6">
                Our Mission
              </h2>
              <p className="text-lg md:text-xl text-gray-700 leading-relaxed mb-6 font-semibold">
                Every engagement is built around two goals: strengthen your personal brand and turn that visibility into business outcomes.
              </p>
              <p className="text-base md:text-lg text-gray-600 leading-relaxed">
                We believe that every leader has a unique story and perspective worth sharing. Our mission is to help you 
                translate your expertise, experience, and insights into a powerful digital presence that drives trust, 
                engagement, and measurable business growth.
              </p>
            </div>
          </div>
        </div>
      </section>

      {/* Journey Roadmap Section */}
      <section className="py-12 sm:py-16 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-slate-50 via-white to-blue-50/30">
        <div className="max-w-6xl mx-auto">
          <div>
            <div className="text-center mb-12">
              <div className="inline-flex items-center px-4 py-2 bg-blue-50 border-2 border-blue-100 rounded-full mb-6 backdrop-blur-sm shadow-lg">
                <Rocket className="h-4 w-4 text-blue-600 mr-2 animate-pulse" />
                <span className="text-blue-700 text-sm font-semibold tracking-wider">OUR JOURNEY</span>
              </div>
              <h2 className="text-3xl sm:text-4xl md:text-5xl font-black text-gray-900 mb-4">
                The <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">Profile Picasso</span> Journey
              </h2>
              <p className="text-lg text-gray-600 max-w-2xl mx-auto">
                From a vision to transforming 100+ executives into industry leaders
              </p>
            </div>

            <div className="relative w-full overflow-visible">
              {/* Timeline line */}
              <div className="hidden md:block absolute left-4 sm:left-8 top-0 bottom-0 w-1 bg-gradient-to-b from-blue-400 via-indigo-500 to-purple-600"></div>

              <div className="space-y-8 md:space-y-12 w-full">
                {/* Timeline Item 1 */}
                <div className="relative flex items-start md:items-center gap-4 sm:gap-6 w-full">
                  <div className="flex-shrink-0 relative z-10">
                    <div className="w-12 h-12 sm:w-16 sm:h-16 rounded-full bg-gradient-to-br from-blue-500 to-indigo-600 flex items-center justify-center shadow-xl border-4 border-white">
                      <GraduationCap className="h-6 w-6 sm:h-8 sm:w-8 text-white" />
                    </div>
                  </div>
                  <div className="flex-1 bg-white rounded-2xl p-4 sm:p-6 md:p-8 shadow-lg border-2 border-gray-100 hover:border-blue-300 transition-all duration-300 hover:shadow-xl overflow-hidden w-full min-w-0">
                    <div className="flex flex-wrap items-center gap-2 sm:gap-3 mb-3">
                      <span className="text-xs sm:text-sm font-bold text-blue-600 bg-blue-50 px-2 sm:px-3 py-1 rounded-full whitespace-nowrap">2015</span>
                      <span className="text-xs font-semibold text-gray-500 uppercase tracking-wide">Foundation</span>
                    </div>
                    <h3 className="text-lg sm:text-xl md:text-2xl font-bold text-gray-900 mb-3 break-words">Master's from University of Sydney</h3>
                    <p className="text-sm sm:text-base text-gray-600 leading-relaxed break-words">
                      Yatharth completed his Master's degree and began his career in Australia, working closely with senior leaders on communication, leadership, and influence strategies.
                    </p>
                  </div>
                </div>

                {/* Timeline Item 2 */}
                <div className="relative flex items-start md:items-center gap-4 sm:gap-6 w-full">
                  <div className="flex-shrink-0 relative z-10">
                    <div className="w-12 h-12 sm:w-16 sm:h-16 rounded-full bg-gradient-to-br from-indigo-500 to-purple-600 flex items-center justify-center shadow-xl border-4 border-white">
                      <Briefcase className="h-6 w-6 sm:h-8 sm:w-8 text-white" />
                    </div>
                  </div>
                  <div className="flex-1 bg-white rounded-2xl p-4 sm:p-6 md:p-8 shadow-lg border-2 border-gray-100 hover:border-blue-300 transition-all duration-300 hover:shadow-xl overflow-hidden w-full min-w-0">
                    <div className="flex flex-wrap items-center gap-2 sm:gap-3 mb-3">
                      <span className="text-xs sm:text-sm font-bold text-indigo-600 bg-indigo-50 px-2 sm:px-3 py-1 rounded-full whitespace-nowrap">2015-2020</span>
                      <span className="text-xs font-semibold text-gray-500 uppercase tracking-wide">Building Expertise</span>
                    </div>
                    <h3 className="text-lg sm:text-xl md:text-2xl font-bold text-gray-900 mb-3 break-words">Five Years in Australia</h3>
                    <p className="text-sm sm:text-base text-gray-600 leading-relaxed break-words">
                      Spent five years working closely with senior leaders, understanding the nuances of executive communication and personal branding at the highest level.
                    </p>
                  </div>
                </div>

                {/* Timeline Item 3 */}
                <div className="relative flex items-start md:items-center gap-4 sm:gap-6 w-full">
                  <div className="flex-shrink-0 relative z-10">
                    <div className="w-12 h-12 sm:w-16 sm:h-16 rounded-full bg-gradient-to-br from-purple-500 to-pink-600 flex items-center justify-center shadow-xl border-4 border-white">
                      <Rocket className="h-6 w-6 sm:h-8 sm:w-8 text-white" />
                    </div>
                  </div>
                  <div className="flex-1 bg-white rounded-2xl p-4 sm:p-6 md:p-8 shadow-lg border-2 border-gray-100 hover:border-blue-300 transition-all duration-300 hover:shadow-xl overflow-hidden w-full min-w-0">
                    <div className="flex flex-wrap items-center gap-2 sm:gap-3 mb-3">
                      <span className="text-xs sm:text-sm font-bold text-purple-600 bg-purple-50 px-2 sm:px-3 py-1 rounded-full whitespace-nowrap">2020-2024</span>
                      <span className="text-xs font-semibold text-gray-500 uppercase tracking-wide">Growth Phase</span>
                    </div>
                    <h3 className="text-lg sm:text-xl md:text-2xl font-bold text-gray-900 mb-3 break-words">Supporting 300+ Leaders</h3>
                    <p className="text-sm sm:text-base text-gray-600 leading-relaxed break-words">
                      Over the course of the career, supported 300+ leaders across industries and geographies, helping them elevate their digital presence and drive business outcomes.
                    </p>
                  </div>
                </div>

                {/* Timeline Item 4 */}
                <div className="relative flex items-start md:items-center gap-4 sm:gap-6 w-full">
                  <div className="flex-shrink-0 relative z-10">
                    <div className="w-12 h-12 sm:w-16 sm:h-16 rounded-full bg-gradient-to-br from-green-500 to-emerald-600 flex items-center justify-center shadow-xl border-4 border-white">
                      <Award className="h-6 w-6 sm:h-8 sm:w-8 text-white" />
                    </div>
                  </div>
                  <div className="flex-1 bg-white rounded-2xl p-4 sm:p-6 md:p-8 shadow-lg border-2 border-gray-100 hover:border-blue-300 transition-all duration-300 hover:shadow-xl overflow-hidden w-full min-w-0">
                    <div className="flex flex-wrap items-center gap-2 sm:gap-3 mb-3">
                      <span className="text-xs sm:text-sm font-bold text-green-600 bg-green-50 px-2 sm:px-3 py-1 rounded-full whitespace-nowrap">2024-2025</span>
                      <span className="text-xs font-semibold text-gray-500 uppercase tracking-wide">Current</span>
                    </div>
                    <h3 className="text-lg sm:text-xl md:text-2xl font-bold text-gray-900 mb-3 break-words">100+ Executives & 80% Top 1% Ranking</h3>
                    <p className="text-sm sm:text-base text-gray-600 leading-relaxed break-words">
                      Today, Profile Picasso partners with 100+ executives. Close to 80% of the leaders we work with rank in the top 1% on LinkedIn within their industries, driving real business outcomes.
                    </p>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* Founder Section */}
      <section className="py-12 sm:py-16 px-4 sm:px-6 lg:px-8 bg-white relative">
        <div className="max-w-6xl mx-auto">
          <div>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-8 md:gap-16 items-start">
              <div className="order-2 md:order-1">
                <div className="inline-flex items-center px-4 py-2 bg-blue-50 border-2 border-blue-100 rounded-full mb-6 backdrop-blur-sm shadow-lg">
                  <Sparkles className="h-4 w-4 text-blue-600 mr-2 animate-pulse" />
                  <span className="text-blue-700 text-sm font-semibold tracking-wider">MEET THE FOUNDER</span>
                </div>
                <h2 className="text-3xl sm:text-4xl md:text-5xl font-black text-gray-900 mb-6">
                  About <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">Yatharth Thakur</span>
                </h2>
                <div className="space-y-5 text-base md:text-lg text-gray-700 leading-relaxed">
                  <p className="text-xl md:text-2xl font-bold text-gray-900 leading-tight">
                    You don't need more content. You need a point of view people can trust.
                  </p>
                  <p>
                    I'm Yatharth Thakur, CEO and Chief Picasso at Profile Picasso.
                  </p>
                  <p>
                    For the last 9+ years, I've helped senior executives use LinkedIn the way it was meant to be used, as a credibility engine that builds visibility, attracts the right conversations, and drives real business outcomes.
                  </p>
                  <p>
                    My work sits at the intersection of strategy, narrative, and execution.
                  </p>
                  <p>
                    I've supported 300+ leaders over the course of my career. Today, Profile Picasso partners with 100+ executives across industries and geographies to elevate how they show up, what they stand for, and how clearly their expertise translates to market relevance.
                  </p>
                  <p>
                    One result I'm proud of: close to 80% of the leaders we work with rank in the top 1% on LinkedIn within their industries.
                  </p>
                  <p className="font-semibold text-gray-900 text-lg">
                    But the metric I care about most is the one leaders don't post screenshots of.
                  </p>
                  <p className="font-bold text-gray-900 text-xl">
                    Inbound trust.
                  </p>
                  <p>
                    More qualified conversations. More credibility in rooms they are not in. A clearer leadership signal when people search their name.
                  </p>
                  <p className="font-semibold text-gray-900 text-lg">
                    My differentiation is simple.
                  </p>
                  <p>
                    We do not run a content factory.
                  </p>
                  <p>
                    We operate as strategic partners. We invest time to understand a leader's mindset, journey, and decision-making style, then craft narratives that sound like them, not like LinkedIn templates.
                  </p>
                  <p>
                    I also believe personal branding is not bragging.
                  </p>
                  <p className="font-semibold text-gray-900 text-lg">
                    It's reflection with intent.
                  </p>
                  <p>
                    You take what you've learned, what you believe, what you've built, then you share it in a way that is useful to others and honest to you. We're not here to create influencers or internet heroes. We're here to translate real executive depth into a clear, consistent presence.
                  </p>
                  <p>
                    I completed my Master's from the University of Sydney and began my career in Australia, where I spent five years working closely with senior leaders on how they communicate, lead, and influence.
                  </p>
                  <p className="text-xl md:text-2xl font-bold text-gray-900 leading-tight mt-8">
                    If you care about substance over noise, we'll get along.
                  </p>
                </div>
              </div>
              <div className="order-1 md:order-2">
                <div className="relative w-full max-w-md mx-auto">
                  <div className="relative w-full aspect-[3/4] rounded-2xl overflow-hidden shadow-2xl border-4 border-gray-100">
                    <Image 
                      src="/20240530_205851.jpg"
                      alt="Yatharth Thakur, CEO and Chief Picasso at Profile Picasso"
                      fill
                      className="object-cover"
                      priority
                    />
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* Values Section */}
      <section className="py-12 sm:py-16 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-gray-50 via-white to-blue-50/30">
        <div className="max-w-6xl mx-auto">
          <div>
            <div className="text-center mb-12">
              <div className="inline-flex items-center px-4 py-2 bg-blue-50 border-2 border-blue-100 rounded-full mb-6 backdrop-blur-sm shadow-lg">
                <Heart className="h-4 w-4 text-blue-600 mr-2 animate-pulse" />
                <span className="text-blue-700 text-sm font-semibold tracking-wider">OUR VALUES</span>
              </div>
              <h2 className="text-3xl sm:text-4xl md:text-5xl font-black text-gray-900 mb-4">
                What <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">Drives Us</span>
              </h2>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-3 gap-6 md:gap-8 w-full">
              <Card className="bg-white border-2 border-gray-100 hover:border-blue-300 transition-all duration-300 hover:shadow-xl hover:-translate-y-1 overflow-hidden w-full">
                <CardContent className="p-6 sm:p-8 text-center w-full box-border">
                  <div className="inline-flex items-center justify-center w-16 h-16 sm:w-20 sm:h-20 rounded-2xl bg-gradient-to-br from-blue-500 to-indigo-600 mb-4 sm:mb-6 shadow-lg mx-auto">
                    <Target className="h-8 w-8 sm:h-10 sm:w-10 text-white" />
                  </div>
                  <h3 className="text-lg sm:text-xl font-bold text-gray-900 mb-3 sm:mb-4 break-words">Measurable Results</h3>
                  <p className="text-sm sm:text-base text-gray-600 leading-relaxed break-words">
                    We are results-driven. We measure success by achieving your personal branding KPIs and actual business outcomes.
                  </p>
                </CardContent>
              </Card>

              <Card className="bg-white border-2 border-gray-100 hover:border-blue-300 transition-all duration-300 hover:shadow-xl hover:-translate-y-1 overflow-hidden w-full">
                <CardContent className="p-6 sm:p-8 text-center w-full box-border">
                  <div className="inline-flex items-center justify-center w-16 h-16 sm:w-20 sm:h-20 rounded-2xl bg-gradient-to-br from-indigo-500 to-purple-600 mb-4 sm:mb-6 shadow-lg mx-auto">
                    <Zap className="h-8 w-8 sm:h-10 sm:w-10 text-white" />
                  </div>
                  <h3 className="text-lg sm:text-xl font-bold text-gray-900 mb-3 sm:mb-4 break-words">Executive-Level Expertise</h3>
                  <p className="text-sm sm:text-base text-gray-600 leading-relaxed break-words">
                    Our team understands C-suite communication, industry dynamics, and the nuances of executive personal branding at the highest level.
                  </p>
                </CardContent>
              </Card>

              <Card className="bg-white border-2 border-gray-100 hover:border-blue-300 transition-all duration-300 hover:shadow-xl hover:-translate-y-1 overflow-hidden w-full">
                <CardContent className="p-6 sm:p-8 text-center w-full box-border">
                  <div className="inline-flex items-center justify-center w-16 h-16 sm:w-20 sm:h-20 rounded-2xl bg-gradient-to-br from-purple-500 to-pink-600 mb-4 sm:mb-6 shadow-lg mx-auto">
                    <Heart className="h-8 w-8 sm:h-10 sm:w-10 text-white" />
                  </div>
                  <h3 className="text-lg sm:text-xl font-bold text-gray-900 mb-3 sm:mb-4 break-words">Authentic Content</h3>
                  <p className="text-sm sm:text-base text-gray-600 leading-relaxed break-words">
                    We develop deep understanding of your expertise, mindset and journey, that ultimately leads to authentic narratives.
                  </p>
                </CardContent>
              </Card>
            </div>
          </div>
        </div>
      </section>

      {/* CTA Section */}
      <section className="py-12 sm:py-16 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-blue-50 via-indigo-50/30 to-purple-50/30">
        <div className="max-w-4xl mx-auto text-center">
          <div className="bg-white rounded-3xl p-10 md:p-12 shadow-xl border border-gray-200">
            <h2 className="text-3xl sm:text-4xl md:text-5xl font-black text-gray-900 mb-6">
              Ready to Build Your Personal Brand?
            </h2>
            <p className="text-lg md:text-xl text-gray-600 mb-8 max-w-2xl mx-auto leading-relaxed">
              Book a 30 min clarity call to discuss how we can help you achieve your goals.
            </p>
            <a href="https://calendly.com/yatharth-profilepicasso" target="_blank" rel="noopener noreferrer">
              <div className="relative inline-block group">
                <div className="absolute inset-0 bg-gray-800 rounded-lg translate-y-1 group-hover:translate-y-1.5 transition-transform duration-300"></div>
                <Button 
                  size="lg"
                  className="relative bg-gray-900 hover:bg-gray-800 text-white font-semibold text-lg px-8 py-6 rounded-lg shadow-lg hover:shadow-xl transition-all duration-300 group"
                >
                  Book a 30 min Clarity Call
                  <TrendingUp className="ml-3 h-5 w-5 text-yellow-400 group-hover:scale-110 transition-transform" />
                </Button>
              </div>
            </a>
          </div>
        </div>
      </section>
    </div>
  );
}
