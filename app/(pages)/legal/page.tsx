"use client";

import { useState, useEffect, useRef } from 'react';
import Header from '@/app/components/Header';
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
        <div className="absolute -top-40 -right-40 w-96 h-96 bg-gradient-to-br from-blue-200/30 to-indigo-300/30 rounded-full blur-3xl animate-float"></div>
        <div className="absolute -bottom-40 -left-40 w-96 h-96 bg-gradient-to-br from-violet-200/30 to-purple-300/30 rounded-full blur-3xl animate-float" style={{ animationDelay: '2s' }}></div>
        <div className="absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2 w-[500px] h-[500px] bg-gradient-to-br from-emerald-200/20 to-teal-300/20 rounded-full blur-3xl animate-breathe"></div>
      </div>

      <Header />
      
      {/* Enhanced Hero Section */}
      <section className="relative pt-32 pb-20 px-4 sm:px-6 lg:px-8">
        <div className="max-w-4xl mx-auto relative z-10">
          <div className={`text-center mb-12 transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`}>
            <div className="inline-flex items-center px-6 py-3 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border border-blue-100 rounded-full mb-6 backdrop-blur-sm shadow-sm">
              <Shield className="h-5 w-5 text-blue-600 mr-2 animate-pulse" />
              <span className="text-blue-700 text-sm font-semibold tracking-wider">LEGAL INFORMATION</span>
            </div>
            <h1 className="text-4xl sm:text-5xl md:text-6xl font-black text-gray-900 mb-6">
              Legal <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">Terms & Policies</span>
            </h1>
            <p className="text-xl text-gray-600 max-w-3xl mx-auto leading-relaxed">
              Important information about our terms of service, privacy policy, and how we protect your data.
            </p>
          </div>
        </div>
      </section>

      {/* Enhanced Legal Sections */}
      <section className="py-20 px-4 sm:px-6 lg:px-8 bg-white relative">
        <div className="max-w-4xl mx-auto">
          <div className="space-y-12">
            {/* Terms of Service */}
            <div 
              ref={(el) => { sectionRefs.current[0] = el; }}
              className="transition-all duration-1000 opacity-0 translate-y-10"
            >
              <Card className="border-gray-200 hover:border-blue-300 transition-all duration-500 hover:-translate-y-2 hover:shadow-xl">
                <CardContent className="p-8">
                  <div className="flex items-center mb-6">
                    <div className="w-16 h-16 rounded-2xl bg-gradient-to-br from-blue-500 to-indigo-600 flex items-center justify-center mr-4 shadow-lg">
                      <FileText className="h-8 w-8 text-white" />
                    </div>
                    <h2 className="text-3xl font-black text-gray-900">Terms of Service</h2>
                  </div>
                  <div className="space-y-4 text-gray-700 leading-relaxed">
                    <p className="text-lg font-semibold text-gray-900">Last updated: January 2025</p>
                    <p>
                      By accessing and using Profile Picasso's services, you agree to be bound by these Terms of Service. 
                      Please read them carefully.
                    </p>
                    <div className="mt-6 space-y-6">
                      {[
                        { title: "1. Services", content: "Profile Picasso provides personal branding, content strategy, and digital marketing services. We reserve the right to modify or discontinue any service at any time without prior notice." },
                        { title: "2. Client Responsibilities", content: "Clients are responsible for providing accurate information, timely feedback, and necessary approvals. Delays in client responses may impact project timelines and deliverables." },
                        { title: "3. Payment Terms", content: "Payment terms will be specified in individual service agreements. Late payments may result in service suspension. All fees are non-refundable unless otherwise stated in writing." },
                        { title: "4. Intellectual Property", content: "Upon full payment, clients receive ownership of custom-created content and materials. Profile Picasso retains the right to showcase work in portfolios and case studies." },
                        { title: "5. Limitation of Liability", content: "Profile Picasso's liability is limited to the amount paid for services. We are not liable for indirect, incidental, or consequential damages arising from the use of our services." }
                      ].map((item, index) => (
                        <div key={index} className="p-4 rounded-xl bg-gradient-to-r from-blue-50/50 to-indigo-50/50 border border-blue-100">
                          <h3 className="font-bold text-gray-900 mb-2">{item.title}</h3>
                          <p>{item.content}</p>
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
              <Card className="border-gray-200 hover:border-blue-300 transition-all duration-500 hover:-translate-y-2 hover:shadow-xl">
                <CardContent className="p-8">
                  <div className="flex items-center mb-6">
                    <div className="w-16 h-16 rounded-2xl bg-gradient-to-br from-indigo-500 to-purple-600 flex items-center justify-center mr-4 shadow-lg">
                      <Lock className="h-8 w-8 text-white" />
                    </div>
                    <h2 className="text-3xl font-black text-gray-900">Privacy Policy</h2>
                  </div>
                  <div className="space-y-4 text-gray-700 leading-relaxed">
                    <p className="text-lg font-semibold text-gray-900">Last updated: January 2025</p>
                    <p>
                      Profile Picasso is committed to protecting your privacy. This policy explains how we collect, 
                      use, and safeguard your personal information.
                    </p>
                    <div className="mt-6 space-y-6">
                      {[
                        { title: "1. Information We Collect", content: "We collect information you provide directly, including name, email, company information, and any content or materials you share with us for service delivery." },
                        { title: "2. How We Use Your Information", content: "We use collected information to provide and improve our services, communicate with you, process payments, and comply with legal obligations. We do not sell your personal information." },
                        { title: "3. Data Security", content: "We implement industry-standard security measures to protect your information. However, no method of transmission over the internet is 100% secure." },
                        { title: "4. Third-Party Services", content: "We may use third-party services (such as analytics tools and payment processors) that have their own privacy policies. We are not responsible for their practices." },
                        { title: "5. Your Rights", content: "You have the right to access, update, or delete your personal information. Contact us to exercise these rights." }
                      ].map((item, index) => (
                        <div key={index} className="p-4 rounded-xl bg-gradient-to-r from-indigo-50/50 to-purple-50/50 border border-indigo-100">
                          <h3 className="font-bold text-gray-900 mb-2">{item.title}</h3>
                          <p>{item.content}</p>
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
              <Card className="border-gray-200 hover:border-blue-300 transition-all duration-500 hover:-translate-y-2 hover:shadow-xl">
                <CardContent className="p-8">
                  <div className="flex items-center mb-6">
                    <div className="w-16 h-16 rounded-2xl bg-gradient-to-br from-purple-500 to-pink-600 flex items-center justify-center mr-4 shadow-lg">
                      <Sparkles className="h-8 w-8 text-white" />
                    </div>
                    <h2 className="text-3xl font-black text-gray-900">Cookie Policy</h2>
                  </div>
                  <div className="space-y-4 text-gray-700 leading-relaxed">
                    <p className="text-lg font-semibold text-gray-900">Last updated: January 2025</p>
                    <p>
                      Our website uses cookies to enhance user experience, analyze site traffic, and improve our services. 
                      By continuing to use our site, you consent to our use of cookies.
                    </p>
                    <div className="mt-6 space-y-6">
                      <div className="p-4 rounded-xl bg-gradient-to-r from-purple-50/50 to-pink-50/50 border border-purple-100">
                        <h3 className="font-bold text-gray-900 mb-3">Types of Cookies We Use</h3>
                        <ul className="list-disc list-inside space-y-2 ml-4">
                          <li>Essential cookies: Required for basic site functionality</li>
                          <li>Analytics cookies: Help us understand how visitors interact with our site</li>
                          <li>Preference cookies: Remember your settings and preferences</li>
                        </ul>
                      </div>
                      <div className="p-4 rounded-xl bg-gradient-to-r from-purple-50/50 to-pink-50/50 border border-purple-100">
                        <h3 className="font-bold text-gray-900 mb-2">Managing Cookies</h3>
                        <p>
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
      <section className="py-20 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-blue-50 to-indigo-50 relative">
        <div className="absolute inset-0 bg-gradient-to-r from-blue-500/5 via-purple-500/5 to-indigo-500/5"></div>
        <div className="max-w-4xl mx-auto text-center relative z-10">
          <Card className="bg-white border-gray-200 shadow-2xl relative overflow-hidden group">
            <div className="absolute inset-0 rounded-3xl p-0.5 bg-gradient-to-r from-blue-500 via-indigo-500 to-purple-500 opacity-0 group-hover:opacity-100 transition-opacity duration-500">
              <div className="w-full h-full bg-white rounded-[23px]"></div>
            </div>
            <CardContent className="p-12 relative z-10">
              <h2 className="text-3xl font-black text-gray-900 mb-4">
                Questions About Our Policies?
              </h2>
              <p className="text-xl text-gray-600 mb-8">
                If you have any questions about our terms, privacy policy, or cookie usage, please contact us.
              </p>
              <p className="text-lg text-gray-700">
                Email: <a href="mailto:legal@profilepicasso.com" className="text-blue-600 hover:text-blue-700 font-semibold transition-colors">legal@profilepicasso.com</a>
              </p>
            </CardContent>
          </Card>
        </div>
      </section>
    </div>
  );
}
