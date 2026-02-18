'use client';

import React, { useState, useRef, useEffect } from 'react';

// Em dash in filename (—) so Microsoft logo path resolves correctly
const MICROSOFT_LOGO_PATH = '/\u2014Pngtree\u2014microsoft logo icon vector_3588808.png';

type LogoSize = 'default' | 'microsoft' | 'deutsche' | 'fpt' | 'xero';

const brandsWithLogos: {
  name: string;
  src: string;
  size?: LogoSize;
  blackFilter?: boolean;
}[] = [
  { name: 'Microsoft', src: MICROSOFT_LOGO_PATH, size: 'microsoft' },
  { name: 'IKEA', src: '/Ikea_logo_PNG1.png' },
  { name: 'Godrej', src: '/idgFl-CPvl_logos.png' },
  { name: 'FPT', src: '/FPT.VN_BIG.D.png', size: 'fpt', blackFilter: true },
  { name: 'Deutsche Bank', src: '/deutsche-bank-logo-png-transparent.png', size: 'deutsche' },
  { name: 'Meta', src: '/Meta-Logo.png' },
  { name: 'SAP', src: 'https://cdn.simpleicons.org/sap' },
  { name: 'Ajio', src: '/ajio-logo-png_seeklogo-348946.png' },
  { name: 'Godrej', src: '/pngegg.png' },
  { name: 'IBM', src: '/pngimg.com - ibm_PNG19658.png' },
  { name: 'Xero', src: '/pngwing.com.png', size: 'xero' },
  { name: 'Prestige Group', src: '/PRESTIGE.NS_BIG.png' },
];

// Triple the list so the strip is dense and no visible gaps; scroll still -50% for seamless loop
const duplicatedBrands = [...brandsWithLogos, ...brandsWithLogos, ...brandsWithLogos];

function getSizeClasses(size: LogoSize | undefined, isHighlighted: boolean) {
  const base = isHighlighted ? 'h-11 sm:h-12' : 'h-9 sm:h-11';
  const maxW = 'max-w-[140px]';
  if (size === 'microsoft') {
    return `${isHighlighted ? 'h-14 sm:h-16' : 'h-12 sm:h-14'} max-w-[160px]`;
  }
  if (size === 'deutsche') {
    return `${isHighlighted ? 'h-16 sm:h-20' : 'h-14 sm:h-16'} max-w-[200px]`;
  }
  if (size === 'fpt') {
    return `${isHighlighted ? 'h-12 sm:h-14' : 'h-10 sm:h-12'} ${maxW}`;
  }
  if (size === 'xero') {
    return `${isHighlighted ? 'h-12 sm:h-14' : 'h-10 sm:h-12'} ${maxW}`;
  }
  return `${base} ${maxW}`;
}

function LogoItem({
  brand,
  isHighlighted,
}: {
  brand: (typeof brandsWithLogos)[0];
  isHighlighted: boolean;
}) {
  const [errored, setErrored] = useState(false);
  const src = brand.src.startsWith('http') ? brand.src : encodeURI(brand.src);

  return (
    <div
      className={`flex-shrink-0 flex items-center justify-center h-14 sm:h-16 w-auto min-w-[120px] max-w-[180px] transition-transform duration-300 ${
        isHighlighted
          ? 'scale-125 opacity-100 z-10'
          : 'opacity-90 hover:opacity-100'
      }`}
      role="img"
      aria-label={brand.name}
    >
      {errored ? (
        <span className="text-slate-400 font-semibold text-sm whitespace-nowrap text-center">
          {brand.name}
        </span>
      ) : (
        <img
          src={src}
          alt=""
          className={`w-auto object-contain ${getSizeClasses(brand.size, isHighlighted)}`}
          style={brand.blackFilter ? { filter: 'brightness(0)' } : undefined}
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
            key={`${brand.name}-${index}`}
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
