'use client';

import { useState, useRef } from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { motion, useInView } from 'framer-motion';
import { Mail, Phone, MapPin, Send, CheckCircle, Instagram, Facebook, Twitter, Youtube, ArrowRight } from 'lucide-react';
import { toast } from 'sonner';

export default function ContactPage() {
  const pathname = usePathname();
  const [formData, setFormData] = useState({
    name: '',
    email: '',
    phone: '',
    message: '',
    membershipInterest: ''
  });
  const [isSubmitting, setIsSubmitting] = useState(false);
  const formRef = useRef(null);
  const infoRef = useRef(null);
  const formInView = useInView(formRef, { once: true, amount: 0.2 });
  const infoInView = useInView(infoRef, { once: true, amount: 0.2 });

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setIsSubmitting(true);
    
    // Here you would integrate with your backend API to create an enquiry
    // For now, we'll just show a success message
    setTimeout(() => {
      toast.success('Thank you for your enquiry! We will contact you soon.');
      setFormData({ name: '', email: '', phone: '', message: '', membershipInterest: '' });
      setIsSubmitting(false);
    }, 1000);
  };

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
              Get In Touch
            </span>
          </motion.h1>
          <motion.p 
            className="text-2xl md:text-3xl text-white/90 max-w-4xl mx-auto font-light leading-relaxed"
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.2, duration: 0.8 }}
          >
            Have questions? We'd love to hear from you. Send us a message and we'll respond as soon as possible.
          </motion.p>
        </div>
      </section>

      {/* Contact Section */}
      <section className="py-32 bg-black relative overflow-hidden">
        <div className="absolute inset-0 bg-[radial-gradient(circle_at_30%_50%,rgba(90,185,234,0.1),transparent_50%)]"></div>
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative z-10">
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-16">
            {/* Contact Info */}
            <motion.div
              ref={infoRef}
              initial={{ opacity: 0, x: -50 }}
              animate={infoInView ? { opacity: 1, x: 0 } : {}}
              transition={{ duration: 0.8 }}
            >
              <h2 className="text-4xl md:text-5xl font-black mb-12 tracking-tight bg-gradient-to-r from-[#5AB9EA] via-[#87CEEB] to-[#5AB9EA] bg-clip-text text-transparent">
                Contact Information
              </h2>
              <div className="space-y-6 mb-12">
                {[
                  {
                    icon: Phone,
                    title: 'Phone',
                    description: 'Contact us via phone for immediate assistance',
                    value: '+91 XXXXX XXXXX'
                  },
                  {
                    icon: Mail,
                    title: 'Email',
                    description: 'Send us an email anytime',
                    value: 'info@thexlgym.com'
                  },
                  {
                    icon: MapPin,
                    title: 'Locations',
                    description: 'Visit us at one of our locations',
                    value: 'Multiple locations across the city'
                  }
                ].map((contact, index) => (
                  <motion.div
                    key={index}
                    initial={{ opacity: 0, y: 20 }}
                    animate={infoInView ? { opacity: 1, y: 0 } : {}}
                    transition={{ delay: index * 0.1 }}
                    whileHover={{ x: 10 }}
                    className="flex items-start gap-5 p-8 bg-gradient-to-br from-gray-900/90 via-gray-800/60 to-gray-900/90 rounded-2xl border-2 border-white/10 hover:border-[#87CEEB]/50 transition-all duration-300 backdrop-blur-md"
                  >
                    <div className="p-4 bg-gradient-to-br from-[#5AB9EA]/20 to-[#87CEEB]/20 rounded-xl">
                      <contact.icon className="w-7 h-7 text-[#87CEEB]" />
                    </div>
                    <div>
                      <h3 className="text-white font-black mb-2 text-xl">{contact.title}</h3>
                      <p className="text-white/70 text-base mb-2">{contact.description}</p>
                      <p className="text-[#87CEEB] text-lg font-semibold">{contact.value}</p>
                    </div>
                  </motion.div>
                ))}
              </div>

              <motion.div
                initial={{ opacity: 0, y: 20 }}
                animate={infoInView ? { opacity: 1, y: 0 } : {}}
                transition={{ delay: 0.4 }}
                className="p-10 bg-gradient-to-br from-gray-900/90 via-gray-800/60 to-gray-900/90 rounded-3xl border-2 border-white/10 backdrop-blur-md"
              >
                <h3 className="text-2xl font-black mb-6 text-white">Why Contact Us?</h3>
                <ul className="space-y-4">
                  {[
                    'Learn about our membership plans',
                    'Schedule a facility tour',
                    'Get personalized fitness advice',
                    'Join our community events',
                    'Ask about our training programs'
                  ].map((item, index) => (
                    <motion.li 
                      key={index} 
                      className="flex items-center gap-4 text-white text-lg"
                      initial={{ opacity: 0, x: -20 }}
                      animate={infoInView ? { opacity: 1, x: 0 } : {}}
                      transition={{ delay: 0.5 + index * 0.05 }}
                    >
                      <CheckCircle className="w-6 h-6 text-[#87CEEB] flex-shrink-0" />
                      <span>{item}</span>
                    </motion.li>
                  ))}
                </ul>
              </motion.div>
            </motion.div>

            {/* Contact Form */}
            <motion.div
              ref={formRef}
              initial={{ opacity: 0, x: 50 }}
              animate={formInView ? { opacity: 1, x: 0 } : {}}
              transition={{ duration: 0.8 }}
            >
              <h2 className="text-4xl md:text-5xl font-black mb-12 tracking-tight bg-gradient-to-r from-[#5AB9EA] via-[#87CEEB] to-[#5AB9EA] bg-clip-text text-transparent">
                Send Us a Message
              </h2>
              <form onSubmit={handleSubmit} className="space-y-6">
                {[
                  { id: 'name', label: 'Full Name', type: 'text', required: true },
                  { id: 'email', label: 'Email Address', type: 'email', required: true },
                  { id: 'phone', label: 'Phone Number', type: 'tel', required: true },
                ].map((field, index) => (
                  <motion.div
                    key={field.id}
                    initial={{ opacity: 0, y: 20 }}
                    animate={formInView ? { opacity: 1, y: 0 } : {}}
                    transition={{ delay: index * 0.1 }}
                  >
                    <label htmlFor={field.id} className="block text-base font-bold text-white mb-3">
                      {field.label} *
                    </label>
                    <input
                      type={field.type}
                      id={field.id}
                      required={field.required}
                      value={formData[field.id as keyof typeof formData]}
                      onChange={(e) => setFormData({ ...formData, [field.id]: e.target.value })}
                      className="w-full px-5 py-4 bg-gray-900/60 border-2 border-white/10 rounded-xl text-white text-lg placeholder-white/40 focus:outline-none focus:border-[#87CEEB] focus:ring-2 focus:ring-[#87CEEB]/20 transition-all duration-300"
                      placeholder={`Enter your ${field.label.toLowerCase()}`}
                    />
                  </motion.div>
                ))}
                
                <motion.div
                  initial={{ opacity: 0, y: 20 }}
                  animate={formInView ? { opacity: 1, y: 0 } : {}}
                  transition={{ delay: 0.3 }}
                >
                  <label htmlFor="membershipInterest" className="block text-base font-bold text-white mb-3">
                    Membership Interest
                  </label>
                  <select
                    id="membershipInterest"
                    value={formData.membershipInterest}
                    onChange={(e) => setFormData({ ...formData, membershipInterest: e.target.value })}
                    className="w-full px-5 py-4 bg-gray-900/60 border-2 border-white/10 rounded-xl text-white text-lg focus:outline-none focus:border-[#87CEEB] focus:ring-2 focus:ring-[#87CEEB]/20 transition-all duration-300"
                  >
                    <option value="">Select membership type</option>
                    <option value="gold">Gold Membership</option>
                    <option value="platinum">Platinum Membership</option>
                    <option value="diamond">Diamond Membership</option>
                    <option value="not-sure">Not Sure Yet</option>
                  </select>
                </motion.div>

                <motion.div
                  initial={{ opacity: 0, y: 20 }}
                  animate={formInView ? { opacity: 1, y: 0 } : {}}
                  transition={{ delay: 0.4 }}
                >
                  <label htmlFor="message" className="block text-base font-bold text-white mb-3">
                    Message *
                  </label>
                  <textarea
                    id="message"
                    required
                    rows={7}
                    value={formData.message}
                    onChange={(e) => setFormData({ ...formData, message: e.target.value })}
                    className="w-full px-5 py-4 bg-gray-900/60 border-2 border-white/10 rounded-xl text-white text-lg placeholder-white/40 focus:outline-none focus:border-[#87CEEB] focus:ring-2 focus:ring-[#87CEEB]/20 transition-all duration-300 resize-none"
                    placeholder="Tell us about your fitness goals or ask any questions..."
                  />
                </motion.div>

                <motion.div
                  initial={{ opacity: 0, y: 20 }}
                  animate={formInView ? { opacity: 1, y: 0 } : {}}
                  transition={{ delay: 0.5 }}
                  whileHover={{ scale: 1.02 }}
                  whileTap={{ scale: 0.98 }}
                >
                  <button
                    type="submit"
                    disabled={isSubmitting}
                    className="w-full px-10 py-5 bg-gradient-to-r from-[#5AB9EA] via-[#6BC5F0] to-[#87CEEB] rounded-full font-black text-xl text-white shadow-xl shadow-[#87CEEB]/30 hover:shadow-2xl hover:shadow-[#87CEEB]/50 transition-all duration-300 disabled:opacity-50 disabled:cursor-not-allowed flex items-center justify-center gap-3"
                  >
                    {isSubmitting ? (
                      <>
                        <div className="w-6 h-6 border-3 border-white/30 border-t-white rounded-full animate-spin"></div>
                        Sending...
                      </>
                    ) : (
                      <>
                        Send Message
                        <Send className="w-6 h-6" />
                      </>
                    )}
                  </button>
                </motion.div>
              </form>
            </motion.div>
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
