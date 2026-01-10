"use client";

import React, { useEffect, useRef } from 'react';

const testimonials = [
  {
    id: 1,
    content: "Their web development expertise transformed our online presence. The modern design and seamless functionality exceeded our expectations completely.",
    name: "Sarah Mitchell",
    role: "CEO, TechStart",
    bgColor: "#FFD700",
    textColor: "#000000",
    initials: "SM",
    date: "July 10, 2025"
  },
  {
    id: 2,
    content: "Outstanding web development service! They transformed our outdated site into a modern, fast-loading platform that our customers love.",
    name: "Michael Chen",
    role: "Marketing Director",
    bgColor: "#90EE90",
    textColor: "#000000",
    initials: "MC",
    date: "July 8, 2025"
  },
  {
    id: 3,
    content: "The team's attention to detail and creative approach to design made all the difference for our brand. Highly recommend their services!",
    name: "Emily Rodriguez",
    role: "Founder & CEO",
    bgColor: "#87CEEB",
    textColor: "#000000",
    initials: "ER",
    date: "July 5, 2025"
  },
  {
    id: 4,
    content: "Professional, responsive, and delivered on time. Our new website has significantly improved our conversion rates.",
    name: "David Kim",
    role: "E-commerce Manager",
    bgColor: "#FFA07A",
    textColor: "#000000",
    initials: "DK",
    date: "July 3, 2025"
  },
  {
    id: 5,
    content: "Their custom web application streamlined our business processes. The clean code and scalable architecture impressed our entire technical team.",
    name: "Rachel Green",
    role: "CTO, InnovateLab",
    bgColor: "#9370DB",
    textColor: "#FFFFFF",
    initials: "RG"
  },
  {
    id: 6,
    content: "The digital marketing tools they implemented helped us reach 3x more customers and improved our conversion rates significantly.",
    name: "Michael Brown",
    role: "Marketing Director",
    bgColor: "#20B2AA",
    textColor: "#FFFFFF",
    initials: "MB"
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
