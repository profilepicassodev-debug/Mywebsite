"use client";

import { useState, useEffect } from 'react';
import Link from 'next/link';
import Image from 'next/image';
import { ArrowRight, TrendingUp } from 'lucide-react';

const navItems = [
  { name: 'Home', href: '/' },
  { name: 'Services', href: '/services' },
  { name: 'About', href: '/about' },
  { name: 'Case Studies', href: '/case-studies' },
  { name: 'Blog', href: '/blog' },
  { name: 'Contact', href: '/contact' },
];

export default function Header() {
  const [isScrolled, setIsScrolled] = useState(false);
  const [isMobileMenuOpen, setIsMobileMenuOpen] = useState(false);

  useEffect(() => {
    const handleScroll = () => {
      setIsScrolled(window.scrollY > 10);
    };

    window.addEventListener('scroll', handleScroll);
    return () => window.removeEventListener('scroll', handleScroll);
  }, []);

  const handleNavClick = (e: React.MouseEvent<HTMLAnchorElement>, href: string) => {
    if (href.startsWith('#')) {
      e.preventDefault();
      setIsMobileMenuOpen(false);
      document.querySelector(href)?.scrollIntoView({ behavior: 'smooth' });
    } else {
      setIsMobileMenuOpen(false);
    }
  };

  return (
    <>
      <header 
        className={`fixed top-0 w-full max-w-full z-50 transition-all duration-500 overflow-x-hidden ${
          isScrolled 
            ? 'bg-white/95 backdrop-blur-2xl shadow-md border-b border-gray-200/50 py-2' 
            : 'bg-white/90 backdrop-blur-2xl border-b border-transparent py-2.5'
        }`}
      >
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative">
          <div className="flex items-center justify-between h-16 md:h-18">
            {/* Logo - always left aligned */}
            <div className="flex-shrink-0 z-10 max-w-[180px] sm:max-w-[200px] md:max-w-[220px]">
              <Link href="/" className="flex items-center group" aria-label="Profile Picasso">
                <div className="relative w-full">
                  <Image 
                    src="/Profile_picasso black.png" 
                    alt="Profile Picasso Logo" 
                    width={200} 
                    height={60}
                    className="h-12 sm:h-14 md:h-16 lg:h-18 w-full object-contain group-hover:scale-105 transition-transform duration-300"
                    priority
                  />
                </div>
              </Link>
            </div>

            {/* Desktop Navigation - centered */}
            <nav className="hidden md:flex items-center justify-center flex-1">
              <div className="flex items-center gap-6 lg:gap-8 xl:gap-10">
                {navItems.map((item) => (
                  <Link
                    key={item.href}
                    href={item.href}
                    onClick={(e) => handleNavClick(e, item.href)}
                    className="text-gray-700 hover:text-blue-600 transition-all duration-300 relative group font-medium text-sm lg:text-base whitespace-nowrap"
                    aria-label={`Navigate to ${item.name}`}
                  >
                    {item.name}
                    <span className="absolute -bottom-1 left-0 w-0 h-0.5 bg-gradient-to-r from-blue-600 to-indigo-600 group-hover:w-full transition-all duration-300 rounded-full"></span>
                  </Link>
                ))}
              </div>
            </nav>

            {/* 3D Button with Growth Icon */}
            <div className="hidden md:flex items-center flex-shrink-0">
              <div className="relative group">
                {/* 3D shadow effect */}
                <div className="absolute inset-0 bg-gray-800 rounded-lg translate-y-0.5 group-hover:translate-y-1 transition-transform duration-300"></div>
                
                {/* Main button */}
                <Link 
                  href="https://calendly.com/yatharth-profilepicasso" 
                  target="_blank"
                  rel="noopener noreferrer"
                  className="relative flex items-center bg-gray-900 text-white font-semibold text-sm lg:text-base px-4 lg:px-5 py-2 rounded-lg 
                            border border-gray-800 hover:border-gray-700
                            transform transition-all duration-300 hover:-translate-y-0.5 active:translate-y-0
                            shadow-md hover:shadow-lg active:shadow-sm whitespace-nowrap"
                >
                  <span className="mr-1.5">Get Started</span>
                  <TrendingUp className="h-4 w-4 text-yellow-400 transition-transform duration-300 group-hover:scale-110" />
                </Link>
              </div>
            </div>

            {/* Mobile menu button */}
            <div className="md:hidden flex-shrink-0 ml-2">
              <button
                onClick={() => setIsMobileMenuOpen(!isMobileMenuOpen)}
                aria-label={isMobileMenuOpen ? 'Close menu' : 'Open menu'}
                className="relative w-10 h-10 rounded-xl bg-white/80 backdrop-blur-md border border-gray-200/50 shadow-lg hover:shadow-xl transition-all duration-300 hover:scale-110 active:scale-95 flex items-center justify-center group overflow-hidden"
              >
                {/* Glassmorphism background effect */}
                <div className="absolute inset-0 bg-gradient-to-br from-blue-50/50 via-indigo-50/30 to-purple-50/50 opacity-0 group-hover:opacity-100 transition-opacity duration-300 rounded-xl"></div>
                
                {/* Animated hamburger lines */}
                <div className="relative w-5 h-5 z-10">
                  <span className={`absolute top-0 left-0 w-5 h-0.5 bg-gradient-to-r from-gray-700 to-gray-600 rounded-full transition-all duration-500 ease-in-out ${
                    isMobileMenuOpen ? 'rotate-45 translate-y-2 bg-gradient-to-r from-blue-600 to-indigo-600' : ''
                  }`}></span>
                  <span className={`absolute top-2 left-0 w-5 h-0.5 bg-gradient-to-r from-gray-700 to-gray-600 rounded-full transition-all duration-300 ease-in-out ${
                    isMobileMenuOpen ? 'opacity-0 scale-0' : 'opacity-100 scale-100'
                  }`}></span>
                  <span className={`absolute top-4 left-0 w-5 h-0.5 bg-gradient-to-r from-gray-700 to-gray-600 rounded-full transition-all duration-500 ease-in-out ${
                    isMobileMenuOpen ? '-rotate-45 -translate-y-2 bg-gradient-to-r from-blue-600 to-indigo-600' : ''
                  }`}></span>
                </div>
                
                {/* Ripple effect */}
                <span className="absolute inset-0 rounded-xl bg-blue-500/20 scale-0 group-active:scale-100 transition-transform duration-300"></span>
              </button>
            </div>
          </div>
        </div>
      </header>

      {/* Enhanced Mobile menu with Glassmorphism - Outside header to avoid overflow issues */}
      {isMobileMenuOpen && (
        <>
          {/* Backdrop overlay */}
          <div 
            className="md:hidden fixed inset-0 top-16 bg-black/30 backdrop-blur-sm z-[100]"
            onClick={() => setIsMobileMenuOpen(false)}
          ></div>
          
          {/* Glassmorphism menu panel */}
          <div 
            className="md:hidden fixed top-16 left-0 right-0 bg-white border-b border-gray-200/50 shadow-2xl z-[101]"
            onClick={(e) => e.stopPropagation()}
            style={{
              maxHeight: 'calc(100vh - 4rem)',
              overflowY: 'auto'
            }}
          >
            <div className="px-4 pt-6 pb-8 space-y-3 bg-white">
              {navItems.map((item, index) => (
                <Link
                  key={item.href}
                  href={item.href}
                  onClick={(e) => handleNavClick(e, item.href)}
                  className="block px-5 py-4 rounded-2xl text-base font-semibold text-gray-800 hover:text-blue-600 transition-all duration-500 transform hover:translate-x-2 hover:scale-105 active:scale-95 relative overflow-hidden group bg-white shadow-sm border border-gray-100"
                  aria-label={`Navigate to ${item.name}`}
                >
                  {/* Glassmorphism background */}
                  <div className="absolute inset-0 bg-gradient-to-r from-blue-50/0 via-blue-50/40 to-indigo-50/0 backdrop-blur-sm rounded-2xl transform -translate-x-full group-hover:translate-x-0 transition-transform duration-700 border border-blue-100/0 group-hover:border-blue-200/50"></div>
                  
                  {/* Highlight border on hover */}
                  <div className="absolute inset-0 rounded-2xl border-2 border-transparent group-hover:border-blue-300/30 transition-all duration-500 shadow-lg group-hover:shadow-blue-200/20"></div>
                  
                  {/* Content */}
                  <span className="flex items-center relative z-10">
                    {/* Animated dot indicator */}
                    <span className="w-3 h-3 rounded-full bg-gradient-to-r from-blue-600 to-indigo-600 mr-4 shadow-lg relative">
                      <span className="absolute inset-0 rounded-full bg-blue-400 animate-ping opacity-75"></span>
                    </span>
                    
                    {/* Text with underline animation */}
                    <span className="relative flex-1 font-bold text-gray-800">
                      {item.name}
                      <span className="absolute -bottom-1 left-0 w-0 h-1 bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 rounded-full group-hover:w-full transition-all duration-700 shadow-lg"></span>
                    </span>
                    
                    {/* Arrow icon with zoom */}
                    <ArrowRight className="h-5 w-5 text-gray-400 group-hover:text-blue-600 transition-all duration-500 group-hover:translate-x-2 group-hover:scale-125" />
                  </span>
                  
                  {/* Shimmer effect */}
                  <div className="absolute inset-0 bg-gradient-to-r from-transparent via-white/30 to-transparent transform -translate-x-full group-hover:translate-x-full transition-transform duration-1000 rounded-2xl"></div>
                </Link>
              ))}
              
              {/* CTA Button with 3D effect matching website */}
              <div className="pt-6 mt-6 border-t border-gray-200/50">
                <div className="relative group">
                  {/* 3D shadow effect */}
                  <div className="absolute inset-0 bg-gray-800 rounded-xl translate-y-1 group-hover:translate-y-1.5 transition-transform duration-300 opacity-50"></div>
                  
                  {/* Main button */}
                  <Link 
                    href="https://calendly.com/yatharth-profilepicasso" 
                    target="_blank"
                    rel="noopener noreferrer"
                    className="relative flex items-center justify-center bg-gray-900 text-white font-bold py-4 px-6 rounded-xl border border-gray-800 hover:border-gray-700 transform transition-all duration-300 hover:-translate-y-0.5 active:translate-y-0 shadow-lg hover:shadow-xl active:shadow-md w-full z-10"
                  >
                    <span className="mr-2">Get Started</span>
                    <TrendingUp className="h-5 w-5 text-yellow-400 transition-transform duration-300 group-hover:scale-110 group-hover:rotate-12" />
                    
                    {/* Shimmer effect */}
                    <span className="absolute inset-0 bg-gradient-to-r from-transparent via-white/20 to-transparent transform -translate-x-full group-hover:translate-x-full transition-transform duration-1000 rounded-xl"></span>
                  </Link>
                </div>
              </div>
            </div>
          </div>
        </>
      )}
    </>
  );
}
