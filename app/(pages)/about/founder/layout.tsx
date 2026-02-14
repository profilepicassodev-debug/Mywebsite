import { Metadata } from 'next';

export const metadata: Metadata = {
  title: 'Meet the Founder | Profile Picasso - The Story Behind Personal Branding Excellence',
  description: 'Meet the founder of Profile Picasso and learn about our mission to transform leaders into digital brands. Discover who we resonate with and how we help executives build thought leadership and drive business results.',
  keywords: 'Profile Picasso founder, personal branding founder, executive branding expert, LinkedIn branding expert, thought leadership expert, personal brand consultant founder',
  alternates: {
    canonical: 'https://profilepicasso.com/about/founder',
  },
  openGraph: {
    title: 'Meet the Founder | Profile Picasso',
    description: 'Learn about the founder of Profile Picasso and our mission to transform leaders into digital brands.',
    url: 'https://profilepicasso.com/about/founder',
    type: 'website',
    images: [
      {
        url: 'https://profilepicasso.com/Profile_picasso%20black.png',
        width: 1200,
        height: 630,
        alt: 'Profile Picasso - Meet the Founder',
        type: 'image/png',
      },
    ],
  },
  twitter: {
    card: 'summary_large_image',
    title: 'Meet the Founder | Profile Picasso',
    description: 'Learn about the founder of Profile Picasso and our mission to transform leaders into digital brands.',
    images: ['https://profilepicasso.com/Profile_picasso%20black.png'],
  },
};

export default function FounderLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return children;
}
