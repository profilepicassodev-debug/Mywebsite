import { caseStudies } from '@/app/data/case-studies';
import { notFound } from 'next/navigation';
import CaseStudyPageClient from './CaseStudyPageClient';
import { Metadata } from 'next';

// Generate static params for static export
export function generateStaticParams() {
  return caseStudies.map((study) => ({
    slug: study.slug,
  }));
}

export async function generateMetadata({ 
  params 
}: { 
  params: Promise<{ slug: string }> | { slug: string } 
}): Promise<Metadata> {
  const resolvedParams = 'then' in params ? await params : params;
  const slug = resolvedParams.slug;
  const study = caseStudies.find(s => s.slug === slug);
  
  if (!study) {
    return {
      title: 'Case Study Not Found | Profile Picasso',
    };
  }

  const title = `${study.title} - Case Study | Profile Picasso`;
  const description = study.excerpt || study.description.substring(0, 160) + '...';
  
  return {
    title,
    description,
    keywords: `personal branding case study, ${study.clientType} branding, LinkedIn success story, executive branding results, thought leadership case study, ${study.title.toLowerCase().replace(/\s+/g, ', ')}, personal branding ROI`,
    alternates: {
      canonical: `https://profilepicasso.com/case-studies/${slug}`,
    },
    openGraph: {
      title,
      description,
      url: `https://profilepicasso.com/case-studies/${slug}`,
      type: 'article',
      images: study.image ? [
        {
          url: study.image,
          width: 1200,
          height: 630,
          alt: study.title,
          type: 'image/png',
        },
      ] : [
        {
          url: 'https://profilepicasso.com/Profile_picasso%20black.png',
          width: 1200,
          height: 630,
          alt: study.title,
          type: 'image/png',
        },
      ],
    },
    twitter: {
      card: 'summary_large_image',
      title,
      description,
      images: study.image ? [study.image] : ['https://profilepicasso.com/Profile_picasso%20black.png'],
    },
  };
}

export default async function CaseStudyPage({ 
  params 
}: { 
  params: Promise<{ slug: string }> | { slug: string } 
}) {
  const resolvedParams = 'then' in params ? await params : params;
  const slug = resolvedParams.slug;
  
  const study = caseStudies.find(s => s.slug === slug);
  if (!study) {
    notFound();
  }
  
  return <CaseStudyPageClient slug={slug} />;
}
