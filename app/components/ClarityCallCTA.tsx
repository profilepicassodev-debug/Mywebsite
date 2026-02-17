'use client';

import { Button } from '@/components/ui/button';
import { TrendingUp } from 'lucide-react';

/**
 * Reusable CTA section: "Ready to Build Your Personal Brand?" with Calendly link.
 * No background wrapper — card only, so it sits on the page’s natural background.
 * Responsive and consistent across all pages.
 */
export default function ClarityCallCTA() {
  return (
    <section className="py-8 sm:py-10 md:py-12 px-4 sm:px-6 lg:px-8">
      <div className="max-w-4xl mx-auto text-center">
        <div className="bg-white/95 backdrop-blur-sm rounded-3xl p-6 sm:p-8 md:p-10 shadow-2xl border-2 border-gray-100 relative overflow-hidden group">
          {/* Animated border gradient on hover */}
          <div className="absolute inset-0 rounded-3xl p-[2px] bg-gradient-to-r from-blue-500 via-indigo-500 to-purple-500 opacity-0 group-hover:opacity-100 transition-opacity duration-500">
            <div className="w-full h-full bg-white rounded-[23px]" />
          </div>

          <div className="relative z-10">
            <h2 className="text-2xl sm:text-3xl md:text-4xl lg:text-5xl font-black text-gray-900 mb-4 sm:mb-5">
              Ready to Build Your Personal Brand?
            </h2>
            <p className="text-base sm:text-lg md:text-xl text-gray-600 mb-6 sm:mb-7 max-w-2xl mx-auto leading-relaxed">
              Book a 30 min clarity call to discuss how we can help you achieve your goals.
            </p>
            <div className="cta-btn-wrap relative group w-full sm:w-auto inline-block">
              <div className="absolute inset-0 bg-gray-800 rounded-xl translate-y-1" />
              <a
                href="https://calendly.com/yatharth-profilepicasso"
                target="_blank"
                rel="noopener noreferrer"
                className="block w-full sm:w-auto"
              >
                <Button
                  className="btn-cta relative flex items-center justify-center bg-gray-900 text-white font-semibold text-base sm:text-lg px-6 sm:px-8 py-5 sm:py-6 rounded-xl border border-gray-800 hover:border-gray-700 transition-colors shadow-md hover:shadow-lg active:shadow-sm w-full sm:w-auto h-14 sm:h-16"
                >
                  Book a 30 min Clarity Call
                  <TrendingUp className="ml-3 h-5 w-5 text-yellow-400 transition-transform duration-300 group-hover:scale-110" />
                </Button>
              </a>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
