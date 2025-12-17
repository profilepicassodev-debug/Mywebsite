'use client';

import { useState, useEffect, useRef } from 'react';

interface DashboardLoaderProps {
  isLoading: boolean;
  children: React.ReactNode;
  minLoadTime?: number; // Minimum time to show loader (in ms)
}

export function DashboardLoader({ isLoading, children, minLoadTime = 2000 }: DashboardLoaderProps) {
  const [showLoader, setShowLoader] = useState(true);
  const [showContent, setShowContent] = useState(false);
  const videoRef = useRef<HTMLVideoElement>(null);
  const startTimeRef = useRef<number>(Date.now());

  useEffect(() => {
    if (!isLoading) {
      const elapsed = Date.now() - startTimeRef.current;
      const remaining = Math.max(0, minLoadTime - elapsed);

      setTimeout(() => {
        // Fade out loader
        setShowLoader(false);
        
        // Show content with animation after a brief delay
        setTimeout(() => {
          setShowContent(true);
        }, 300);
      }, remaining);
    } else {
      // Reset when loading starts
      startTimeRef.current = Date.now();
      setShowLoader(true);
      setShowContent(false);
    }
  }, [isLoading, minLoadTime]);

  // Auto-play video when loader is shown
  useEffect(() => {
    if (showLoader && videoRef.current) {
      videoRef.current.play().catch(() => {
        // Auto-play might fail, that's okay
      });
    }
  }, [showLoader]);

  return (
    <>
      {/* Loader Video - Full screen overlay covering everything including sidebar and drawer */}
      {showLoader && (
        <div 
          className="fixed inset-0 z-[10000] flex items-center justify-center bg-gradient-to-br from-gray-900 via-gray-800 to-black"
          data-nextjs-scroll-focus-boundary={false}
          style={{
            opacity: showLoader ? 1 : 0,
            transition: 'opacity 0.5s ease-out',
            position: 'fixed',
            top: 0,
            left: 0,
            right: 0,
            bottom: 0,
            width: '100vw',
            height: '100vh',
            pointerEvents: 'auto',
          }}
        >
          <div className="relative w-full h-full flex items-center justify-center">
            <video
              ref={videoRef}
              className="w-full h-full object-cover"
              autoPlay
              loop
              muted
              playsInline
            >
              <source src="/mixboxing.mp4" type="video/mp4" />
              Your browser does not support the video tag.
            </video>
            
            {/* Overlay with gradient */}
            <div className="absolute inset-0 bg-gradient-to-b from-transparent via-black/20 to-black/40" />
          </div>
        </div>
      )}

      {/* Dashboard Content with Animations */}
      <div
        className={`transition-all duration-1000 ease-out ${
          showContent 
            ? 'opacity-100 translate-y-0 scale-100' 
            : 'opacity-0 translate-y-8 scale-95'
        }`}
        style={{
          visibility: showContent ? 'visible' : 'hidden',
          transition: 'opacity 0.8s cubic-bezier(0.4, 0, 0.2, 1), transform 0.8s cubic-bezier(0.4, 0, 0.2, 1)',
        }}
      >
        <div className="animate-fade-in-up">
          {children}
        </div>
      </div>
    </>
  );
}

