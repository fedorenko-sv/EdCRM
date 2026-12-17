/** Deployment branding. Public values are embedded by Next.js at build time. */
export function getBrandConfig() {
  return {
    name: process.env.NEXT_PUBLIC_CENTER_NAME?.trim() || 'EdCRM',
    city: process.env.NEXT_PUBLIC_CENTER_CITY?.trim() || '',
    logo: process.env.NEXT_PUBLIC_CENTER_LOGO?.trim() || '/favicon.svg',
  };
}
