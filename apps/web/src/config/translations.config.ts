import type { Config } from '@/adapters/translation/_types/config';

// The website is in English only (specs/002-one-page-website, ADR 0056).
export const translationConfig: Config = {
  languages: [{ label: 'English', locale: 'en' }],
  defaultLocale: 'en',
  namespaces: ['common', 'pricing', 'faq', 'landing'],
  defaultNamespace: 'common',
};
