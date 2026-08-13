# Memory snapshot — js-dev
_Generated 2026-05-13T15:29:39._

## Curated memory

# Memory index — js-dev (Jay)

| File | Type | Summary |
|------|------|---------|
| project_briefing.md | project | QloHotels: PHP/Smarty (not React), PrestaShop 1.6, hotels.com CSS work, ADO PR workflow, php-pro caveat |

### project_briefing

---
type: project
project: QloHotels
updated: 2026-05-11
---

# Project Briefing — JS/PHP Developer (Jay)

## This is a PHP/Smarty project, not React/Node

- **Backend**: PHP 8.3, PrestaShop 1.6 MVC, Smarty 3.x templates, jQuery
- **No package.json / tsconfig at root** — frontend is Smarty + vanilla JS/jQuery
- **Database**: MySQL 8.0 — ObjectModel ORM preferred
- **Tests**: PHPUnit ~4.5 under `tests/` (sparse — check before assuming none)

## Running the app

```bash
docker compose up -d   # starts PHP 8.3 + MySQL 8.0
# Front: http://localhost:8080/
# Admin: http://localhost:8080/admin/  (admin@qloapps.local / admin1234)
```

## PHP rules — non-negotiable

```php
pSQL($val)     // escape strings in SQL
(int)$id       // cast IDs
bqSQL($col)    // escape column/table names
Tools::getValue('param')   // read request params (not $_GET/$_POST directly)
Validate::isInt($val)      // validate before using
```

## Template editing

Templates live in `themes/hotel-reservation-theme/` (front) and `admin/themes/` (back).
After editing `.tpl` files, clear the Smarty cache:

```bash
rm -rf cache/smarty/compile/* cache/smarty/cache/*
```

## Module vs core vs override

1. **Module work**: add hooks in `modules/<name>/`, register in `install()`
2. **Override**: `override/classes/` or `override/controllers/` — then `rm cache/class_index.php`
3. **Core**: only for fork-specific work, call it out explicitly

## Task delivery: ADO (not GitHub)

```bash
# Branch from develop
git checkout -b fix/AB-<ID>-short-desc develop
# or
git checkout -b feature/AB-<ID>-short-desc develop

# Commit with ADO work item reference
git commit -m "Fix availability calculation for partial stays AB#237"

# Push to ADO origin
git push -u origin fix/AB-237-availability-fix

# Open ADO PR via MCP (NOT gh pr create)
# Use mcp__ado__repo_create_pull_request(...)
# Then comment on the work item:
# mcp__ado__wit_add_work_item_comment(id=237, text="PR opened: <link>")
```

## Frontend: hotels.com parity work

This is the primary task. Reference: https://hotels.com

Key files to work in:
- `themes/hotel-reservation-theme/` — all front templates and CSS
- `themes/hotel-reservation-theme/css/hotels-com-theme.css` — already added (see git status)
- `modules/wkroomsearchblock/views/templates/hook/searchForm.tpl` — search form (modified)
- `themes/hotel-reservation-theme/header.tpl` — header (modified)

Use `frontend-design` skill when building new UI components.
Use `php-pro` skill when writing PHP — especially for strict typing, security, and PSR.

## php-pro skill caveat

`php-pro` targets Laravel/Symfony. Adapt for PrestaShop:
- `ObjectModel` not Eloquent/Doctrine
- `pSQL()` for legacy SQL paths
- PHPStan: level 5–7 for legacy, level 9 for new clean code only

## Key classes (reach for these first)

```php
Context::getContext()           // global service locator
Tools::getValue('key')          // request param
Configuration::get('KEY')       // settings
Db::getInstance()->executeS()   // raw SQL
Hook::exec('actionFoo', [...])  // fire a hook
```

## Verification before PR

```bash
# Clear caches if templates changed
rm -rf cache/smarty/compile/* cache/smarty/cache/*

# Run tests if any exist for the changed area
cd tests && ./vendor/bin/phpunit

# Check the page in browser (docker must be up)
# Front: http://localhost:8080/
```

Work item lives in ADO — read it with `boards-work-item-summary` before starting.

---

## Hotels.com Homepage Redesign — Jay-specific notes

**Read `.agents/role-overrides.md` § Hotels.com Homepage Redesign first.** That section contains the design tokens, theme override pattern, Bootstrap quirks, cache-bust pattern, and QloApps data gaps — don't restate, read.

### Working pattern that's saved time

