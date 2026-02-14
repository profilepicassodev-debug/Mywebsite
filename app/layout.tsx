import './globals.css';
import type { Metadata } from 'next';
import { Inter } from 'next/font/google';
import Footer from './components/Footer';

const inter = Inter({ subsets: ['latin'] });

export const metadata: Metadata = {
  metadataBase: new URL('https://profilepicasso.com'),
  icons: {
    icon: [
      { url: '/Profile_picasso black.png', sizes: 'any' },
      { url: '/Profile_picasso black.png', sizes: '32x32', type: 'image/png' },
      { url: '/Profile_picasso black.png', sizes: '16x16', type: 'image/png' },
    ],
    shortcut: '/Profile_picasso black.png',
    apple: '/Profile_picasso black.png',
  },
  title: {
    default: 'Profile Picasso - LinkedIn Personal Branding for Executives | CEO Branding Agency',
    template: '%s | Profile Picasso'
  },
  description: 'Profile Picasso helps CEOs, founders, and C-suite executives build powerful LinkedIn personal brands that drive opportunities. 100+ executives trust us. 80% rank in top 1% of their industry. Strategic personal branding, thought leadership, and lead generation.',
  keywords: [
    'LinkedIn personal branding',
    'executive branding',
    'CEO personal branding',
    'founder branding',
    'C-suite personal branding',
    'thought leadership',
    'LinkedIn marketing for executives',
    'lead generation for executives',
    'content strategy for leaders',
    'digital branding agency',
    'personal brand building',
    'executive presence',
    'LinkedIn optimization',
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
    'executive thought leadership',
    'LinkedIn profile optimization',
    'CEO LinkedIn strategy',
    'founder LinkedIn branding',
    'CHRO personal branding',
    'CFO LinkedIn presence',
    'CISO thought leadership'
  ],
  authors: [{ name: 'Profile Picasso', url: 'https://profilepicasso.com' }],
  creator: 'Profile Picasso',
  publisher: 'Profile Picasso',
  alternates: {
    canonical: 'https://profilepicasso.com',
  },
  openGraph: {
    title: 'Profile Picasso - LinkedIn Personal Branding for Executives | CEO Branding',
    description: 'Profile Picasso helps CEOs, founders, and C-suite executives build powerful LinkedIn personal brands. 100+ executives trust us. 80% rank in top 1% of their industry. Strategic personal branding and thought leadership.',
    url: 'https://profilepicasso.com',
    siteName: 'Profile Picasso',
    locale: 'en_US',
    type: 'website',
    images: [
      {
        url: 'https://profilepicasso.com/Profile_picasso%20black.png',
        width: 1200,
        height: 630,
        alt: 'Profile Picasso - LinkedIn Personal Branding Agency for Executives',
        type: 'image/png',
      },
    ],
  },
  twitter: {
    card: 'summary_large_image',
    title: 'Profile Picasso - LinkedIn Personal Branding for Executives',
    description: 'Build powerful LinkedIn personal brands. 100+ executives trust us. 80% rank in top 1% of their industry. Strategic personal branding for CEOs, founders, and C-suite.',
    creator: '@profilepicasso',
    images: ['https://profilepicasso.com/Profile_picasso%20black.png'],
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
      email: 'yatharth@profilepicasso.com',
      areaServed: 'Worldwide',
      availableLanguage: 'English'
    },
    sameAs: [
      'https://in.linkedin.com/company/profile-picasso'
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
        <link rel="icon" href="/Profile_picasso black.png" type="image/png" sizes="any" />
        <link rel="icon" href="/Profile_picasso black.png" type="image/png" sizes="32x32" />
        <link rel="icon" href="/Profile_picasso black.png" type="image/png" sizes="16x16" />
        <link rel="shortcut icon" href="/Profile_picasso black.png" type="image/png" />
        <link rel="apple-touch-icon" href="/Profile_picasso black.png" />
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