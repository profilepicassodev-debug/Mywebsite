import { Metadata } from 'next';

export const metadata: Metadata = {
  title: 'Contact Profile Picasso | Get Started with Personal Branding Services',
  description: 'Get in touch with Profile Picasso to transform your executive presence. Book a free 30-minute clarity call to discuss your personal branding goals and how we can help you build thought leadership and drive business results.',
  keywords: 'contact Profile Picasso, personal branding consultation, executive branding services, book a call, LinkedIn branding consultation, thought leadership strategy, personal brand consultation',
  alternates: {
    canonical: 'https://profilepicasso.com/contact',
  },
  openGraph: {
    title: 'Contact Profile Picasso | Get Started with Personal Branding',
    description: 'Book a free consultation to discuss your personal branding goals and transform your executive presence.',
    url: 'https://profilepicasso.com/contact',
    type: 'website',
  },
};

export default function ContactLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return children;
}
