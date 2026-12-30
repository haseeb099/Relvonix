import { RELVO_BRAND } from '@/constants/BrandConfig';
import { DOCUMENTATION_BASE_URL } from '@/constants/DocumentationBaseUrl';

describe('RELVO_BRAND', () => {
  it('exposes canonical Relvo branding and legal attribution fields', () => {
    expect(RELVO_BRAND.name).toBe('Relvo');
    expect(RELVO_BRAND.fullName).toBe('Relvo CRM');
    expect(RELVO_BRAND.domain).toBe('relvonix.com');
    expect(RELVO_BRAND.websiteUrl).toBe('https://relvonix.com');
    expect(RELVO_BRAND.docsUrl).toBe('https://docs.relvonix.com');
    expect(RELVO_BRAND.sourceCodeUrl).toBe(
      'https://github.com/haseeb099/Relvonix',
    );
    expect(RELVO_BRAND.emailFromAddress).toBe('noreply@relvonix.com');
    expect(RELVO_BRAND.emailFromName).toBe('Relvo');
    expect(RELVO_BRAND.upstreamAttribution).toContain('Twenty');
  });

  it('routes documentation base URL through RELVO_BRAND', () => {
    expect(DOCUMENTATION_BASE_URL).toBe(RELVO_BRAND.docsUrl);
  });
});
