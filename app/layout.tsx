import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Exilium",
  description: "Exiled Reign kingdom intelligence and management.",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
