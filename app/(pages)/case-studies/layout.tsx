import { Metadata } from 'next';

export const metadata: Metadata = {
  title: 'Personal Branding Case Studies | Profile Picasso - Real Results from Real Leaders',
  description: 'See how Profile Picasso has helped CISOs, CHROs, founders, and senior executives transform their personal brands. Real results: 228-300%+ increase in impressions, 180-240% increase in engagements, and measurable business growth.',
  keywords: 'personal branding case studies, LinkedIn success stories, executive branding results, thought leadership case studies, personal brand ROI, C-suite branding success, founder branding results, LinkedIn metrics, personal branding results',
  alternates: {
    canonical: 'https://profilepicasso.com/case-studies',
  },
  openGraph: {
    title: 'Personal Branding Case Studies | Profile Picasso',
    description: 'Real results from real leaders. See how we\'ve helped executives transform their personal brands.',
    url: 'https://profilepicasso.com/case-studies',
    type: 'website',
  },
};

export default function CaseStudiesLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return children;
}
