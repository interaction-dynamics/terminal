# Make the website one dark, English-only page

## Context and Problem Statement

The website still carried the Ship it boilerplate's blog, legal page (a generic terms of service), separate FAQ and pricing pages, a French translation with a language switcher, and a light/dark toggle.
Zeph has no posts, collects nothing and is presented in English, and Thibault asked on 2026-12-05 for one page in the style of linear.app, with animation and pictures of the app (spec `002-one-page-website`).
How should the website be shaped, and how should the app be pictured when no screenshot exists yet?

## Considered Options

- One page, dark only, English only, the app pictured with live HTML drawn from the look spec
- One page, keeping the light theme and French, with exported screenshots of the app
- Keep the separate pages and only restyle them

## Decision Outcome

Chosen option: "One page, dark only, English only, the app pictured with live HTML drawn from the look spec", because it is the shortest path from landing to download, matches the app (dark by default) and the requested style, and pictures stay sharp at every size, follow the theme tokens and can animate how a feature behaves.

- Removed: the `blog` feature and its routes, the `legal` route and the terms-of-service content, the `faq`, `pricing` and `translations` routes, the French messages, the language switcher and the theme toggle, and the unused effect components (`Cover`, `SparklesCore`, `WobbleCard`, `AnimatedGradientText`) with the `@tsparticles/*` and `motion` dependencies, and the code only the removed pages used (`format-datetime`, `get-social-icon`, the `card` and `dropdown-menu` primitives, `@radix-ui/react-dropdown-menu`).
- `/faq` and `/pricing` redirect permanently to their part of the home page; `/blog` and `/legal` answer 404.
- The FAQ becomes the `faq` feature in `apps/web/src/features/faq`, rendered by the landing page.
- The translation adapter stays, configured with English only; a stored locale cookie that is no longer configured falls back to the default locale.
- The app pictures are React components in the landing page's `_components/mockups`, built from `apps/macos/specs/02-look.md`; motion is CSS keyframes started when a picture scrolls into view and switched off under reduced motion.
- The `content-management` adapter stays: the MDX tutorial still uses its build wrapper.

### Consequences

- Good, because the site is one route to keep fast, check and translate, with fewer dependencies.
- Good, because the pictures cannot go stale in a different way from the spec, and weigh nothing next to images.
- Bad, because drawn pictures are not real screenshots; once the app is stable, exported screenshots or a short video should replace or join them.
- Bad, because bringing back a blog, a legal page or a second language needs a new decision record.
