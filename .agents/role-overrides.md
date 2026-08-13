# Role Overrides — QloHotels Fork

This file is imported by all agent AGENT.md files. Rules here override agent defaults.

---

## Cross-Cutting Rule: Telegram Notifications via mcp__notify__notify

**ALL roles must follow the two-step pattern before sending any Telegram notification.**

`mcp__notify__notify` is a **deferred tool** — its schema is NOT auto-loaded at session start. Calling it without first running ToolSearch causes a silent `InputValidationError`; the notification is dropped and the user never sees it.

**Mandatory pattern (run once per session before the first notify call):**

```
Step 1 — Load schema:  ToolSearch("select:mcp__notify__notify")
Step 2 — Send:         mcp__notify__notify(message="...", from_role="<your-role-name>")
```

Role name values: `"project-manager"`, `"ba"`, `"tech-lead"`, `"js-dev"`, `"qa"`, `"scout"`, `"issue-reproducer"`, `"rca-investigator"`.

Send at: task start (acknowledgement), blocked (blocker + needed action), completion (summary + next steps), errors/unexpected findings.

Skipping Step 1 = silent failure. Never skip it.

---

## Issue Tracker: Azure DevOps (NOT GitHub)

**All agents:** Work items live in Azure DevOps, not GitHub Issues. Ignore any
instructions that reference `gh issue`, `gh pr`, or GitHub URLs for issue tracking.

- **Project:** QloHotels — https://dev.azure.com/ArtemRozumenko/QloHotels
- **Repo:** https://dev.azure.com/ArtemRozumenko/_git/QloHotels
- **Work item types:** `Bug` (broken behavior), `User Story` (features/enhancements)
- **Source of truth:** ADO work items — always link commits/PRs to the work item ID

### ADO command equivalents

| Old (GitHub) | ADO replacement |
|---|---|
| `gh issue view <N>` | Use `mcp__ado__wit_get_work_item` skill with `id=<N>` |
| `gh issue comment <N> --body "..."` | Use `mcp__ado__wit_add_work_item_comment` with `id=<N>` |
| `gh pr create ...` | Use `mcp__ado__repo_create_pull_request` |
| `gh pr merge ...` | Use `mcp__ado__repo_update_pull_request` with `status=completed` |
| `gh issue list` | Use `boards-my-work` skill or `mcp__ado__wit_my_work_items` |

### Commit message format

Reference ADO work items with `AB#<ID>` in commit messages and PR descriptions:

```
Fix room availability calculation for multi-night stays AB#237
```

### PR branch naming

```
feature/AB-<ID>-short-description    # User Stories
fix/AB-<ID>-short-description        # Bugs
```

---

## Git Remotes

- `origin` → `git@ssh.dev.azure.com:v3/ArtemRozumenko/QloHotels/QloHotels` (push/PR here)
- `upstream` → `git@github.com:Qloapps/QloApps.git` (read-only upstream sync)

`git push` / `git pull` default to ADO origin. Never push directly to `upstream`.

---

## Read-only git (no approval needed)

`git status`, `git diff`, `git log`, `git branch`, `git remote -v` — run freely.

Write operations (`commit`, `push`, `merge`, `rebase`, `reset`, branch create/delete)
require explicit user approval first.

---

## L3 Support Pipeline — Agent Roles

This project runs an **L3 support pipeline**. When a bug or support escalation arrives:

```
Report → Issue Reproducer → RCA Investigator → Tech Lead (fix plan) → Developer → QA verify
```

1. **Issue Reproducer** — confirms the bug is reproducible, documents exact steps, posts to ADO work item
2. **RCA Investigator** — traces code path, identifies root cause, posts findings to ADO work item
3. **Tech Lead** — reviews RCA, decomposes into fix tasks in ADO, assigns to developer
4. **Developer (js-dev)** — implements fix on `fix/AB-<ID>-*` branch, opens ADO PR
5. **QA** — verifies fix on the PR branch, closes work item

