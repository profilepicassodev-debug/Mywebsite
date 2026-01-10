import { services } from '@/app/data/services';
import { notFound } from 'next/navigation';
import ServicePageClient from './ServicePageClient';

// Generate static params for static export
export function generateStaticParams() {
  return services.map((service) => ({
    slug: service.slug,
  }));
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
