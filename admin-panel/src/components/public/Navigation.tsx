'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { motion } from 'framer-motion';

export default function Navigation() {
  const pathname = usePathname();

  const navItems = [
    { href: '/', label: 'Home' },
    { href: '/activities', label: 'Activities' },
    { href: '/about', label: 'About' },
    { href: '/contact', label: 'Contact' },
  ];

  return (
    <motion.nav 
      initial={{ y: -100 }}
      animate={{ y: 0 }}
      transition={{ duration: 0.6, ease: "easeOut" }}
      className="fixed top-0 left-0 right-0 z-50 bg-black/90 backdrop-blur-xl border-b border-[#87CEEB]/20 shadow-lg shadow-[#87CEEB]/10"
    >
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="flex items-center justify-between h-24">
          <motion.div 
            whileHover={{ scale: 1.05 }}
            whileTap={{ scale: 0.95 }}
            className="flex items-center space-x-3 cursor-pointer"
          >
            <Link href="/">
              <motion.img 
                src="/TheXlGymlogo.png" 
                alt="The XL Gym" 
                className="h-14 w-14"
                whileHover={{ rotate: 360 }}
                transition={{ duration: 0.6 }}
              />
            </Link>
          </motion.div>
          <div className="hidden md:flex items-center space-x-10">
            {navItems.map((item, index) => (
              <motion.div
                key={item.href}
                initial={{ opacity: 0, y: -20 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay: index * 0.1 }}
              >
                <Link 
                  href={item.href}
                  className={`relative font-medium transition-colors duration-300 group ${
                    pathname === item.href 
                      ? 'text-[#87CEEB]' 
                      : 'text-white hover:text-[#87CEEB]'
                  }`}
                >
                  {item.label}
                  {pathname === item.href && (
                    <motion.span
                      className="absolute bottom-0 left-0 w-full h-0.5 bg-gradient-to-r from-[#5AB9EA] to-[#87CEEB]"
                      layoutId="underline"
                    />
                  )}
                  {pathname !== item.href && (
                    <motion.span
                      className="absolute bottom-0 left-0 w-0 h-0.5 bg-gradient-to-r from-[#5AB9EA] to-[#87CEEB] group-hover:w-full transition-all duration-300"
                    />
                  )}
                </Link>
              </motion.div>
            ))}
            <motion.div
              initial={{ opacity: 0, scale: 0.8 }}
              animate={{ opacity: 1, scale: 1 }}
              transition={{ delay: 0.4 }}
              whileHover={{ scale: 1.05 }}
              whileTap={{ scale: 0.95 }}
            >
              <Link 
                href="/login" 
                className="px-8 py-3 bg-gradient-to-r from-[#5AB9EA] via-[#6BC5F0] to-[#87CEEB] rounded-full font-bold text-white shadow-lg shadow-[#87CEEB]/30 hover:shadow-xl hover:shadow-[#87CEEB]/50 transition-all duration-300"
              >
                Login
              </Link>
            </motion.div>
          </div>
          <div className="md:hidden">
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
  );
}