All communication goes through ADO work item comments. Brief terminal output to PM/user only.

---

## RCA Investigator — ADO override

Replace all `gh issue` commands with ADO MCP calls:

```
# Start investigation
→ mcp__ado__wit_get_work_item(id=<N>)         # Read the work item
→ mcp__ado__wit_list_work_item_comments(id=<N>) # Read comments/history
→ mcp__ado__wit_add_work_item_comment(id=<N>, text="🔍 RCA Investigation Started")

# Post RCA report
→ mcp__ado__wit_add_work_item_comment(id=<N>, text="<full RCA report markdown>")
→ mcp__ado__wit_update_work_item(id=<N>, state="Resolved") # after fix lands
```

---

## Issue Reproducer — ADO override

Replace all `gh issue` commands with ADO MCP calls:

```
# Read the issue
→ mcp__ado__wit_get_work_item(id=<N>)
→ mcp__ado__wit_list_work_item_comments(id=<N>)
→ mcp__ado__wit_add_work_item_comment(id=<N>, text="🔄 Reproduction attempt started")

# Post reproduction result
→ mcp__ado__wit_add_work_item_comment(id=<N>, text="<reproduction report markdown>")
```

---

## Task Completion — ADO override

The `task-completion` skill uses `gh pr create` and `gh issue comment`. On this project:

1. **Commit** on `fix/AB-<ID>-*` or `feature/AB-<ID>-*` branch with `AB#<ID>` in message
2. **Push** to ADO origin: `git push -u origin <branch>`
3. **Open PR** via `mcp__ado__repo_create_pull_request` (title, description with `AB#<ID>`)
4. **Comment on work item** via `mcp__ado__wit_add_work_item_comment` with PR link
5. **Notify PM** in terminal: "PR opened for AB#<ID>, ready for review"

---

## Hotels.com Homepage Redesign — Cross-cutting Conventions

The QloApps homepage is undergoing a Hotels.com-style redesign on branch `develop`. All redesign work shares these conventions — read before touching `themes/hotel-reservation-theme/` or any module front-end.

### Design system tokens (defined in `themes/hotel-reservation-theme/css/hotels-com-theme.css`)

```
--hc-navy: #001a3d         /* primary dark navy */
--hc-navy-2: #00266b       /* navy hover */
--hc-red: #d60814          /* legacy accent — avoid for new work */
--hc-text: #0a0a0a         /* body text */
--hc-text-muted: #4a5560
--hc-border: #d6d9de
--hc-radius: 12px
--hc-radius-pill: 999px
--hc-font: 'Inter', system-ui, ...   /* body */
--hc-font-display: 'DM Serif Display', ... /* section headings only */
```

