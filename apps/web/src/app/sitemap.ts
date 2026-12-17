import { MetadataRoute } from "next";
import { publicSiteUrl } from "@/shared/config/public-site";

export default function sitemap(): MetadataRoute.Sitemap {
  const routes = [
    "",
    "/robototekhnika-dlya-detey",
    "/programmirovanie-dlya-detey",
    "/scratch-dlya-detey",
    "/python-dlya-detey",
    "/arduino-dlya-detey",
    "/probnoe-zanyatie",
    "/raspisanie",
    "/stoimost",
    "/contacts",
    "/teachers",
    "/legal",
    "/privacy",
    "/privacy-policy",
    "/consent",
    "/offer",
    "/payment",
    "/refund",
  ];

  return routes.map((route) => ({
    url: publicSiteUrl(route || "/"),
    lastModified: new Date(),
    changeFrequency: "weekly" as const,
    priority: route === "" ? 1.0 : 0.8,
  }));
}
