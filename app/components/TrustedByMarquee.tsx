'use client';

import React, { useState, useRef, useEffect } from 'react';

// Only brands with reliable Simple Icons so no gaps from missing logos; duplicated for a full strip
const brandsWithLogos: { name: string; slug: string }[] = [
  { name: 'Microsoft', slug: 'microsoft' },
  { name: 'IBM', slug: 'ibm' },
  { name: 'Meta', slug: 'meta' },
  { name: 'SAP', slug: 'sap' },
  { name: 'IKEA', slug: 'ikea' },
  { name: 'Xero', slug: 'xero' },
  { name: 'LinkedIn', slug: 'linkedin' },
  { name: 'Google', slug: 'google' },
  { name: 'Amazon', slug: 'amazon' },
  { name: 'Spotify', slug: 'spotify' },
];

// Duplicate so marquee has enough items and seamless loop (scroll -50%)
const duplicatedBrands = [...brandsWithLogos, ...brandsWithLogos];

const LOGO_BASE = 'https://cdn.simpleicons.org';

function LogoItem({
  brand,
  isHighlighted,
}: {
  brand: (typeof brandsWithLogos)[0];
  isHighlighted: boolean;
}) {
  const [errored, setErrored] = useState(false);
  const src = `${LOGO_BASE}/${brand.slug}`;

  return (
    <div
      className={`flex-shrink-0 flex items-center justify-center h-14 sm:h-16 w-auto min-w-[110px] transition-transform duration-300 ${
        isHighlighted
          ? 'scale-125 opacity-100 z-10'
          : 'opacity-90 hover:opacity-100'
      }`}
      role="img"
      aria-label={brand.name}
    >
      {errored ? (
        <span className="text-slate-400 font-semibold text-sm whitespace-nowrap min-w-0 max-w-[160px] text-center">
          {brand.name}
        </span>
      ) : (
        <img
          src={src}
          alt=""
          className={`w-auto object-contain max-w-[140px] ${
            isHighlighted ? 'h-11 sm:h-12' : 'h-9 sm:h-11'
          }`}
          onError={() => setErrored(true)}
        />
      )}
    </div>
  );
}

export default function TrustedByMarquee() {
  const containerRef = useRef<HTMLDivElement>(null);
  const logoRefs = useRef<(HTMLDivElement | null)[]>([]);
  const [highlightedIndex, setHighlightedIndex] = useState(0);

  useEffect(() => {
    const container = containerRef.current;
    if (!container) return;

    let rafId: number;

    const updateHighlighted = () => {
      const containerRect = container.getBoundingClientRect();
      const centerX = containerRect.left + containerRect.width / 2;

      let closestIndex = 0;
      let closestDistance = Infinity;

      logoRefs.current.forEach((el, index) => {
        if (!el) return;
        const rect = el.getBoundingClientRect();
        const logoCenterX = rect.left + rect.width / 2;
        const distance = Math.abs(logoCenterX - centerX);
        if (distance < closestDistance) {
          closestDistance = distance;
          closestIndex = index;
        }
      });

      setHighlightedIndex((prev) => (prev !== closestIndex ? closestIndex : prev));
      rafId = requestAnimationFrame(updateHighlighted);
    };

    rafId = requestAnimationFrame(updateHighlighted);
    return () => cancelAnimationFrame(rafId);
  }, []);

  return (
    <div
      ref={containerRef}
      className="relative w-full overflow-hidden"
      style={{ isolation: 'isolate' }}
    >
      <div
        className="trusted-by-marquee-track flex gap-14 sm:gap-20 items-center py-6 w-max shrink-0"
        style={{
          animation: 'trustedByMarqueeScroll 45s linear infinite',
          willChange: 'transform',
        }}
        onMouseEnter={(e) => {
          e.currentTarget.style.animationPlayState = 'paused';
        }}
        onMouseLeave={(e) => {
          e.currentTarget.style.animationPlayState = 'running';
        }}
      >
        {duplicatedBrands.map((brand, index) => (
          <div
            key={`${brand.slug}-${index}`}
            ref={(el) => {
              logoRefs.current[index] = el;
            }}
            className="flex-shrink-0"
          >
            <LogoItem
              brand={brand}
              isHighlighted={index === highlightedIndex}
            />
          </div>
        ))}
      </div>
    </div>
  );
}
