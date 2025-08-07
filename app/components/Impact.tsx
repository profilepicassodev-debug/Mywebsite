'use client';

import { useState, useEffect, useRef } from 'react';
import { ArrowRight, TrendingUp } from 'lucide-react';
import { Swiper, SwiperSlide } from 'swiper/react';
import { Pagination, Autoplay } from 'swiper/modules';
import 'swiper/css';
import 'swiper/css/pagination';

interface StatItem {
  label: string;
  value: string;
  description: string;
}

interface SuccessStory {
  name: string;
  description: string;
  stats: StatItem[];
  image: string;
}

const successStories: SuccessStory[] = [
  {
    name: "Partner @ IBM Consulting",
    description: "Profile Picasso helped this client go from silent to seen on LinkedIn — with a system that delivered consistent reach, better visibility, and sharp growth in engagement within just 90 days.",
    stats: [
      { label: "IMPRESSIONS", value: "+1,367.4%", description: "From almost zero to 18,694 impressions in 90 days." },
      { label: "ENGAGEMENTS", value: "+2,890%", description: "Jumped to 598 engagements, including 527 reactions and 69 comments." },
      { label: "AUDIENCE GROWTH", value: "+978.5%", description: "Reached 4,713 members — 10x visibility over the previous 90 days." }
    ],
    image: "https://cdn.prod.website-files.com/6839917877ab78ff3e81f250/683d9e967f650cb8f156f19a_Impression-3.avif"
  },
  {
    name: "Georges Salem",
    description: "Profile Picasso helped this client turn their offline authority into online traction by leveraging timely industry news and updates to keep them top-of-mind on LinkedIn within the first 90 days.",
    stats: [
      { label: "IMPRESSIONS", value: "+382,363%", description: "From near-zero to 72,761 impressions in 90 days." },
      { label: "ENGAGEMENTS", value: "+1,215", description: "Includes 1,128 reactions, 74 comments, and 13 reposts — from cold to conversation-worthy." },
      { label: "AUDIENCE GROWTH", value: "+95.3%", description: "Follower count nearly doubled to 3,877, with consistent daily growth." }
    ],
    image: "https://cdn.prod.website-files.com/6839917877ab78ff3e81f250/683dcab36c8090c71ec160c1_Impression-2.avif"
  },
  {
    name: "Sundar Sampath",
    description: "Profile Picasso helped this client transform their LinkedIn presence with strategic content, consistent storytelling, and data-backed execution — leading to massive spikes in visibility, reach, and brand engagement.",
    stats: [
      { label: "IMPRESSIONS", value: "+1,143.7%", description: "Over the past 90 days, impressions grew from nearly zero to 26,690." },
      { label: "ENGAGEMENTS", value: "+888.9%", description: "Engagements jumped to 623, with 580+ reactions and consistent post activity." },
      { label: "AUDIENCE GROWTH", value: "+40.9%", description: "Follower base grew to 2,195, with spikes in both reach and engagement." }
    ],
    image: "https://cdn.prod.website-files.com/6839917877ab78ff3e81f250/683d844ec8b459f517276f52_Impression-1.avif"
  }
];

