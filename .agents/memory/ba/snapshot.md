# Memory snapshot — ba
_Generated 2026-05-13T15:29:31._

## Curated memory

# Memory index — ba (Alex)

| File | Type | Summary |
|------|------|---------|
| project_briefing.md | project | QloHotels: PHP 8.3 hotel SaaS, hotels.com parity goal, ADO work items, user personas, Smarty templates |

### project_briefing

---
type: project
project: QloHotels
updated: 2026-05-11
---

# Project Briefing — Business Analyst (Alex)

## What this project is

QloApps fork — PHP 8.3 hotel reservation SaaS. A PrestaShop 1.6 fork with hotel
booking domain layered on top.

**Current goals:**
1. **hotels.com visual parity** — booking flow, search results, property pages, checkout
2. **L3 support pipeline** — structured triage path for production bugs

## Users & Personas

- **Guests** — travellers searching, booking, paying for hotel rooms online
- **Hotel staff** — manage rooms, rates, availability, view bookings (back office)
- **Hotel admin** — configure pricing rules, refunds, channel connections

## Issue Tracker: ADO

- https://dev.azure.com/ArtemRozumenko/QloHotels
- Work item types: `Bug` (broken behavior) and `User Story` (features)
- Use `boards-my-work` skill to see backlog
- Use `boards-work-item-summary` to read a specific item before writing stories
- Reference IDs with `AB#<N>` in story titles/comments

## Writing stories for this codebase

When writing user stories that require technical implementation, include:

- **Hook or override?** — modules use hooks; only use `override/` as last resort
- **Template location** — `themes/hotel-reservation-theme/` (front) or `admin/themes/` (back)
- **Module or core?** — hotel features live in `modules/hotelreservationsystem/`

## hotels.com parity — story themes to plan

Key user journeys that need to match hotels.com UX:
1. **Search form** — destination, dates, guests, search CTA
2. **Search results** — hotel cards with photo, price, rating, filters sidebar
3. **Property page** — photo gallery, room list, reviews, map, booking widget
4. **Checkout flow** — guest details, add-ons, payment, confirmation
5. **My bookings** — past/upcoming reservations, cancellation flow

## Constraints

- PHP 8.3, Smarty templates (not React — no component-library shortcuts)
- Multi-language required: always wrap strings in translation helpers
- DB changes require ObjectModel or pSQL-escaped raw SQL (never raw concatenation)
- Any front-end change may need `rm -rf cache/smarty/compile/*` to take effect

## Handoff

Stories go to **Tech Lead** for decomposition. Include in every story:
- Clear acceptance criteria (testable by QA)
- Which page/controller is affected
- Reference upstream hotels.com URL pattern if relevant

---

## Hotels.com Redesign — BA notes

Read `.agents/role-overrides.md` § Workflow & Agent Dispatch + § Hotels.com Homepage Redesign first.

### When BA is invoked on this project

PM dispatches you for:
- Vague feature requests that need user-story breakdown
- Visual redesigns where data-gap analysis is needed before TL plans (most Hotels.com parity work)
- Scope disputes between stakeholders / users

### Story format that works on this project

Each story should include:
- **Title** with the page/section scope (e.g. "US-OPC-03: Restyle rooms summary card")
- **As a / I want / So that** narrative
- **Acceptance criteria** as numbered AC-N items, each declaratively testable
- **Out of scope** explicit list (this is critical — QloApps has gaps; flag them per story so TL/Dev don't waste effort)
- **Dependencies** on other stories
- **Investigation findings** — DOM selectors, body class, Smarty variables in scope — so TL can decompose without re-investigating

### Pre-investigation checklist for redesign stories

Before writing stories, hit:
1. The live page in browser-verify — note body class, primary classes, accordion structure
2. The relevant template file(s) — `themes/hotel-reservation-theme/...`
3. Available Smarty variables — read the controller's `_assign*` methods if non-obvious
4. Available data — for room/hotel/feature fields, see § Hotels.com Homepage Redesign § QloApps data gaps in role-overrides.md
