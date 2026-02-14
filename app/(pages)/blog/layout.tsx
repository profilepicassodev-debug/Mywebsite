import { Metadata } from 'next';

export const metadata: Metadata = {
  title: 'Personal Branding Blog | Profile Picasso - Thought Leadership & Executive Branding Insights',
  description: 'Learn about personal branding, thought leadership, LinkedIn strategy, and executive presence. Expert insights, case studies, and actionable tips for building your digital brand.',
  keywords: 'personal branding blog, LinkedIn strategy, thought leadership, executive branding tips, personal brand building, content strategy, LinkedIn marketing, executive presence, founder branding, C-suite branding',
  alternates: {
    canonical: 'https://profilepicasso.com/blog',
  },
  openGraph: {
    title: 'Personal Branding Blog | Profile Picasso',
    description: 'Expert insights on personal branding, thought leadership, and LinkedIn strategy for executives and founders.',
    url: 'https://profilepicasso.com/blog',
    type: 'website',
    images: [
      {
        url: 'https://profilepicasso.com/Profile_picasso%20black.png',
        width: 1200,
        height: 630,
        alt: 'Profile Picasso - Blog',
        type: 'image/png',
      },
    ],
  },
  twitter: {
    card: 'summary_large_image',
    title: 'Personal Branding Blog | Profile Picasso',
    description: 'Expert insights on personal branding, thought leadership, and LinkedIn strategy for executives and founders.',
    images: ['https://profilepicasso.com/Profile_picasso%20black.png'],
  },
};

export default function BlogLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return children;
}
