'use client';

import { useState, useEffect, useRef } from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { motion, useInView, useScroll, useTransform } from 'framer-motion';
import { ArrowRight, Users, Dumbbell, Heart, Trophy, Sparkles, Waves, Utensils, Target, Instagram, Facebook, Twitter, Youtube, ChevronLeft, ChevronRight, Mail, Phone, MapPin } from 'lucide-react';

export default function HomePage() {
  const pathname = usePathname();
  const [isVideoLoaded, setIsVideoLoaded] = useState(false);
  const [currentImageIndex, setCurrentImageIndex] = useState(0);
  const { scrollY } = useScroll();
  const opacity = useTransform(scrollY, [0, 300], [1, 0]);
  const scale = useTransform(scrollY, [0, 300], [1, 0.8]);

  // Gallery images from assets/images folder
  const galleryImages = [
    '/images/young-beautiful-sportive-girl-posing-dark-wall.jpg',
    '/images/young-athletic-man-jogging-running-track-while-exercising-health-club.jpg',
    '/images/woman-training-gym.jpg',
    '/images/woman-lying-exercising-abs.jpg',
    '/images/woman-jumping-with-rope-gym.jpg',
    '/images/silhouette-man-gym.jpg',
    '/images/serious-young-sports-lady-standing-black-wall.jpg',
    '/images/man-training-with-machine-medium-shot.jpg',
    '/images/man-training-gym.jpg',
    '/images/man-training-gym-side-view.jpg',
    '/images/man-exercising-with-kettlebell-full-shot.jpg',
    '/images/man-taking-break-gym.jpg',
    '/images/male-boxer-posing-his-powerful-back.jpg',
    '/images/handsome-man-training-summer-park.jpg',
    '/images/full-shot-man-doing-plank.jpg',
    '/images/full-body-image-sporty-brunette-female-doing-squats-with-barbell-gym-club.jpg',
  ];

  const featuresRef = useRef(null);
  const membershipRef = useRef(null);
  const galleryRef = useRef(null);
  const featuresInView = useInView(featuresRef, { once: true, amount: 0.2 });
  const membershipInView = useInView(membershipRef, { once: true, amount: 0.2 });
  const galleryInView = useInView(galleryRef, { once: true, amount: 0.2 });

  const nextImage = () => {
    setCurrentImageIndex((prev) => (prev + 1) % galleryImages.length);
  };

  const prevImage = () => {
    setCurrentImageIndex((prev) => (prev - 1 + galleryImages.length) % galleryImages.length);
  };

  useEffect(() => {
    const interval = setInterval(nextImage, 5000);
    return () => clearInterval(interval);
  }, []);

  return (
    <div className="min-h-screen bg-black text-white overflow-hidden">
      {/* Enhanced Navigation */}
      <motion.nav 
        initial={{ y: -100 }}
        animate={{ y: 0 }}
        transition={{ duration: 0.6, ease: "easeOut" }}
        className="fixed top-0 left-0 right-0 z-50 bg-black/95 backdrop-blur-2xl border-b border-[#87CEEB]/30 shadow-2xl shadow-[#87CEEB]/20"
      >
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex items-center justify-between h-28">
            {/* Logo - Bigger on Left */}
            <motion.div 
              whileHover={{ scale: 1.1 }}
              whileTap={{ scale: 0.95 }}
              className="flex-shrink-0"
            >
              <Link href="/">
                <motion.img 
                  src="/TheXlGymlogo.png" 
                  alt="The XL Gym" 
                  className="h-20 w-20 md:h-24 md:w-24"
                  whileHover={{ rotate: 360 }}
                  transition={{ duration: 0.6 }}
                />
              </Link>
            </motion.div>

            {/* Navigation Items - Closer Together */}
            <div className="hidden lg:flex items-center justify-center flex-1">
              <div className="flex items-center gap-8">
                {[
                  { href: '/', label: 'Home' },
                  { href: '/activities', label: 'Activities' },
                  { href: '/about', label: 'About' },
                  { href: '/contact', label: 'Contact' },
                ].map((item, index) => {
                  const isActive = pathname === item.href;
                  return (
                    <motion.div
                      key={item.href}
                      initial={{ opacity: 0, y: -20 }}
                      animate={{ opacity: 1, y: 0 }}
                      transition={{ delay: index * 0.1 }}
                    >
                      <Link 
                        href={item.href}
                        className={`relative px-3 py-2 font-bold text-lg transition-all duration-300 group ${
                          isActive 
                            ? 'text-[#87CEEB]' 
                            : 'text-white hover:text-[#87CEEB]'
                        }`}
                      >
                        {item.label}
                        {isActive && (
                          <motion.span
                            className="absolute bottom-0 left-0 w-full h-0.5 bg-gradient-to-r from-[#5AB9EA] to-[#87CEEB]"
                            layoutId="nav-underline"
                            transition={{ type: "spring", stiffness: 380, damping: 30 }}
                          />
                        )}
                        {!isActive && (
                          <motion.span
                            className="absolute bottom-0 left-0 w-0 h-0.5 bg-gradient-to-r from-[#5AB9EA] to-[#87CEEB] group-hover:w-full transition-all duration-300"
                          />
                        )}
                      </Link>
                    </motion.div>
                  );
                })}
              </div>
            </div>

            {/* Login Button - Right */}
            <motion.div
              initial={{ opacity: 0, scale: 0.8 }}
              animate={{ opacity: 1, scale: 1 }}
              transition={{ delay: 0.4 }}
              whileHover={{ scale: 1.05 }}
              whileTap={{ scale: 0.95 }}
              className="flex-shrink-0"
            >
              <Link 
                href="/login" 
                className="px-8 py-3.5 bg-gradient-to-r from-[#5AB9EA] via-[#6BC5F0] to-[#87CEEB] rounded-full font-bold text-white text-base shadow-xl shadow-[#87CEEB]/40 hover:shadow-2xl hover:shadow-[#87CEEB]/60 transition-all duration-300"
              >
                Login
              </Link>
            </motion.div>

            {/* Mobile Menu */}
            <div className="lg:hidden">
              <Link 
                href="/login" 
                className="px-4 py-2 bg-gradient-to-r from-[#5AB9EA] to-[#87CEEB] rounded-full text-sm font-semibold"
              >
                Login
              </Link>
            </div>
          </div>
        </div>
      </motion.nav>

      {/* Hero Section with Full-Screen Video */}
      <section className="relative h-screen w-full flex items-center justify-center overflow-hidden">
        {/* Video Background */}
        <div className="absolute inset-0 z-0">
          <video
            autoPlay
            loop
            muted
            playsInline
            className="w-full h-full object-cover"
            onLoadedData={() => setIsVideoLoaded(true)}
          >
            <source src="/mixboxing.mp4" type="video/mp4" />
            <source src="/Xlgym gif logo.mp4" type="video/mp4" />
          </video>
          {/* Enhanced Overlay */}
          <div className="absolute inset-0 bg-gradient-to-b from-black/85 via-black/75 to-black/90"></div>
          <div className="absolute inset-0 bg-[radial-gradient(circle_at_50%_50%,rgba(90,185,234,0.2),transparent_70%)]"></div>
        </div>

        {/* Content */}
        <motion.div 
          style={{ opacity, scale }}
          className="relative z-10 text-center px-4 sm:px-6 lg:px-8 max-w-6xl mx-auto"
        >
          <motion.div
            initial={{ opacity: 0, y: 30 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.2, duration: 0.8 }}
            className="mb-8"
          >
            <motion.h1 
              className="font-black leading-[0.95] tracking-[-0.02em]"
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ delay: 0.3, duration: 0.8 }}
            >
              <motion.span 
                className="block text-4xl sm:text-5xl md:text-6xl lg:text-7xl xl:text-8xl bg-gradient-to-r from-white via-[#87CEEB] to-[#5AB9EA] bg-clip-text text-transparent drop-shadow-2xl mb-1"
                initial={{ opacity: 0, scale: 0.9 }}
                animate={{ opacity: 1, scale: 1 }}
                transition={{ delay: 0.4, duration: 0.8, ease: "easeOut" }}
              >
                FITNESS IS LIFE
              </motion.span>
              <motion.span 
                className="block text-3xl sm:text-4xl md:text-5xl lg:text-6xl xl:text-7xl text-white drop-shadow-2xl font-black tracking-[-0.02em]"
                initial={{ opacity: 0, scale: 0.9 }}
                animate={{ opacity: 1, scale: 1 }}
                transition={{ delay: 0.6, duration: 0.8, ease: "easeOut" }}
              >
                BY THE GYM
              </motion.span>
            </motion.h1>
          </motion.div>
          <motion.p 
            className="text-base sm:text-lg md:text-xl text-white/85 mb-12 font-light tracking-wide max-w-2xl mx-auto"
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.8, duration: 0.8 }}
          >
            Transform Your Body, Transform Your Life
          </motion.p>
          <motion.div 
            className="flex flex-col sm:flex-row items-center justify-center gap-6"
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.9, duration: 0.8 }}
          >
            <motion.div whileHover={{ scale: 1.05 }} whileTap={{ scale: 0.95 }}>
              <Link
                href="/activities"
                className="group px-10 py-5 bg-gradient-to-r from-[#5AB9EA] via-[#6BC5F0] to-[#87CEEB] rounded-full font-bold text-xl text-white shadow-2xl shadow-[#87CEEB]/40 hover:shadow-[#87CEEB]/60 transition-all duration-300 flex items-center gap-3"
              >
                Explore Activities
                <ArrowRight className="w-6 h-6 group-hover:translate-x-1 transition-transform" />
              </Link>
            </motion.div>
            <motion.div whileHover={{ scale: 1.05 }} whileTap={{ scale: 0.95 }}>
              <Link
                href="/contact"
                className="px-10 py-5 border-3 border-white/50 rounded-full font-bold text-xl text-white hover:bg-white/10 hover:border-white/70 transition-all duration-300 backdrop-blur-sm"
              >
                Get Started
              </Link>
            </motion.div>
          </motion.div>
        </motion.div>

        {/* Enhanced Scroll Indicator */}
        <motion.div 
          className="absolute bottom-12 left-1/2 transform -translate-x-1/2 z-10"
          animate={{ y: [0, 12, 0] }}
          transition={{ duration: 2, repeat: Infinity }}
        >
          <div className="w-7 h-12 border-2 border-white/50 rounded-full flex items-start justify-center p-2 backdrop-blur-md bg-white/10 shadow-lg">
            <motion.div 
              className="w-2 h-4 bg-white rounded-full"
              animate={{ y: [0, 16, 0] }}
              transition={{ duration: 2, repeat: Infinity }}
            />
          </div>
        </motion.div>
      </section>

      {/* Features Section */}
      <section ref={featuresRef} className="py-40 bg-gradient-to-b from-black via-gray-950 to-black relative overflow-hidden">
        <div className="absolute inset-0 bg-[radial-gradient(circle_at_30%_50%,rgba(90,185,234,0.12),transparent_50%)]"></div>
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative z-10">
          <motion.div 
            className="text-center mb-24"
            initial={{ opacity: 0, y: 30 }}
            animate={featuresInView ? { opacity: 1, y: 0 } : {}}
            transition={{ duration: 0.8 }}
          >
            <h2 className="text-5xl md:text-6xl lg:text-7xl font-black mb-8 tracking-tight bg-gradient-to-r from-[#5AB9EA] via-[#87CEEB] to-[#5AB9EA] bg-clip-text text-transparent">
              Why Choose The XL Gym?
            </h2>
            <p className="text-2xl md:text-3xl text-white/90 max-w-4xl mx-auto font-light leading-relaxed">
              State-of-the-art facilities and world-class trainers to help you achieve your fitness goals
            </p>
          </motion.div>

          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-10">
            {[
              {
                icon: <Dumbbell className="w-12 h-12" />,
                title: 'Premium Equipment',
                description: 'Latest fitness equipment from top brands for the ultimate workout experience'
              },
              {
                icon: <Users className="w-12 h-12" />,
                title: 'Expert Trainers',
                description: 'Certified personal trainers dedicated to your success and fitness journey'
              },
              {
                icon: <Heart className="w-12 h-12" />,
                title: 'Body Composition',
                description: 'Advanced InBody analysis to track your progress and optimize your training'
              },
              {
                icon: <Trophy className="w-12 h-12" />,
                title: 'Multiple Locations',
                description: 'Convenient locations across the city to fit your lifestyle'
              },
              {
                icon: <Sparkles className="w-12 h-12" />,
                title: 'Group Classes',
                description: 'Spivi spinning, CrossFit, and specialized group training sessions'
              },
              {
                icon: <Utensils className="w-12 h-12" />,
                title: 'Nutrition Support',
                description: 'Personalized nutrition plans and meal guidance from certified nutritionists'
              }
            ].map((feature, index) => (
              <motion.div
                key={index}
                initial={{ opacity: 0, y: 50 }}
                animate={featuresInView ? { opacity: 1, y: 0 } : {}}
                transition={{ delay: index * 0.1, duration: 0.6, ease: "easeOut" }}
                whileHover={{ y: -12, scale: 1.03 }}
                className="group relative p-10 bg-gradient-to-br from-gray-900/90 via-gray-800/60 to-gray-900/90 rounded-3xl border-2 border-white/10 hover:border-[#87CEEB]/60 transition-all duration-500 hover:shadow-2xl hover:shadow-[#87CEEB]/30 backdrop-blur-md overflow-visible"
              >
                {/* Gradient overlay on hover */}
                <div className="absolute inset-0 bg-gradient-to-br from-[#5AB9EA]/0 via-[#87CEEB]/0 to-[#5AB9EA]/0 group-hover:from-[#5AB9EA]/10 group-hover:via-[#87CEEB]/5 group-hover:to-[#5AB9EA]/10 transition-all duration-500 rounded-3xl"></div>
                
                <div className="relative z-10">
                  <motion.div 
                    className="mb-6"
                    initial={{ opacity: 0, scale: 0.8 }}
                    animate={featuresInView ? { opacity: 1, scale: 1 } : {}}
                    transition={{ delay: index * 0.1 + 0.2, duration: 0.5 }}
                    whileHover={{ 
                      scale: 1.3,
                      y: -8,
                      transition: { 
                        type: "spring",
                        stiffness: 400,
                        damping: 15
                      }
                    }}
                  >
                    <motion.div
                      className="text-[#87CEEB] [&>svg]:stroke-[#87CEEB]"
                      whileHover={{
                        rotate: [0, -10, 10, -10, 0],
                        transition: {
                          type: "tween",
                          duration: 0.6,
                          ease: "easeInOut"
                        }
                      }}
                    >
                      {feature.icon}
                    </motion.div>
                  </motion.div>
                  <h3 className="text-3xl font-black mb-4 text-white tracking-tight">{feature.title}</h3>
                  <p className="text-white/85 leading-relaxed text-lg">{feature.description}</p>
                </div>
              </motion.div>
            ))}
          </div>
        </div>
      </section>

      {/* Membership Tiers */}
      <section ref={membershipRef} className="py-40 bg-black relative overflow-hidden">
        <div className="absolute inset-0 bg-[radial-gradient(circle_at_70%_50%,rgba(135,206,235,0.12),transparent_50%)]"></div>
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative z-10">
          <motion.div 
            className="text-center mb-24"
            initial={{ opacity: 0, y: 30 }}
            animate={membershipInView ? { opacity: 1, y: 0 } : {}}
            transition={{ duration: 0.8 }}
          >
            <h2 className="text-5xl md:text-6xl lg:text-7xl font-black mb-8 tracking-tight bg-gradient-to-r from-[#5AB9EA] via-[#87CEEB] to-[#5AB9EA] bg-clip-text text-transparent">
              Choose Your Journey
            </h2>
            <p className="text-2xl md:text-3xl text-white/90 font-light">Membership plans designed for every fitness goal</p>
          </motion.div>

          <div className="grid grid-cols-1 md:grid-cols-3 gap-10">
            {[
              {
                name: 'Gold',
                color: 'from-yellow-400 via-yellow-500 to-yellow-600',
                price: 'Starting at',
                features: [
                  'Initial Formalities',
                  'InBody + Measurement',
                  'Nutrition Counselling',
                  'Card Planning',
                  'Gym Access',
                  '45-Day Reassessment'
                ]
              },
              {
                name: 'Platinum',
                color: 'from-purple-400 via-purple-500 to-purple-600',
                price: 'Starting at',
                features: [
                  'All Gold Benefits',
                  'CrossFit Training',
                  'Spivi Spinning',
                  'Nutrition Plan',
                  'Enhanced Support',
                  '45-Day Reassessment'
                ],
                popular: true
              },
              {
                name: 'Diamond',
                color: 'from-blue-400 via-blue-500 to-blue-600',
                price: '5-Year Fitness Journey',
                features: [
                  'All Platinum Benefits',
                  'VIP Locker Access',
                  'Premium Amenities',
                  'Priority Booking',
                  'Exclusive Classes',
                  'Lifetime Support'
                ]
              }
            ].map((tier, index) => (
              <motion.div
                key={index}
                initial={{ opacity: 0, y: 50 }}
                animate={membershipInView ? { opacity: 1, y: 0 } : {}}
                transition={{ delay: index * 0.2, duration: 0.6 }}
                whileHover={{ y: -12, scale: 1.03 }}
                className={`relative p-10 rounded-3xl border-2 ${
                  tier.popular
                    ? 'border-[#87CEEB] bg-gradient-to-br from-gray-900 via-gray-800 to-gray-900 scale-105 shadow-2xl shadow-[#87CEEB]/40'
                    : 'border-white/10 bg-gradient-to-br from-gray-900/90 via-gray-800/60 to-gray-900/90'
                } backdrop-blur-md overflow-hidden`}
              >
                {/* Animated background gradient */}
                <div className={`absolute inset-0 bg-gradient-to-br ${tier.color} opacity-0 group-hover:opacity-5 transition-opacity duration-500`}></div>
                
                {tier.popular && (
                  <motion.div 
                    className="absolute -top-5 left-1/2 transform -translate-x-1/2 px-8 py-2 bg-gradient-to-r from-[#5AB9EA] to-[#87CEEB] rounded-full text-sm font-black text-white shadow-xl"
                    animate={{ scale: [1, 1.05, 1] }}
                    transition={{ duration: 2, repeat: Infinity }}
                  >
                    Most Popular
                  </motion.div>
                )}
                <div className="relative z-10">
                  <div className={`text-6xl font-black mb-4 bg-gradient-to-r ${tier.color} bg-clip-text text-transparent`}>
                    {tier.name}
                  </div>
                  <div className="text-white mb-10 text-xl font-medium">{tier.price}</div>
                  <ul className="space-y-4 mb-12">
                    {tier.features.map((feature, i) => (
                      <motion.li 
                        key={i} 
                        className="flex items-start gap-3 text-white"
                        initial={{ opacity: 0, x: -20 }}
                        animate={membershipInView ? { opacity: 1, x: 0 } : {}}
                        transition={{ delay: index * 0.2 + i * 0.05 }}
                      >
                        <Target className="w-6 h-6 text-[#87CEEB] mt-0.5 flex-shrink-0" />
                        <span className="text-lg text-white">{feature}</span>
                      </motion.li>
                    ))}
                  </ul>
                  <motion.div whileHover={{ scale: 1.05 }} whileTap={{ scale: 0.95 }}>
                    <Link
                      href="/contact"
                      className={`block w-full text-center py-4 rounded-full font-black text-lg text-white transition-all ${
                        tier.popular
                          ? 'bg-gradient-to-r from-[#5AB9EA] to-[#87CEEB] hover:shadow-xl hover:shadow-[#87CEEB]/50'
                          : 'bg-white/10 hover:bg-white/20 border-2 border-white/20'
                      }`}
                    >
                      Learn More
                    </Link>
                  </motion.div>
                </div>
              </motion.div>
            ))}
          </div>
        </div>
      </section>

      {/* Gallery Section */}
      <section ref={galleryRef} className="py-40 bg-gradient-to-b from-black via-gray-950 to-black relative overflow-hidden">
        <div className="absolute inset-0 bg-[radial-gradient(circle_at_50%_50%,rgba(90,185,234,0.15),transparent_70%)]"></div>
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative z-10">
          <motion.div 
            className="text-center mb-24"
            initial={{ opacity: 0, y: 30 }}
            animate={galleryInView ? { opacity: 1, y: 0 } : {}}
            transition={{ duration: 0.8 }}
          >
            <h2 className="text-5xl md:text-6xl lg:text-7xl font-black mb-8 tracking-tight bg-gradient-to-r from-[#5AB9EA] via-[#87CEEB] to-[#5AB9EA] bg-clip-text text-transparent">
              Our Gallery
            </h2>
            <p className="text-2xl md:text-3xl text-white/90 font-light">See our state-of-the-art facilities and vibrant community</p>
          </motion.div>

          {/* Main Featured Image */}
          <motion.div 
            className="relative mb-12 rounded-3xl overflow-hidden shadow-2xl"
            initial={{ opacity: 0, scale: 0.9 }}
            animate={galleryInView ? { opacity: 1, scale: 1 } : {}}
            transition={{ duration: 0.8 }}
          >
            <div className="aspect-[16/9] relative group">
              <motion.img
                key={currentImageIndex}
                src={galleryImages[currentImageIndex]}
                alt={`Gallery image ${currentImageIndex + 1}`}
                className="w-full h-full object-cover"
                initial={{ opacity: 0, scale: 1.1 }}
                animate={{ opacity: 1, scale: 1 }}
                transition={{ duration: 0.6 }}
              />
              <div className="absolute inset-0 bg-gradient-to-t from-black/70 via-transparent to-transparent"></div>
              <motion.button
                onClick={prevImage}
                whileHover={{ scale: 1.1 }}
                whileTap={{ scale: 0.9 }}
                className="absolute left-6 top-1/2 -translate-y-1/2 p-4 bg-black/70 backdrop-blur-md rounded-full text-white hover:bg-black/90 transition-all shadow-xl"
              >
                <ChevronLeft className="w-7 h-7" />
              </motion.button>
              <motion.button
                onClick={nextImage}
                whileHover={{ scale: 1.1 }}
                whileTap={{ scale: 0.9 }}
                className="absolute right-6 top-1/2 -translate-y-1/2 p-4 bg-black/70 backdrop-blur-md rounded-full text-white hover:bg-black/90 transition-all shadow-xl"
              >
                <ChevronRight className="w-7 h-7" />
              </motion.button>
              <div className="absolute bottom-6 left-1/2 transform -translate-x-1/2 flex gap-2">
                {galleryImages.map((_, idx) => (
                  <motion.div
                    key={idx}
                    className={`h-2 rounded-full transition-all ${
                      idx === currentImageIndex ? 'w-8 bg-[#87CEEB]' : 'w-2 bg-white/40'
                    }`}
                    animate={{ width: idx === currentImageIndex ? 32 : 8 }}
                  />
                ))}
              </div>
            </div>
          </motion.div>

          {/* Thumbnail Grid */}
          <motion.div 
            className="grid grid-cols-2 md:grid-cols-4 gap-6"
            initial={{ opacity: 0, y: 30 }}
            animate={galleryInView ? { opacity: 1, y: 0 } : {}}
            transition={{ delay: 0.3, duration: 0.8 }}
          >
            {galleryImages.slice(0, 8).map((img, index) => (
              <motion.div
                key={`thumb-${index}`}
                whileHover={{ scale: 1.05, y: -5 }}
                whileTap={{ scale: 0.95 }}
                onClick={() => setCurrentImageIndex(index)}
                className={`aspect-square rounded-2xl overflow-hidden cursor-pointer border-3 transition-all shadow-xl ${
                  currentImageIndex === index 
                    ? 'border-[#87CEEB] shadow-[#87CEEB]/50 ring-4 ring-[#87CEEB]/30' 
                    : 'border-white/20 hover:border-white/40'
                }`}
              >
                <img 
                  src={img} 
                  alt={`Gallery thumbnail ${index + 1}`} 
                  className="w-full h-full object-cover"
                  loading="lazy"
                  onError={(e) => {
                    console.error('Thumbnail failed to load:', img);
                    // Fallback to logo if image fails
                    e.currentTarget.src = '/TheXlGymlogo.png';
                  }}
                />
              </motion.div>
            ))}
          </motion.div>
        </div>
      </section>

      {/* Enhanced CTA Section */}
      <section className="py-48 bg-gradient-to-r from-[#5AB9EA] via-[#6BC5F0] to-[#87CEEB] relative overflow-hidden">
        {/* Animated Background Elements */}
        <div className="absolute inset-0 bg-[radial-gradient(circle_at_50%_50%,rgba(255,255,255,0.2),transparent_70%)]"></div>
        <motion.div 
          className="absolute top-0 left-0 w-96 h-96 bg-white/10 rounded-full blur-3xl"
          animate={{ 
            x: [0, 100, 0],
            y: [0, 50, 0],
            scale: [1, 1.2, 1]
          }}
          transition={{ duration: 20, repeat: Infinity }}
        />
        <motion.div 
          className="absolute bottom-0 right-0 w-96 h-96 bg-white/10 rounded-full blur-3xl"
          animate={{ 
            x: [0, -100, 0],
            y: [0, -50, 0],
            scale: [1, 1.2, 1]
          }}
          transition={{ duration: 20, repeat: Infinity, delay: 10 }}
        />
        
        <div className="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8 text-center relative z-10">
          <motion.div
            initial={{ opacity: 0, y: 30 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true }}
            transition={{ duration: 0.8 }}
          >
            <motion.h2 
              className="text-5xl md:text-6xl lg:text-7xl xl:text-8xl font-black mb-8 text-white tracking-tight"
              initial={{ opacity: 0, y: 20 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true }}
              transition={{ delay: 0.1, duration: 0.8 }}
            >
              Ready to Start Your Fitness Journey?
            </motion.h2>
            <motion.p 
              className="text-xl md:text-2xl lg:text-3xl text-white/95 mb-12 font-light max-w-4xl mx-auto leading-relaxed"
              initial={{ opacity: 0, y: 20 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true }}
              transition={{ delay: 0.2, duration: 0.8 }}
            >
              Join thousands of members who have transformed their lives at The XL Gym
            </motion.p>
          </motion.div>
          
          <motion.div 
            className="flex flex-col sm:flex-row items-center justify-center gap-6"
            initial={{ opacity: 0, y: 20 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true }}
            transition={{ delay: 0.4, duration: 0.8 }}
          >
            <motion.div 
              whileHover={{ scale: 1.05, y: -2 }} 
              whileTap={{ scale: 0.95 }}
            >
              <Link
                href="/contact"
                className="group px-14 py-7 bg-white text-[#5AB9EA] rounded-full font-black text-xl shadow-2xl hover:shadow-3xl transition-all duration-300 flex items-center gap-3"
              >
                Get Started Today
                <ArrowRight className="w-6 h-6 group-hover:translate-x-1 transition-transform" />
              </Link>
            </motion.div>
            <motion.div 
              whileHover={{ scale: 1.05, y: -2 }} 
              whileTap={{ scale: 0.95 }}
            >
              <Link
                href="/activities"
                className="px-14 py-7 border-3 border-white rounded-full font-black text-xl text-white hover:bg-white/10 transition-all duration-300 backdrop-blur-sm"
              >
                View Activities
              </Link>
            </motion.div>
          </motion.div>
        </div>
      </section>

      {/* Enhanced Footer */}
      <footer className="bg-black border-t-2 border-[#87CEEB]/30 py-20 relative overflow-hidden">
        <div className="absolute inset-0 bg-[radial-gradient(circle_at_50%_0%,rgba(90,185,234,0.08),transparent_50%)]"></div>
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative z-10">
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-12 mb-16">
            {/* Brand Section */}
            <motion.div
              initial={{ opacity: 0, y: 20 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true }}
              transition={{ duration: 0.6 }}
              className="lg:col-span-1"
            >
              <div className="flex items-center space-x-3 mb-6">
                <motion.img 
                  src="/TheXlGymlogo.png" 
                  alt="The XL Gym" 
                  className="h-14 w-14"
                  whileHover={{ rotate: 360 }}
                  transition={{ duration: 0.6 }}
                />
              </div>
              <p className="text-white/80 text-base leading-relaxed mb-8">
                Fitness is life by the gym. Transform your body, transform your life.
              </p>
              <div className="flex items-center space-x-4">
                {[
                  { icon: Instagram, href: '#', label: 'Instagram' },
                  { icon: Facebook, href: '#', label: 'Facebook' },
                  { icon: Twitter, href: '#', label: 'Twitter' },
                  { icon: Youtube, href: '#', label: 'YouTube' },
                ].map((social, index) => (
                  <motion.a
                    key={index}
                    href={social.href}
                    whileHover={{ scale: 1.2, y: -3 }}
                    whileTap={{ scale: 0.9 }}
                    className="p-3 bg-white/5 rounded-xl hover:bg-[#87CEEB]/20 transition-all border border-white/10 hover:border-[#87CEEB]/30"
                    aria-label={social.label}
                  >
                    <social.icon className="w-6 h-6 text-white/70 hover:text-[#87CEEB]" />
                  </motion.a>
                ))}
              </div>
            </motion.div>

            {/* Quick Links */}
            <motion.div
              initial={{ opacity: 0, y: 20 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true }}
              transition={{ delay: 0.1, duration: 0.6 }}
            >
              <h3 className="text-white font-black mb-8 text-xl">Quick Links</h3>
              <ul className="space-y-4">
                {[
                  { href: '/', label: 'Home' },
                  { href: '/activities', label: 'Activities' },
                  { href: '/about', label: 'About' },
                  { href: '/contact', label: 'Contact' },
                ].map((link, index) => (
                  <motion.li 
                    key={index}
                    whileHover={{ x: 5 }}
                  >
                    <Link href={link.href} className="text-white/70 hover:text-[#87CEEB] transition-colors duration-300 text-lg font-medium">
                      {link.label}
                    </Link>
                  </motion.li>
                ))}
              </ul>
            </motion.div>

            {/* Membership */}
            <motion.div
              initial={{ opacity: 0, y: 20 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true }}
              transition={{ delay: 0.2, duration: 0.6 }}
            >
              <h3 className="text-white font-black mb-8 text-xl">Membership</h3>
              <ul className="space-y-4">
                {[
                  { href: '/activities#gold', label: 'Gold' },
                  { href: '/activities#platinum', label: 'Platinum' },
                  { href: '/activities#diamond', label: 'Diamond' },
                ].map((link, index) => (
                  <motion.li 
                    key={index}
                    whileHover={{ x: 5 }}
                  >
                    <Link href={link.href} className="text-white/70 hover:text-[#87CEEB] transition-colors duration-300 text-lg font-medium">
                      {link.label}
                    </Link>
                  </motion.li>
                ))}
              </ul>
            </motion.div>

            {/* Contact Info */}
            <motion.div
              initial={{ opacity: 0, y: 20 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true }}
              transition={{ delay: 0.3, duration: 0.6 }}
            >
              <h3 className="text-white font-black mb-8 text-xl">Contact</h3>
              <ul className="space-y-4">
                <motion.li 
                  className="flex items-center gap-3 text-white/70 hover:text-[#87CEEB] transition-colors"
                  whileHover={{ x: 5 }}
                >
                  <Phone className="w-5 h-5 text-[#87CEEB]" />
                  <span className="text-lg font-medium">+91 XXXXX XXXXX</span>
                </motion.li>
                <motion.li 
                  className="flex items-center gap-3 text-white/70 hover:text-[#87CEEB] transition-colors"
                  whileHover={{ x: 5 }}
                >
                  <Mail className="w-5 h-5 text-[#87CEEB]" />
                  <span className="text-lg font-medium">info@thexlgym.com</span>
                </motion.li>
                <motion.li 
                  className="flex items-center gap-3 text-white/70 hover:text-[#87CEEB] transition-colors"
                  whileHover={{ x: 5 }}
                >
                  <MapPin className="w-5 h-5 text-[#87CEEB]" />
                  <span className="text-lg font-medium">Multiple Locations</span>
                </motion.li>
                <motion.li 
                  className="pt-4"
                  whileHover={{ x: 5 }}
                >
                  <Link href="/login" className="text-white/70 hover:text-[#87CEEB] transition-colors duration-300 text-lg font-medium">
                    Member Login
                  </Link>
                </motion.li>
              </ul>
            </motion.div>
          </div>
          
          {/* Bottom Bar */}
          <motion.div 
            className="pt-12 border-t-2 border-white/10"
            initial={{ opacity: 0 }}
            whileInView={{ opacity: 1 }}
            viewport={{ once: true }}
            transition={{ delay: 0.4, duration: 0.6 }}
          >
            <div className="flex flex-col md:flex-row items-center justify-between gap-4">
              <p className="text-white/60 text-base">
                &copy; {new Date().getFullYear()} The XL Gym. All rights reserved.
              </p>
              <div className="flex items-center gap-6 text-sm text-white/60">
                <Link href="#" className="hover:text-[#87CEEB] transition-colors">Privacy Policy</Link>
                <Link href="#" className="hover:text-[#87CEEB] transition-colors">Terms of Service</Link>
                <Link href="#" className="hover:text-[#87CEEB] transition-colors">Cookie Policy</Link>
              </div>
            </div>
          </motion.div>
        </div>
      </footer>
    </div>
  );
}