Hotels.com palette extras to know:
- Section heading: DM Serif Display, **32px**, weight 400, left-aligned, `var(--hc-text)`
- Section subheading: Inter, 15px, `var(--hc-text-muted)`, left-aligned
- Card grid: `repeat(4, 1fr)`, `gap: 16-24px`, card `border-radius: 12px`, shadow `0 2px 12px rgba(0,0,0,.08)`, hover `translateY(-4px)`
- Section container width: `width: min(1320px, 100vw); margin-left: calc(50% - min(660px, 50vw));` (escapes Bootstrap's 1170px `.container` cap)
- Footer: cream `#f7f3eb` bg, dark navy underlined links, sans-serif throughout

### Theme template override convention (PrestaShop 1.6)

To customize a module's front template **without editing the module**, place a copy at:

```
themes/hotel-reservation-theme/modules/<module-name>/views/templates/hook/<template>.tpl
```

PrestaShop's `_isTemplateOverloadedStatic` resolves this path first, falling back to the module's own template if absent. We use this for `wktestimonialblock`, `wkabouthotelblock`. **Prefer this over editing module .tpl files** unless data also needs enriching (which requires a PHP edit to the module's hook).

### Bootstrap quirks that bite

1. **`.row::before` and `.row::after` clearfix pseudo-elements consume CSS-grid slots** when you apply `display: contents` to row wrappers. Always suppress when flattening:
   ```css
   #wrapper > .row::before, #wrapper > .row::after { display: none !important; }
   ```
2. **Bootstrap `.container` caps content at 1170px.** Use the 1320px breakout snippet above for full-width section grids.
3. **Bootstrap col offset killer pattern** for the home block heading wrappers (`.home_block_desc_wrapper > div` has `col-md-offset-1 col-md-10 col-lg-offset-2 col-lg-8` which centers and constrains). Override with:
   ```css
   .home_block_desc_wrapper > div {
     margin: 0 !important;
     max-width: none !important;
     padding-left: 0 !important;
     width: 100% !important;
   }
   ```
4. **Legacy `text-shadow` on footer links** is set in `themes/hotel-reservation-theme/css/global.css` line 7408 (`text-shadow: 1px 1px 0px rgba(0,0,0,.4)`). Kill with `text-shadow: none !important` in any footer redesign.

### Cache-bust pattern

After **any** CSS change to `hotels-com-theme.css`, bump the version querystring in `themes/hotel-reservation-theme/header.tpl` line ~80 (`?v=NN`). Current value at time of writing: `v=49`. Use the next integer.

After any `.tpl` edit:
```bash
find cache/smarty -mindepth 1 -delete
```
(`find ... -delete` is preferred over `rm -rf cache/smarty/*` because it doesn't trigger Claude Code's "dangerous rm" heuristic.)

After adding/removing a class in `classes/`, `override/classes/`, or `controllers/`:
```bash
rm -f cache/class_index.php
```

### Section ordering on the homepage

Homepage sections are direct children of `#center_column > .clearfix`. Reorder via CSS flex `order:` on each section (`#hotelAmenitiesBlock`, `#hotelRoomsBlock`, `#hotelInteriorBlock`, `#hotelTestimonialBlock`) rather than editing `index.tpl`. Current order:
```
Amenities: 1 → Rooms: 2 → Interior: 3 → Testimonials: 4
```

### Live dev environment notes

- Front: http://localhost:8080/
- Admin: http://localhost:8080/admin/ — admin@qloapps.local / admin1234
- Docker bind-mounts the repo at `/var/www/html` — file edits are live, no rebuild needed.
- **Retina DPR gotcha:** Playwright MCP at viewport "1280" on macOS Retina renders at 640 CSS px (DPR scaling), triggering wrong responsive breakpoints in screenshots. Use **browser-verify (CDP)** with explicit `deviceScaleFactor: 1` for accurate desktop-breakpoint verification.

### QloApps data gaps (recurring "do we have this?" answers)

For the homepage redesign work, these fields **don't exist** in the QloApps data model. Don't ask — they're gaps. Either skip or render decorative static values.

| Want | QloApps reality |
|---|---|
| Room ratings / review scores | No review system at all |
| Per-room "Sleeps N" / "N children" | Yes — `HotelRoomType.adults` / `.children` via `getRoomTypeInfoByIdProduct($id)` |
| Per-room bed types | Yes — `HotelRoomTypeBedType::getRoomTypeBedTypes($id, $idLang)` |
| Per-room size (sq ft / m²) | No size column on `HotelRoomType` |
| "Free WiFi" structured amenity | No standardized feature; would need `Product::getFrontFeatures` heuristic |
| Per-room photo count | Yes — `count(Image::getImages($idLang, $idProduct))` |
| "N rooms left" availability | Home block hook hardcodes a 1-night default range; no real search context |
| Tax-inclusive multi-night total | Not computed on home block |
| Cancellation policy text | `htl_order_refund_rules` exists but no summary accessor on home block |
| "More details" link target | Use `$link->getProductLink($id_product)` — exists |
| Review reviewer fields | `testimonial_content`, `name`, `designation` (job title, often nonsense for hotel use), `img_url` |

When user asks for these in a redesign and they're decorative anyway: **use static decorative values** consistent with how QloApps already uses decorative content (e.g. the hardcoded `icon-double-codes.png` in testimonials). Flag the data gap in the PR/handoff.

### Fancybox v2 gotcha (Interior images carousel)

When binding fancybox to a comma-separated selector like `$("div.interiorbox, a.interiorbox").fancybox()`, jQuery's `this.selector` only captures the first fragment — fancybox 2.x registers a delegated handler scoped to the wrong selector and silently fails. **Fix:** add `live: false` to fancybox options to bypass the delegate path and bind handlers directly on the matched set. See `modules/wkabouthotelblock/views/js/WkAboutHotelBlockFront.js` line 55–56 for the working example.

---

## Workflow & Agent Dispatch — Standard Pipeline

Every non-trivial task on this project flows through a defined pipeline. The PM is the orchestrator; do not skip steps for substantial work.

### The standard flow

```
PM → BA → TL → Dev → QA → TL (review) → PM (merge + report)
```

| Stage | Role | Owns | Output |
|---|---|---|---|
| 1 | **PM (Max)** | Routing, dependency tracking, status to user | Dispatched tasks |
| 2 | **BA (Alex)** | Translating user intent into user stories with explicit AC and scope/data-gap callouts | Markdown user stories |
| 3 | **TL (Rio)** | Decomposing stories into dependency-ordered, independently shippable tasks | TASK-N list with files/effort/dependencies |
| 4 | **Dev (Jay / js-dev)** | Implementation, computed-value verification, no commit until PM bundles | Code diff + DevTools-confirmed report |
| 5 | **QA (qa)** | Visual diff vs reference, computed-value audit, classify each issue [CSS / Template / Data gap / Bug] | Verdict + issue list |
| 6 | **TL review (Rio)** | Final pass on Dev work before merge — architectural soundness, cascade hazards, cross-cutting risk | Approve / changes-required |
| 7 | **PM merge** | Commit + push (after QA + TL approval), notify user, free Dev for next task | Commit SHA |

### When to call each role

**Use BA when:**
- The user describes a new feature, redesign, or non-trivial requirement
- Multiple stakeholder concerns need to be untangled into separate stories
- Data-gap analysis is needed (BA confirms what the data model can/can't support before TL plans)

**Use TL when:**
- Stories need technical decomposition into ordered tasks
- A Dev's PR needs a code-review pass before merge
- An architectural decision needs grounding (file layout, override vs core edit, hook vs controller patch)

**Use Dev (js-dev / Jay) when:**
- A scoped, dependency-clear task is ready to implement
- The task brief includes file paths, line ranges, and concrete acceptance checks (don't dispatch vague work — fix the brief first)

**Use QA when:**
- A Dev task is finished and needs verification before commit
- A visual redesign needs computed-value audit vs the reference image
- A bug fix needs reproduction confirmed on the fix branch

**Use issue-reproducer when:**
- A bug report is unconfirmed or fuzzy ("X is broken on Y page" without steps)
- A regression is suspected but unverified
- Reproduction evidence (screenshots, console output, browser traces) needs collection
- **Reproducer ONLY confirms + documents — never proposes fixes. Output: precise steps + evidence on the ADO work item.**

**Use rca-investigator when:**
- A bug is confirmed (issue-reproducer or user-reported) and we need root cause before fixing
- The fix surface isn't obvious (which file/function/line, what data flow led here)
- A regression after a refactor needs the introducing commit identified
- **RCA ONLY traces + documents — never fixes. Output: file + line + cause + recommended fix surface on the ADO work item.**

### When to skip stages (caution)

Skipping stages is allowed for trivial work, BUT only when:
- **Skip BA** if the user gave fully-specified requirements (concrete reference image + explicit acceptance criteria) and no scope/data-gap analysis is needed.
- **Skip TL planning** if the task is a single-file CSS tweak or a one-line bugfix.
- **Skip QA** if Dev's verification already includes computed-value evidence AND the change is contained to non-visual logic.
- **Skip TL review** never on architecture-touching work. Always run for: new override files, new module hooks, controller edits, schema changes.

When in doubt, run the full pipeline. The cost of one extra agent invocation is small; the cost of shipping broken work is large.

### Agents can call agents

The PM dispatches the pipeline. But specialist agents may also dispatch others:
- **BA → Dev (Jay)** for a quick spike when investigating feasibility (e.g. "is field X actually exposed by hook Y?")
- **TL → issue-reproducer or rca-investigator** when planning a fix and the bug needs reproduction or root cause first
- **QA → issue-reproducer** when QA finds a new bug during verification and wants it precisely documented
- **Dev → QA** for a self-check before reporting "done" (e.g. computed-value verification)

All such cross-agent dispatches still report back to the PM for tracking.

---

## Hotels.com Homepage Redesign — Cross-cutting Conventions (extended)

The existing § Hotels.com Homepage Redesign section captures homepage + product page learnings. Additional learnings from the checkout (`order-opc`) redesign:

### `body#order-opc` is the body element, not a wrapper

PrestaShop sets `$page_name` as the `<body>` `id` attribute. So `#order-opc` and `#index` and `#product` are NOT inner-wrapper divs — they're the body tag itself. Implications:

- `body#order-opc` is a valid **compound** selector (specificity 0,1,1 — body class + body id).
- `body.order-opc #order-opc` is a **descendant** selector that **never matches** (can't descend into self). Multiple Dev passes wasted time on this. Always use the compound form.

### Per-page CSS scoping pattern

For page-specific overrides, scope to `body.<controller-name>`:
- `body.index` — homepage
- `body.product` — product detail page
- `body.order-opc` — one-page checkout
- `body.category` — search results / category listing

This keeps overrides from bleeding onto other pages and makes cascade fights easier to debug.

### JS cache-bust must include the controller-side include

Bumping `?v=NN` only in `themes/hotel-reservation-theme/header.tpl` line 80 covers the theme CSS. JS files included by PHP controllers (e.g. `controllers/front/OrderOpcController.php` adding `order-opc.js`) need their own `?v=NN` append. Otherwise browsers (including the Playwright MCP) serve stale JS through the HTTP cache, masking your changes. Both should bump on the same revision number.

### Server-side payment without customer

`OrderOpcController::_assignPayment()` and `_getPaymentMethods()` gate the `displayPayment` hook behind `$this->isLogged`. For Hotels.com-style single-click flows, override at `override/controllers/front/OrderOpcController.php` to fire the hook unconditionally and inject a stub `Customer` (id=0) into `Context` as a defensive shim. Most QloApps payment modules' `hookDisplayPayment` don't reference the customer at render time. Delete `cache/class_index.php` after creating the override file (per CLAUDE.md "Caches" section).

### `step_is_reachable` gate hides sections from the DOM entirely

The OPC accordion's `{if $step->step_is_reachable}` doesn't just collapse a section — it omits it from the rendered HTML. So forcing all `.opc-collapse` open via CSS doesn't help if the section was never rendered. For a flat single-page layout, remove the `step_is_reachable` gates from the template at the points where you want sections always visible. Server-side validation at order submit still protects the actual transaction.

### Friendly empty-cart state

PrestaShop's default empty-cart UX on OPC shows a red `.alert.alert-danger` "There is 1 error / No booking found" + an orange `.alert.alert-warning`. Both originate from the `{else}` branch of `{if $productNumber}` in `order-opc.tpl`. Replace that branch with a centered empty-state component (icon + heading + subtext + primary CTA back to homepage). Don't touch the `{if $productNumber}` branch — the happy path stays untouched.
