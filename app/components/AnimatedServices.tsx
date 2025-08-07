'use client';

import { useState, useEffect, useRef } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { Code, Palette, Smartphone, BarChart2, Zap, Shield, Check, Sparkles } from 'lucide-react';

const services = [
  {
    id: 1,
    title: "Web Development",
    description: "Custom, responsive websites built with modern technologies to ensure fast loading and optimal performance across all devices.",
    icon: <Code className="w-8 h-8" />,
    color: "from-blue-500 to-blue-600",
    bgColor: "bg-blue-100",
    textColor: "text-blue-700"
  },
  {
    id: 2,
    title: "UI/UX Design",
    description: "Beautiful, intuitive interfaces designed to enhance user experience and drive engagement with your brand.",
    icon: <Palette className="w-8 h-8" />,
    color: "from-purple-500 to-purple-600",
    bgColor: "bg-purple-100",
    textColor: "text-purple-700"
  },
  {
    id: 3,
    title: "Mobile Development",
    description: "Cross-platform mobile applications that deliver seamless experiences on both iOS and Android devices.",
    icon: <Smartphone className="w-8 h-8" />,
    color: "from-green-500 to-green-600",
    bgColor: "bg-green-100",
    textColor: "text-green-700"
  },
  {
    id: 4,
    title: "Digital Marketing",
    description: "Data-driven marketing strategies to increase your online visibility and drive qualified traffic to your business.",
    icon: <BarChart2 className="w-8 h-8" />,
    color: "from-red-500 to-red-600",
    bgColor: "bg-red-100",
    textColor: "text-red-700"
  },
  {
    id: 5,
    title: "SEO Optimization",
    description: "Improve your search engine rankings and organic traffic with our comprehensive SEO services.",
    icon: <Zap className="w-8 h-8" />,
    color: "from-yellow-500 to-yellow-600",
    bgColor: "bg-yellow-100",
    textColor: "text-yellow-700"
  },
  {
    id: 6,
    title: "Security & Maintenance",
    description: "Keep your digital assets secure and up-to-date with our ongoing maintenance and security services.",
    icon: <Shield className="w-8 h-8" />,
    color: "from-indigo-500 to-indigo-600",
    bgColor: "bg-indigo-100",
    textColor: "text-indigo-700"
  }
];

interface ServiceItemProps {
  service: {
    id: number;
    title: string;
    description: string;
    icon: React.ReactNode;
    color: string;
    bgColor: string;
    textColor: string;
  };
  isActive: boolean;
  onClick: () => void;
  onHoverStart: () => void;
  onHoverEnd: () => void;
}

