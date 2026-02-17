"use client";

import { useState, useEffect, useRef } from 'react';
import Header from '@/app/components/Header';
import ClarityCallCTA from '@/app/components/ClarityCallCTA';
import { Card, CardContent } from '@/components/ui/card';
import { Shield, FileText, Lock, Sparkles } from 'lucide-react';

export default function LegalPage() {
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
        <div className="absolute -top-40 -right-40 w-96 h-96 bg-gradient-to-br from-blue-200/30 to-indigo-300/30 rounded-full blur-3xl"></div>
        <div className="absolute -bottom-40 -left-40 w-96 h-96 bg-gradient-to-br from-violet-200/30 to-purple-300/30 rounded-full blur-3xl"></div>
        <div className="absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2 w-[500px] h-[500px] bg-gradient-to-br from-emerald-200/20 to-teal-300/20 rounded-full blur-3xl"></div>
      </div>

      <Header />
      
      {/* Enhanced Hero Section */}
      <section className="relative pt-[7rem] sm:pt-[6.5rem] md:pt-[7rem] lg:pt-[7.5rem] pb-12 sm:pb-16 px-4 sm:px-6 lg:px-8">
        <div className="max-w-5xl mx-auto relative z-10">
          <div className={`text-center mb-10 sm:mb-12 transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`}>
            <div className="inline-flex items-center px-3 sm:px-4 md:px-5 py-1.5 sm:py-2 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border-2 border-blue-100 rounded-full mb-4 sm:mb-5 backdrop-blur-sm shadow-lg max-w-full">
              <Shield className="h-3.5 w-3.5 sm:h-4 sm:w-4 text-blue-600 mr-1.5 sm:mr-2 animate-pulse flex-shrink-0" />
              <span className="text-blue-700 text-xs sm:text-sm font-semibold tracking-wider break-words">LEGAL INFORMATION</span>
            </div>
            <h1 className="text-3xl sm:text-4xl md:text-5xl lg:text-6xl font-black text-gray-900 mb-4 sm:mb-5 leading-tight break-words px-2 sm:px-0">
              Legal <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent relative">
                Terms & Policies
                <div className="absolute -inset-3 bg-gradient-to-r from-blue-600/10 via-indigo-600/10 to-purple-600/10 rounded-xl blur-xl -z-10"></div>
              </span>
            </h1>
            <p className="text-sm sm:text-base md:text-lg text-gray-600 max-w-3xl mx-auto leading-relaxed px-4">
              Important information about our terms of service, privacy policy, and how we protect your data.
            </p>
          </div>
        </div>
      </section>

      {/* Enhanced Legal Sections */}
      <section className="py-12 sm:py-16 md:py-20 px-4 sm:px-6 lg:px-8 bg-white relative">
        <div className="max-w-5xl mx-auto">
          <div className="space-y-16 sm:space-y-20 md:space-y-24">
            {/* Terms of Service */}
            <div 
              ref={(el) => { sectionRefs.current[0] = el; }}
              className="transition-all duration-1000 opacity-0 translate-y-10"
            >
              <Card className="border-2 border-gray-200 hover:border-blue-400 transition-all duration-500 hover:-translate-y-1 hover:shadow-2xl relative overflow-hidden group">
                <div className="absolute inset-0 bg-gradient-to-r from-blue-50/0 via-indigo-50/0 to-purple-50/0 group-hover:from-blue-50/30 group-hover:via-indigo-50/30 group-hover:to-purple-50/30 transition-all duration-500"></div>
                <CardContent className="p-8 sm:p-10 md:p-12 relative z-10">
                  <div className="flex items-center mb-8 sm:mb-10">
                    <div className="w-16 h-16 sm:w-20 sm:h-20 rounded-2xl bg-gradient-to-br from-blue-500 to-indigo-600 flex items-center justify-center mr-4 sm:mr-6 shadow-lg group-hover:scale-110 group-hover:rotate-6 transition-all duration-300">
                      <FileText className="h-8 w-8 sm:h-10 sm:w-10 text-white" />
                    </div>
                    <h2 className="text-3xl sm:text-4xl md:text-5xl font-black text-gray-900">
                      <span className="bg-gradient-to-r from-gray-900 via-blue-900 to-indigo-900 bg-clip-text text-transparent">
                        Terms of Service
                      </span>
                    </h2>
                  </div>
                  <div className="space-y-4 sm:space-y-6 text-gray-700 leading-relaxed">
                    <p className="text-lg sm:text-xl font-semibold text-gray-900">Last updated: January 2025</p>
                    <p className="text-base sm:text-lg">
                      By accessing and using Profile Picasso's services, you agree to be bound by these Terms of Service. 
                      Please read them carefully.
                    </p>
                    <div className="mt-8 space-y-4 sm:space-y-6">
                      {[
                        { title: "1. Services", content: "Profile Picasso provides personal branding, content strategy, and digital marketing services. We reserve the right to modify or discontinue any service at any time without prior notice." },
                        { title: "2. Client Responsibilities", content: "Clients are responsible for providing accurate information, timely feedback, and necessary approvals. Delays in client responses may impact project timelines and deliverables." },
                        { title: "3. Payment Terms", content: "Payment terms will be specified in individual service agreements. Late payments may result in service suspension. All fees are non-refundable unless otherwise stated in writing." },
                        { title: "4. Intellectual Property", content: "Upon full payment, clients receive ownership of custom-created content and materials. Profile Picasso retains the right to showcase work in portfolios and case studies." },
                        { title: "5. Limitation of Liability", content: "Profile Picasso's liability is limited to the amount paid for services. We are not liable for indirect, incidental, or consequential damages arising from the use of our services." }
                      ].map((item, index) => (
                        <div key={index} className="p-5 sm:p-6 rounded-xl sm:rounded-2xl bg-gradient-to-r from-blue-50/50 via-indigo-50/50 to-purple-50/50 border-2 border-blue-100 hover:border-blue-200 transition-all duration-300 group/item">
                          <h3 className="font-bold text-gray-900 mb-2 sm:mb-3 text-lg sm:text-xl">{item.title}</h3>
                          <p className="text-base sm:text-lg">{item.content}</p>
                        </div>
                      ))}
                    </div>
                  </div>
                </CardContent>
              </Card>
            </div>

            {/* Privacy Policy */}
            <div 
              ref={(el) => { sectionRefs.current[1] = el; }}
              className="transition-all duration-1000 opacity-0 translate-y-10"
            >
              <Card className="border-2 border-gray-200 hover:border-indigo-400 transition-all duration-500 hover:-translate-y-1 hover:shadow-2xl relative overflow-hidden group">
                <div className="absolute inset-0 bg-gradient-to-r from-indigo-50/0 via-purple-50/0 to-pink-50/0 group-hover:from-indigo-50/30 group-hover:via-purple-50/30 group-hover:to-pink-50/30 transition-all duration-500"></div>
                <CardContent className="p-8 sm:p-10 md:p-12 relative z-10">
                  <div className="flex items-center mb-8 sm:mb-10">
                    <div className="w-16 h-16 sm:w-20 sm:h-20 rounded-2xl bg-gradient-to-br from-indigo-500 to-purple-600 flex items-center justify-center mr-4 sm:mr-6 shadow-lg group-hover:scale-110 group-hover:rotate-6 transition-all duration-300">
                      <Lock className="h-8 w-8 sm:h-10 sm:w-10 text-white" />
                    </div>
                    <h2 className="text-3xl sm:text-4xl md:text-5xl font-black text-gray-900">
                      <span className="bg-gradient-to-r from-gray-900 via-indigo-900 to-purple-900 bg-clip-text text-transparent">
                        Privacy Policy
                      </span>
                    </h2>
                  </div>
                  <div className="space-y-4 sm:space-y-6 text-gray-700 leading-relaxed">
                    <p className="text-lg sm:text-xl font-semibold text-gray-900">Last updated: January 2025</p>
                    <p className="text-base sm:text-lg">
                      Profile Picasso is committed to protecting your privacy. This policy explains how we collect, 
                      use, and safeguard your personal information.
                    </p>
                    <div className="mt-8 space-y-4 sm:space-y-6">
                      {[
                        { title: "1. Information We Collect", content: "We collect information you provide directly, including name, email, company information, and any content or materials you share with us for service delivery." },
                        { title: "2. How We Use Your Information", content: "We use collected information to provide and improve our services, communicate with you, process payments, and comply with legal obligations. We do not sell your personal information." },
                        { title: "3. Data Security", content: "We implement industry-standard security measures to protect your information. However, no method of transmission over the internet is 100% secure." },
                        { title: "4. Third-Party Services", content: "We may use third-party services (such as analytics tools and payment processors) that have their own privacy policies. We are not responsible for their practices." },
                        { title: "5. Your Rights", content: "You have the right to access, update, or delete your personal information. Contact us to exercise these rights." }
                      ].map((item, index) => (
                        <div key={index} className="p-5 sm:p-6 rounded-xl sm:rounded-2xl bg-gradient-to-r from-indigo-50/50 via-purple-50/50 to-pink-50/50 border-2 border-indigo-100 hover:border-indigo-200 transition-all duration-300 group/item">
                          <h3 className="font-bold text-gray-900 mb-2 sm:mb-3 text-lg sm:text-xl">{item.title}</h3>
                          <p className="text-base sm:text-lg">{item.content}</p>
                        </div>
                      ))}
                    </div>
                  </div>
                </CardContent>
              </Card>
            </div>

            {/* Cookie Policy */}
            <div 
              ref={(el) => { sectionRefs.current[2] = el; }}
              className="transition-all duration-1000 opacity-0 translate-y-10"
            >
              <Card className="border-2 border-gray-200 hover:border-purple-400 transition-all duration-500 hover:-translate-y-1 hover:shadow-2xl relative overflow-hidden group">
                <div className="absolute inset-0 bg-gradient-to-r from-purple-50/0 via-pink-50/0 to-rose-50/0 group-hover:from-purple-50/30 group-hover:via-pink-50/30 group-hover:to-rose-50/30 transition-all duration-500"></div>
                <CardContent className="p-8 sm:p-10 md:p-12 relative z-10">
                  <div className="flex items-center mb-8 sm:mb-10">
                    <div className="w-16 h-16 sm:w-20 sm:h-20 rounded-2xl bg-gradient-to-br from-purple-500 to-pink-600 flex items-center justify-center mr-4 sm:mr-6 shadow-lg group-hover:scale-110 group-hover:rotate-6 transition-all duration-300">
                      <Sparkles className="h-8 w-8 sm:h-10 sm:w-10 text-white" />
                    </div>
                    <h2 className="text-3xl sm:text-4xl md:text-5xl font-black text-gray-900">
                      <span className="bg-gradient-to-r from-gray-900 via-purple-900 to-pink-900 bg-clip-text text-transparent">
                        Cookie Policy
                      </span>
                    </h2>
                  </div>
                  <div className="space-y-4 sm:space-y-6 text-gray-700 leading-relaxed">
                    <p className="text-lg sm:text-xl font-semibold text-gray-900">Last updated: January 2025</p>
                    <p className="text-base sm:text-lg">
                      Our website uses cookies to enhance user experience, analyze site traffic, and improve our services. 
                      By continuing to use our site, you consent to our use of cookies.
                    </p>
                    <div className="mt-8 space-y-4 sm:space-y-6">
                      <div className="p-5 sm:p-6 rounded-xl sm:rounded-2xl bg-gradient-to-r from-purple-50/50 via-pink-50/50 to-rose-50/50 border-2 border-purple-100 hover:border-purple-200 transition-all duration-300">
                        <h3 className="font-bold text-gray-900 mb-3 sm:mb-4 text-lg sm:text-xl">Types of Cookies We Use</h3>
                        <ul className="list-disc list-inside space-y-2 sm:space-y-3 ml-4 text-base sm:text-lg">
                          <li>Essential cookies: Required for basic site functionality</li>
                          <li>Analytics cookies: Help us understand how visitors interact with our site</li>
                          <li>Preference cookies: Remember your settings and preferences</li>
                        </ul>
                      </div>
                      <div className="p-5 sm:p-6 rounded-xl sm:rounded-2xl bg-gradient-to-r from-purple-50/50 via-pink-50/50 to-rose-50/50 border-2 border-purple-100 hover:border-purple-200 transition-all duration-300">
                        <h3 className="font-bold text-gray-900 mb-2 sm:mb-3 text-lg sm:text-xl">Managing Cookies</h3>
                        <p className="text-base sm:text-lg">
                          You can control cookies through your browser settings. Note that disabling cookies may 
                          affect website functionality.
                        </p>
                      </div>
                    </div>
                  </div>
                </CardContent>
              </Card>
            </div>
          </div>
        </div>
      </section>

      {/* Enhanced Contact Section */}
      <section className="py-16 sm:py-24 md:py-32 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-blue-50 via-indigo-50 to-purple-50 relative overflow-hidden">
        {/* Decorative background elements */}
        <div className="absolute inset-0 bg-gradient-to-r from-blue-500/5 via-purple-500/5 to-indigo-500/5"></div>
        <div className="absolute -top-20 -right-20 w-96 h-96 bg-blue-200/20 rounded-full blur-3xl"></div>
        <div className="absolute -bottom-20 -left-20 w-96 h-96 bg-purple-200/20 rounded-full blur-3xl"></div>
        
        <div className="max-w-4xl mx-auto text-center relative z-10">
          <Card className="bg-white border-2 border-gray-200 shadow-2xl relative overflow-hidden group">
            <div className="absolute inset-0 rounded-3xl sm:rounded-[2rem] p-0.5 bg-gradient-to-r from-blue-500 via-indigo-500 to-purple-500 opacity-0 group-hover:opacity-100 transition-opacity duration-500">
              <div className="w-full h-full bg-white rounded-[calc(1.5rem-2px)] sm:rounded-[calc(2rem-2px)]"></div>
            </div>
            {/* Decorative elements */}
            <div className="absolute top-0 right-0 w-64 h-64 bg-gradient-to-br from-blue-100/30 to-transparent rounded-full blur-2xl"></div>
            <div className="absolute bottom-0 left-0 w-64 h-64 bg-gradient-to-tr from-purple-100/30 to-transparent rounded-full blur-2xl"></div>
            <CardContent className="p-8 sm:p-12 md:p-16 relative z-10">
              <div className="inline-flex items-center justify-center w-16 h-16 sm:w-20 sm:h-20 rounded-2xl bg-gradient-to-br from-blue-500 to-indigo-600 mb-6 sm:mb-8 shadow-lg">
                <Shield className="h-8 w-8 sm:h-10 sm:w-10 text-white" />
              </div>
              <h2 className="text-3xl sm:text-4xl md:text-5xl font-black text-gray-900 mb-4 sm:mb-6 leading-tight">
                Questions About Our Policies?
              </h2>
              <p className="text-lg sm:text-xl md:text-2xl text-gray-600 mb-6 sm:mb-8 leading-relaxed">
                If you have any questions about our terms, privacy policy, or cookie usage, please contact us.
              </p>
              <p className="text-base sm:text-lg md:text-xl text-gray-700">
                Email: <a href="mailto:legal@profilepicasso.com" className="text-blue-600 hover:text-blue-700 font-semibold transition-colors underline decoration-2 underline-offset-4">legal@profilepicasso.com</a>
              </p>
            </CardContent>
          </Card>
        </div>
      </section>

      <ClarityCallCTA />
    </div>
  );
}
