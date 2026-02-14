"use client";

import { Mail } from 'lucide-react';

export default function ContactHeader() {
  return (
    <div className="text-center max-w-4xl mx-auto mb-16">
      {/* Badge with animation */}
      <div className="inline-flex items-center px-6 py-3 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border-2 border-blue-200/50 rounded-full mb-8 backdrop-blur-sm shadow-lg hover:scale-105 transition-all duration-500 group">
        <Mail className="h-5 w-5 text-blue-600 mr-3 group-hover:animate-bounce" />
        <span className="text-blue-700 text-sm font-semibold tracking-wide">GET IN TOUCH</span>
      </div>
      
      {/* Main Title with gradient highlight */}
      <h2 className="text-4xl sm:text-5xl md:text-6xl font-black text-gray-900 mb-6 leading-tight">
        Ready to Transform Your{' '}
        <span className="relative inline-block">
          <span className="relative z-10">Digital Brand?</span>
          <span className="absolute bottom-2 left-0 w-full h-4 bg-gradient-to-r from-blue-200 via-indigo-200 to-purple-200 -z-0 opacity-70"></span>
        </span>
      </h2>
      
      {/* Subtitle */}
      <p className="text-lg sm:text-xl text-gray-600 leading-relaxed">
        Let&apos;s discuss how we can position you as an industry authority and drive measurable business growth through strategic digital branding.
      </p>
    </div>
  );
}
