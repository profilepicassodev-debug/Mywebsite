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
  const [videoPlayedOnce, setVideoPlayedOnce] = useState(false);
  const logoVideoRef = useRef<HTMLVideoElement>(null);
  const startTimeRef = useRef<number>(Date.now());

  useEffect(() => {
    if (!isLoading) {
      const checkAndHideLoader = () => {
        const elapsed = Date.now() - startTimeRef.current;
        const minTimeMet = elapsed >= minLoadTime;
        
        // Hide loader only when:
        // 1. Video has played at least once completely
        // 2. Minimum load time has passed
        if (videoPlayedOnce && minTimeMet) {
          // Fade out loader
          setShowLoader(false);
          
          // Show content with animation after a brief delay
          setTimeout(() => {
            setShowContent(true);
          }, 300);
        } else {
          // Check again after a short delay
          setTimeout(checkAndHideLoader, 100);
        }
      };

      // Start checking immediately
      checkAndHideLoader();
    } else {
      // Reset when loading starts
      startTimeRef.current = Date.now();
      setShowLoader(true);
      setShowContent(false);
      setVideoPlayedOnce(false);
    }
  }, [isLoading, minLoadTime, videoPlayedOnce]);

  // Auto-play logo video when loader is shown
  useEffect(() => {
    if (showLoader && logoVideoRef.current) {
      logoVideoRef.current.play().catch(() => {
        // Auto-play might fail, that's okay
      });
    }
  }, [showLoader]);

  // Track when video completes one playthrough
  const handleVideoEnded = () => {
    setVideoPlayedOnce(true);
    // Loop video if still showing loader (in case minLoadTime hasn't passed yet)
    if (showLoader && logoVideoRef.current) {
      logoVideoRef.current.currentTime = 0;
      logoVideoRef.current.play().catch(() => {});
    }
  };

  return (
    <>
      {/* Loader Video - Full screen overlay covering everything including sidebar and drawer */}
      {showLoader && (
        <div 
          className="fixed inset-0 z-[10000] flex items-center justify-center bg-black"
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
          <div className="relative flex items-center justify-center">
            {/* Centered logo video in 400px container */}
            <div className="w-[400px] h-auto flex items-center justify-center">
              <video
                ref={logoVideoRef}
                className="w-full h-auto object-contain"
                autoPlay
                loop={false}
                muted
                playsInline
                onEnded={handleVideoEnded}
              >
                <source src="/Xlgym gif logo.mp4" type="video/mp4" />
                Your browser does not support the video tag.
              </video>
            </div>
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

