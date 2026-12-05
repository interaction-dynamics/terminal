# Feature Specification: Public site without accounts

**Feature Branch**: `001-public-site-without-accounts`

**Created**: 2026-12-05

**Status**: Implemented

**Input**: User description: "Remove the database and everything that depends on it from the Zeph website (`apps/web`) and `infrastructure/adapters`, in its own PR against `master`. […] Routes that need sign-in: admin, checkout, dashboard, email, notifications, plus `unauthorized/` and `forbidden/` pages if only used by them. Check whether `pricing/` links to checkout. […] Keep the landing page, blog, faq, legal, tutorial, pricing (minus checkout) working."

## Clarifications

### Session 2026-12-05

- Prompt: "Remove the database and everything that depends on it" → Created this spec: User Stories 1–2, FR-001 to FR-005, SC-001 to SC-002.
- Prompt: "remove the blog section, legal and move the faq on the main page" → Removed the blog, FAQ, pricing and legal pages from User Story 1 and moved FR-005 to the landing page (see 002-one-page-website).

## User Scenarios & Testing _(mandatory)_

### User Story 1 - Read the whole site without an account (Priority: P1)

A visitor reads every page of the website (landing and tutorial) and downloads Zeph without signing up or signing in.
Zeph is free and has no accounts, so the website asks for none.

**Why this priority**: The website exists to present Zeph and lead to the download; every page must be reachable by anyone.

**Independent Test**: Open each page in a fresh browser with no cookies and check it renders without a sign-in prompt or redirect.

**Acceptance Scenarios**:

1. **Given** a visitor with no session, **When** they open the landing or tutorial page, **Then** the page renders its content.
2. **Given** a visitor on the price part of the landing page, **When** they choose to get Zeph, **Then** they are sent to the latest release download, not to a checkout.

---

### User Story 2 - No sign-in or member area (Priority: P2)

The website offers no sign-in, sign-up, dashboard, admin panel, checkout or test pages for email and notifications.

**Why this priority**: Pages that need an account would promise something Zeph does not have and would need a stateful backend to work.

**Independent Test**: Open the former member-area addresses and check they show the not-found page; check no page or footer links to them.

**Acceptance Scenarios**:

1. **Given** any visitor, **When** they open the address of a former sign-in, dashboard, admin, checkout, email or notifications page, **Then** they see the not-found page.
2. **Given** any page, **When** a visitor reads its header and footer, **Then** no link leads to a sign-in, account or checkout page.

---

### Edge Cases

- A visitor follows an old bookmark to a sign-in page: they get the not-found page, which links back to the site.

## Requirements _(mandatory)_

### Functional Requirements

- **FR-001**: Every page of the website MUST be readable without an account or a session.
- **FR-002**: The website MUST NOT offer sign-in, sign-up or sign-out.
- **FR-003**: The website MUST NOT offer a dashboard, admin panel, checkout, or email and notification test pages.
- **FR-004**: The website MUST NOT store data about its visitors.
- **FR-005**: The price part of the landing page MUST lead to the download, with no payment step.

## Success Criteria _(mandatory)_

### Measurable Outcomes

- **SC-001**: 100% of the website's pages render for a visitor with no cookies.
- **SC-002**: The website deploys with no environment variable set.

## Assumptions

- Analytics, monitoring and A/B tests stay as they are: they need no account and fall back to doing nothing when unconfigured.
- If Zeph ever needs accounts, a new spec and decision record replace this one.
