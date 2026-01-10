export interface CaseStudy {
  slug: string;
  title: string;
  clientType: string;
  excerpt: string;
  description: string;
  challenge: string;
  solution: string;
  results: {
    label: string;
    value: string;
    description: string;
  }[];
  image?: string;
}

export const caseStudies: CaseStudy[] = [
  {
    slug: "ciso-from-silent-to-industry-voice",
    title: "CISO: From Silent Profile to Industry Voice",
    clientType: "CISO",
    excerpt: "Transformed a cybersecurity leader's silent LinkedIn profile into an authoritative industry voice with measurable results.",
    description: "A Chief Information Security Officer with deep expertise but minimal online presence needed to establish thought leadership in the cybersecurity space to support business development and industry recognition.",
    challenge: "Despite being a recognized expert in cybersecurity with decades of experience, the CISO had almost no LinkedIn presence. Their profile received minimal views, they posted infrequently, and senior decision-makers in tech and security couldn't find or engage with their insights. This limited their ability to attract consulting opportunities, speaking engagements, and industry recognition.",
    solution: "We developed a comprehensive personal branding strategy focused on positioning the CISO as a reference voice in cybersecurity. This included: defining clear content pillars around security frameworks, threat intelligence, and executive leadership; creating a consistent posting cadence with research-backed insights; crafting long-form articles on emerging security threats; and building a targeted network of CISOs, security leaders, and tech executives.",
    results: [
      { label: "IMPRESSIONS", value: "228% increase", description: "Impressions increased by 228-300%+, reaching senior leaders in cyber, HR, and finance sectors." },
      { label: "ENGAGEMENTS", value: "240% increase", description: "Engagements increased by 180-240% across C-suite and founder profiles." },
      { label: "PROFILE VIEWS", value: "300% increase", description: "Profile views increased significantly as the CISO became discoverable to target audiences." },
      { label: "NEW CONNECTIONS", value: "280+ senior connections", description: "Gained 280 new senior decision-maker connections in cybersecurity and tech, all organic." }
    ],
    image: "https://images.unsplash.com/photo-1563013544-824ae1b704d3?w=1200&h=600&fit=crop"
  },
  {
    slug: "founders-consulting-go-to-category",
    title: "Founders + Consulting Brand: Becoming the 'Go-To' in Their Category",
    clientType: "Founders & Consulting Brand",
    excerpt: "Helped a consulting firm and its three founder profiles establish category leadership through strategic personal branding.",
    description: "A consulting firm with three founder profiles needed to establish category leadership in the startup growth space to support business development, attract clients, and position the founders as thought leaders.",
    challenge: "The consulting firm had strong expertise but lacked visibility in their target market. The three founders had minimal LinkedIn presence, and the brand page had low engagement. They were competing in a crowded market without a clear differentiation strategy or thought leadership presence.",
    solution: "We developed a multi-pronged strategy that positioned all three founders as category leaders while building the brand page. This included: creating consistent, value-driven content across all profiles; establishing clear positioning and messaging; developing a content calendar that showcased expertise through frameworks and case studies; and building targeted networks of founders, investors, and startup executives. We also coordinated brand page content to reinforce the founders' thought leadership.",
    results: [
      { label: "FOUNDER IMPRESSIONS", value: "250% increase", description: "250% increase in impressions and 200% increase in engagements across three founder profiles." },
      { label: "BRAND PAGE IMPRESSIONS", value: "100% increase", description: "Brand page impressions up 100%, engagements up 78%." },
      { label: "FOLLOWER GROWTH", value: "1000/month", description: "1000 followers/month organic growth from senior execs and founders." },
      { label: "BUSINESS IMPACT", value: "Increased opportunities", description: "Significant increase in inbound inquiries and business development conversations." }
    ],
    image: "https://images.unsplash.com/photo-1522071820081-009f0129c71c?w=1200&h=600&fit=crop"
  },
  {
    slug: "chro-fortune-500-positioning",
    title: "CHRO: Positioning for a Fortune 500 C-Level Move",
    clientType: "CHRO",
    excerpt: "Positioned a CHRO for a Fortune 500 C-level role transition with strategic personal branding that showcased executive readiness.",
    description: "A Chief Human Resources Officer preparing for a transition into a Fortune 500 C-level role needed to build visibility and demonstrate thought leadership to attract the right opportunities.",
    challenge: "The CHRO had strong credentials but limited online visibility. Recruiters and board members couldn't easily find evidence of their thought leadership or strategic capabilities. They needed to position themselves as a C-level-ready executive with a clear point of view on HR transformation, talent strategy, and organizational leadership.",
    solution: "We developed a strategic positioning plan focused on C-level readiness. This included: creating content that showcased strategic thinking around HR transformation and talent strategy; building visibility among executive recruiters and board members; establishing thought leadership through long-form articles on organizational leadership; and growing a targeted network of C-suite executives, board members, and Fortune 500 leaders. We also optimized their profile to clearly communicate their readiness for C-level roles.",
    results: [
      { label: "IMPRESSIONS", value: "300% increase", description: "300% increase in impressions and 189% increase in engagements." },
      { label: "PROFILE VIEWS", value: "1000% increase", description: "1000% growth in profile views as they became discoverable to executive recruiters and board members." },
      { label: "NEW CONNECTIONS", value: "250+ senior connections", description: "250 new senior connections and a 10+ point jump in SSI score." },
      { label: "CAREER IMPACT", value: "C-level positioning", description: "Successfully positioned for Fortune 500 C-level opportunities." }
    ],
    image: "https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?w=1200&h=600&fit=crop"
  },
  {
    slug: "fs-professional-expertise-visibility",
    title: "Financial Services Professional: Turning Expertise into Visibility",
    clientType: "Financial Services Leader",
    excerpt: "Helped a financial services professional transform their deep expertise into visible thought leadership that attracted senior connections.",
    description: "A senior financial services professional with extensive expertise needed to build online visibility to attract consulting opportunities, speaking engagements, and strategic partnerships.",
    challenge: "Despite being a recognized expert in their field, the professional had minimal LinkedIn presence. Their insights and expertise weren't reaching their target audience of senior financial services executives, potential clients, and industry peers. This limited their ability to monetize their expertise and build their practice.",
    solution: "We developed a content strategy that transformed their expertise into consistent, valuable thought leadership. This included: identifying key themes where they had unique perspectives; creating content that referenced industry reports and market data; building a consistent posting cadence; developing long-form articles on financial services trends; and strategically growing their network of senior FS executives, consultants, and industry leaders.",
    results: [
      { label: "IMPRESSIONS", value: "113% increase", description: "113% increase in impressions as content reached target audiences." },
      { label: "ENGAGEMENTS", value: "180% increase", description: "180% increase in engagements across their network." },
      { label: "PROFILE VIEWS", value: "320% increase", description: "320% increase in profile views from target audiences." },
      { label: "NEW CONNECTIONS", value: "350+ senior connections", description: "350 new senior connections in financial services and related industries, all organic." }
    ],
    image: "https://images.unsplash.com/photo-1551288049-bebda4e38f71?w=1200&h=600&fit=crop"
  },
  {
    slug: "supply-chain-leader-visibility",
    title: "Supply Chain Leader: Building Thought Leadership in Operations",
    clientType: "Supply Chain Professional",
    excerpt: "Positioned a supply chain professional as a thought leader in operations and logistics through strategic content and network building.",
    description: "A supply chain professional with deep operational expertise needed to establish thought leadership to support career advancement and attract advisory opportunities.",
    challenge: "The supply chain professional had strong operational expertise but lacked online visibility. Their insights on supply chain management, logistics, and operations weren't reaching industry peers, potential employers, or advisory clients. They needed to build a presence that showcased their strategic thinking and operational excellence.",
    solution: "We developed a positioning strategy focused on supply chain thought leadership. This included: creating content around supply chain resilience, logistics innovation, and operational excellence; sharing insights on industry trends and best practices; building a network of supply chain leaders, operations executives, and industry professionals; and developing content that demonstrated both tactical expertise and strategic thinking.",
    results: [
      { label: "IMPRESSIONS", value: "128% increase", description: "128% increase in impressions as content reached target audiences." },
      { label: "ENGAGEMENTS", value: "180% increase", description: "180% increase in engagements across their network." },
      { label: "PROFILE VIEWS", value: "200% increase", description: "200% increase in profile views from operations and supply chain professionals." },
      { label: "NEW CONNECTIONS", value: "180+ senior connections", description: "180 new senior connections in supply chain, operations, and logistics, all organic." }
    ],
    image: "https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?w=1200&h=600&fit=crop"
  },
  {
    slug: "legal-academic-sustainable-brand",
    title: "Legal Academic & Sustainable Brand: From Niche to Recognized",
    clientType: "Legal Academic & Sustainable Brand",
    excerpt: "Helped a legal academic and sustainable brand founder build visibility from niche expertise to recognized thought leadership.",
    description: "A legal academic and sustainable brand founder needed to build visibility for both their academic work and their sustainable brand, moving from niche recognition to broader industry visibility.",
    challenge: "The legal academic had strong expertise but was known only within academic circles. Their sustainable brand had minimal online presence. They needed to expand their reach beyond academia to include legal practitioners, sustainability professionals, and potential brand customers. Both profiles needed strategic positioning to attract the right opportunities.",
    solution: "We developed a dual-strategy approach: positioning the legal academic as a bridge between academia and practice, and building the sustainable brand's presence. This included: creating content that made academic insights accessible to practitioners; sharing perspectives on legal trends and sustainability; building networks across legal, academic, and sustainability communities; developing brand content that resonated with sustainability-conscious audiences; and coordinating messaging across both profiles.",
    results: [
      { label: "LEGAL ACADEMIC IMPRESSIONS", value: "147% increase", description: "Legal academic: 147% impressions, 160% engagements, 250% profile views, 200 new senior connections." },
      { label: "PERSONAL PROFILE", value: "90% impressions, 130% engagements", description: "Sustainable brand founder: 90% impressions and 130% engagements on personal profile." },
      { label: "BRAND PAGE", value: "134% impressions, 175% engagements", description: "Brand page impressions up 134%, engagements up 175%." },
      { label: "VISIBILITY EXPANSION", value: "Industry recognition", description: "Successfully expanded from niche to recognized thought leadership in legal and sustainability spaces." }
    ],
    image: "https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=1200&h=600&fit=crop"
  }
];
