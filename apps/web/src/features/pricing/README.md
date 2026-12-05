---
# TODO: owner
creation_date: 2026-03-06
---

# Pricing

Shows that Zeph is free and links to its latest download, in a part of the home page.

## How it works

- `Pricing` renders the single free plan with what it includes and a download button pointing at the latest GitHub release (`getLatestReleaseUrl()`).
- The landing page (`app/(main)/(landing)/page.tsx`) renders it under the `#pricing` anchor; `/pricing` redirects there (`next.config.ts`).
- `Pricing` is exported from `index.ts`; the components in `components/` are private.
