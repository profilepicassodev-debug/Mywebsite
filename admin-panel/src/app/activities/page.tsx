'use client';

import { useRef } from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { motion, useInView } from 'framer-motion';
import { Dumbbell, Heart, Users, Sparkles, Waves, Utensils, Target, CheckCircle, ArrowRight, Instagram, Facebook, Twitter, Youtube, Mail, Phone, MapPin } from 'lucide-react';

export default function ActivitiesPage() {
  const pathname = usePathname();
  const activitiesRef = useRef(null);
  const membershipRef = useRef(null);
  const activitiesInView = useInView(activitiesRef, { once: true, amount: 0.2 });
  const membershipInView = useInView(membershipRef, { once: true, amount: 0.2 });

  return (
    <div className="min-h-screen bg-black text-white">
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

      {/* Hero Section */}
      <section className="pt-40 pb-24 bg-gradient-to-b from-black via-gray-950 to-black relative overflow-hidden">
        <div className="absolute inset-0 bg-[radial-gradient(circle_at_50%_50%,rgba(90,185,234,0.12),transparent_70%)]"></div>
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 text-center relative z-10">
          <motion.h1 
            className="text-6xl md:text-7xl lg:text-8xl font-black mb-8 tracking-tight"
            initial={{ opacity: 0, y: 30 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.8 }}
          >
            <span className="bg-gradient-to-r from-[#5AB9EA] via-[#87CEEB] to-[#5AB9EA] bg-clip-text text-transparent">
              Our Activities
            </span>
          </motion.h1>
          <motion.p 
            className="text-2xl md:text-3xl text-white/90 max-w-4xl mx-auto font-light leading-relaxed"
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.2, duration: 0.8 }}
          >
            Discover a wide range of fitness activities and services designed to help you achieve your goals
          </motion.p>
        </div>
      </section>

      {/* Activities Grid */}
      <section ref={activitiesRef} className="py-32 bg-black relative overflow-hidden">
        <div className="absolute inset-0 bg-[radial-gradient(circle_at_30%_50%,rgba(90,185,234,0.1),transparent_50%)]"></div>
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative z-10">
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-10">
            {[
              {
                icon: <Dumbbell className="w-14 h-14" />,
                title: 'Gym Training',
                description: 'State-of-the-art equipment for strength training, cardio, and functional fitness',
                features: ['Free Weights', 'Cardio Machines', 'Functional Training', 'General Trainers'],
                image: '/images/man-training-gym.jpg'
              },
              {
                icon: <Heart className="w-14 h-14" />,
                title: 'Body Composition Analysis',
                description: 'Advanced InBody analysis to track muscle mass, body fat, and overall health metrics',
                features: ['InBody 270 Analysis', 'Progress Tracking', 'Detailed Reports', 'Nutrition Guidance'],
                image: '/images/serious-young-sports-lady-standing-black-wall.jpg'
              },
              {
                icon: <Users className="w-14 h-14" />,
                title: 'Personal Training',
                description: 'One-on-one sessions with certified trainers tailored to your fitness goals',
                features: ['Customized Programs', 'Form Correction', 'Goal Setting', 'Progress Monitoring'],
                image: '/images/man-training-with-machine-medium-shot.jpg'
              },
              {
                icon: <Sparkles className="w-14 h-14" />,
                title: 'CrossFit Training',
                description: 'High-intensity functional fitness workouts combining strength and conditioning',
                features: ['Group Classes', 'Scalable Workouts', 'Community Support', 'Expert Coaches'],
                image: '/images/man-exercising-with-kettlebell-full-shot.jpg'
              },
              {
                icon: <Waves className="w-14 h-14" />,
                title: 'Spivi Spinning',
                description: 'Interactive indoor cycling classes with immersive virtual experiences',
                features: ['Virtual Routes', 'Real-time Feedback', 'Group Motivation', 'Calorie Tracking'],
                image: '/images/young-athletic-man-jogging-running-track-while-exercising-health-club.jpg'
              },
              {
                icon: <Utensils className="w-14 h-14" />,
                title: 'Nutrition Counselling',
                description: 'Personalized nutrition plans and meal guidance from certified nutritionists',
                features: ['Diet Plans', 'Meal Planning', 'Macro Tracking', 'Lifestyle Coaching'],
                image: '/images/woman-training-gym.jpg'
              },
              {
                icon: <Target className="w-14 h-14" />,
                title: 'Card Planning',
                description: 'Structured workout programs designed for your fitness level and goals',
                features: ['Custom Programs', 'Progressive Overload', 'Goal Tracking', 'Regular Updates'],
                image: '/images/full-body-image-sporty-brunette-female-doing-squats-with-barbell-gym-club.jpg'
              },
              {
                icon: <CheckCircle className="w-14 h-14" />,
                title: '45-Day Reassessment',
                description: 'Regular progress evaluations to adjust your program and celebrate achievements',
                features: ['Body Measurements', 'Strength Tests', 'Goal Review', 'Program Updates'],
                image: '/images/woman-lying-exercising-abs.jpg'
              },
              {
                icon: <Sparkles className="w-14 h-14" />,
                title: 'VIP Locker Access',
                description: 'Premium locker facilities with additional amenities for Diamond members',
                features: ['Secure Storage', 'T-shirts & Kits', 'Water Bottle', 'Priority Access'],
                image: '/images/man-taking-break-gym.jpg'
              }
            ].map((activity, index) => (
              <motion.div
                key={index}
                initial={{ opacity: 0, y: 50 }}
                animate={activitiesInView ? { opacity: 1, y: 0 } : {}}
                transition={{ delay: index * 0.1, duration: 0.6 }}
                whileHover={{ y: -12, scale: 1.03 }}
                className="group relative p-10 bg-gradient-to-br from-gray-900/90 via-gray-800/60 to-gray-900/90 rounded-3xl border-2 border-white/10 hover:border-[#87CEEB]/60 transition-all duration-500 hover:shadow-2xl hover:shadow-[#87CEEB]/30 backdrop-blur-md overflow-visible"
              >
                {/* Background Image */}
                {activity.image && (
                  <div className="absolute inset-0 opacity-20 group-hover:opacity-30 transition-opacity duration-500">
                    <img 
                      src={activity.image} 
                      alt={activity.title}
                      className="w-full h-full object-cover"
                      onError={(e) => {
                        e.currentTarget.style.display = 'none';
                      }}
                    />
                    <div className="absolute inset-0 bg-gradient-to-br from-gray-900/95 via-gray-800/95 to-gray-900/95"></div>
                  </div>
                )}
                
                {/* Gradient overlay */}
                <div className="absolute inset-0 bg-gradient-to-br from-[#5AB9EA]/0 via-[#87CEEB]/0 to-[#5AB9EA]/0 group-hover:from-[#5AB9EA]/10 group-hover:via-[#87CEEB]/5 group-hover:to-[#5AB9EA]/10 transition-all duration-500"></div>
                
                <div className="relative z-10">
                  <motion.div 
                    className="mb-6"
                    initial={{ opacity: 0, scale: 0.8 }}
                    animate={activitiesInView ? { opacity: 1, scale: 1 } : {}}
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
                      {activity.icon}
                    </motion.div>
                  </motion.div>
                  <h3 className="text-3xl font-black mb-4 text-white tracking-tight">{activity.title}</h3>
                  <p className="text-white mb-6 leading-relaxed text-lg">{activity.description}</p>
                  <ul className="space-y-3">
                    {activity.features.map((feature, i) => (
                      <motion.li 
                        key={i} 
                        className="flex items-center gap-3 text-white text-base"
                        initial={{ opacity: 0, x: -10 }}
                        animate={activitiesInView ? { opacity: 1, x: 0 } : {}}
                        transition={{ delay: index * 0.1 + i * 0.05 }}
                      >
                        <CheckCircle className="w-5 h-5 text-[#87CEEB] flex-shrink-0" />
                        <span className="text-white">{feature}</span>
                      </motion.li>
                    ))}
                  </ul>
                </div>
              </motion.div>
            ))}
          </div>
        </div>
      </section>

      {/* Membership Tiers */}
      <section ref={membershipRef} id="membership" className="py-40 bg-gradient-to-b from-black via-gray-950 to-black relative overflow-hidden">
        <div className="absolute inset-0 bg-[radial-gradient(circle_at_70%_50%,rgba(135,206,235,0.12),transparent_50%)]"></div>
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative z-10">
          <motion.div 
            className="text-center mb-24"
            initial={{ opacity: 0, y: 30 }}
            animate={membershipInView ? { opacity: 1, y: 0 } : {}}
            transition={{ duration: 0.8 }}
          >
            <h2 className="text-5xl md:text-6xl lg:text-7xl font-black mb-8 tracking-tight bg-gradient-to-r from-[#5AB9EA] via-[#87CEEB] to-[#5AB9EA] bg-clip-text text-transparent">
              Membership Plans
            </h2>
            <p className="text-2xl md:text-3xl text-white/90 font-light">Choose the plan that fits your fitness journey</p>
          </motion.div>

          <div className="grid grid-cols-1 md:grid-cols-3 gap-10">
            {[
              {
                id: 'gold',
                name: 'Gold Membership',
                color: 'from-yellow-400 via-yellow-500 to-yellow-600',
                description: 'Perfect for beginners and regular gym-goers',
                includes: [
                  'Initial Formalities',
                  'InBody + Measurement',
                  'Nutrition Counselling',
                  'Card Planning',
                  'Gym Accesses (Gym Training + Cardio Training + General Trainers)',
                  'After every 45 days Reassessment'
                ]
              },
              {
                id: 'platinum',
                name: 'Platinum Membership',
                color: 'from-purple-400 via-purple-500 to-purple-600',
                description: 'Enhanced training with premium features',
                includes: [
                  'All Gold Membership Benefits',
                  'CrossFit Training',
                  'Spivi – Spinning Training',
                  'Nutrition Plan (For Yearly Membership)',
                  'After every 45 days Reassessment'
                ],
                popular: true
              },
              {
                id: 'diamond',
                name: 'Diamond Membership',
                color: 'from-blue-400 via-blue-500 to-blue-600',
                description: '5-Year Fitness Journey (FYFJ) - The ultimate experience',
                includes: [
                  'All Platinum Membership Benefits',
                  'VIP Locker Access',
                  'T-shirts, Kits, Water Bottle',
                  'Locker Allocation',
                  'Priority Booking',
                  'Exclusive Classes',
                  'Lifetime Support'
                ]
              }
            ].map((tier, index) => (
              <motion.div
                key={index}
                id={tier.id}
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
                  <div className={`text-4xl font-black mb-4 bg-gradient-to-r ${tier.color} bg-clip-text text-transparent`}>
                    {tier.name}
                  </div>
                  <p className="text-white mb-10 text-xl font-medium">{tier.description}</p>
                  <div className="mb-10">
                    <div className="text-base font-bold text-white mb-6">Package Includes:</div>
                    <ul className="space-y-4">
                      {tier.includes.map((item, i) => (
                        <motion.li 
                          key={i} 
                          className="flex items-start gap-3 text-white text-base"
                          initial={{ opacity: 0, x: -20 }}
                          animate={membershipInView ? { opacity: 1, x: 0 } : {}}
                          transition={{ delay: index * 0.2 + i * 0.05 }}
                        >
                          <CheckCircle className="w-6 h-6 text-[#87CEEB] mt-0.5 flex-shrink-0" />
                          <span className="text-white">{item}</span>
                        </motion.li>
                      ))}
                    </ul>
                  </div>
                  <motion.div whileHover={{ scale: 1.05 }} whileTap={{ scale: 0.95 }}>
                    <Link
                      href="/contact"
                      className={`block w-full text-center py-4 rounded-full font-black text-lg text-white transition-all ${
                        tier.popular
                          ? 'bg-gradient-to-r from-[#5AB9EA] to-[#87CEEB] hover:shadow-xl hover:shadow-[#87CEEB]/50'
                          : 'bg-white/10 hover:bg-white/20 border-2 border-white/20'
                      }`}
                    >
                      Get Started
                      <ArrowRight className="w-5 h-5 inline-block ml-2" />
                    </Link>
                  </motion.div>
                </div>
              </motion.div>
            ))}
          </div>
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
              Contact us today to learn more about our activities and membership plans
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
