import type { Metadata } from "next"
import { Inter } from "next/font/google"
import "./globals.css"
import { Providers } from "@/components/providers"
import { Toaster } from "sonner"

const inter = Inter({ subsets: ["latin"] })

export const metadata: Metadata = {
  title: "The XL Gym - Fitness is Life by the Gym",
  description: "Transform your body, transform your life. Premium gym facilities, expert trainers, and comprehensive fitness programs. Join The XL Gym today.",
  icons: {
    icon: '/TheXlGymlogo.png',
    shortcut: '/TheXlGymlogo.png',
    apple: '/TheXlGymlogo.png',
  },
}

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode
}>) {
  return (
    <html lang="en" suppressHydrationWarning>
      <body className={inter.className}>
        <Providers>
          {children}
          <Toaster position="top-right" />
        </Providers>
      </body>
    </html>
  )
}