const ServiceItem: React.FC<ServiceItemProps> = ({ 
  service, 
  isActive, 
  onClick, 
  onHoverStart, 
  onHoverEnd 
}) => {
  return (
    <motion.div 
      initial={false}
      onClick={onClick}
      onHoverStart={onHoverStart}
      onHoverEnd={onHoverEnd}
      className={`flex items-start gap-6 p-6 rounded-2xl border transition-all duration-300 cursor-pointer ${
        isActive 
          ? `${service.bgColor} border-${service.color.split('-')[1]}-300 shadow-lg scale-[1.02]` 
          : 'bg-white border-gray-200 hover:bg-gray-50'
      }`}
      whileHover={{ scale: 1.02 }}
      whileTap={{ scale: 0.98 }}
    >
      <motion.div 
        className={`flex items-center justify-center w-16 h-16 rounded-2xl text-2xl font-bold ${
          isActive 
            ? `bg-gradient-to-r ${service.color} text-white shadow-md` 
            : `${service.bgColor} ${service.textColor}`
        }`}
        animate={{
          scale: isActive ? [1, 1.1, 1] : 1,
          rotate: isActive ? [0, 5, -5, 0] : 0
        }}
        transition={{ duration: 0.5 }}
      >
        {isActive ? <Check className="w-8 h-8" /> : service.icon}
      </motion.div>
      <div className="flex-1">
        <div className="flex items-center gap-3 mb-2">
          <motion.span 
            className={`text-sm font-semibold px-3 py-1 rounded-full ${
              isActive 
                ? 'bg-white/90 text-gray-900' 
                : `${service.bgColor} ${service.textColor}`
            }`}
            initial={false}
            animate={{
              x: isActive ? [0, -5, 5, 0] : 0
            }}
            transition={{ duration: 0.5 }}
          >
            {`Service ${service.id}`}
          </motion.span>
          {isActive && (
            <motion.div 
              className="h-1.5 bg-white/50 rounded-full flex-1 overflow-hidden"
              initial={{ opacity: 0, width: 0 }}
              animate={{ 
                opacity: 1,
                width: '100%',
                transition: { delay: 0.2 }
              }}
            >
              <motion.div 
                className="h-full bg-white rounded-full"
                initial={{ width: 0 }}
                animate={{ 
                  width: '100%',
                  transition: { 
                    duration: 4.8, // Slightly less than 5s to complete before next slide
                    ease: 'linear'
                  }
                }}
              />
            </motion.div>
          )}
        </div>
        <motion.h3 
          className={`text-xl font-semibold mb-2 ${
            isActive ? 'text-gray-900' : 'text-gray-800'
          }`}
          initial={false}
          animate={{
            color: isActive ? '#111827' : '#1f2937' // gray-900 : gray-800
          }}
        >
          {service.title}
        </motion.h3>
        <motion.p 
          className={`leading-relaxed ${
            isActive ? 'text-gray-700' : 'text-gray-600'
          }`}
          initial={false}
          animate={{
            color: isActive ? '#374151' : '#4b5563' // gray-700 : gray-600
          }}
        >
          {service.description}
        </motion.p>
      </div>
    </motion.div>
  );
};

