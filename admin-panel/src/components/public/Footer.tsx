'use client';

import Link from 'next/link';
import { motion } from 'framer-motion';
import { Instagram, Facebook, Twitter, Youtube } from 'lucide-react';

export default function Footer() {
  return (
    <footer className="bg-black border-t border-[#87CEEB]/20 py-16 relative overflow-hidden">
      <div className="absolute inset-0 bg-[radial-gradient(circle_at_50%_0%,rgba(90,185,234,0.05),transparent_50%)]"></div>
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative z-10">
        <div className="grid grid-cols-1 md:grid-cols-4 gap-12 mb-12">
          <motion.div
            initial={{ opacity: 0, y: 20 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true }}
            transition={{ duration: 0.6 }}
          >
            <div className="flex items-center space-x-3 mb-6">
              <motion.img 
                src="/TheXlGymlogo.png" 
                alt="The XL Gym" 
                className="h-12 w-12"
                whileHover={{ rotate: 360 }}
                transition={{ duration: 0.6 }}
              />
            </div>
            <p className="text-white/80 text-sm leading-relaxed mb-6">
              Fitness is life by the gym. Transform your body, transform your life.
            </p>
            <div className="flex items-center space-x-4">
              {[
                { icon: Instagram, href: '#' },
                { icon: Facebook, href: '#' },
                { icon: Twitter, href: '#' },
                { icon: Youtube, href: '#' },
              ].map((social, index) => (
                <motion.a
                  key={index}
                  href={social.href}
                  whileHover={{ scale: 1.2, y: -2 }}
                  whileTap={{ scale: 0.9 }}
                  className="p-2 bg-white/5 rounded-lg hover:bg-[#87CEEB]/20 transition-all"
                >
                  <social.icon className="w-5 h-5 text-white/70 hover:text-[#87CEEB]" />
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
            <h3 className="text-white font-bold mb-6 text-lg">Quick Links</h3>
            <ul className="space-y-3">
              {[
                { href: '/', label: 'Home' },
                { href: '/activities', label: 'Activities' },
                { href: '/about', label: 'About' },
                { href: '/contact', label: 'Contact' },
              ].map((link, index) => (
                <li key={index}>
                  <Link href={link.href} className="text-white/70 hover:text-[#87CEEB] transition-colors duration-300">
                    {link.label}
                  </Link>
                </li>
              ))}
            </ul>
          </motion.div>
          <motion.div
            initial={{ opacity: 0, y: 20 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true }}
            transition={{ delay: 0.2, duration: 0.6 }}
          >
            <h3 className="text-white font-bold mb-6 text-lg">Membership</h3>
            <ul className="space-y-3">
              {[
                { href: '/activities#gold', label: 'Gold' },
                { href: '/activities#platinum', label: 'Platinum' },
                { href: '/activities#diamond', label: 'Diamond' },
              ].map((link, index) => (
                <li key={index}>
                  <Link href={link.href} className="text-white/70 hover:text-[#87CEEB] transition-colors duration-300">
                    {link.label}
                  </Link>
                </li>
              ))}
            </ul>
          </motion.div>
          <motion.div
            initial={{ opacity: 0, y: 20 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true }}
            transition={{ delay: 0.3, duration: 0.6 }}
          >
            <h3 className="text-white font-bold mb-6 text-lg">Contact</h3>
            <ul className="space-y-3">
              <li>
                <Link href="/login" className="text-white/70 hover:text-[#87CEEB] transition-colors duration-300">
                  Login
                </Link>
              </li>
              <li>
                <Link href="/contact" className="text-white/70 hover:text-[#87CEEB] transition-colors duration-300">
                  Contact Us
                </Link>
              </li>
            </ul>
          </motion.div>
        </div>
        <motion.div 
          className="pt-8 border-t border-white/10 text-center"
          initial={{ opacity: 0 }}
          whileInView={{ opacity: 1 }}
          viewport={{ once: true }}
          transition={{ delay: 0.4, duration: 0.6 }}
        >
          <p className="text-white/60 text-sm">
            &copy; {new Date().getFullYear()} The XL Gym. All rights reserved.
          </p>
        </motion.div>
      </div>
    </footer>
  );
}
