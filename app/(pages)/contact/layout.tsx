import { Metadata } from 'next';

export const metadata: Metadata = {
  title: 'Contact Profile Picasso | Book a Free Consultation | LinkedIn Branding',
  description: 'Contact Profile Picasso to transform your executive presence. Book a free 30-minute clarity call with Yatharth Thakur. Email: yatharth@profilepicasso.com | Phone: +91-9350462599 | Bengaluru, India.',
  keywords: 'contact Profile Picasso, personal branding consultation, executive branding services, book a call, LinkedIn branding consultation, thought leadership strategy, personal brand consultation, Yatharth Thakur, Profile Picasso contact',
  alternates: {
    canonical: 'https://profilepicasso.com/contact',
  },
  openGraph: {
    title: 'Contact Profile Picasso | Book a Free Consultation',
    description: 'Book a free 30-minute clarity call to discuss your personal branding goals and transform your executive presence. Email: yatharth@profilepicasso.com',
    url: 'https://profilepicasso.com/contact',
    type: 'website',
    images: [
      {
        url: 'https://profilepicasso.com/Profile_picasso%20black.png',
        width: 1200,
        height: 630,
        alt: 'Profile Picasso - Contact Us',
        type: 'image/png',
      },
    ],
  },
  twitter: {
    card: 'summary_large_image',
    title: 'Contact Profile Picasso | Book a Free Consultation',
    description: 'Book a free 30-minute clarity call to discuss your personal branding goals.',
    images: ['https://profilepicasso.com/Profile_picasso%20black.png'],
  },
};

export default function ContactLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return children;
}
