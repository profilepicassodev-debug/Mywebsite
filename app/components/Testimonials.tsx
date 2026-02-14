"use client";

import React, { useEffect, useRef } from 'react';

const testimonials = [
  {
    id: 1,
    content: "My profile moved from low recall to becoming a consistent inbound channel. Over 18 months, Avg monthly Impressions grew ~210% and engagements grew ~225%, with profile views up ~280%. We also unlocked external proof points: awards, podcast/panel invites, and qualified inbound leads for accounting and CFO services.",
    name: "CFO at a Fortune 500 company",
    role: "",
    bgColor: "#FFD700",
    textColor: "#000000",
    initials: "CFO",
    date: ""
  },
  {
    id: 2,
    content: "My technical work started landing with the global audience it was meant for. Over 24 months, monthly engagement grew 200% on a monthly average and impressions climbed 238%. I sustained a 4.67% engagement rate (top 0.5% in the industry) and strengthened visibility across Middle East and US circles.",
    name: "CEO of a $50 million dollar revenue company",
    role: "",
    bgColor: "#90EE90",
    textColor: "#000000",
    initials: "CEO",
    date: ""
  },
  {
    id: 3,
    content: "Our company aligned three leadership voices into one coherent narrative that markets could recognise. In 2025 alone, we published 100+ posts and generated over a Million impressions with 50K engagements. Engagement rate stayed at 5% vs ~2% industry average, and SSI placed all 3 leaders in the top 1% of their industry.",
    name: "CEO + CTO + COO LinkedIn Presence Amplification",
    role: "",
    bgColor: "#87CEEB",
    textColor: "#000000",
    initials: "C3O",
    date: ""
  },
  {
    id: 4,
    content: "This helped me move from \"known internally\" to visible externally, with the right audience. Avg Monthly Impressions increased 200% and engagements increased 245%. Beyond metrics, I saw stronger senior-network growth and more inbound requests for panels, podcasts, and collaborations.",
    name: "CISO with 30 years of experience",
    role: "",
    bgColor: "#FFA07A",
    textColor: "#000000",
    initials: "CISO",
    date: ""
  },
  {
    id: 5,
    content: "We turned my profile from a static resume into a real industry asset. Over 24 months, we sustained ~4.5% monthly engagement rate and ranked my profile in top 1% in the industry, which translated into tangible recognition and opportunities.",
    name: "A Senior Supply Chain Leader",
    role: "",
    bgColor: "#9370DB",
    textColor: "#FFFFFF",
    initials: "SCL"
  },
  {
    id: 6,
    content: "My LinkedIn presence finally matched the clarity I bring into coaching rooms. Avg Monthly Impressions rose 333%, engagements rose 380%, and profile views rose 520%. I also began receiving speaking invites and leads without actively chasing them.",
    name: "A Leadership Coach",
    role: "",
    bgColor: "#20B2AA",
    textColor: "#FFFFFF",
    initials: "LC"
  },
  {
    id: 7,
    content: "My research finally travelled beyond journals and internal circles. Reach increased 300% and engagements rose 389%, while profile views jumped 1000%. The biggest shift was credibility in-market, with more invites for podcasts and conferences, plus a 10+ point SSI lift.",
    name: "A Senior Academic Leader",
    role: "",
    bgColor: "#FF6B6B",
    textColor: "#FFFFFF",
    initials: "SAL"
  }
];

// Duplicate the testimonials for seamless looping
const duplicatedTestimonials = [...testimonials, ...testimonials];

