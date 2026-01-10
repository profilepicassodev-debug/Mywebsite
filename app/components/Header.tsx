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
          ? 'bg-white/95 backdrop-blur-2xl shadow-lg border-b border-gray-200/50 py-2' 
          : 'bg-white/90 backdrop-blur-2xl border-b border-transparent py-4'
      }`}
    >
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative">
        <div className="flex flex-col md:flex-row justify-between items-center h-16 md:h-20">
          {/* Logo - positioned absolutely on mobile, relative on desktop */}
          <div className="md:absolute left-4 lg:left-8 top-1/2 transform md:-translate-y-1/2 z-10">
            <Link href="/" className="flex items-center group" aria-label="Profile Picasso">
              <div className="relative">
                <div className="w-10 h-10 md:w-12 md:h-12 bg-gradient-to-br from-blue-600 via-indigo-600 to-purple-700 rounded-2xl flex items-center justify-center mr-3 group-hover:scale-110 group-hover:rotate-3 transition-all duration-500 shadow-xl">
                  <Sparkles className="h-5 w-5 md:h-6 md:w-6 text-white animate-pulse" />
                </div>
                <div className="absolute -inset-1 bg-gradient-to-r from-blue-600/20 to-indigo-600/20 rounded-2xl blur opacity-0 group-hover:opacity-100 transition-opacity duration-500"></div>
              </div>
              <span className="text-2xl md:text-3xl font-black bg-gradient-to-r from-gray-900 via-blue-900 to-indigo-900 bg-clip-text text-transparent group-hover:scale-105 transition-transform duration-300">
                Profile Picasso
              </span>
            </Link>
          </div>

          {/* Desktop Navigation - centered */}
          <nav className="hidden md:flex items-center justify-center flex-1">
            <div className="flex items-center space-x-8">
              {navItems.map((item) => (
                <Link
                  key={item.href}
                  href={item.href}
                  onClick={(e) => handleNavClick(e, item.href)}
                  className="text-gray-700 hover:text-blue-600 transition-all duration-300 hover:scale-105 relative group font-semibold text-base lg:text-lg px-3 py-2"
                  aria-label={`Navigate to ${item.name}`}
                >
                  {item.name}
                  <span className="absolute -bottom-1 left-1/2 transform -translate-x-1/2 w-0 h-0.5 bg-gradient-to-r from-blue-600 to-indigo-600 group-hover:w-4/5 transition-all duration-300 rounded-full"></span>
                </Link>
              ))}
            </div>
          </nav>

          {/* 3D Button with Growth Icon */}
          <div className="hidden md:block absolute right-4 lg:right-8 top-1/2 transform -translate-y-1/2">
            <div className="relative">
              {/* 3D shadow effect */}
              <div className="absolute inset-0 bg-gray-800 rounded-lg translate-y-1 group-hover:translate-y-1.5 transition-transform duration-300"></div>
              
              {/* Main button */}
              <Link 
                href="/contact" 
                className="relative flex items-center bg-gray-900 text-white font-semibold text-base px-6 py-3 rounded-lg 
                          border border-gray-800 hover:border-gray-700
                          transform transition-all duration-300 hover:-translate-y-0.5 active:translate-y-0
                          shadow-md hover:shadow-lg active:shadow-sm"
              >
                <span className="mr-2">Get Started</span>
                <TrendingUp className="h-5 w-5 text-yellow-400 transition-transform duration-300 group-hover:scale-110" />
              </Link>
            </div>
          </div>

          {/* Mobile menu button - positioned absolutely on the right */}
          <div className="absolute right-4 top-1/2 transform -translate-y-1/2 md:hidden">
            <Button
              onClick={() => setIsMobileMenuOpen(!isMobileMenuOpen)}
              variant="ghost"
              size="icon"
              aria-label={isMobileMenuOpen ? 'Close menu' : 'Open menu'}
              className="text-gray-700 hover:bg-gray-100 rounded-full p-2"
            >
              {isMobileMenuOpen ? (
                <X className="h-6 w-6" />
              ) : (
                <Menu className="h-6 w-6" />
              )}
            </Button>
          </div>
        </div>
      </div>

      {/* Mobile menu */}
      <div
        className={`md:hidden transition-all duration-300 ease-in-out overflow-hidden ${
          isMobileMenuOpen ? 'max-h-96 opacity-100' : 'max-h-0 opacity-0'
        }`}
      >
        <div className="px-2 pt-2 pb-3 space-y-1 sm:px-3 bg-white/95 backdrop-blur-2xl border-t border-gray-200">
          {navItems.map((item) => (
            <Link
              key={item.href}
              href={item.href}
              onClick={(e) => handleNavClick(e, item.href)}
              className="block px-3 py-3 rounded-lg text-base font-medium text-gray-700 hover:text-blue-600 hover:bg-blue-50 transition-colors duration-200"
              aria-label={`Navigate to ${item.name}`}
            >
              {item.name}
            </Link>
          ))}
          <Button 
            asChild
            className="w-full mt-2 bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-700 hover:from-blue-700 hover:via-indigo-700 hover:to-purple-800 text-white font-bold py-3 text-base rounded-lg transition-all duration-300"
          >
            <Link href="/contact" className="flex items-center justify-center">
              Get Started
              <ArrowRight className="ml-2 h-4 w-4" />
            </Link>
          </Button>
        </div>
      </div>
    </header>
  );
}
