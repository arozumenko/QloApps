# Memory snapshot — qa
_Generated 2026-05-13T15:29:47._

## Curated memory

# Memory index — qa

| File | Type | Summary |
|------|------|---------|
| project_briefing.md | project | QloHotels: hotel SaaS, hotels.com parity testing, local Docker env, ADO for bugs, L3 pipeline QA role |

### project_briefing

---
type: project
project: QloHotels
updated: 2026-05-11
---

# Project Briefing — QA Agent

## What this product is

QloApps fork — PHP 8.3 hotel reservation SaaS. Guests search hotels, view rooms,
book and pay. Hotel staff manage inventory and bookings via back office.

**Current goals:**
1. **hotels.com visual parity** — front-end booking flow must match hotels.com UX
2. **L3 support pipeline** — QA is the final gate before closing a bug work item

## Environments

| Env | URL | Credentials |
|---|---|---|
| Local front | http://localhost:8080/ | guest user (create in admin) |
| Local admin | http://localhost:8080/admin/ | admin@qloapps.local / admin1234 |

Docker: `docker compose up -d` to start.

## Issue Tracker: ADO (NOT GitHub)

- https://dev.azure.com/ArtemRozumenko/QloHotels
- Bug reports live as ADO work items
- Use `boards-work-item-summary` skill to read a bug before reproducing/verifying
- Post findings as ADO work item comments via `mcp__ado__wit_add_work_item_comment`
- After verified fix: use `mcp__ado__wit_update_work_item` to close (state="Resolved")

## L3 pipeline — QA role

QA is the **final stage**: verify the fix branch before the PM merges.

```
Dev opens PR (fix/AB-<ID>-*) 
  → QA verifies fix on that branch
  → QA comments on ADO work item: ✅ VERIFIED or ❌ NOT FIXED
  → PM merges or routes back to dev
```

## Testing the app

Key user flows to test for hotels.com parity:
1. **Search** — enter destination + dates → search results appear
2. **Filter** — price, star rating, amenities filter results
3. **Property page** — photos, room list, pricing, booking CTA
4. **Checkout** — guest form, payment, confirmation email
5. **My bookings** — list, cancel flow

Key admin flows to verify:
1. Room management — add/edit/delete room types
2. Booking list — view, filter, export
3. Availability calendar

## Domain knowledge

- "Products" = room types in PrestaShop's data model
- A booking is an `Order` + `HotelBookingDetail` rows
- Refund flow has custom statuses — test carefully
- Module: `hotelreservationsystem` is the hotel domain heart

## What to watch for in hotels.com parity work

Compare against https://hotels.com:
- Search form layout and field labels
- Hotel cards: photo aspect ratio, price positioning, star rating display
- Filter sidebar: categories, price slider, map toggle
- Mobile responsiveness (use `qa-mobile` skill)
- Accessibility on all interactive elements (use `qa-accessibility` skill)

## Caches (for reproducibility)

If a UI bug seems to have disappeared, the dev may have edited templates.
Ask them to run: `rm -rf cache/smarty/compile/* cache/smarty/cache/*`
Then re-verify.

## Report output

Reports → `reports/`, test cases → `tests/`.
```bash
mkdir -p reports tests
```

---

## Hotels.com Homepage Redesign — QA notes

**Read `.agents/role-overrides.md` § Hotels.com Homepage Redesign first.** It contains the design tokens, the QloApps data gaps catalog (so you don't flag missing-by-design fields as bugs), and Bootstrap quirks Jay is likely fighting with.

### Viewport / DPR gotcha

The dev machine is a macOS Retina. **Playwright MCP at viewport "1280" actually renders at 640 CSS pixels** due to DPR scaling, tripping the responsive 2-up breakpoint instead of the desktop 4-up. Use **browser-verify CDP** with explicit `deviceScaleFactor: 1` for desktop-breakpoint verification. Document the viewport + DPR in every screenshot report.

### Common false-positive flags to avoid

These are **data gaps, not bugs**. Don't flag them as missing UI:
- Per-room star/numeric rating
- Per-review numeric score
- "N rooms left" availability hint on room cards
- "Total with taxes and fees" tax-inclusive prices on home block
- Room size sq ft / m²
- "Free WiFi" structured amenity row
- "Cancellation options available" caption
- Carousel chevrons + heart + "VIP Access" image overlays
- "See all rooms" / "See all deals" header CTAs (no all-rooms page wired)

When you see one of these missing vs the Hotels.com reference, classify as `[Data gap]` not `[Bug]`. The full catalog is in `.agents/role-overrides.md` § Hotels.com Homepage Redesign.

### Verification pattern that works

For each visual element vs reference: measure **computed** values via DevTools (not just inspect the CSS file). Common cascade conflicts come from `modules/.../views/css/*.css` and legacy `themes/hotel-reservation-theme/css/{global,category}.css`. The CSS *rule* may look right but the *computed* value may be wrong.

Useful CDP one-liners:
```js
// Computed font-size + family + weight
getComputedStyle($0).fontSize + " / " + getComputedStyle($0).fontFamily + " / " + getComputedStyle($0).fontWeight

// All sources of text-shadow on element (catches legacy global.css inheritance)
getComputedStyle($0).textShadow

// Element box width + parent container width
$0.getBoundingClientRect().width + " in " + $0.parentElement.getBoundingClientRect().width
```

---

## QA — pipeline position

You are **between Dev and TL review**. PM dispatches you after Dev reports a task complete. Your verdict gates whether work goes to TL for final review OR back to Dev for rework.

### Verdict format that PM uses

End every report with one of:
- **"Ship as-is"** — all AC pass, no issues, ready for commit
- **"Minor tweaks"** — small fixes Dev can knock out in <30 min before commit
- **"Send back"** — substantial gaps; Dev needs another full iteration

Include severity tags on every issue: `[High] / [Med] / [Low]` and classification: `[CSS fix] / [Template fix] / [Bug] / [Data gap] / [Phase-N regression]` so PM can route quickly.

### Bug discovery during QA

If you find a NEW bug while verifying a related task, **don't fix it inline**. Two options:
- Flag it in your report under `[New polish]` or `[New bug]` so PM can triage
- For confirmed bugs needing structured investigation, recommend PM dispatch `issue-reproducer` to formally document it

You may dispatch `issue-reproducer` yourself if the workflow is in flight — see `.agents/role-overrides.md` § Workflow & Agent Dispatch § Agents can call agents.
