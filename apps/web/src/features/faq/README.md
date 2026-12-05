---
# TODO: owner
creation_date: 2026-12-05
---

# FAQ

Answers the common questions about Zeph (price, Macs, privacy, first launch, shells, updates) in a part of the home page.

## How it works

- `Faq` renders the questions of `content/json/faq.en.json` as an accordion, with the title and description of the `faq` messages.
- The landing page (`app/(main)/(landing)/page.tsx`) renders it under the `#faq` anchor; `/faq` redirects there (`next.config.ts`).
- `Faq` is exported from `index.ts`; the components in `components/` are private.
- Spec: `specs/002-one-page-website`.
