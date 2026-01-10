"use client";

import Link from 'next/link';
import { Linkedin, Twitter, Instagram, Sparkles, Mail, Phone, MapPin, ArrowRight } from 'lucide-react';

export default function Footer() {
  return (
    <footer className="bg-gradient-to-br from-gray-900 via-slate-900 to-black text-white py-16 sm:py-20 md:py-24 px-4 sm:px-6 lg:px-8 relative overflow-hidden border-t border-gray-800">
      {/* Animated background elements */}
      <div className="absolute inset-0 bg-gradient-to-r from-blue-900/10 via-indigo-900/10 to-purple-900/10"></div>
      <div className="absolute top-0 left-0 w-full h-1 bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600"></div>
      
      {/* Floating particles */}
      <div className="absolute top-20 right-20 w-2 h-2 bg-blue-400/20 rounded-full animate-float hidden lg:block"></div>
      <div className="absolute bottom-32 left-32 w-3 h-3 bg-purple-400/20 rounded-full animate-float hidden lg:block" style={{ animationDelay: '2s' }}></div>
      <div className="absolute top-1/2 left-1/4 w-2 h-2 bg-indigo-400/20 rounded-full animate-float hidden lg:block" style={{ animationDelay: '4s' }}></div>
      
      <div className="max-w-7xl mx-auto relative z-10">
        {/* Main Footer Content */}
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-8 sm:gap-10 lg:gap-12 mb-12 sm:mb-16">
          {/* Brand Section */}
          <div className="sm:col-span-2 lg:col-span-2">
            <div className="flex items-center mb-6 sm:mb-8">
              <div className="w-12 h-12 sm:w-14 sm:h-14 bg-gradient-to-br from-blue-600 via-indigo-600 to-purple-700 rounded-2xl flex items-center justify-center mr-3 sm:mr-4 hover:scale-110 hover:rotate-3 transition-all duration-500 flex-shrink-0 shadow-xl group">
                <Sparkles className="h-6 w-6 sm:h-7 sm:w-7 text-white animate-pulse group-hover:animate-none" />
                <div className="absolute -inset-1 bg-gradient-to-r from-blue-600/20 to-indigo-600/20 rounded-2xl blur opacity-0 group-hover:opacity-100 transition-opacity duration-500"></div>
              </div>
              <span className="text-2xl sm:text-3xl font-black bg-gradient-to-r from-blue-400 via-indigo-400 to-purple-400 bg-clip-text text-transparent">
                Profile Picasso
              </span>
            </div>
            <p className="text-gray-400 leading-relaxed text-base sm:text-lg mb-6 sm:mb-8 max-w-md">
              Transforming leaders into digital brands through strategic storytelling and data-driven results.
            </p>
            
            {/* Contact Information */}
            <div className="space-y-4 mb-6 sm:mb-8">
              <a href="mailto:hello@profilepicasso.com" className="flex items-center text-gray-400 hover:text-blue-400 transition-colors duration-300 group">
                <div className="w-10 h-10 bg-gray-800 rounded-xl flex items-center justify-center mr-3 group-hover:bg-gradient-to-r group-hover:from-blue-600 group-hover:to-indigo-600 transition-all duration-300 flex-shrink-0">
                  <Mail className="h-5 w-5 text-gray-400 group-hover:text-white transition-colors duration-300" />
                </div>
                <span className="text-sm sm:text-base">hello@profilepicasso.com</span>
              </a>
              
              <a href="tel:+15551234567" className="flex items-center text-gray-400 hover:text-blue-400 transition-colors duration-300 group">
                <div className="w-10 h-10 bg-gray-800 rounded-xl flex items-center justify-center mr-3 group-hover:bg-gradient-to-r group-hover:from-indigo-600 group-hover:to-purple-600 transition-all duration-300 flex-shrink-0">
                  <Phone className="h-5 w-5 text-gray-400 group-hover:text-white transition-colors duration-300" />
                </div>
                <span className="text-sm sm:text-base">+1 (555) 123-4567</span>
              </a>
              
              <div className="flex items-start text-gray-400 group">
                <div className="w-10 h-10 bg-gray-800 rounded-xl flex items-center justify-center mr-3 group-hover:bg-gradient-to-r group-hover:from-purple-600 group-hover:to-pink-600 transition-all duration-300 flex-shrink-0">
                  <MapPin className="h-5 w-5 text-gray-400 group-hover:text-white transition-colors duration-300" />
                </div>
                <span className="text-sm sm:text-base pt-2">New York, NY</span>
              </div>
            </div>
            
            {/* Social Media */}
            <div className="flex flex-wrap gap-3 sm:gap-4">
              {[
                { Icon: Linkedin, href: "#", label: "LinkedIn" },
                { Icon: Twitter, href: "#", label: "Twitter" },
                { Icon: Instagram, href: "#", label: "Instagram" }
              ].map(({ Icon, href, label }, index) => (
                <a
                  key={index}
                  href={href}
                  aria-label={label}
                  className="w-12 h-12 bg-gray-800 hover:bg-gradient-to-r hover:from-blue-600 hover:to-indigo-600 rounded-xl flex items-center justify-center hover:scale-110 hover:rotate-6 transition-all duration-300 cursor-pointer group shadow-lg hover:shadow-xl"
                >
                  <Icon className="h-5 w-5 sm:h-6 sm:w-6 text-gray-400 group-hover:text-white transition-colors duration-300" />
                </a>
              ))}
            </div>
          </div>

          {/* Services Section */}
          <div>
            <h4 className="font-black mb-6 text-lg sm:text-xl text-white flex items-center">
              <span className="bg-gradient-to-r from-blue-400 to-indigo-400 bg-clip-text text-transparent">
                Services
              </span>
            </h4>
            <ul className="space-y-3 sm:space-y-4">
              <li>
                <Link 
                  href="/services"
                  className="text-gray-400 hover:text-blue-400 transition-all duration-300 cursor-pointer text-sm sm:text-base flex items-center group"
                >
                  <ArrowRight className="h-3 w-3 mr-2 opacity-0 group-hover:opacity-100 group-hover:translate-x-1 transition-all duration-300" />
                  <span className="group-hover:translate-x-4 transition-transform duration-300">All Services</span>
                </Link>
              </li>
              <li>
                <Link 
                  href="/services/thought-leadership-personal-brand-building"
                  className="text-gray-400 hover:text-blue-400 transition-all duration-300 cursor-pointer text-sm sm:text-base flex items-center group"
                >
                  <ArrowRight className="h-3 w-3 mr-2 opacity-0 group-hover:opacity-100 group-hover:translate-x-1 transition-all duration-300" />
                  <span className="group-hover:translate-x-4 transition-transform duration-300">Thought Leadership</span>
                </Link>
              </li>
              <li>
                <Link 
                  href="/services/lead-generation-database-creation"
                  className="text-gray-400 hover:text-blue-400 transition-all duration-300 cursor-pointer text-sm sm:text-base flex items-center group"
                >
                  <ArrowRight className="h-3 w-3 mr-2 opacity-0 group-hover:opacity-100 group-hover:translate-x-1 transition-all duration-300" />
                  <span className="group-hover:translate-x-4 transition-transform duration-300">Lead Generation</span>
                </Link>
              </li>
              <li>
                <Link 
                  href="/services/personal-website-building"
                  className="text-gray-400 hover:text-blue-400 transition-all duration-300 cursor-pointer text-sm sm:text-base flex items-center group"
                >
                  <ArrowRight className="h-3 w-3 mr-2 opacity-0 group-hover:opacity-100 group-hover:translate-x-1 transition-all duration-300" />
                  <span className="group-hover:translate-x-4 transition-transform duration-300">Website Building</span>
                </Link>
              </li>
              <li>
                <Link 
                  href="/services/podcast-video-creation-editing"
                  className="text-gray-400 hover:text-blue-400 transition-all duration-300 cursor-pointer text-sm sm:text-base flex items-center group"
                >
                  <ArrowRight className="h-3 w-3 mr-2 opacity-0 group-hover:opacity-100 group-hover:translate-x-1 transition-all duration-300" />
                  <span className="group-hover:translate-x-4 transition-transform duration-300">Video & Podcast</span>
                </Link>
              </li>
              <li>
                <Link 
                  href="/services/blog-article-writing-newsletter"
                  className="text-gray-400 hover:text-blue-400 transition-all duration-300 cursor-pointer text-sm sm:text-base flex items-center group"
                >
                  <ArrowRight className="h-3 w-3 mr-2 opacity-0 group-hover:opacity-100 group-hover:translate-x-1 transition-all duration-300" />
                  <span className="group-hover:translate-x-4 transition-transform duration-300">Blog & Newsletter</span>
                </Link>
              </li>
            </ul>
          </div>

          {/* Company Section */}
          <div>
            <h4 className="font-black mb-6 text-lg sm:text-xl text-white flex items-center">
              <span className="bg-gradient-to-r from-indigo-400 to-purple-400 bg-clip-text text-transparent">
                Company
              </span>
            </h4>
            <ul className="space-y-3 sm:space-y-4">
              <li>
                <Link 
                  href="/about"
                  className="text-gray-400 hover:text-blue-400 transition-all duration-300 cursor-pointer text-sm sm:text-base flex items-center group"
                >
                  <ArrowRight className="h-3 w-3 mr-2 opacity-0 group-hover:opacity-100 group-hover:translate-x-1 transition-all duration-300" />
                  <span className="group-hover:translate-x-4 transition-transform duration-300">About Us</span>
                </Link>
              </li>
              <li>
                <Link 
                  href="/about/founder"
                  className="text-gray-400 hover:text-blue-400 transition-all duration-300 cursor-pointer text-sm sm:text-base flex items-center group"
                >
                  <ArrowRight className="h-3 w-3 mr-2 opacity-0 group-hover:opacity-100 group-hover:translate-x-1 transition-all duration-300" />
                  <span className="group-hover:translate-x-4 transition-transform duration-300">Meet the Founder</span>
                </Link>
              </li>
              <li>
                <Link 
                  href="/case-studies"
                  className="text-gray-400 hover:text-blue-400 transition-all duration-300 cursor-pointer text-sm sm:text-base flex items-center group"
                >
                  <ArrowRight className="h-3 w-3 mr-2 opacity-0 group-hover:opacity-100 group-hover:translate-x-1 transition-all duration-300" />
                  <span className="group-hover:translate-x-4 transition-transform duration-300">Case Studies</span>
                </Link>
              </li>
              <li>
                <Link 
                  href="/blog"
                  className="text-gray-400 hover:text-blue-400 transition-all duration-300 cursor-pointer text-sm sm:text-base flex items-center group"
                >
                  <ArrowRight className="h-3 w-3 mr-2 opacity-0 group-hover:opacity-100 group-hover:translate-x-1 transition-all duration-300" />
                  <span className="group-hover:translate-x-4 transition-transform duration-300">Blog</span>
                </Link>
              </li>
              <li>
                <Link 
                  href="/legal"
                  className="text-gray-400 hover:text-blue-400 transition-all duration-300 cursor-pointer text-sm sm:text-base flex items-center group"
                >
                  <ArrowRight className="h-3 w-3 mr-2 opacity-0 group-hover:opacity-100 group-hover:translate-x-1 transition-all duration-300" />
                  <span className="group-hover:translate-x-4 transition-transform duration-300">Legal</span>
                </Link>
              </li>
            </ul>
          </div>

          {/* Connect Section */}
          <div>
            <h4 className="font-black mb-6 text-lg sm:text-xl text-white flex items-center">
              <span className="bg-gradient-to-r from-purple-400 to-pink-400 bg-clip-text text-transparent">
                Connect
              </span>
            </h4>
            <ul className="space-y-3 sm:space-y-4">
              <li>
                <Link 
                  href="/contact"
                  className="text-gray-400 hover:text-blue-400 transition-all duration-300 cursor-pointer text-sm sm:text-base flex items-center group font-semibold"
                >
                  <ArrowRight className="h-3 w-3 mr-2 opacity-0 group-hover:opacity-100 group-hover:translate-x-1 transition-all duration-300" />
                  <span className="group-hover:translate-x-4 transition-transform duration-300">Contact Us</span>
                </Link>
              </li>
              <li>
                <a 
                  href="mailto:hello@profilepicasso.com"
                  className="text-gray-400 hover:text-blue-400 transition-all duration-300 cursor-pointer text-sm sm:text-base flex items-center group"
                >
                  <ArrowRight className="h-3 w-3 mr-2 opacity-0 group-hover:opacity-100 group-hover:translate-x-1 transition-all duration-300" />
                  <span className="group-hover:translate-x-4 transition-transform duration-300">Email Us</span>
                </a>
              </li>
              <li>
                <a 
                  href="tel:+15551234567"
                  className="text-gray-400 hover:text-blue-400 transition-all duration-300 cursor-pointer text-sm sm:text-base flex items-center group"
                >
                  <ArrowRight className="h-3 w-3 mr-2 opacity-0 group-hover:opacity-100 group-hover:translate-x-1 transition-all duration-300" />
                  <span className="group-hover:translate-x-4 transition-transform duration-300">Call Us</span>
                </a>
              </li>
              <li>
                <a 
                  href="#"
                  className="text-gray-400 hover:text-blue-400 transition-all duration-300 cursor-pointer text-sm sm:text-base flex items-center group"
                >
                  <ArrowRight className="h-3 w-3 mr-2 opacity-0 group-hover:opacity-100 group-hover:translate-x-1 transition-all duration-300" />
                  <span className="group-hover:translate-x-4 transition-transform duration-300">Newsletter</span>
                </a>
              </li>
            </ul>
          </div>
        </div>

        {/* Bottom Bar */}
        <div className="border-t border-gray-800 pt-8 sm:pt-12 mt-12 sm:mt-16">
          <div className="flex flex-col items-center gap-4 sm:gap-6">
            {/* Copyright and Developer Credit */}
            <div className="flex flex-col sm:flex-row items-center justify-center gap-2 sm:gap-3 text-center">
              <p className="text-gray-400 text-sm sm:text-base">
                &copy; {new Date().getFullYear()} profilepicasso.com All rights reserved.
              </p>
              <span className="text-gray-600 hidden sm:inline">|</span>
              <a 
                href="https://www.warpvision.in" 
                target="_blank" 
                rel="noopener noreferrer"
                className="text-gray-400 hover:text-blue-400 transition-colors duration-300 text-sm sm:text-base"
              >
                Developed by Warp Vision
              </a>
            </div>
            
            {/* Legal Links */}
            <div className="flex flex-wrap items-center justify-center gap-2 sm:gap-3 text-center">
              <Link 
                href="/legal" 
                className="text-gray-400 hover:text-blue-400 transition-colors duration-300 text-sm sm:text-base"
              >
                Privacy Policy
              </Link>
              <span className="text-gray-600">|</span>
              <Link 
                href="/legal" 
                className="text-gray-400 hover:text-blue-400 transition-colors duration-300 text-sm sm:text-base"
              >
                Terms of Service
              </Link>
              <span className="text-gray-600">|</span>
              <Link 
                href="/legal" 
                className="text-gray-400 hover:text-blue-400 transition-colors duration-300 text-sm sm:text-base"
              >
                Cookie Policy
              </Link>
            </div>
          </div>
        </div>
      </div>
    </footer>
  );
}
