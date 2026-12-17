import { afterEach, describe, expect, it, vi } from 'vitest';
import { getPublicSiteConfig } from '../shared/config/public-site';
import { buildPublicMetadata, buildOrganizationJsonLd } from '../shared/seo/public-metadata';
import { getMediaUrl } from '../shared/utils/media';

afterEach(() => vi.unstubAllEnvs());
describe('standalone installation configuration', () => {
  it('uses a neutral local origin and organization when configuration is absent', () => {
    vi.stubEnv('NEXT_PUBLIC_APP_URL', '');
    vi.stubEnv('DEFAULT_ORG_SLUG', '');
    vi.stubEnv('NEXT_PUBLIC_DEFAULT_ORG_SLUG', '');
    expect(getPublicSiteConfig()).toMatchObject({ origin: 'http://localhost:3000', organizationSlug: 'education-center' });
  });
  it('keeps localhost HTTP for production build smoke', () => {
    vi.stubEnv('NODE_ENV', 'production');
    vi.stubEnv('NEXT_PUBLIC_APP_URL', 'http://127.0.0.1:3012');
    expect(getPublicSiteConfig().origin).toBe('http://127.0.0.1:3012');
  });
  it('uses the configured center in SEO and deduplicates its suffix', () => {
    vi.stubEnv('NEXT_PUBLIC_CENTER_NAME', 'Демо Академия');
    const metadata = buildPublicMetadata({title: 'Курсы — Демо Академия', description: 'Учебные программы'});
    expect(metadata.title).toBe('Курсы — Демо Академия');
    expect(metadata.openGraph?.siteName).toBe('Демо Академия');
  });
  it('uses the configured city in organization structured data', () => {
    vi.stubEnv('NEXT_PUBLIC_CENTER_CITY', 'Демонстрационный город');
    expect(buildOrganizationJsonLd({name: 'Демо', description: 'Учебный центр', address: 'Учебная улица'}).address)
      .toMatchObject({addressLocality: 'Демонстрационный город'});
  });
  it('never resolves missing media configuration to another installation', () => {
    vi.stubEnv('NEXT_PUBLIC_SUPABASE_URL', '');
    vi.stubEnv('MEDIA_DRIVER', 'supabase');
    expect(getMediaUrl('projects/demo.svg')).toBe('');
    expect(getMediaUrl('/favicon.svg')).toBe('/favicon.svg');
  });
});
