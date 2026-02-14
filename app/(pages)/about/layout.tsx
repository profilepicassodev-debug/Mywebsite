import { Metadata } from 'next';

export const metadata: Metadata = {
  title: 'About Profile Picasso | LinkedIn Personal Branding Agency for Executives',
  description: 'Profile Picasso helps 100+ executives build powerful LinkedIn personal brands. 80% rank in top 1% of their industry. Meet Yatharth Thakur, CEO and Chief Picasso. 9+ years of experience transforming leaders into digital brands.',
  keywords: 'about Profile Picasso, Yatharth Thakur, personal branding agency, executive branding company, LinkedIn branding agency, thought leadership agency, founder branding services, personal brand consultant, CEO branding, C-suite branding',
  alternates: {
    canonical: 'https://profilepicasso.com/about',
  },
  openGraph: {
    title: 'About Profile Picasso | LinkedIn Personal Branding Agency',
    description: 'Profile Picasso helps 100+ executives build powerful LinkedIn personal brands. 80% rank in top 1% of their industry. Meet Yatharth Thakur, CEO and Chief Picasso.',
    url: 'https://profilepicasso.com/about',
    type: 'website',
    images: [
      {
        url: 'https://profilepicasso.com/Profile_picasso%20black.png',
        width: 1200,
        height: 630,
        alt: 'Profile Picasso - About Us',
        type: 'image/png',
      },
    ],
  },
  twitter: {
    card: 'summary_large_image',
    title: 'About Profile Picasso | LinkedIn Personal Branding Agency',
    description: 'Profile Picasso helps 100+ executives build powerful LinkedIn personal brands. 80% rank in top 1% of their industry.',
    images: ['https://profilepicasso.com/Profile_picasso%20black.png'],
  },
};

export default function AboutLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return children;
}
