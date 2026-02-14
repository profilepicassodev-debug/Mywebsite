"use client";

import { useState, useEffect, useRef } from 'react';
import { notFound } from 'next/navigation';
import Link from 'next/link';
import Image from 'next/image';
import Header from '@/app/components/Header';
import { blogs } from '@/app/data/blogs';
import { Button } from '@/components/ui/button';
import { ArrowRight, Calendar, User, Sparkles, TrendingUp } from 'lucide-react';
import StructuredData from '@/app/components/StructuredData';

export default function BlogPostPageClient({ slug }: { slug: string }) {
  const [isVisible, setIsVisible] = useState(false);
  const contentRef = useRef<HTMLDivElement>(null);
  
  const blog = blogs.find(b => b.slug === slug);

  useEffect(() => {
    if (slug) {
      setIsVisible(true);
    }
  }, [slug]);

  useEffect(() => {
    if (!slug) return;
    
    const observer = new IntersectionObserver(
      ([entry]) => {
        if (entry.isIntersecting) {
          setIsVisible(true);
        }
      },
      { threshold: 0.1 }
    );

    if (contentRef.current) {
      observer.observe(contentRef.current);
    }

    return () => {
      if (contentRef.current) {
        observer.unobserve(contentRef.current);
      }
    };
  }, [slug]);

  if (!blog) {
    notFound();
  }

  // Structured data for blog post
  const articleStructuredData = {
    '@context': 'https://schema.org',
    '@type': 'BlogPosting',
    headline: blog.title,
    description: blog.excerpt,
    image: blog.image || 'https://profilepicasso.com/Profile_picasso%20black.png',
    datePublished: blog.date,
    dateModified: blog.date,
    author: {
      '@type': 'Organization',
      name: blog.author,
      url: 'https://profilepicasso.com'
    },
    publisher: {
      '@type': 'Organization',
      name: 'Profile Picasso',
      logo: {
        '@type': 'ImageObject',
        url: 'https://profilepicasso.com/logo.png'
      }
    },
    mainEntityOfPage: {
      '@type': 'WebPage',
      '@id': `https://profilepicasso.com/blog/${slug}`
    }
  };

      // Convert markdown-like content to HTML (basic implementation)
      const formatContent = (content: string) => {
        return content.split('\n').map((paragraph, index) => {
          if (paragraph.startsWith('## ')) {
            return (
              <h2 
                key={index} 
                className="text-2xl sm:text-3xl md:text-4xl lg:text-5xl font-black text-gray-900 mt-12 sm:mt-16 mb-4 sm:mb-6 bg-gradient-to-r from-gray-900 via-blue-900 to-indigo-900 bg-clip-text text-transparent relative"
              >
                {paragraph.replace('## ', '')}
                <div className="absolute -bottom-1.5 left-0 w-20 h-0.5 sm:h-1 bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 rounded-full mt-2"></div>
              </h2>
            );
          }
          if (paragraph.startsWith('### ')) {
            return (
              <h3 
                key={index} 
                className="text-xl sm:text-2xl md:text-3xl font-black text-gray-900 mt-10 sm:mt-12 mb-3 sm:mb-4"
              >
                {paragraph.replace('### ', '')}
              </h3>
            );
          }
          if (paragraph.startsWith('- **')) {
            const text = paragraph.replace('- **', '').replace('**: ', ': ');
            const [bold, rest] = text.split(': ');
            return (
              <li key={index} className="mb-4 sm:mb-5 text-gray-700 leading-relaxed flex items-start group">
                <span className="w-3 h-3 rounded-full bg-gradient-to-r from-blue-500 to-indigo-500 mt-2 mr-4 flex-shrink-0 group-hover:scale-125 transition-transform duration-300"></span>
                <span className="pt-0.5"><strong className="text-gray-900 font-semibold">{bold}:</strong> {rest}</span>
              </li>
            );
          }
          if (paragraph.trim() === '') {
            return <br key={index} />;
          }
          return (
            <p key={index} className="text-gray-700 leading-relaxed mb-6 sm:mb-8">
              {paragraph}
            </p>
          );
        });
      };

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 via-white to-blue-50/30 overflow-hidden relative">
      <StructuredData data={articleStructuredData} />
      {/* Enhanced Animated Background Elements */}
      <div className="fixed inset-0 overflow-hidden pointer-events-none">
        <div className="absolute -top-40 -right-40 w-96 h-96 bg-gradient-to-br from-blue-200/30 to-indigo-300/30 rounded-full blur-3xl animate-float"></div>
        <div className="absolute -bottom-40 -left-40 w-96 h-96 bg-gradient-to-br from-violet-200/30 to-purple-300/30 rounded-full blur-3xl animate-float" style={{ animationDelay: '2s' }}></div>
        <div className="absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2 w-[500px] h-[500px] bg-gradient-to-br from-emerald-200/20 to-teal-300/20 rounded-full blur-3xl animate-breathe"></div>
      </div>

      <Header />
      
      {/* Enhanced Hero Section */}
      <section className="relative pt-[7rem] sm:pt-[6.5rem] md:pt-[7rem] lg:pt-[7.5rem] pb-12 sm:pb-16 px-4 sm:px-6 lg:px-8">
        <div className="max-w-5xl mx-auto relative z-10">
          <div className={`mb-4 sm:mb-6 transition-all duration-1000 ${isVisible ? 'opacity-100 translate-x-0' : 'opacity-0 -translate-x-10'}`}>
            <Link 
              href="/blog" 
              className="inline-flex items-center text-blue-600 hover:text-blue-700 font-semibold group transition-all duration-300 px-3 sm:px-4 py-1.5 sm:py-2 rounded-lg hover:bg-blue-50 text-xs sm:text-sm"
            >
              <ArrowRight className="h-3.5 w-3.5 sm:h-4 sm:w-4 mr-1.5 sm:mr-2 rotate-180 group-hover:-translate-x-1 transition-transform duration-300" />
              <span>Back to Blog</span>
            </Link>
          </div>

          <div className={`transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`}>
            {blog.image && (
              <div className="relative h-48 sm:h-64 md:h-80 lg:h-96 w-full rounded-xl sm:rounded-2xl overflow-hidden mb-6 sm:mb-8 shadow-2xl group">
                <Image
                  src={blog.image}
                  alt={blog.title}
                  fill
                  className="object-cover group-hover:scale-110 transition-transform duration-700"
                />
                <div className="absolute inset-0 bg-gradient-to-t from-black/50 via-black/20 to-transparent"></div>
                <div className="absolute top-3 left-3 sm:top-4 sm:left-4 max-w-[calc(100%-1.5rem)] sm:max-w-none">
                  <span className="inline-block px-3 py-1.5 bg-white/90 backdrop-blur-sm text-blue-700 text-xs sm:text-sm font-semibold rounded-full shadow-lg break-words max-w-full">
                    {blog.category}
                  </span>
                </div>
              </div>
            )}

            {!blog.image && (
              <div className="mb-5 sm:mb-6 px-2 sm:px-0">
                <span className="inline-block px-3 sm:px-4 py-1.5 sm:py-2 bg-gradient-to-r from-blue-100 to-indigo-100 text-blue-700 text-xs sm:text-sm font-semibold rounded-full shadow-lg break-words max-w-full">
                  {blog.category}
                </span>
              </div>
            )}

            <h1 className="text-3xl sm:text-4xl md:text-5xl lg:text-6xl font-black text-gray-900 mb-4 sm:mb-5 leading-tight break-words px-2 sm:px-0">
              <span className="bg-gradient-to-r from-gray-900 via-blue-900 to-indigo-900 bg-clip-text text-transparent relative inline-block w-full">
                {blog.title}
                <div className="absolute -inset-3 bg-gradient-to-r from-blue-600/10 via-indigo-600/10 to-purple-600/10 rounded-xl blur-xl -z-10"></div>
              </span>
            </h1>

            <div className="flex flex-col sm:flex-row items-start sm:items-center gap-4 sm:gap-6 text-gray-600 mb-12 sm:mb-16 pb-8 border-b-2 border-gray-200">
              <div className="flex items-center group">
                <div className="w-12 h-12 sm:w-14 sm:h-14 rounded-xl bg-gradient-to-br from-blue-500 to-indigo-600 flex items-center justify-center mr-3 sm:mr-4 group-hover:scale-110 group-hover:rotate-6 transition-all duration-300 shadow-lg">
                  <User className="h-6 w-6 sm:h-7 sm:w-7 text-white" />
                </div>
                <span className="font-semibold text-base sm:text-lg">{blog.author}</span>
              </div>
              <div className="flex items-center">
                <Calendar className="h-5 w-5 sm:h-6 sm:w-6 mr-2 sm:mr-3 text-blue-600" />
                <span className="text-base sm:text-lg">{new Date(blog.date).toLocaleDateString('en-US', { 
                  year: 'numeric', 
                  month: 'long', 
                  day: 'numeric' 
                })}</span>
              </div>
            </div>
          </div>

          <div 
            ref={contentRef}
            className={`prose prose-lg max-w-none transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`}
            style={{ transitionDelay: '200ms' }}
          >
            <div className="text-lg sm:text-xl md:text-2xl text-gray-700 leading-relaxed mb-12 sm:mb-16 font-medium bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 p-8 sm:p-10 md:p-12 rounded-2xl sm:rounded-3xl border-2 border-blue-100 shadow-lg">
              <div className="flex items-start gap-4">
                <Sparkles className="h-6 w-6 sm:h-8 sm:w-8 text-blue-600 flex-shrink-0 mt-1 animate-pulse" />
                <p className="italic">{blog.excerpt}</p>
              </div>
            </div>
            
            <article className="blog-content space-y-6 sm:space-y-8 text-base sm:text-lg md:text-xl leading-relaxed text-gray-700">
              {formatContent(blog.content)}
            </article>
          </div>
        </div>
      </section>

      {/* Enhanced CTA Section */}
      <section className="py-16 sm:py-24 md:py-32 px-4 sm:px-6 lg:px-8 bg-gradient-to-br from-blue-50 via-indigo-50 to-purple-50 relative overflow-hidden">
        {/* Decorative background elements */}
        <div className="absolute inset-0 bg-gradient-to-r from-blue-500/5 via-purple-500/5 to-indigo-500/5"></div>
        <div className="absolute -top-20 -right-20 w-96 h-96 bg-blue-200/20 rounded-full blur-3xl"></div>
        <div className="absolute -bottom-20 -left-20 w-96 h-96 bg-purple-200/20 rounded-full blur-3xl"></div>
        
        <div className="max-w-4xl mx-auto text-center relative z-10">
          <div className="bg-white rounded-3xl sm:rounded-[2rem] p-8 sm:p-12 md:p-16 shadow-2xl border-2 border-gray-100 relative overflow-hidden group">
            {/* Animated border gradient */}
            <div className="absolute inset-0 rounded-3xl sm:rounded-[2rem] p-0.5 bg-gradient-to-r from-blue-500 via-indigo-500 to-purple-500 opacity-0 group-hover:opacity-100 transition-opacity duration-500">
              <div className="w-full h-full bg-white rounded-[calc(1.5rem-2px)] sm:rounded-[calc(2rem-2px)]"></div>
            </div>
            
            {/* Decorative elements */}
            <div className="absolute top-0 right-0 w-64 h-64 bg-gradient-to-br from-blue-100/30 to-transparent rounded-full blur-2xl"></div>
            <div className="absolute bottom-0 left-0 w-64 h-64 bg-gradient-to-tr from-purple-100/30 to-transparent rounded-full blur-2xl"></div>
            
            <div className="relative z-10">
              <div className="inline-flex items-center justify-center w-16 h-16 sm:w-20 sm:h-20 rounded-2xl bg-gradient-to-br from-blue-500 to-indigo-600 mb-6 sm:mb-8 shadow-lg">
                <Sparkles className="h-8 w-8 sm:h-10 sm:w-10 text-white" />
              </div>
              <h2 className="text-3xl sm:text-4xl md:text-5xl font-black text-gray-900 mb-4 sm:mb-6 leading-tight">
                Ready to Build Your Personal Brand?
              </h2>
              <p className="text-lg sm:text-xl md:text-2xl text-gray-600 mb-8 sm:mb-10 max-w-2xl mx-auto leading-relaxed">
                Book a 30 min clarity call to discuss how we can help you achieve your goals.
              </p>
              <Link href="/contact">
                <div className="relative inline-block group/btn">
                  <div className="absolute inset-0 bg-gray-800 rounded-xl translate-y-1 group-hover/btn:translate-y-1.5 transition-transform duration-300"></div>
                  <Button 
                    size="lg"
                    className="relative bg-gray-900 text-white font-semibold text-base sm:text-lg px-8 sm:px-10 py-6 sm:py-7 rounded-xl border-2 border-gray-800 hover:border-gray-700 transform transition-all duration-300 hover:-translate-y-0.5 active:translate-y-0 shadow-lg hover:shadow-xl"
                  >
                    Book a 30 min Clarity Call
                    <TrendingUp className="ml-3 h-5 w-5 text-yellow-400 transition-transform duration-300 group-hover/btn:scale-110 group-hover/btn:rotate-12" />
                  </Button>
                </div>
              </Link>
            </div>
          </div>
        </div>
      </section>
    </div>
  );
}
