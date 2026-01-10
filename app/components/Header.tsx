"use client";

import { useState, useEffect } from 'react';
import Link from 'next/link';
import { ArrowRight, Sparkles, Menu, X, TrendingUp } from 'lucide-react';
import { Button } from '@/components/ui/button';

const navItems = [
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
      // Let the link navigate normally
    }
  };

  return (
    <header 
      className={`fixed top-0 w-full z-50 transition-all duration-500 ${
        isScrolled 
          ? 'bg-white/95 backdrop-blur-2xl shadow-lg border-b border-gray-200/50 py-1' 
          : 'bg-white/90 backdrop-blur-2xl border-b border-transparent py-1.5'
      }`}
    >
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative">
        <div className="flex items-center justify-between h-12 md:h-14">
          {/* Logo - always left aligned */}
          <div className="flex-shrink-0 z-10">
            <Link href="/" className="flex items-center group" aria-label="Profile Picasso">
              <div className="relative">
                <div className="w-8 h-8 sm:w-9 sm:h-9 md:w-10 md:h-10 bg-gradient-to-br from-blue-600 via-indigo-600 to-purple-700 rounded-xl sm:rounded-2xl flex items-center justify-center mr-2 sm:mr-3 group-hover:scale-110 group-hover:rotate-3 transition-all duration-500 shadow-xl">
                  <Sparkles className="h-4 w-4 sm:h-4 sm:w-4 md:h-5 md:w-5 text-white animate-pulse" />
                </div>
                <div className="absolute -inset-1 bg-gradient-to-r from-blue-600/20 to-indigo-600/20 rounded-xl sm:rounded-2xl blur opacity-0 group-hover:opacity-100 transition-opacity duration-500"></div>
              </div>
              <span className="text-base sm:text-lg md:text-xl lg:text-2xl font-black bg-gradient-to-r from-gray-900 via-blue-900 to-indigo-900 bg-clip-text text-transparent group-hover:scale-105 transition-transform duration-300 break-words">
                Profile Picasso
              </span>
            </Link>
          </div>

          {/* Desktop Navigation - centered */}
          <nav className="hidden md:flex items-center justify-center flex-1 px-4">
            <div className="flex items-center space-x-6 lg:space-x-8">
              {navItems.map((item) => (
                <Link
                  key={item.href}
                  href={item.href}
                  onClick={(e) => handleNavClick(e, item.href)}
                  className="text-gray-700 hover:text-blue-600 transition-all duration-300 hover:scale-105 relative group font-semibold text-sm lg:text-base px-2 lg:px-3 py-2 whitespace-nowrap"
                  aria-label={`Navigate to ${item.name}`}
                >
                  {item.name}
                  <span className="absolute -bottom-1 left-1/2 transform -translate-x-1/2 w-0 h-0.5 bg-gradient-to-r from-blue-600 to-indigo-600 group-hover:w-4/5 transition-all duration-300 rounded-full"></span>
                </Link>
              ))}
            </div>
          </nav>

          {/* 3D Button with Growth Icon */}
          <div className="hidden md:flex items-center flex-shrink-0">
            <div className="relative group">
              {/* 3D shadow effect */}
              <div className="absolute inset-0 bg-gray-800 rounded-lg translate-y-1 group-hover:translate-y-1.5 transition-transform duration-300"></div>
              
              {/* Main button */}
              <Link 
                href="/contact" 
                className="relative flex items-center bg-gray-900 text-white font-semibold text-sm lg:text-base px-4 lg:px-6 py-2 lg:py-2.5 rounded-lg 
                          border border-gray-800 hover:border-gray-700
                          transform transition-all duration-300 hover:-translate-y-0.5 active:translate-y-0
                          shadow-md hover:shadow-lg active:shadow-sm whitespace-nowrap"
              >
                <span className="mr-2">Get Started</span>
                <TrendingUp className="h-4 w-4 lg:h-5 lg:w-5 text-yellow-400 transition-transform duration-300 group-hover:scale-110" />
              </Link>
            </div>
          </div>

          {/* Mobile menu button */}
          <div className="md:hidden flex-shrink-0 ml-2">
            <Button
              onClick={() => setIsMobileMenuOpen(!isMobileMenuOpen)}
              variant="ghost"
              size="icon"
              aria-label={isMobileMenuOpen ? 'Close menu' : 'Open menu'}
              className="text-gray-700 hover:bg-gray-100 rounded-lg p-2 h-9 w-9"
            >
              {isMobileMenuOpen ? (
                <X className="h-5 w-5 transition-transform duration-300 rotate-90" />
              ) : (
                <Menu className="h-5 w-5 transition-transform duration-300" />
              )}
            </Button>
          </div>
        </div>
      </div>

      {/* Enhanced Mobile menu */}
      <div
        className={`md:hidden transition-all duration-300 ease-in-out overflow-hidden ${
          isMobileMenuOpen ? 'max-h-96 opacity-100' : 'max-h-0 opacity-0'
        }`}
      >
        <div className="px-4 pt-4 pb-4 space-y-2 bg-white/98 backdrop-blur-2xl border-t border-gray-200 shadow-lg">
          {navItems.map((item, index) => (
            <Link
              key={item.href}
              href={item.href}
              onClick={(e) => handleNavClick(e, item.href)}
              className="block px-4 py-3 rounded-xl text-base font-semibold text-gray-700 hover:text-blue-600 hover:bg-gradient-to-r hover:from-blue-50 hover:to-indigo-50 transition-all duration-200 transform hover:translate-x-1 active:scale-95"
              aria-label={`Navigate to ${item.name}`}
              style={{ 
                animationDelay: isMobileMenuOpen ? `${index * 50}ms` : '0ms',
                animation: isMobileMenuOpen ? 'slideInLeft 0.3s ease-out forwards' : 'none'
              }}
            >
              <span className="flex items-center">
                <span className="w-2 h-2 rounded-full bg-blue-600 opacity-0 group-hover:opacity-100 mr-3 transition-opacity"></span>
                {item.name}
              </span>
            </Link>
          ))}
          <div className="pt-2 mt-3 border-t border-gray-200">
            <Button 
              asChild
              className="w-full bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-700 hover:from-blue-700 hover:via-indigo-700 hover:to-purple-800 text-white font-bold py-3.5 text-base rounded-xl transition-all duration-300 shadow-lg hover:shadow-xl transform hover:scale-105 active:scale-95"
            >
              <Link href="/contact" className="flex items-center justify-center">
                Get Started
                <ArrowRight className="ml-2 h-5 w-5 transition-transform duration-300 group-hover:translate-x-1" />
              </Link>
            </Button>
          </div>
        </div>
      </div>
    </header>
  );
}
