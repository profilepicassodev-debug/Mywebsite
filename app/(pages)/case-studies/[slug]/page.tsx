import { caseStudies } from '@/app/data/case-studies';
import { notFound } from 'next/navigation';
import CaseStudyPageClient from './CaseStudyPageClient';

// Generate static params for static export
export function generateStaticParams() {
  return caseStudies.map((study) => ({
    slug: study.slug,
  }));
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
