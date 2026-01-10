import { Metadata } from 'next';

export const metadata: Metadata = {
  title: 'Legal Information | Terms of Service, Privacy Policy & Cookie Policy | Profile Picasso',
  description: 'Read Profile Picasso\'s Terms of Service, Privacy Policy, and Cookie Policy. Learn how we protect your data and manage our services.',
  keywords: 'Profile Picasso terms of service, privacy policy, cookie policy, legal information, data protection, privacy statement',
  alternates: {
    canonical: 'https://profilepicasso.com/legal',
  },
  openGraph: {
    title: 'Legal Information | Profile Picasso',
    description: 'Terms of Service, Privacy Policy, and Cookie Policy for Profile Picasso.',
    url: 'https://profilepicasso.com/legal',
    type: 'website',
  },
  robots: {
    index: true,
    follow: true,
  },
};

export default function LegalLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return children;
}