export default function Impact() {
  const [activeIndex, setActiveIndex] = useState(0);
  const [isVisible, setIsVisible] = useState(false);
  const sectionRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const currentRef = sectionRef.current;
    if (!currentRef) return;

    const observer = new IntersectionObserver(
      ([entry]) => {
        if (entry.isIntersecting) {
          setIsVisible(true);
        }
      },
      {
        threshold: 0.1,
        rootMargin: '0px 0px -50px 0px'
      }
    );

    observer.observe(currentRef);

    return () => {
      observer.unobserve(currentRef);
    };
  }, []);

  const handleSlideChange = (swiper: any) => {
    setActiveIndex(swiper.activeIndex);
  };

  return (
    <section 
      id="impact" 
      ref={sectionRef}
      className={`py-20 relative overflow-hidden bg-gradient-to-b from-white to-gray-50 transition-all duration-1000 ${isVisible ? 'opacity-100 translate-y-0' : 'opacity-0 translate-y-10'}`}
    >
      <div className="absolute inset-0 bg-[url('https://assets.website-files.com/63f25528689b7270f8dbe93b/63f5d3c7e4d3b16f0e1b3b3a_noise.png')] opacity-5"></div>
      <div className="absolute inset-0 bg-gradient-to-b from-blue-50 via-white to-gray-50"></div>
      
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative z-10">
        <div className="text-center mb-16">
          <div className="inline-flex items-center px-6 py-3 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border border-blue-100 rounded-full mb-6 backdrop-blur-sm shadow-sm">
            <TrendingUp className="h-5 w-5 text-blue-600 mr-2" />
            <span className="text-blue-700 text-sm font-semibold tracking-wider">PROVEN RESULTS</span>
          </div>
          <h2 className="text-4xl sm:text-5xl md:text-6xl font-black text-gray-900 mb-6">
            Real Impact, <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">Measurable Results</span>
          </h2>
          <p className="text-xl text-gray-600 max-w-3xl mx-auto leading-relaxed">
            See how we&apos;ve helped professionals and businesses transform their online presence
          </p>
        </div>

        {/* Desktop Grid */}
        <div className="hidden md:grid md:grid-cols-3 gap-8 mb-16">
          {successStories.map((story, index) => (
            <div 
              key={index}
              className="bg-white backdrop-blur-sm rounded-2xl p-8 border border-gray-200 hover:border-blue-300 transition-all duration-500 hover:-translate-y-2 shadow-lg hover:shadow-xl hover:shadow-blue-100"
            >
              <div className="h-full flex flex-col">
                <div className="flex-1">
                  <h3 className="text-2xl font-bold text-gray-900 mb-4">{story.name}</h3>
                  <p className="text-gray-600 mb-6">{story.description}</p>
                  
                  <div className="space-y-4">
                    {story.stats.map((stat, statIndex) => (
                      <div key={statIndex} className="bg-gradient-to-br from-blue-50 to-indigo-50 p-5 rounded-xl border border-gray-100 hover:border-blue-200 transition-colors duration-300">
                        <p className="text-xs font-semibold text-blue-600 uppercase tracking-wider mb-2">{stat.label}</p>
                        <p className="text-2xl font-bold bg-gradient-to-r from-blue-600 to-indigo-600 bg-clip-text text-transparent mb-2">
                          {stat.value}
                        </p>
                        <p className="text-sm text-gray-600">{stat.description}</p>
                      </div>
                    ))}
                  </div>
                </div>
                
                <div className="mt-8 pt-6 border-t border-gray-200">
                  <button className="w-full py-3 px-6 bg-gray-900 text-white font-medium rounded-lg border border-gray-800 hover:border-transparent transition-all duration-300 transform hover:-translate-y-0.5 flex items-center justify-center">
                    <span>View Case Study</span>
                    <ArrowRight className="ml-2 h-4 w-4 text-yellow-400" />
                  </button>
                </div>
              </div>
            </div>
          ))}
        </div>

        {/* Mobile Carousel */}
        <div className="md:hidden relative">
          <Swiper
            modules={[Pagination, Autoplay]}
            spaceBetween={24}
            slidesPerView={1}
            pagination={{ 
              clickable: true,
              el: '.swiper-pagination',
              bulletClass: 'swiper-pagination-bullet !bg-blue-500 !opacity-50',
              bulletActiveClass: '!opacity-100',
            }}
            autoplay={{
              delay: 5000,
              disableOnInteraction: false,
            }}
            loop={true}
            onSlideChange={handleSlideChange}
            className="pb-12"
          >
            {successStories.map((story, index) => (
              <SwiperSlide key={index}>
                <div className="bg-gradient-to-b from-blue-800/30 to-blue-900/50 backdrop-blur-sm rounded-2xl p-8 border border-blue-700/30 hover:border-blue-500/50 transition-all duration-500 hover:-translate-y-2 shadow-lg mx-4">
                  <div className="h-full flex flex-col">
                    <div className="flex-1">
                      <h3 className="text-xl font-bold text-white mb-4">{story.name}</h3>
                      <p className="text-blue-100 mb-6">{story.description}</p>
                      
                      <div className="space-y-4">
                        {story.stats.map((stat, statIndex) => (
                          <div key={statIndex} className="bg-blue-900/30 p-4 rounded-xl border border-blue-800/30">
                            <p className="text-sm font-semibold text-cyan-300 mb-1">{stat.label}</p>
                            <p className="text-2xl font-bold bg-gradient-to-r from-cyan-300 to-blue-300 bg-clip-text text-transparent mb-2">
                              {stat.value}
                            </p>
                            <p className="text-sm text-blue-200">{stat.description}</p>
                          </div>
                        ))}
                      </div>
                    </div>
                    
                    <div className="mt-6 pt-4">
                      <button className="w-full py-3 px-6 bg-gray-900 text-white font-medium rounded-lg border border-gray-800 hover:border-transparent transition-all duration-300 transform hover:-translate-y-0.5 flex items-center justify-center">
                        <span>View Case Study</span>
                        <ArrowRight className="ml-2 h-4 w-4 text-yellow-400" />
                      </button>
                    </div>
                  </div>
                </div>
              </SwiperSlide>
            ))}
          </Swiper>
          <div className="swiper-pagination mt-6 flex justify-center space-x-2"></div>
        </div>

        {/* CTA Button */}
        <div className="mt-16 text-center">
          <div className="inline-block">
            <button 
              className="flex items-center justify-center bg-gray-900 text-white font-semibold text-base px-8 py-4 rounded-full 
                        border border-gray-800 hover:border-transparent
                        transform transition-all duration-300 hover:-translate-y-0.5 active:translate-y-0
                        shadow-md hover:shadow-lg active:shadow-sm"
            >
              <span>Get Started with Profile Picasso</span>
              <TrendingUp className="h-5 w-5 ml-3 text-yellow-400" />
            </button>
          </div>
        </div>
      </div>
    </section>
  );
}
