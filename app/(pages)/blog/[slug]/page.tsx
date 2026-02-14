import { blogs } from '@/app/data/blogs';
import { notFound } from 'next/navigation';
import BlogPostPageClient from './BlogPostPageClient';
import { Metadata } from 'next';

// Generate static params for static export
export function generateStaticParams() {
  return blogs.map((blog) => ({
    slug: blog.slug,
  }));
}

export async function generateMetadata({ 
  params 
}: { 
  params: Promise<{ slug: string }> | { slug: string } 
}): Promise<Metadata> {
  const resolvedParams = 'then' in params ? await params : params;
  const slug = resolvedParams.slug;
  const blog = blogs.find(b => b.slug === slug);
  
  if (!blog) {
    return {
      title: 'Blog Post Not Found | Profile Picasso',
    };
  }

  const title = `${blog.title} | Profile Picasso Blog`;
  const description = blog.excerpt || blog.content.substring(0, 160) + '...';
  
  return {
    title,
    description,
    keywords: `personal branding, LinkedIn branding, thought leadership, ${blog.category.toLowerCase()}, executive branding, ${blog.title.toLowerCase().replace(/\s+/g, ', ')}, content strategy`,
    authors: [{ name: blog.author }],
    alternates: {
      canonical: `https://profilepicasso.com/blog/${slug}`,
    },
    openGraph: {
      title,
      description,
      url: `https://profilepicasso.com/blog/${slug}`,
      type: 'article',
      publishedTime: blog.date,
      authors: [blog.author],
      images: blog.image ? [
        {
          url: blog.image,
          width: 1200,
          height: 630,
          alt: blog.title,
          type: 'image/png',
        },
      ] : [
        {
          url: 'https://profilepicasso.com/Profile_picasso%20black.png',
          width: 1200,
          height: 630,
          alt: blog.title,
          type: 'image/png',
        },
      ],
    },
    twitter: {
      card: 'summary_large_image',
      title,
      description,
      images: blog.image ? [blog.image] : ['https://profilepicasso.com/Profile_picasso%20black.png'],
    },
  };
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
