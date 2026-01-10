import './globals.css';
import type { Metadata } from 'next';
import { Inter } from 'next/font/google';

const inter = Inter({ subsets: ['latin'] });

export const metadata: Metadata = {
  metadataBase: new URL('https://profilepicasso.com'),
  title: 'Profile Picasso - We Turn Leaders Into Digital Brands',
  description: 'Transform your executive presence into a powerful digital brand that drives trust, engagement, and business growth. Where Your Story Meets Strategy.',
  keywords: 'LinkedIn personal branding, executive branding, social media marketing, lead generation, content strategy, digital branding agency',
  authors: [{ name: 'Profile Picasso' }],
  creator: 'Profile Picasso',
  publisher: 'Profile Picasso',
  openGraph: {
    title: 'Profile Picasso - We Turn Leaders Into Digital Brands',
    description: 'Transform your executive presence into a powerful digital brand that drives trust, engagement, and business growth.',
    url: 'https://profilepicasso.com',
    siteName: 'Profile Picasso',
    locale: 'en_US',
    type: 'website',
  },
  twitter: {
    card: 'summary_large_image',
    title: 'Profile Picasso - We Turn Leaders Into Digital Brands',
    description: 'Transform your executive presence into a powerful digital brand that drives trust, engagement, and business growth.',
    creator: '@profilepicasso',
  },
  robots: {
    index: true,
    follow: true,
    googleBot: {
      index: true,
      follow: true,
      'max-video-preview': -1,
      'max-image-preview': 'large',
      'max-snippet': -1,
    },
  },
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en">
      <body className={inter.className}>
        {children}
      </body>
    </html>
  );
}