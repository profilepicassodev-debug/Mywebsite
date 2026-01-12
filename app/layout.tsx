import './globals.css';
import type { Metadata } from 'next';
import { Inter } from 'next/font/google';
import Footer from './components/Footer';

const inter = Inter({ subsets: ['latin'] });

export const metadata: Metadata = {
  metadataBase: new URL('https://profilepicasso.com'),
  icons: {
    icon: '/icon.svg',
    shortcut: '/icon.svg',
    apple: '/icon.svg',
  },
  title: {
    default: 'Profile Picasso - We Turn Leaders Into Digital Brands | Personal Branding Agency',
    template: '%s | Profile Picasso'
  },
  description: 'Transform your executive presence into a powerful digital brand that drives trust, engagement, and measurable business growth. Leading personal branding agency for CEOs, founders, and senior executives. LinkedIn branding, thought leadership, content strategy.',
  keywords: [
    'LinkedIn personal branding',
    'executive branding',
    'CEO personal branding',
    'founder branding',
    'thought leadership',
    'social media marketing',
    'lead generation',
    'content strategy',
    'digital branding agency',
    'personal brand building',
    'executive presence',
    'LinkedIn marketing',
    'personal branding services',
    'executive branding agency',
    'thought leadership content',
    'personal brand strategy',
    'executive positioning',
    'C-suite branding',
    'founder personal brand',
    'professional branding',
    'digital reputation management',
    'executive content strategy',
    'personal brand consultant',
    'LinkedIn optimization',
    'executive thought leadership'
  ],
  authors: [{ name: 'Profile Picasso', url: 'https://profilepicasso.com' }],
  creator: 'Profile Picasso',
  publisher: 'Profile Picasso',
  alternates: {
    canonical: 'https://profilepicasso.com',
  },
  openGraph: {
    title: 'Profile Picasso - We Turn Leaders Into Digital Brands',
    description: 'Transform your executive presence into a powerful digital brand that drives trust, engagement, and measurable business growth. Leading personal branding agency for CEOs, founders, and senior executives.',
    url: 'https://profilepicasso.com',
    siteName: 'Profile Picasso',
    locale: 'en_US',
    type: 'website',
    images: [
      {
        url: 'https://profilepicasso.com/og-image.jpg',
        width: 1200,
        height: 630,
        alt: 'Profile Picasso - Personal Branding Agency',
      },
    ],
  },
  twitter: {
    card: 'summary_large_image',
    title: 'Profile Picasso - We Turn Leaders Into Digital Brands',
    description: 'Transform your executive presence into a powerful digital brand. Leading personal branding agency for CEOs, founders, and senior executives.',
    creator: '@profilepicasso',
    images: ['https://profilepicasso.com/og-image.jpg'],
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
  verification: {
    google: 'your-google-verification-code',
    // Add other verification codes as needed
  },
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  const organizationJsonLd = {
    '@context': 'https://schema.org',
    '@type': 'Organization',
    name: 'Profile Picasso',
    url: 'https://profilepicasso.com',
    logo: 'https://profilepicasso.com/logo.png',
    description: 'Transform your executive presence into a powerful digital brand that drives trust, engagement, and measurable business growth.',
    contactPoint: {
      '@type': 'ContactPoint',
      contactType: 'Customer Service',
      email: 'hello@profilepicasso.com',
      areaServed: 'Worldwide',
      availableLanguage: 'English'
    },
    sameAs: [
      'https://www.linkedin.com/company/profilepicasso',
      'https://twitter.com/profilepicasso',
      'https://instagram.com/profilepicasso'
    ],
    aggregateRating: {
      '@type': 'AggregateRating',
      ratingValue: '4.9',
      reviewCount: '127'
    }
  };

  const serviceJsonLd = {
    '@context': 'https://schema.org',
    '@type': 'Service',
    serviceType: 'Personal Branding Services',
    provider: {
      '@type': 'Organization',
      name: 'Profile Picasso'
    },
    areaServed: 'Worldwide',
    hasOfferCatalog: {
      '@type': 'OfferCatalog',
      name: 'Personal Branding Services',
      itemListElement: [
        {
          '@type': 'Offer',
          itemOffered: {
            '@type': 'Service',
            name: 'Thought Leadership & Personal Brand Building'
          }
        },
        {
          '@type': 'Offer',
          itemOffered: {
            '@type': 'Service',
            name: 'Lead Generation & Database Creation'
          }
        },
        {
          '@type': 'Offer',
          itemOffered: {
            '@type': 'Service',
            name: 'Personal Website Building'
          }
        },
        {
          '@type': 'Offer',
          itemOffered: {
            '@type': 'Service',
            name: 'Podcast & Video Creation'
          }
        },
        {
          '@type': 'Offer',
          itemOffered: {
            '@type': 'Service',
            name: 'Blog Article Writing & Newsletters'
          }
        }
      ]
    }
  };

  const websiteJsonLd = {
    '@context': 'https://schema.org',
    '@type': 'WebSite',
    name: 'Profile Picasso',
    url: 'https://profilepicasso.com',
    potentialAction: {
      '@type': 'SearchAction',
      target: 'https://profilepicasso.com/search?q={search_term_string}',
      'query-input': 'required name=search_term_string'
    }
  };

  return (
    <html lang="en">
      <head>
        <script
          type="application/ld+json"
          dangerouslySetInnerHTML={{ __html: JSON.stringify(organizationJsonLd) }}
        />
        <script
          type="application/ld+json"
          dangerouslySetInnerHTML={{ __html: JSON.stringify(serviceJsonLd) }}
        />
        <script
          type="application/ld+json"
          dangerouslySetInnerHTML={{ __html: JSON.stringify(websiteJsonLd) }}
        />
      </head>
      <body className={inter.className}>
        {children}
        <Footer />
      </body>
    </html>
  );
}