import { blogs } from '@/app/data/blogs';
import { notFound } from 'next/navigation';
import BlogPostPageClient from './BlogPostPageClient';

// Generate static params for static export
export function generateStaticParams() {
  return blogs.map((blog) => ({
    slug: blog.slug,
  }));
}

export default async function BlogPostPage({ 
  params 
}: { 
  params: Promise<{ slug: string }> | { slug: string } 
}) {
  const resolvedParams = 'then' in params ? await params : params;
  const slug = resolvedParams.slug;
  
  const blog = blogs.find(b => b.slug === slug);
  if (!blog) {
    notFound();
  }
  
  return <BlogPostPageClient slug={slug} />;
}