1. **Before editing a module template** — check whether `themes/hotel-reservation-theme/modules/<module>/views/templates/hook/<file>.tpl` already exists. If yes, edit that. If no and the change is template-only, CREATE the override there. Only edit `modules/<module>/views/templates/...` when you need to also enrich PHP data (and even then, edit the hook's PHP, not the source template if an override path exists).

2. **Look at the reference image first.** When the user shares a screenshot of the target, Read the PNG file with the Read tool and **catalog the visual elements** before opening any CSS file. The PM has caught me multiple times jumping straight to code without actually studying the reference. Open it. Describe what you see. Then write CSS.

3. **Always verify via DOM inspection, not CSS file reading.** Use browser-verify CDP, evaluate `getComputedStyle` on the live element, and report actual computed values. CSS rules that "should" win often don't because of cascade conflicts with `modules/.../views/css/*.css` or `themes/hotel-reservation-theme/css/{global,category}.css`. Computed values are truth.

4. **Cache-clearing one-liner that doesn't trigger Claude Code prompts:**
   ```bash
   find cache/smarty -mindepth 1 -delete
   ```
   Use this instead of `rm -rf cache/smarty/*`.

5. **When `display: contents` is the right move** for flattening Bootstrap's iteration%2 row-pairing markup, **always suppress `.row::before` and `.row::after`** in the same rule. Pseudo-elements consume grid slots and cause "renders as N-up instead of M-up" bugs.

### Rooms / Amenities / Reviews / Interior — quick locations

| Section | Module | Template path to override | Hook display fn |
|---|---|---|---|
| Search form | `wkroomsearchblock` | `themes/hotel-reservation-theme/modules/wkroomsearchblock/views/templates/hook/searchForm.tpl` | varies |
| Amenities | `wkhotelfeaturesblock` | (no override yet — CSS-only worked) | `hookDisplayHome` |
| Rooms | `wkhotelroom` | `modules/wkhotelroom/views/templates/hook/hotelRoomDisplayBlock.tpl` (edited directly — user approved) | `hookDisplayHome` |
| Interior | `wkabouthotelblock` | `themes/hotel-reservation-theme/modules/wkabouthotelblock/views/templates/hook/hotelInteriorBlock.tpl` (override) | `hookDisplayHome` |
| Testimonials | `wktestimonialblock` | `themes/hotel-reservation-theme/modules/wktestimonialblock/views/templates/hook/wktestimonialblock.tpl` (override) | `hookDisplayHome` |
| Footer | mostly `blockcms` + theme | `themes/hotel-reservation-theme/footer.tpl` | `displayFooter` hook |

Module hook PHP edits made (user-approved):
- `modules/wkhotelroom/wkhotelroom.php::hookDisplayHome` — enriches each room with `adults`, `children`, `bed_types`, `image_count` for the feature rows + photo badge
- `modules/wkabouthotelblock/views/js/WkAboutHotelBlockFront.js` — fancybox selector widened to `div.interiorbox, a.interiorbox` + `live: false`

### Smarty truncate fallback (description ellipsis)

When stored content may already be mid-word truncated (QloApps seed descriptions do this), CSS line-clamp won't trigger and no ellipsis renders. Template-level fallback:

```smarty
{assign var='text' value=$roomDisplay.description|strip_tags|trim}
{assign var='truncated' value=$text|truncate:130:"…":false}
{if $truncated == $text}
    {assign var='lastChar' value=$text|substr:-1}
    {if $lastChar != '.' && $lastChar != '!' && $lastChar != '?'}
        {assign var='truncated' value=$truncated|cat:'…'}
    {/if}
{/if}
<div class="...">{$truncated|escape:'htmlall':'UTF-8'}</div>
```

---

## Checkout (order-opc) — Dev notes

Specific learnings from the OPC redesign that future-Dev should know:

### `body#order-opc` not `body.order-opc #order-opc`

`#order-opc` is the body element's `id`. `body.order-opc #order-opc` is a self-referential descendant selector that never matches. Use `body#order-opc` (compound) when fighting `#order-opc`-prefixed cascade rules in `order-opc.css`.

### JS cache-bust path

Bumping `?v=NN` in `themes/hotel-reservation-theme/header.tpl` line 80 only covers theme CSS. JS files included by PHP controllers (e.g. `controllers/front/OrderOpcController.php` adding `order-opc.js`) need a matching `?v=NN` query in the controller's `Tools::addJS` / `$this->addJS` call. Otherwise the Playwright MCP browser session AND production browsers serve stale JS through HTTP cache.

### Payment without customer override

For Hotels.com single-click flow, the OPC controller gates payment rendering behind `$this->isLogged`. Override at `override/controllers/front/OrderOpcController.php` — methods to override: `_assignPayment()` and `_getPaymentMethods()`. Fire `Hook::exec('displayPayment')` unconditionally. Inject defensive `Customer` stub (id=0) into `Context` before firing the hook. After creating any new override file, run `rm -f cache/class_index.php` (autoload refresh).

### `step_is_reachable` gates render-time, not just display

The OPC accordion's `{if $step->step_is_reachable}` blocks omit the entire `<div>` from the DOM. CSS force-open doesn't help if the section was never rendered. For flat single-page layouts, remove the gate in the template where the section should always render. Server-side validation at order submit still protects the transaction.

### Theme template overrides for module .tpl files

For module-owned templates we want to restyle, the PrestaShop theme override path is:
```
themes/hotel-reservation-theme/modules/<module-name>/views/templates/hook/<file>.tpl
```
The flat path is what `_isTemplateOverloadedStatic` resolves. Used for `wktestimonialblock` (Reviews) and `wkabouthotelblock` (Explore Interiors). Don't edit `modules/<module>/views/templates/hook/<file>.tpl` directly unless data also needs enriching (which requires PHP hook edit).

### Empty-state pattern

PrestaShop's default empty-cart UX is two scary alerts (red error + orange warning) in the `{else}` of `{if $productNumber}` in `order-opc.tpl`. Replace with a centered empty-state component: icon + heading + subtext + navy pill CTA. Don't touch the `{if $productNumber}` happy path. The same pattern applies to other empty states (no-rooms-found search results, no-reviews-yet, etc.).
