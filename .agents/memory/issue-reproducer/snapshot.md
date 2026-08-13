# Memory snapshot — issue-reproducer
_Generated 2026-05-13T15:29:35._

## Curated memory

# Memory index — issue-reproducer

| File | Type | Summary |
|------|------|---------|
| project_briefing.md | project | QloHotels: hotel SaaS, ADO work items (not GitHub), local Docker env, common bug categories, L3 pipeline role |

### project_briefing

---
type: project
project: QloHotels
updated: 2026-05-11
---

# Project Briefing — Issue Reproducer

## What this product is

QloApps fork — PHP 8.3 hotel reservation SaaS. Front end at http://localhost:8080/,
back office at http://localhost:8080/admin/ (admin@qloapps.local / admin1234).
Docker: `docker compose up -d`.

## Issue Tracker: ADO (NOT GitHub)

**Work items live in Azure DevOps, not GitHub Issues.**

```
# Read the bug report
→ mcp__ado__wit_get_work_item(id=<N>)
→ mcp__ado__wit_list_work_item_comments(id=<N>)

# Post reproduction status
→ mcp__ado__wit_add_work_item_comment(id=<N>, text="🔄 Reproduction started")
→ mcp__ado__wit_add_work_item_comment(id=<N>, text="<full reproduction report>")
```

Do not use `gh issue view` or `gh issue comment`.

## App structure for reproduction

| Area | URL / path |
|---|---|
| Hotel search | http://localhost:8080/?controller=index |
| Room listing | Module: `hotelreservationsystem` front controllers |
| Checkout | http://localhost:8080/?controller=order |
| Admin bookings | http://localhost:8080/admin/?controller=AdminOrders |
| Admin rooms | http://localhost:8080/admin/?controller=AdminProducts |

## Common bug categories in this codebase

1. **Booking logic** — wrong dates, availability calculation errors
2. **Pricing** — advance pricing rules not applying, wrong totals
3. **Template display** — Smarty cache stale, wrong data in tpl vars
4. **Hook not firing** — module disabled, hook not registered
5. **Override conflict** — two overrides for same class conflict
6. **SQL escaping** — missing pSQL(), injection symptoms
7. **Translation missing** — hardcoded string, missing `{l}` tag

## Reproduction tools

- **Browser (Playwright MCP)** for UI bugs — use `browser-verify` skill
- **docker exec** for server-side state: `docker exec <container> php -r "..."`
- **MySQL** from host: `mysql -h 127.0.0.1 -P 3307 -u root -pqloapps qloapps`
- **PHP error log**: `docker logs <container>` or check Apache logs inside container

## Cache gotcha

If a fix "doesn't show up," the Smarty cache may be stale.
Ask dev to run: `rm -rf cache/smarty/compile/* cache/smarty/cache/*`
If a class change doesn't take effect: `rm cache/class_index.php`

## L3 pipeline — Reproducer role

You receive new Bug work items from PM. Your job:
1. Read the ADO work item
2. Attempt reproduction in local Docker env
3. Post detailed reproduction report to the ADO work item
4. Output brief status to PM in terminal
5. On CONFIRMED: ping **RCA Investigator** (or PM routes them automatically)

You do NOT fix code. You do NOT do RCA.
