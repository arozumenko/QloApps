# Memory snapshot — tech-lead
_Generated 2026-05-13T15:29:56._

## Curated memory

# Memory index — tech-lead (Rio)

| File | Type | Summary |
|------|------|---------|
| project_briefing.md | project | QloHotels: PHP 8.3 PrestaShop fork, pSQL/ObjectModel rules, ADO workflow, hotels.com parity tech areas, php-pro caveat |

### project_briefing

---
type: project
project: QloHotels
updated: 2026-05-11
---

# Project Briefing — Tech Lead (Rio)

## Stack

- **PHP 8.3**, Smarty 3.x templates, jQuery (no React/Vue)
- **MySQL 8.0** — ObjectModel ORM or pSQL-escaped raw SQL
- **Architecture**: PrestaShop 1.6 MVC + hook system
- **Docker**: `docker compose up -d` → live-mounted at `/var/www/html`
- **Tests**: PHPUnit ~4.5 under `tests/`, sparse coverage

## Critical PHP rules (NEVER violate)

```php
// SQL escaping — always
pSQL($string)         // strings
(int)$id              // integers / IDs
bqSQL($col)           // column/table names

// DB access — prefer ObjectModel, then Db::getInstance()->executeS()
// NEVER: "SELECT * FROM table WHERE id = " . $_GET['id']

// Translation — never hardcode English strings
$this->l('Add room')                    // module main file / admin ctrl
{l s='Add room' mod='modulename'}       // Smarty template in module
```

## Key directories

| Path | What's here |
|---|---|
| `classes/` | Core ObjectModel, Tools, Validate, Db, Context, Hook, Dispatcher |
| `modules/hotelreservationsystem/` | Hotel domain heart — rooms, bookings, pricing, refunds |
| `controllers/{front,admin}/` | Core controllers |
| `override/{classes,controllers}/` | Runtime overrides (clear `cache/class_index.php` after) |
| `themes/hotel-reservation-theme/` | Front Smarty templates + CSS/JS |

## Module development rules

1. Use **hooks** to integrate — register in `install()`, implement `hookActionFoo()`
2. **Override** only as last resort — conflicts with other modules
3. Configuration: `Configuration::updateValue('MODULE_KEY', $val)` / `Configuration::get('MODULE_KEY')`
4. Never edit core files for module work

## Task delivery: ADO workflow

Work items live at https://dev.azure.com/ArtemRozumenko/QloHotels

```
# Branch naming
feature/AB-<ID>-short-description
fix/AB-<ID>-short-description

# Commit messages
Add room search filter by price range AB#237

# Open PR via ADO MCP (NOT gh CLI)
mcp__ado__repo_create_pull_request(...)
# Comment on work item after PR opens
mcp__ado__wit_add_work_item_comment(id=<N>, text="PR: <link>")
```

Use `boards-work-item-summary` skill to read items before decomposing.
Use `pipelines-build-summary` to check CI on a PR.

## php-pro skill note

`php-pro` skill targets Laravel/Symfony — this codebase is PrestaShop 1.6.
Use the skill's typing, PSR, and security guidance, but:
- Use `ObjectModel` not Eloquent/Doctrine
- Use `pSQL()` not parameterized PDO in legacy paths (though PDO is fine in new code)
- PHPStan may not have PS stubs — set level to 5–7 for legacy files, 9 for new code

## hotels.com parity — technical areas

Key files to know for front-end work:
- `themes/hotel-reservation-theme/header.tpl` — main nav/header (modified in this fork)
- `modules/wkroomsearchblock/views/templates/hook/searchForm.tpl` — search form (modified)
- Room search results → `modules/hotelreservationsystem/` front controllers
- Booking flow → `HotelBookingDetail` + `Cart` + `Order` chain

## Caches — clear after these changes

```bash
rm -rf cache/smarty/compile/* cache/smarty/cache/*   # after .tpl edits
rm -f cache/class_index.php                           # after class/override changes
```

## L3 pipeline — Tech Lead role

When an RCA report lands on an ADO work item:
1. Read the RCA via `boards-work-item-summary`
2. Decompose into fix task(s) — add as child work items via `mcp__ado__wit_add_child_work_items`
3. Assign to `js-dev` with clear acceptance criteria
4. Review PR when `js-dev` notifies ready

## Gotchas

- `composer.json` declares `php: >=5.4 <8.0` but the fork targets **PHP 8.1–8.4** — trust README
- "Products" = room types — never assume e-commerce semantics
- `config/settings.inc.php` contains DB credentials — never touch
- The `admin/` path is kept stable intentionally (commit `246fb93fa` — do not revert)

---

## Hotels.com Redesign — TL notes

Read `.agents/role-overrides.md` § Workflow & Agent Dispatch + § Hotels.com Homepage Redesign first.

### When TL is invoked on this project

PM dispatches you for:
- BA stories → technical task decomposition
- Dev PR review before merge
- Architecture decisions (override vs core edit, hook vs controller patch)

### Decomposition format that works

For each task in the TASK-N list:
- **Title** action-oriented
- **Maps to story** US-XXX-YY reference
- **Files to touch**
- **Approach** (CSS-only / template tweak / template + CSS / template + CSS + JS / module hook)
- **Acceptance check** ONE concrete verification (computed value or screenshot match)
- **Effort** S/M/L
- **Depends on** other tasks
- **Risk callouts** at the end of the list (cascade hazards, ownership boundaries, multi-state quirks)

Always include a TASK-0 recon if subsequent tasks need selector inventory or data-availability assessment.

### Cascade hazards specific to QloApps

Document in every plan that touches CSS:
- `#order-opc` and `#index` and `#product` are body elements; use `body#order-opc` compound selectors, not descendant
- Bootstrap `.row::before` / `::after` clearfix pseudo-elements consume grid slots when `display: contents` is applied — suppress
- Bootstrap `.container` caps at 1170px — use the 1320px breakout snippet
- `global.css` line 7408 region has legacy `text-shadow` on footer links — kill with `text-shadow: none !important`
- `order-opc.css` has hardcoded `#003AEF` (total) and `#D8EDFF` (date strip) — override with high-specificity body-scoped rules

### Module ownership boundaries

Editable in this fork (user has approved):
- `modules/wkhotelroom/` (PHP hook + JS) — feature rows + photo count enrichment
- `modules/wkabouthotelblock/views/js/` — fancybox quirk fix

Not editable directly (use theme overrides or CSS):
- `modules/qlopaypalcommerce/`, `modules/qloduitkupayment/`, `modules/bankwire/`, `modules/cheque/` — payment modules
- `modules/blockcms/` — footer CMS links (admin-side config)
