"use client";

import { useEffect } from 'react';

interface StructuredDataProps {
  data: object | object[];
}

export default function StructuredData({ data }: StructuredDataProps) {
  useEffect(() => {
    const scripts = Array.isArray(data) ? data : [data];
    
    scripts.forEach((scriptData, index) => {
      const script = document.createElement('script');
      script.type = 'application/ld+json';
      script.id = `structured-data-${index}`;
      script.innerHTML = JSON.stringify(scriptData);
      document.head.appendChild(script);
    });

    return () => {
      scripts.forEach((_, index) => {
        const script = document.getElementById(`structured-data-${index}`);
        if (script) {
          document.head.removeChild(script);
        }
      });
    };
  }, [data]);

  return null;
}
