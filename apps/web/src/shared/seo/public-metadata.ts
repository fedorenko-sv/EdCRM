import type { Metadata } from "next";
import { getBrandConfig } from "@/shared/config/brand";
import { publicAssetUrl, publicSiteUrl } from "@/shared/config/public-site";

export const PUBLIC_BRAND_NAME = getBrandConfig().name;
export const DEFAULT_HOME_TITLE = "Робототехника и программирование для детей в учебном центре";
export const DEFAULT_HOME_DESCRIPTION = "Курсы робототехники, Scratch, Python и Arduino для детей 6–14 лет в учебном центре. Запись на бесплатное пробное занятие в мини-группе.";

function titleWithoutBrand(value: string) {
  let title = String(value || "").trim();
  const brand = getBrandConfig().name;
  const escaped = brand.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
  const suffix = new RegExp(`\\s*(?:[|—–-]\\s*)?${escaped}\\s*$`, "i");
  while (suffix.test(title) && title.toLocaleLowerCase("ru") !== brand.toLocaleLowerCase("ru")) {
    title = title.replace(suffix, "").trim();
  }
  return title || DEFAULT_HOME_TITLE;
}

export function brandedPublicTitle(value: string) {
  const title = titleWithoutBrand(value);
  const brand = getBrandConfig().name;
  return title === brand ? title : `${title} — ${brand}`;
}

export function buildPublicMetadata({
  title,
  description,
  path = "/",
  image = "/og-default.svg",
  favicon = "/favicon.svg",
  noIndex = false,
}: {
  title: string;
  description: string;
  path?: string;
  image?: string | null;
  favicon?: string | null;
  noIndex?: boolean;
}): Metadata {
  const finalTitle = brandedPublicTitle(title);
  const canonical = publicSiteUrl(path);
  const socialImage = publicAssetUrl(image);
  const faviconUrl = favicon?.startsWith("/") ? favicon : favicon ? publicAssetUrl(favicon, "/favicon.svg") : "/favicon.svg";

  return {
    title: finalTitle,
    description,
    alternates: { canonical },
    robots: noIndex ? { index: false, follow: false } : { index: true, follow: true },
    icons: {
      icon: [{ url: faviconUrl || "/favicon.svg" }, { url: "/favicon.svg", type: "image/svg+xml" }],
      shortcut: "/favicon.svg",
    },
    openGraph: {
      title: finalTitle,
      description,
      url: canonical,
      siteName: getBrandConfig().name,
      locale: "ru_RU",
      type: "website",
      images: [{ url: socialImage, width: 1200, height: 630, alt: finalTitle }],
    },
    twitter: {
      card: "summary_large_image",
      title: finalTitle,
      description,
      images: [socialImage],
    },
  };
}

export function resolveHomeSeo(block: { title?: string | null; subtitle?: string | null; content?: Record<string, unknown> | null } | null | undefined) {
  const content = block?.content || {};
  return {
    title: String(block?.title || "").trim() || DEFAULT_HOME_TITLE,
    description: String(block?.subtitle || "").trim() || DEFAULT_HOME_DESCRIPTION,
    image: String(content.ogImage || content.socialImage || "").trim() || "/og-default.svg",
    favicon: String(content.favicon || "").trim() || "/favicon.svg",
  };
}

export function buildOrganizationJsonLd({
  name,
  description,
  phone,
  address,
  logo,
  image,
}: {
  name: string;
  description: string;
  phone?: string | null;
  address?: string | null;
  logo?: string | null;
  image?: string | null;
}) {
  return {
    "@context": "https://schema.org",
    "@type": ["EducationalOrganization", "LocalBusiness"],
    "@id": `${publicSiteUrl("/")}/#organization`,
    name,
    url: publicSiteUrl("/"),
    logo: publicAssetUrl(logo, "/favicon.svg"),
    image: publicAssetUrl(image, "/og-default.svg"),
    description,
    ...(phone ? { telephone: phone } : {}),
    ...(address ? { address: { "@type": "PostalAddress", streetAddress: address, addressLocality: getBrandConfig().city, addressCountry: "RU" } } : {}),
  };
}

export function safeJsonLdStringify(value: unknown) {
  return JSON.stringify(value).replace(/</g, "\\u003c").replace(/>/g, "\\u003e").replace(/&/g, "\\u0026");
}
