# Feature Specification: One-page website

**Feature Branch**: `002-one-page-website`

**Created**: 2026-12-05

**Status**: Implemented

**Input**: User description: "remove the blog section, legal and move the faq on the main page. Update the website to follow linear app website style with nice animation, screenshots, etc" — then: "remove the french switcher in the website too"

## Clarifications

### Session 2026-12-05

- Prompt: "remove the blog section, legal and move the faq on the main page. Update the website to follow linear app website style with nice animation, screenshots, etc" → Created this spec: User Stories 1–3, FR-001 to FR-009, SC-001 to SC-003.
- Prompt: "remove the french switcher in the website too" → Added User Story 4, FR-010, FR-011.
- Prompt: "Also add that your mac deserves a beautiful terminal. Something that match your aesthetics but be light and optimized" → Added acceptance scenario 4 to User Story 1, FR-012.

## User Scenarios & Testing _(mandatory)_

### User Story 1 - Understand Zeph from one page (Priority: P1)

A visitor lands on the website and, by scrolling one page, sees what Zeph is, what it looks like, what it does, what it leaves out, what it costs and the answers to common questions, then downloads it.
The page looks like a polished product site in the style of linear.app: dark, quiet, precise type, the product's own interface shown large, and short, purposeful motion.

**Why this priority**: The website exists to present Zeph and lead to the download; one page is the shortest path.

**Independent Test**: Open the home page, scroll to the end and check each part (hero, product view, features, what it leaves out, price, FAQ, download) is there and readable.

**Acceptance Scenarios**:

1. **Given** a visitor on the home page, **When** the first screen loads, **Then** they see what Zeph is, a download button and a large view of the Zeph window.
2. **Given** a visitor on the home page, **When** they read the feature sections, **Then** each of the four must-haves (speed, the look, the hotkey window, the smart input with autocompletion) is shown with a picture of that part of the interface.
3. **Given** a visitor on the home page, **When** they use the navigation, **Then** it takes them to the features, price and FAQ parts of the same page.
4. **Given** a visitor who has seen the Zeph window, **When** they scroll on, **Then** they read that their Mac deserves a beautiful terminal, one that matches their aesthetics while staying light and optimized.

---

### User Story 2 - FAQ on the home page (Priority: P1)

The frequently asked questions are part of the home page, not a separate page.

**Why this priority**: The questions (price, Macs, privacy, first launch) decide a download; they belong next to the download button.

**Independent Test**: Open the home page, reach the FAQ part and open a question.

**Acceptance Scenarios**:

1. **Given** a visitor on the home page, **When** they open a question in the FAQ part, **Then** its answer shows.
2. **Given** a visitor with an old link to the FAQ page, **When** they open it, **Then** they land on the FAQ part of the home page.

---

### User Story 3 - No blog or legal pages (Priority: P2)

The website has no blog and no legal page, and no link points to them.

**Why this priority**: Zeph has no posts and collects nothing, so these pages were empty boilerplate.

**Independent Test**: Open the former blog and legal addresses and check they show the not-found page; check no page links to them.

**Acceptance Scenarios**:

1. **Given** any visitor, **When** they open the former blog or legal address, **Then** they see the not-found page.
2. **Given** any page, **When** a visitor reads its header and footer, **Then** no link leads to a blog or legal page.

---

### User Story 4 - English only (Priority: P2)

The website is in English only and offers no language switcher.

**Why this priority**: The product and its copy are in English; a half-translated site is worse than one language.

**Independent Test**: Open the home page with a French browser and check it shows in English with no language switcher.

**Acceptance Scenarios**:

1. **Given** a visitor whose browser prefers French, **When** they open the home page, **Then** it shows in English.
2. **Given** a visitor who picked French before this change, **When** they open the home page, **Then** it shows in English.

---

### Edge Cases

- A visitor who asks for reduced motion sees every part at rest, with nothing hidden.
- A visitor with JavaScript off still reads every word and sees every product picture.
- On a phone, the product pictures shrink to fit the screen without sideways scrolling.

## Requirements _(mandatory)_

### Functional Requirements

- **FR-001**: The home page MUST present, in order: what Zeph is with a download action, a large view of the Zeph window, the features, what Zeph leaves out, the price, the FAQ and a closing download action.
- **FR-002**: The home page MUST show pictures of Zeph's interface: the window with its tab sidebar, the hotkey window, the smart input and the autocompletion.
- **FR-003**: Pictures of the interface MUST match the app's specified look (dark theme, tab sidebar, command headers, prompt chips, input pinned at the bottom).
- **FR-004**: The page MUST use short motion: an entrance on load and small loops that show how a feature behaves; motion MUST stop for visitors who ask for reduced motion.
- **FR-005**: The header MUST link to the features, price and FAQ parts of the page and to the download.
- **FR-006**: The FAQ MUST be a part of the home page.
- **FR-007**: The former FAQ and pricing addresses MUST lead to their part of the home page.
- **FR-008**: The website MUST NOT have a blog or a legal page.
- **FR-009**: No page MUST link to a blog or a legal page.
- **FR-010**: The website MUST be in English only, whatever the visitor's browser language or earlier choice.
- **FR-011**: The website MUST NOT show a language switcher.
- **FR-012**: The home page MUST state, right after the large view of the Zeph window, that a Mac deserves a beautiful terminal that matches its owner's aesthetics while staying light and optimized.

## Success Criteria _(mandatory)_

### Measurable Outcomes

- **SC-001**: A visitor reaches the download from the first screen in one click.
- **SC-002**: The home page has no accessibility violation in an automated check.
- **SC-003**: The former blog and legal addresses answer "not found"; the former FAQ address lands on the FAQ part of the home page.

## Assumptions

- The page is dark only, like the app's default theme and linear.app; the theme toggle goes.
- Zeph has no recorded screenshots yet, so the interface pictures are drawn from the app's look spec; real screenshots can replace them later.
- No figures (speeds, user counts) appear on the page until they are measured.
