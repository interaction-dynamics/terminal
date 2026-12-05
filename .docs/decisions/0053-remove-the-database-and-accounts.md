# Remove the database and accounts from the website

## Context and Problem Statement

The website (`apps/web`) was created from the Ship it boilerplate, which ships with a Postgres database (Neon, Drizzle) and Better Auth sign-in.
On top of them sat sign-in pages, a dashboard, an admin panel, a checkout and test pages for email and notifications.
Zeph is a free, open-source macOS app with no accounts (accounts are on the app's non-goals list), and its website only presents and links to the download.
On 2026-12-05 Thibault decided Zeph does not need a database: the Vercel project has no environment variables, and ADR 0052 removed the production migration workflow, saying the database code would go in a separate change.
Should the website keep the database and accounts code, unused, or remove it?

## Considered Options

- Remove the database, authentication and every page that needs a signed-in user
- Keep the code and leave it unconfigured (the blank adapters already make the site run without it)
- Remove only the database and keep authentication with a stateless provider

## Decision Outcome

Chosen option: "Remove the database, authentication and every page that needs a signed-in user", because nothing on the website stores data or needs a user, and unused code still costs dependencies, security advisories, CI time and agent context.

Removed:

- The `database` capability (Drizzle client, schema and migrations, `drizzle.config.ts`, the `db:*` scripts) and the `drizzle-orm`, `drizzle-kit`, `@neondatabase/serverless` and `dotenv` dependencies.
- The `authentication` capability (Better Auth, its route handlers, proxy and OTP email), the app's authentication wrapper and the `login` feature, with the `better-auth` and `auth` dependencies.
- The sign-in routes (`/login`, `/logout`, `/api/auth/*`), the routes that required one (`/dashboard`, `/admin`, `/checkout`, `/email`, `/notifications`) and the `/unauthorized` and `/forbidden` pages that only they used.
- The `User` entity, the `check-auth-schema` script and its CI step, the `drizzle-schema-change` skill, the `manage-users` how-to, the `neon-readonly` project MCP server, and the `Migrate Production Database` workflow (also removed by ADR 0052).

Kept: the landing page, blog, FAQ, legal, tutorial and pricing pages, and the `email`, `notifications` and `payment` capabilities, which do not depend on the database and fall back to their blank adapters.
Those capabilities have no caller left; removing them is a separate decision.

This supersedes ADR 0011, ADR 0024, ADR 0039, ADR 0040, ADR 0042 and ADR 0049 for this repository.

### Consequences

- Good, because the website has no stateful backend to host, secure, migrate or pay for, and needs no environment variable to deploy.
- Good, because fewer dependencies and pages mean faster installs, builds and CI, and fewer advisories to triage.
- Good, because the code matches the product: free, no account, no telemetry.
- Bad, because adding accounts or stored data later means bringing back a database and an authentication adapter, with a new decision record.
- Bad, because the `email`, `notifications` and `payment` adapters stay without a caller until they are removed or used.
