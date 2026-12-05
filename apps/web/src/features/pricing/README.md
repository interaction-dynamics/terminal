---
# TODO: owner
creation_date: 2026-03-06
---

# Pricing

Shows that Zeph is free and links to its latest download, on the landing page and on the pricing page.

## How it works

- `Pricing` renders the single free plan with what it includes and a download button pointing at the latest GitHub release (`getLatestReleaseUrl()`).
- The landing page (`app/(main)/(landing)/page.tsx`) and the `/pricing` route (`app/(main)/pricing/page.tsx`) both render it.
- `Pricing` is exported from `index.ts`; the components in `components/` are private.