export default function AnimatedServices() {
  const [activeService, setActiveService] = useState(0);
  const [isPaused, setIsPaused] = useState(false);
  const [direction, setDirection] = useState(0);
  const constraintsRef = useRef(null);
  
  // Auto-rotate services
  useEffect(() => {
    if (isPaused) return;
    
    const timer = setInterval(() => {
      setDirection(1);
      setActiveService((prev) => (prev + 1) % services.length);
    }, 5000);
    
    return () => clearInterval(timer);
  }, [isPaused]);
  
  const handlePrev = () => {
    setDirection(-1);
    setActiveService(prev => (prev - 1 + services.length) % services.length);
    setIsPaused(true);
  };
  
  const handleNext = () => {
    setDirection(1);
    setActiveService(prev => (prev + 1) % services.length);
    setIsPaused(true);
  };
  
  const variants = {
    enter: (direction: number) => ({
      x: direction > 0 ? 1000 : -1000,
      opacity: 0
    }),
    center: {
      x: 0,
      opacity: 1
    },
    exit: (direction: number) => ({
      x: direction < 0 ? 1000 : -1000,
      opacity: 0
    })
  };

  return (
    <section id="services" className="py-16 sm:py-20 md:py-24 px-4 sm:px-6 lg:px-8 bg-white overflow-hidden">
      <div className="max-w-7xl mx-auto">
        <motion.div 
          className="text-center mb-16 px-2"
          initial={{ opacity: 0, y: 20 }}
          whileInView={{ opacity: 1, y: 0 }}
          viewport={{ once: true }}
          transition={{ duration: 0.6 }}
        >
          <div className="inline-flex items-center px-6 py-3 bg-gradient-to-r from-blue-50 via-indigo-50 to-purple-50 border border-blue-100 rounded-full mb-6 backdrop-blur-sm shadow-sm">
            <Sparkles className="h-5 w-5 text-blue-600 mr-2" />
            <span className="text-blue-700 text-sm font-semibold tracking-wider">OUR SERVICES</span>
          </div>
          <h2 className="text-4xl sm:text-5xl md:text-6xl font-black text-gray-900 mb-6">
            Comprehensive <span className="bg-gradient-to-r from-blue-600 via-indigo-600 to-purple-600 bg-clip-text text-transparent">Digital Solutions</span>
          </h2>
          <p className="text-xl text-gray-600 max-w-3xl mx-auto leading-relaxed">
            End-to-end services to build, grow, and scale your digital presence
          </p>
        </motion.div>
        
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-12 items-start">
          {/* Services List */}
          <div className="space-y-4">
            {services.map((service, index) => (
              <ServiceItem
                key={service.id}
                service={service}
                isActive={index === activeService}
                onClick={() => {
                  setActiveService(index);
                  setIsPaused(true);
                }}
                onHoverStart={() => setIsPaused(true)}
                onHoverEnd={() => setIsPaused(false)}
              />
            ))}
          </div>
          
          {/* Service Preview */}
          <div className="sticky top-24 h-[600px] rounded-3xl overflow-hidden border border-gray-200 bg-gradient-to-br from-gray-50 to-white shadow-xl">
            <motion.div 
              className="relative h-full w-full flex items-center justify-center p-8"
              key={activeService}
              custom={direction}
              variants={variants}
              initial="enter"
              animate="center"
              exit="exit"
              transition={{
                x: { type: 'spring', stiffness: 300, damping: 30 },
                opacity: { duration: 0.2 }
              }}
            >
              <div className="text-center">
                <motion.div 
                  className="text-8xl mb-8"
                  animate={{
                    scale: [1, 1.1, 1],
                    rotate: [0, 5, -5, 0]
                  }}
                  transition={{ duration: 0.6 }}
                >
                  {services[activeService].icon}
                </motion.div>
                <motion.h3 
                  className="text-3xl font-bold text-gray-900 mb-4"
                  initial={{ opacity: 0, y: 20 }}
                  animate={{ opacity: 1, y: 0 }}
                  transition={{ delay: 0.2 }}
                >
                  {services[activeService].title}
                </motion.h3>
                <motion.p 
                  className="text-lg text-gray-600 max-w-md mx-auto"
                  initial={{ opacity: 0, y: 20 }}
                  animate={{ opacity: 1, y: 0 }}
                  transition={{ delay: 0.3 }}
                >
                  {services[activeService].description}
                </motion.p>
                
                <motion.div 
                  className="mt-8 flex justify-center gap-4"
                  initial={{ opacity: 0, y: 20 }}
                  animate={{ opacity: 1, y: 0 }}
                  transition={{ delay: 0.4 }}
                >
                  <button 
                    onClick={handlePrev}
                    className="w-12 h-12 rounded-full bg-white shadow-md flex items-center justify-center hover:bg-gray-50 transition-colors"
                    aria-label="Previous service"
                  >
                    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className="w-5 h-5 text-gray-700">
                      <path d="m15 18-6-6 6-6"/>
                    </svg>
                  </button>
                  <button 
                    onClick={handleNext}
                    className="w-12 h-12 rounded-full bg-white shadow-md flex items-center justify-center hover:bg-gray-50 transition-colors"
                    aria-label="Next service"
                  >
                    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className="w-5 h-5 text-gray-700">
                      <path d="m9 18 6-6-6-6"/>
                    </svg>
                  </button>
                </motion.div>
              </div>
              
              <div className="absolute bottom-6 left-1/2 transform -translate-x-1/2 flex items-center gap-2">
                {services.map((_, index) => (
                  <button
                    key={index}
                    onClick={() => {
                      setDirection(index > activeService ? 1 : -1);
                      setActiveService(index);
                      setIsPaused(true);
                    }}
                    className={`w-2.5 h-2.5 rounded-full transition-all ${
                      index === activeService 
                        ? `w-8 bg-gradient-to-r ${services[activeService].color}` 
                        : 'bg-gray-300 hover:bg-gray-400'
                    }`}
                    aria-label={`Go to service ${index + 1}`}
                  />
                ))}
              </div>
            </motion.div>
          </div>
        </div>
      </div>
    </section>
  );
}
