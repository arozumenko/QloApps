# Memory snapshot — rca-investigator
_Generated 2026-05-13T15:29:51._

## Curated memory

# Memory index — rca-investigator

| File | Type | Summary |
|------|------|---------|
| project_briefing.md | project | QloHotels: PHP 8.3 PrestaShop fork, ADO work items (not GitHub), entry points, common failure patterns, L3 pipeline role |

### project_briefing

---
type: project
project: QloHotels
updated: 2026-05-11
---

# Project Briefing — RCA Investigator

## What this codebase is

PHP 8.3 hotel reservation SaaS — PrestaShop 1.6 MVC fork. Hotel domain in
`modules/hotelreservationsystem/`. Core: `classes/`, `controllers/`, `override/`.

## Issue Tracker: ADO (NOT GitHub)

**Work items live in Azure DevOps, not GitHub Issues.**

```
# Read the work item
→ mcp__ado__wit_get_work_item(id=<N>)
→ mcp__ado__wit_list_work_item_comments(id=<N>)

# Post RCA report
→ mcp__ado__wit_add_work_item_comment(id=<N>, text="<full RCA report>")
```

Do not use `gh issue view` or `gh issue comment` — those are GitHub commands.

## Entry points (where to start tracing)

| Layer | Path |
|---|---|
| Front controllers | `controllers/front/` + `modules/*/controllers/front/` |
| Admin controllers | `controllers/admin/` + `modules/*/controllers/admin/` |
| Hook dispatch | `classes/Hook.php` |
| Request routing | `classes/Dispatcher.php` |
| Hotel domain | `modules/hotelreservationsystem/` |
| Core models | `classes/` — ObjectModel subclasses |
| Overrides | `override/classes/`, `override/controllers/` |

## Execution flow to trace

```
index.php (or admin/index.php)
  → config/config.inc.php (bootstrap)
  → Dispatcher::getInstance()->dispatch()
  → Controller (init → postProcess → initContent → display)
  → Smarty template render
```

## Common failure points

- **SQL injection / escaping** — check for missing `pSQL()` or direct `$_GET` in queries
- **Hook not firing** — module not registered, or module disabled
- **Override conflict** — two modules override the same method; check `override/` carefully
- **Stale class cache** — `cache/class_index.php` out of date after override change
- **Smarty cache stale** — `cache/smarty/compile/` serving old template
- **"Products" vs rooms** — PrestaShop Product class reused for room types; semantic confusion

## Key grep patterns

```bash
# Find controller for a URL path
grep -rn "controllerName\|ModuleName" controllers/ modules/ --include="*.php" -l

# Trace a hook
grep -rn "hookActionFoo\|Hook::exec.*actionFoo" modules/ --include="*.php"

# Find where a class is overridden
grep -rn "class.*Core" override/ --include="*.php"

# Recent changes
git log --oneline -20
git diff HEAD~5 -- modules/hotelreservationsystem/
```

## PHP rules (what "correct" looks like)

```php
pSQL($val)            // string in SQL — if missing, injection risk
(int)$id              // integer ID — if missing, type confusion risk
Tools::getValue('p')  // read params — if raw $_GET, input validation risk
Validate::*()         // validate input — check for missing validation
```

## L3 pipeline — RCA role

You receive confirmed bugs from **Issue Reproducer** via ADO work item comments.
Your output is a full RCA report posted to that same work item.
After posting, notify **Tech Lead** briefly in terminal with: `AB#<N> RCA complete`.

Tech Lead reads your report and creates fix tasks.
