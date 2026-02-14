import { services } from '@/app/data/services';
import { notFound } from 'next/navigation';
import ServicePageClient from './ServicePageClient';
import { Metadata } from 'next';

// Generate static params for static export
export function generateStaticParams() {
  return services.map((service) => ({
    slug: service.slug,
  }));
}

export async function generateMetadata({ 
  params 
}: { 
  params: Promise<{ slug: string }> | { slug: string } 
}): Promise<Metadata> {
  const resolvedParams = 'then' in params ? await params : params;
  const slug = resolvedParams.slug;
  const service = services.find(s => s.slug === slug);
  
  if (!service) {
    return {
      title: 'Service Not Found | Profile Picasso',
    };
  }

  const title = `${service.title} | Profile Picasso - Personal Branding Services`;
  const description = `${service.description} Professional personal branding services for executives, founders, and senior leaders.`;
  
  return {
    title,
    description,
    keywords: `personal branding, ${service.title.toLowerCase()}, executive branding, LinkedIn branding, thought leadership, CEO branding, founder branding, ${service.title.toLowerCase().replace(/\s+/g, ', ')}`,
    alternates: {
      canonical: `https://profilepicasso.com/services/${slug}`,
    },
    openGraph: {
      title,
      description,
      url: `https://profilepicasso.com/services/${slug}`,
      type: 'website',
      images: [
        {
          url: 'https://profilepicasso.com/Profile_picasso%20black.png',
          width: 1200,
          height: 630,
          alt: title,
          type: 'image/png',
        },
      ],
    },
    twitter: {
      card: 'summary_large_image',
      title,
      description,
      images: ['https://profilepicasso.com/Profile_picasso%20black.png'],
    },
  };
}

export default async function ServicePage({ 
  params 
}: { 
  params: Promise<{ slug: string }> | { slug: string } 
}) {
  const resolvedParams = 'then' in params ? await params : params;
  const slug = resolvedParams.slug;
  
  const service = services.find(s => s.slug === slug);
  if (!service) {
    notFound();
  }
  
  return <ServicePageClient slug={slug} />;
}
