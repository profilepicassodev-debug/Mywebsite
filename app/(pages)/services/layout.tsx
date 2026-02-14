import { Metadata } from 'next';

export const metadata: Metadata = {
  title: 'Personal Branding Services | Profile Picasso - Thought Leadership, Lead Generation & More',
  description: 'Comprehensive personal branding services for executives, founders, and senior leaders. Thought leadership, LinkedIn branding, lead generation, personal websites, content creation, and more. Transform your digital presence.',
  keywords: 'personal branding services, LinkedIn branding services, thought leadership services, executive branding, founder branding, personal brand building, lead generation services, personal website building, content creation services, LinkedIn optimization',
  alternates: {
    canonical: 'https://profilepicasso.com/services',
  },
  openGraph: {
    title: 'Personal Branding Services | Profile Picasso',
    description: 'Comprehensive personal branding services for executives, founders, and senior leaders. Transform your digital presence.',
    url: 'https://profilepicasso.com/services',
    type: 'website',
    images: [
      {
        url: 'https://profilepicasso.com/Profile_picasso%20black.png',
        width: 1200,
        height: 630,
        alt: 'Profile Picasso - Services',
        type: 'image/png',
      },
    ],
  },
  twitter: {
    card: 'summary_large_image',
    title: 'Personal Branding Services | Profile Picasso',
    description: 'Comprehensive personal branding services for executives, founders, and senior leaders. Transform your digital presence.',
    images: ['https://profilepicasso.com/Profile_picasso%20black.png'],
  },
};

export default function ServicesLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return children;
}
