import { Metadata } from 'next';

export const metadata: Metadata = {
  title: 'About Profile Picasso | Personal Branding Agency for Executives & Founders',
  description: 'Learn about Profile Picasso - where we transform leaders into digital brands. We help executives, founders, and senior leaders build thought leadership, drive engagement, and generate business results through strategic personal branding.',
  keywords: 'about Profile Picasso, personal branding agency, executive branding company, LinkedIn branding agency, thought leadership agency, founder branding services, personal brand consultant',
  alternates: {
    canonical: 'https://profilepicasso.com/about',
  },
  openGraph: {
    title: 'About Profile Picasso | Personal Branding Agency',
    description: 'Learn about Profile Picasso - where we transform leaders into digital brands.',
    url: 'https://profilepicasso.com/about',
    type: 'website',
  },
};

export default function AboutLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return children;
}