const Testimonials = () => {
  const containerRef = useRef<HTMLDivElement>(null);
  const scrollContainerRef = useRef<HTMLDivElement>(null);
  const animationRef = useRef<number>();
  const scrollPosition = useRef(0);
  const scrollSpeed = 0.8; // pixels per frame

  useEffect(() => {
    const scrollContainer = scrollContainerRef.current;
    const container = containerRef.current;
    
    if (!scrollContainer || !container) return;

    const animate = () => {
      if (!scrollContainer) return;
      
      scrollPosition.current -= scrollSpeed;
      
      // Reset scroll position when reaching the end of the content
      const containerHeight = scrollContainer.scrollHeight / 2;
      if (Math.abs(scrollPosition.current) >= containerHeight) {
        scrollPosition.current = 0;
      }
      
      scrollContainer.style.transform = `translateY(${scrollPosition.current}px)`;
      animationRef.current = requestAnimationFrame(animate);
    };

    animationRef.current = requestAnimationFrame(animate);

    // Pause animation on hover
    const handleMouseEnter = () => {
      if (animationRef.current) {
        cancelAnimationFrame(animationRef.current);
      }
    };

    const handleMouseLeave = () => {
      animationRef.current = requestAnimationFrame(animate);
    };

    container.addEventListener('mouseenter', handleMouseEnter);
    container.addEventListener('mouseleave', handleMouseLeave);

    return () => {
      if (animationRef.current) {
        cancelAnimationFrame(animationRef.current);
      }
      container.removeEventListener('mouseenter', handleMouseEnter);
      container.removeEventListener('mouseleave', handleMouseLeave);
    };
  }, []);

  return (
    <div className="relative w-full h-[400px] sm:h-[450px] md:h-[500px] overflow-hidden" ref={containerRef}>
      <div 
        ref={scrollContainerRef}
        className="transition-transform duration-1000 ease-linear absolute w-full"
        style={{ willChange: 'transform' }}
      >
        {/* First set of testimonials */}
        {duplicatedTestimonials.map((testimonial, index) => (
          <div 
            key={`testimonial-${testimonial.id}-${index}`} 
            className="mb-4 sm:mb-5 w-full flex-shrink-0 p-4 sm:p-5 rounded-xl border border-gray-200 bg-white shadow-md hover:shadow-lg transition-all duration-300 hover:border-yellow-400"
            style={{ minWidth: '100%' }}
          >
            <div className="flex flex-col sm:flex-row items-start gap-3 sm:gap-4 mb-3 sm:mb-4">
              <div 
                className="relative h-12 w-12 sm:h-14 sm:w-14 rounded-full flex-shrink-0 flex items-center justify-center text-base sm:text-lg font-bold" 
                style={{
                  backgroundColor: testimonial.bgColor,
                  color: testimonial.textColor
                }}
              >
                {testimonial.initials}
              </div>
              <div className="flex-1 min-w-0 w-full sm:w-auto">
                <div className="flex flex-col sm:flex-row sm:items-center gap-1 sm:gap-2 mb-1 sm:mb-0">
                  <div className="font-semibold text-gray-900 text-sm sm:text-base">{testimonial.name}</div>
                  <div className="text-yellow-500 text-xs whitespace-nowrap">{testimonial.role}</div>
                </div>
                {testimonial.date && (
                  <div className="text-xs sm:text-sm text-gray-500">{testimonial.date}</div>
                )}
              </div>
            </div>
            <div className="text-gray-700 text-xs sm:text-sm leading-relaxed">
              &ldquo;{testimonial.content}&rdquo;
            </div>
          </div>
        ))}
        
        {/* Duplicated set for seamless looping */}
        {duplicatedTestimonials.map((testimonial, index) => (
          <div 
            key={`duplicate-${testimonial.id}-${index}`} 
            className="mb-4 sm:mb-5 w-full flex-shrink-0 p-4 sm:p-5 rounded-xl border border-gray-200 bg-white shadow-md hover:shadow-lg transition-all duration-300 hover:border-yellow-400"
            style={{ minWidth: '100%' }}
          >
            <div className="flex flex-col sm:flex-row items-start gap-3 sm:gap-4 mb-3 sm:mb-4">
              <div 
                className="relative h-12 w-12 sm:h-14 sm:w-14 rounded-full flex-shrink-0 flex items-center justify-center text-base sm:text-lg font-bold" 
                style={{
                  backgroundColor: testimonial.bgColor,
                  color: testimonial.textColor
                }}
              >
                {testimonial.initials}
              </div>
              <div className="flex-1 min-w-0 w-full sm:w-auto">
                <div className="flex flex-col sm:flex-row sm:items-center gap-1 sm:gap-2 mb-1 sm:mb-0">
                  <div className="font-semibold text-gray-900 text-sm sm:text-base">{testimonial.name}</div>
                  <div className="text-yellow-500 text-xs whitespace-nowrap">{testimonial.role}</div>
                </div>
                {testimonial.date && (
                  <div className="text-xs sm:text-sm text-gray-500">{testimonial.date}</div>
                )}
              </div>
            </div>
            <div className="text-gray-700 text-xs sm:text-sm leading-relaxed">
              &ldquo;{testimonial.content}&rdquo;
            </div>
          </div>
        ))}
    </div>
    </div>
  );
};

export default Testimonials;
