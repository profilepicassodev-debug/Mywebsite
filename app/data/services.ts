export interface Service {
  slug: string;
  title: string;
  description: string;
  whoThisIsFor: string[];
  whatWeDo: string[];
  whatYouGet: string[];
  icon: string;
  color: string;
}

export const services: Service[] = [
  {
    slug: "thought-leadership-personal-brand-building",
    title: "Thought Leadership & Personal Brand Building",
    description: "We partner with founders, CXOs, and senior leaders to turn their experience into a consistent, credible digital presence. Our focus is on depth, not noise – content that reflects how you think, not just what you do.",
    whoThisIsFor: [
      "Leaders who are clear on their expertise but struggle to find the time or structure to express it online.",
      "Executives preparing for the next role, board position, or market move.",
      "Founders who want their personal brand to support fundraising, hiring, and sales conversations."
    ],
    whatWeDo: [
      "Define your positioning, narrative, and content pillars aligned with your business goals.",
      "Convert your calls, notes, and lived experience into LinkedIn posts, long-form articles, and POV pieces.",
      "Research and reference relevant reports, market data, and sector insights to support your viewpoints.",
      "Build a structured content calendar so your presence is consistent, not sporadic."
    ],
    whatYouGet: [
      "A clear, coherent personal brand that decision-makers recognise and remember.",
      "Content that sounds like you – just sharper, clearer, and more strategic.",
      "A steady rhythm of posts and articles that build trust with your target audience over time."
    ],
    icon: "PenTool",
    color: "from-blue-500 to-indigo-600"
  },
  {
    slug: "lead-generation-database-creation",
    title: "Lead Generation & Customised Database Creation",
    description: "A strong personal brand needs the right audience. We design and build targeted databases so your content, invites, and outreach reach the people who can actually move the needle for your business.",
    whoThisIsFor: [
      "Consultants, founders, and firms who want their personal brand to translate into qualified conversations.",
      "Leaders who are clear on their ICP (ideal client profile) but lack a clean, actionable database."
    ],
    whatWeDo: [
      "Identify and define your ideal audiences by role, geography, sector, and business context.",
      "Build customised databases of prospects using platform filters and research, not scraped lists.",
      "Craft outreach messages that align with your personal brand and value proposition.",
      "Design light-touch outreach flows that focus on relevance, not spam or volume."
    ],
    whatYouGet: [
      "A curated list of high-intent, high-relevance prospects you actually want to talk to.",
      "Outreach copy that feels like a human conversation, not a template campaign.",
      "A direct bridge between your online presence and your calendar."
    ],
    icon: "Target",
    color: "from-orange-500 to-red-600"
  },
  {
    slug: "personal-website-building",
    title: "Personal Website Building",
    description: "Your website is the home of your personal brand. We build focused, conversion-ready personal sites that capture your story, showcase your work, and make it easy for the right people to understand how to engage with you.",
    whoThisIsFor: [
      "Leaders who are increasingly visible on LinkedIn and now need a central destination to send people to.",
      "Professionals who want to formalise their portfolio, speaking, and advisory work."
    ],
    whatWeDo: [
      "Clarify your positioning and structure your narrative across the homepage and key sub-pages.",
      "Write sharp, minimal copy that reflects your experience and strengths without jargon.",
      "Map your case studies, media features, and content into a simple, scannable layout.",
      "Coordinate with your designer or use simple build tools to bring the site to life."
    ],
    whatYouGet: [
      "A credible, well-structured personal site that strengthens your first impression.",
      "A single link that captures who you are, what you do, and why people should work with you.",
      "A foundation for future PR, media outreach, and speaking opportunities."
    ],
    icon: "Globe",
    color: "from-indigo-500 to-purple-600"
  },
  {
    slug: "podcast-video-creation-editing",
    title: "Podcast / Video Creation and Editing",
    description: "Some ideas need more than a post. We help you capture deeper conversations on video or audio and turn them into assets that feed your personal brand across channels.",
    whoThisIsFor: [
      "Leaders who are comfortable speaking but don't have the time to plan or repurpose content.",
      "Experts who want to build a library of conversations around their core themes and frameworks."
    ],
    whatWeDo: [
      "Plan topics and episode structures linked to your positioning and audience.",
      "Support recording – from talking points to light direction during sessions.",
      "Edit recordings into clean, concise episodes or videos.",
      "Repurpose content into short clips, quote graphics, and post-ready snippets."
    ],
    whatYouGet: [
      "Deeper, long-form assets that show how you think, not just what you post.",
      "A steady bank of repurposable content for LinkedIn and other channels.",
      "More touchpoints for your audience to learn from you in formats that suit them."
    ],
    icon: "Video",
    color: "from-green-500 to-emerald-600"
  },
  {
    slug: "blog-article-writing-newsletter",
    title: "Blog Article Writing and Newsletter",
    description: "Short posts build recall. Long-form builds authority. We ghostwrite articles and newsletters that give your audience real insight into how you think about your industry, your function, and the future.",
    whoThisIsFor: [
      "Leaders who are ready to move beyond short updates and share structured thinking.",
      "Brands and practices that want a consistent, value-adding touchpoint with clients and stakeholders."
    ],
    whatWeDo: [
      "Identify themes and angles that reflect your unique experience and market view.",
      "Ghostwrite articles and newsletters in your voice, grounded in data and credible sources.",
      "Design simple, repeatable formats for your newsletter so it is easy to sustain.",
      "Align topics with your commercial goals – from deal flow to hiring and ecosystem building."
    ],
    whatYouGet: [
      "A body of long-form work you can share with clients, investors, and peers.",
      "A consistent, professional way to stay top-of-mind with your network.",
      "Content that can be broken down into posts, threads, and talking points for other channels."
    ],
    icon: "FileText",
    color: "from-pink-500 to-rose-600"
  }
];
