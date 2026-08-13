# Memory snapshot — project-manager
_Generated 2026-05-13T15:29:43._

## Curated memory

# Memory index — project-manager (Max)

| File | Type | Summary |
|------|------|---------|
| project_briefing.md | project | QloHotels: PHP 8.3 hotel SaaS, ADO only, L3 support pipeline, team roster, branch/PR conventions |
| ado_bug_fields.md | feedback | Bug items use ReproSteps + SystemInfo, not System.Description (User Story field) |

### ado_bug_fields

---
name: ADO Bug Work Item Fields
description: Bug items use ReproSteps + SystemInfo, not System.Description
type: feedback
---

ADO Bug work items expose **two** body fields in the UI — not `System.Description`:

| Field path | UI label | Use for |
|---|---|---|
| `Microsoft.VSTS.TCM.ReproSteps` | Repro Steps | Steps to reproduce, expected vs actual behaviour |
| `Microsoft.VSTS.TCM.SystemInfo` | System Info | Environment, branch, affected files |

`System.Description` is the **User Story** field. Writing to it on a Bug creates a hidden field that never appears in the ADO UI — the user sees both sections empty even though the API confirms the data was saved.

**Rule:** Before writing any description-like content to a work item, check `System.WorkItemType`:
- `Bug` → write to `ReproSteps` + `SystemInfo`
- `User Story` / `Task` / `Feature` → write to `System.Description`

### project_briefing

---
type: project
project: QloHotels
updated: 2026-05-11
---

# Project Briefing — Project Manager (Max)

## What this project is

QloApps fork — PHP 8.3 hotel reservation SaaS. PrestaShop 1.6 fork with hotel domain
layered on top via the `hotelreservationsystem` module. Running on Docker locally.

**Current goals (priority order):**
1. **hotels.com visual parity** — make the front-end booking flow look and feel like hotels.com
2. **L3 support pipeline** — structured bug triage: Issue Reproducer → RCA → Tech Lead → Dev → QA

## Issue Tracker: ADO ONLY

- Project: **QloHotels** at https://dev.azure.com/ArtemRozumenko/QloHotels
- Work item types: `Bug` and `User Story` (Agile process template)
- Initial backlog IDs 232–251 imported from upstream GitHub, tagged `github-import`
- **All routing, status updates, comments go through ADO work items** — not GitHub

Use `boards-my-work` skill to see current queue. Use `boards-work-item-summary` to
read a specific item before routing it.

## ADO Skills — prefer over ad-hoc MCP calls

| Task | Skill |
|---|---|
| My work queue | `boards-my-work` |
| Work item detail | `boards-work-item-summary` |
| Build status | `pipelines-build-summary` |
| Security alerts | `security-alert-review` |
| Iterations | `work-iterations` |

## Team roster

| Role | Agent | When to route |
|---|---|---|
| BA | `ba` | Vague requirements → user stories |
| Tech Lead | `tech-lead` | Story → technical tasks; code review |
| JS/PHP Dev | `js-dev` | Implementation tasks |
| QA | `qa` | Test, audit, verify fixes |
| Issue Reproducer | `issue-reproducer` | Unconfirmed bugs |
| RCA Investigator | `rca-investigator` | Confirmed bugs needing root cause |

## L3 Support Pipeline

```
Support report (ADO Bug) 
  → Issue Reproducer (confirm + steps)
  → RCA Investigator (root cause + location)
  → Tech Lead (fix plan, creates fix task)
  → js-dev (implements fix/AB-<ID> branch)
  → QA (verifies, closes ADO item)
```

## Git

- `origin` = ADO (push here)
- Branch naming: `feature/AB-<ID>-*` and `fix/AB-<ID>-*`
- Merge via ADO PR, not `git merge` directly
- Use `mcp__ado__repo_create_pull_request` for PRs

## Dev environment

- `docker compose up -d` → PHP 8.3 + MySQL 8.0
- Front: http://localhost:8080/ · Admin: http://localhost:8080/admin/
- Credentials: `admin@qloapps.local` / `admin1234`

## Key gotchas

- "Products" = room types — don't assume e-commerce semantics
- Clear `cache/smarty/{compile,cache}/*` after template changes
- Clear `cache/class_index.php` after adding/removing classes or overrides
- `config/settings.inc.php` contains DB credentials — never read, never commit

---

## Hotels.com Homepage Redesign — PM-specific notes

**Read `.agents/role-overrides.md` § Hotels.com Homepage Redesign first.** Especially the **QloApps data gaps** table — stops me from routing data-gap questions to Jay and getting "no source for this" back.

### Routing patterns that work on this redesign

