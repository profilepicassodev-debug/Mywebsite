import { Metadata } from 'next';

export const metadata: Metadata = {
  title: 'Personal Branding Case Studies | Profile Picasso - Real Results from Executives',
  description: 'See how Profile Picasso helped CISO, CHRO, CFO, founders, and senior executives achieve 348K+ impressions, 75K+ engagements, and top 1% industry rankings. Real case studies with measurable results.',
  keywords: 'personal branding case studies, LinkedIn success stories, executive branding results, CISO LinkedIn branding, CHRO personal branding, CFO LinkedIn presence, founder branding results, LinkedIn metrics, personal branding results, thought leadership case studies',
  alternates: {
    canonical: 'https://profilepicasso.com/case-studies',
  },
  openGraph: {
    title: 'Personal Branding Case Studies | Profile Picasso - Real Executive Results',
    description: 'Real results from real leaders. See how we\'ve helped executives achieve 348K+ impressions, 75K+ engagements, and top 1% industry rankings.',
    url: 'https://profilepicasso.com/case-studies',
    type: 'website',
    images: [
      {
        url: 'https://profilepicasso.com/Profile_picasso%20black.png',
        width: 1200,
        height: 630,
        alt: 'Profile Picasso - Case Studies',
        type: 'image/png',
      },
    ],
  },
  twitter: {
    card: 'summary_large_image',
    title: 'Personal Branding Case Studies | Profile Picasso',
    description: 'Real results from real leaders. See how we\'ve helped executives transform their personal brands.',
    images: ['https://profilepicasso.com/Profile_picasso%20black.png'],
  },
};

export default function CaseStudiesLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return children;
}
