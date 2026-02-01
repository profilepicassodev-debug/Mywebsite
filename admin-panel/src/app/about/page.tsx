'use client';

import { useRef } from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { motion, useInView } from 'framer-motion';
import { Target, Heart, Users, Award, CheckCircle, Instagram, Facebook, Twitter, Youtube, Mail, Phone, MapPin, ArrowRight } from 'lucide-react';

export default function AboutPage() {
  const pathname = usePathname();
  const missionRef = useRef(null);
  const valuesRef = useRef(null);
  const featuresRef = useRef(null);
  const missionInView = useInView(missionRef, { once: true, amount: 0.2 });
  const valuesInView = useInView(valuesRef, { once: true, amount: 0.2 });
  const featuresInView = useInView(featuresRef, { once: true, amount: 0.2 });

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
              About The XL Gym
            </span>
          </motion.h1>
          <motion.p 
            className="text-2xl md:text-3xl text-white/90 max-w-4xl mx-auto font-light leading-relaxed"
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.2, duration: 0.8 }}
          >
            Where fitness meets excellence, and every journey begins with a single step
          </motion.p>
        </div>
      </section>

      {/* Mission Section */}
      <section ref={missionRef} className="py-40 bg-black relative overflow-hidden">
        <div className="absolute inset-0 bg-[radial-gradient(circle_at_30%_50%,rgba(90,185,234,0.1),transparent_50%)]"></div>
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative z-10">
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-16 items-center">
            <motion.div
              initial={{ opacity: 0, x: -50 }}
              animate={missionInView ? { opacity: 1, x: 0 } : {}}
              transition={{ duration: 0.8 }}
            >
              <h2 className="text-5xl md:text-6xl lg:text-7xl font-black mb-10 tracking-tight bg-gradient-to-r from-[#5AB9EA] via-[#87CEEB] to-[#5AB9EA] bg-clip-text text-transparent">
                Our Mission
              </h2>
              <p className="text-xl text-white mb-6 leading-relaxed font-light">
                At The XL Gym, we believe that <strong className="text-[#87CEEB] font-bold">fitness is life by the gym</strong>. 
                Our mission is to empower individuals to transform their bodies and lives through comprehensive fitness 
                programs, state-of-the-art facilities, and unwavering support.
              </p>
              <p className="text-xl text-white mb-10 leading-relaxed font-light">
                We're not just a gym—we're a community dedicated to helping you achieve your fitness goals, 
                whether you're just starting your journey or looking to take your training to the next level.
              </p>
              <div className="space-y-5">
                {[
                  'State-of-the-art equipment and facilities',
                  'Certified trainers and nutritionists',
                  'Multiple membership tiers for every goal',
                  'Advanced body composition analysis',
                  'Comprehensive wellness programs'
                ].map((item, index) => (
                  <motion.div 
                    key={index} 
                    className="flex items-center gap-4"
                    initial={{ opacity: 0, x: -20 }}
                    animate={missionInView ? { opacity: 1, x: 0 } : {}}
                    transition={{ delay: index * 0.1 }}
                  >
                    <CheckCircle className="w-7 h-7 text-[#87CEEB] flex-shrink-0" />
                    <span className="text-white text-lg">{item}</span>
                  </motion.div>
                ))}
              </div>
            </motion.div>
            <motion.div 
              className="relative"
              initial={{ opacity: 0, x: 50 }}
              animate={missionInView ? { opacity: 1, x: 0 } : {}}
              transition={{ duration: 0.8 }}
            >
              <div className="aspect-square rounded-3xl bg-gradient-to-br from-[#5AB9EA]/20 to-[#87CEEB]/20 border-2 border-[#87CEEB]/30 p-12 flex items-center justify-center backdrop-blur-md shadow-2xl">
                <div className="text-center">
                  <div className="text-7xl font-black bg-gradient-to-r from-[#5AB9EA] to-[#87CEEB] bg-clip-text text-transparent mb-6">
                    FITNESS IS LIFE
                  </div>
                  <div className="text-4xl font-bold text-white">
                    BY THE GYM
                  </div>
                </div>
              </div>
            </motion.div>
          </div>
        </div>
      </section>

      {/* Values Section */}
      <section ref={valuesRef} className="py-40 bg-gradient-to-b from-black via-gray-950 to-black relative overflow-hidden">
        <div className="absolute inset-0 bg-[radial-gradient(circle_at_70%_50%,rgba(135,206,235,0.12),transparent_50%)]"></div>
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative z-10">
          <motion.div 
            className="text-center mb-24"
            initial={{ opacity: 0, y: 30 }}
            animate={valuesInView ? { opacity: 1, y: 0 } : {}}
            transition={{ duration: 0.8 }}
          >
            <h2 className="text-5xl md:text-6xl lg:text-7xl font-black mb-8 tracking-tight bg-gradient-to-r from-[#5AB9EA] via-[#87CEEB] to-[#5AB9EA] bg-clip-text text-transparent">
              Our Core Values
            </h2>
            <p className="text-2xl md:text-3xl text-white/90 font-light">What drives us every day</p>
          </motion.div>

          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-10">
            {[
              {
                icon: <Target className="w-12 h-12" />,
                title: 'Excellence',
                description: 'We strive for excellence in everything we do, from our facilities to our service'
              },
              {
                icon: <Heart className="w-12 h-12" />,
                title: 'Wellness',
                description: 'Holistic approach to fitness, focusing on both physical and mental well-being'
              },
              {
                icon: <Users className="w-12 h-12" />,
                title: 'Community',
                description: 'Building a supportive community where everyone feels welcome and motivated'
              },
              {
                icon: <Award className="w-12 h-12" />,
                title: 'Results',
                description: 'Committed to helping you achieve measurable, lasting results'
              }
            ].map((value, index) => (
              <motion.div
                key={index}
                initial={{ opacity: 0, y: 50 }}
                animate={valuesInView ? { opacity: 1, y: 0 } : {}}
                transition={{ delay: index * 0.1, duration: 0.6 }}
                whileHover={{ y: -12, scale: 1.03 }}
                className="relative p-10 bg-gradient-to-br from-gray-900/90 via-gray-800/60 to-gray-900/90 rounded-3xl border-2 border-white/10 hover:border-[#87CEEB]/60 transition-all duration-500 text-center backdrop-blur-md overflow-hidden"
              >
                <div className="absolute inset-0 bg-gradient-to-br from-[#5AB9EA]/0 via-[#87CEEB]/0 to-[#5AB9EA]/0 hover:from-[#5AB9EA]/10 hover:via-[#87CEEB]/5 hover:to-[#5AB9EA]/10 transition-all duration-500"></div>
                <div className="relative z-10">
                  <motion.div 
                    className="text-[#87CEEB] mb-6 flex justify-center"
                    whileHover={{ scale: 1.2, rotate: 5 }}
                    transition={{ type: "spring", stiffness: 300 }}
                  >
                    <div className="p-4 bg-gradient-to-br from-[#5AB9EA]/20 to-[#87CEEB]/20 rounded-2xl">
                      {value.icon}
                    </div>
                  </motion.div>
                  <h3 className="text-3xl font-black mb-4 text-white tracking-tight">{value.title}</h3>
                  <p className="text-white/85 leading-relaxed text-lg">{value.description}</p>
                </div>
              </motion.div>
            ))}
          </div>
        </div>
      </section>

      {/* Why Choose Us */}
      <section ref={featuresRef} className="py-40 bg-black relative overflow-hidden">
        <div className="absolute inset-0 bg-[radial-gradient(circle_at_50%_50%,rgba(90,185,234,0.1),transparent_50%)]"></div>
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
            <p className="text-2xl md:text-3xl text-white/90 font-light">What sets us apart</p>
          </motion.div>

          <div className="grid grid-cols-1 md:grid-cols-3 gap-10">
            {[
              {
                number: '01',
                title: 'Advanced Technology',
                description: 'InBody 270 body composition analysis for precise tracking of your fitness journey'
              },
              {
                number: '02',
                title: 'Expert Team',
                description: 'Certified trainers, nutritionists, and wellness coaches dedicated to your success'
              },
              {
                number: '03',
                title: 'Comprehensive Programs',
                description: 'From Gold to Diamond memberships, we have a plan for every fitness goal'
              },
              {
                number: '04',
                title: 'Modern Facilities',
                description: 'State-of-the-art equipment and spacious training areas for optimal workouts'
              },
              {
                number: '05',
                title: 'Flexible Options',
                description: 'Multiple locations and membership tiers to fit your lifestyle and budget'
              },
              {
                number: '06',
                title: 'Proven Results',
                description: 'Thousands of members have transformed their lives with our programs'
              }
            ].map((feature, index) => (
              <motion.div
                key={index}
                initial={{ opacity: 0, y: 50 }}
                animate={featuresInView ? { opacity: 1, y: 0 } : {}}
                transition={{ delay: index * 0.1, duration: 0.6 }}
                whileHover={{ y: -12, scale: 1.03 }}
                className="group relative p-10 bg-gradient-to-br from-gray-900/90 via-gray-800/60 to-gray-900/90 rounded-3xl border-2 border-white/10 hover:border-[#87CEEB]/60 transition-all duration-500 backdrop-blur-md overflow-hidden"
              >
                <div className="absolute inset-0 bg-gradient-to-br from-[#5AB9EA]/0 via-[#87CEEB]/0 to-[#5AB9EA]/0 group-hover:from-[#5AB9EA]/10 group-hover:via-[#87CEEB]/5 group-hover:to-[#5AB9EA]/10 transition-all duration-500"></div>
                <div className="relative z-10">
                  <div className="text-7xl font-black text-[#87CEEB]/20 mb-6 group-hover:text-[#87CEEB]/30 transition-colors">
                    {feature.number}
                  </div>
                  <h3 className="text-3xl font-black mb-4 text-white tracking-tight">{feature.title}</h3>
                  <p className="text-white/85 leading-relaxed text-lg">{feature.description}</p>
                </div>
              </motion.div>
            ))}
          </div>
        </div>
      </section>

      {/* Stats Section */}
      <section className="py-40 bg-gradient-to-r from-[#5AB9EA] via-[#6BC5F0] to-[#87CEEB] relative overflow-hidden">
        <div className="absolute inset-0 bg-[radial-gradient(circle_at_50%_50%,rgba(255,255,255,0.15),transparent_70%)]"></div>
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative z-10">
          <div className="grid grid-cols-2 md:grid-cols-4 gap-12 text-center">
            {[
              { number: '1000+', label: 'Active Members' },
              { number: '50+', label: 'Expert Trainers' },
              { number: '10+', label: 'Years Experience' },
              { number: '3', label: 'Locations' }
            ].map((stat, index) => (
              <motion.div
                key={index}
                initial={{ opacity: 0, scale: 0.5 }}
                whileInView={{ opacity: 1, scale: 1 }}
                viewport={{ once: true }}
                transition={{ delay: index * 0.1, duration: 0.6 }}
                whileHover={{ scale: 1.1 }}
              >
                <div className="text-5xl md:text-6xl lg:text-7xl font-black text-white mb-3">{stat.number}</div>
                <div className="text-white/95 text-lg md:text-xl font-medium">{stat.label}</div>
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
              Start your fitness journey today and become part of a community that's transforming lives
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