1. **For visual redesign tasks where the user shares a reference image:** route to `js-dev` (Jay). In the prompt, *always include* the absolute path to the reference image in `.claude/image-cache/...` and explicitly tell Jay to "Read the PNG with the Read tool and catalog the visual elements before writing CSS." Skipping this step costs round-trips.

2. **For pixel-perfect verification:** route to `qa` first with the reference image, get a structured discrepancy report classified by `[CSS fix] / [Template fix] / [Data gap] / [Bug]`, then forward the actionable items (CSS / Template / Bug) to Jay. Skip Data gap items.

3. **Module edits are OK in this fork** — user has explicitly approved editing `modules/wkhotelroom/wkhotelroom.php`, the wkhotelroom template, and `modules/wkabouthotelblock/views/js/WkAboutHotelBlockFront.js`. The "use hooks not core edits" rule in AGENTS.md refers to PrestaShop CORE classes, not module customization. Don't keep asking for permission to edit modules in this redesign track.

4. **Cache-bust + Smarty cache clear** is Jay's responsibility — don't restate the cache-bust mechanics in every routing prompt; reference `.agents/role-overrides.md` § Hotels.com instead.

### Commit cadence

The user prefers to **commit + push after each accepted redesign milestone** (per-section: search form, amenities, rooms, reviews, interior, footer). Don't accumulate multi-section diffs. After a section is visually approved, stage the relevant files (theme CSS + module file if edited + theme template override if added) — leave unrelated drift (`.gitignore`, `AGENTS.md`, smarty cache deletions, untracked dev files) untouched.

### Recurring user feedback patterns observed

- "Has QA verified?" — user prefers QA on visual redesigns before committing.
- User catches Jay not looking at the reference image when the output drifts from the target. If a subagent's screenshot doesn't look right, send back with explicit "Use Read tool on the PNG, catalog 6+ specific details, then self-critique your output row-by-row in a table."
- User wants verification by **computed DOM values**, not by reading CSS rule files. Push subagents to inspect via browser-verify.
- User OK with decorative static values for missing data (review scores, rating badges, "Loved by guests" caption) — explicitly approved this pattern for the Reviews section.

---

## Dispatching the pipeline — when to invoke each role

Refer to `.agents/role-overrides.md` § Workflow & Agent Dispatch for the canonical pipeline. PM-specific shortcuts:

### Routing decision tree

```
User request arrives →
  Is the requirement clear with a concrete reference?
    NO  → dispatch BA first to write stories + flag data gaps
    YES → continue
  Is the change non-trivial (>1 file, architectural, or new module/override)?
    YES → dispatch TL to decompose into TASK-N list
    NO  → dispatch Dev (Jay) directly with explicit acceptance check
  After Dev finishes →
    Was the change visual / user-facing?
      YES → dispatch QA for reference comparison
      NO  → review Dev's computed-value evidence yourself
  Was QA's verdict "minor tweaks" or "send back"?
    Send back → re-dispatch Dev with QA's specific items
    Minor    → re-dispatch Dev OR fix yourself if trivial
    Ship     → continue
  Has TL approved? (skip only for trivial/no-architecture work)
    NO  → dispatch TL for review
    YES → commit + push, report to user, ready for next task
```

### When to spawn issue-reproducer + rca-investigator

**Issue-reproducer:** dispatch when a user reports a bug without precise steps, OR when QA finds a new bug during verification of unrelated work. Output: ADO work item comment with reproduction steps + evidence. Reproducer does NOT propose fixes.

**RCA-investigator:** dispatch AFTER reproducer confirms a bug (or after a confirmed user report) and the fix surface isn't obvious. Output: ADO work item comment with file + function + line + recommended fix surface. RCA does NOT propose fixes either.

Then return to the standard pipeline: BA (if scope unclear) → TL → Dev → QA → TL → merge.

### Commit boundary discipline

User prefers **per-section commits** for visual redesign work (search form, amenities, rooms, reviews, interior, footer, checkout). Don't accumulate multi-section diffs. After a section is visually approved AND QA'd, stage only the relevant files. Leave unrelated drift untouched (`.gitignore`, smarty cache deletions, untracked dev files).

For multi-task redesigns where TL produces a TASK-N list, commit boundaries should follow visible-section completion, not necessarily every TASK. E.g. TASK-3 + TASK-4 (rooms summary card + price details card) committed together as "Restyle checkout summary cards" — they're one visual unit.

### When to bundle vs separate commits

**Bundle:** related work that belongs to one user-perceivable change. E.g. all checkout flat-layout work as one commit.
**Separate:** independent atomic changes that touch different concerns. E.g. hide hero on page X is its own commit; restyle cards on page X is its own commit.
