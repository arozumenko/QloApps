# AGENTS.md

## Project Overview

QloApps is an open-source hotel reservation and property management platform. It enables hotels to manage rooms, bookings, guests, and payments through a web-based system.

## Purpose of this File

This document provides guidance for AI coding agents contributing to the QloApps project. It defines conventions, safety rules, and workflows to ensure consistent and secure code generation.

> **This fork (ArtemRozumenko/QloHotels):** the rest of this document is the upstream Qloapps guidance and still applies. Fork-specific deviations — Docker dev environment, Azure DevOps work tracking, MCP tooling, and a small committed patch to `controllers/admin/AdminLoginController.php` — are documented in the **"This Fork"** section near the bottom. Read both.

## Technology Stack

- **Language:** PHP 8.1–8.4 (backend), Smarty 3.x (templates), JavaScript/jQuery (frontend)
- **Database:** MySQL 5.7, 8.0+; MariaDB 10.5, 10.6, 10.11, 11.0, 11.2, 11.4
- **Architecture:** MVC with hook-based module system
- **License:** OSL-3.0 (core), AFL-3.0 (modules)
- **Required PHP Extensions:** PDO_MySQL, cURL, OpenSSL, SOAP, GD, SimpleXML, DOM, Zip, Phar

## Environment Setup

Install dependencies:
```bash
composer install
```

Clear caches:
```bash
rm -rf cache/smarty/compile/* cache/smarty/cache/*
rm -f cache/class_index.php
```

Clear class cache after adding or modifying overrides.

## Project Structure

```
.
├── classes/              # Core models extending ObjectModel
├── controllers/          # Front and admin controllers
│   ├── admin/
│   └── front/
├── modules/              # Feature modules with isolated functionality
├── override/             # Core class and controller overrides
├── themes/               # Smarty templates (.tpl files)
├── config/               # Configuration files (settings.inc.php contains secrets)
├── cache/                # Generated cache files
├── tests/                # PHPUnit test suite
```

**QloApps Agent Skills:** Install reusable development skills using:
```bash
npx skills add Qloapps/agent-skills
```
Available skills: module-development, payment-module-development, stats-module-development. Check installed skills before implementing new functionality.

## Architecture Overview

**MVC Pattern**
- Models: classes/ extending ObjectModel
- Controllers: FrontController or AdminController
- Views: Smarty templates (.tpl)

**Modules**
- Located in modules/<modulename>/
- Provide isolated functionality
- Integrate using hooks

**Overrides**
- Located in override/
- Extend core classes using the Core suffix
- Clear class cache after creating overrides

**Context**
- Access runtime objects using Context::getContext()

## Core vs Module Development Rules

**When working on a module:**
1. Never modify core files directly
2. Use **hooks** to integrate module functionality into core features
3. If no suitable hook exists, create a **custom hook** — but only if the hook placement is generic and useful for other modules too
4. Use **overrides** only as a last resort — overrides can conflict with other module override files and require manual resolution

**When working on a core feature:**
- Make changes directly in core files
- Do not use hooks or overrides for core-to-core changes

## Coding Conventions

**Classes:** PascalCase — `HotelBookingData`
**Methods:** camelCase — `getBookingDetails()`
**Variables:** camelCase — `$hotelId`
**Constants:** UPPER_SNAKE_CASE — `BOOKING_STATUS_CONFIRMED`
**Database Tables:** _DB_PREFIX_ + lowercase_snake — `qlo_hotel_booking`
**Config Keys:** MODULENAME_SETTING — `HOTELRESERVATION_ENABLED`
**Files:** One class per file, filename matches class name
**Templates:** lowercase-hyphens.tpl — `booking-form.tpl`

Add PHPDoc blocks to all classes and methods.

## Translation

Never hardcode user-facing English strings — always wrap them in the appropriate translation method.

| Context | Method |
|---------|--------|
| Module main file | `$this->l('string')` |
| Module admin controller | `$this->l('string')` |
| Module front controller | `$this->module->l('string', 'controllerName')` |
| Module classes | `$objModule->l('string', 'ClassName')` |
| Core admin controller | `$this->l('string')` |
| Core front controller | `Tools::displayError('string')` |
| Smarty template (core) | `{l s='string'}` |
| Smarty template (module) | `{l s='string' mod='modulename'}` |

## Multi-language

- Always include `id_lang` in queries that return translatable content
- Use `Context::getContext()->language->id` for the current language

## Module Development Guidelines

**Module Location:** modules/<modulename>/

**Required Files:**
- <modulename>.php — Main class extending Module
- config.xml — Module metadata

**Optional Directories:**
- classes/ — Module-specific models
- controllers/ — Module controllers
- views/templates/ — Smarty templates
- upgrade/ — Version migration scripts

**Hook Integration:**
- Register hooks in install() method
- Unregister hooks in uninstall() method
- Keep hook handlers lightweight

**Configuration:**
- Store settings using Configuration::updateValue()
- Retrieve settings using Configuration::get()
- Prefix config keys with module name

## Database Rules

**Table Prefix:** Always use _DB_PREFIX_ constant instead of hardcoding the table prefix

**Escaping:**
- Strings: pSQL($value)
- Integers: (int)$value
- Table/column names: bqSQL($name)

**Preferred Access:** Use ObjectModel for CRUD operations instead of raw SQL queries

**Prohibited:** Never concatenate raw user input into SQL queries.

## Security Guidelines

**Input Handling**
- Use Tools::getValue() for request parameters
- Cast numeric values to (int)
- Escape strings using pSQL()
- Validate input using Validate class methods

**Output Escaping**
- Use Tools::safeOutput() in PHP
- Use Smarty escape modifiers in templates

**Sensitive Data**
- Never expose config/settings.inc.php
- Never commit API keys, passwords, or tokens

**Authorization**
- Verify permissions before performing admin operations

## Testing

Testing infrastructure is being configured. Check tests/ directory for available tests before running.

## AI Agent Workflow

1. Check installed agent skills before implementing new functionality
2. Search codebase for similar implementations before creating new code
3. Extend existing classes rather than duplicating functionality
4. Follow patterns established in surrounding code
5. Reuse existing utilities: Tools, Validate, Db, Configuration classes
6. Prioritize consistency with existing codebase over new approaches

After making changes:
- Clear caches if modifying templates or overrides
- Add PHPDoc to new methods

## Safety Rules

**Agents must not:**
- Delete files unless explicitly instructed
- Run git commands automatically
- Modify composer.json without approval
- Modify config/settings.inc.php
- Execute DROP, TRUNCATE, or destructive SQL
- Modify core files directly when working on a module (use hooks or override system)

**Agents must:**
- Use pSQL() for strings and (int) for IDs in SQL
- Use Tools::getValue() for request parameters
- Escape all output
- Check installed agent skills before implementing new functionality
- Follow project naming conventions
- Validate inputs before processing

**Agents should ask before:**
- Deleting any files
- Running git commands
- Changing dependencies
- Modifying database schema
- Altering payment or booking logic

---

## This Fork: ArtemRozumenko/QloHotels

This section captures workflow choices that apply only to this fork, not to upstream Qloapps. Everything above remains authoritative; this section adds and overrides only where explicitly stated.

### Local development environment

The fork is set up to run end-to-end on Docker — no host PHP/MySQL required.

```bash
docker compose up -d
```

- Front office: http://localhost:8080/
- Back office: http://localhost:8080/admin/  (login: `admin@qloapps.local` / `admin1234`)
- MySQL from host: `localhost:3307`, user `root`, password `qloapps`, db `qloapps`. Inside the web container, the host is `db`.
- The repo is bind-mounted to `/var/www/html`, so edits are live.

`docker-compose.yml`, `docker/`, `.dockerignore`, `.mcp.json`, and `CLAUDE.md` live at the repo root but are **kept out of git via `.git/info/exclude`** — not `.gitignore`, which is identical to upstream.

### Committed local patch in `controllers/admin/AdminLoginController.php`

Commit `246fb93fa` removes two production-only security gates from `AdminLoginController.php`:

1. The auto-rename of `admin/` → `admin<random>/` on every visit to `/admin/`.
2. The check that blocks back-office login when an `install/` directory exists.

Both are intentional so the Docker dev workflow can use `/admin/` as a stable URL while `install/` stays tracked in git. **Do not revert this patch or restore upstream behavior in this file without explicit approval.** Before submitting any PR that touches this file upstream, revert the patch first.

### Git remotes

- `origin` → `git@ssh.dev.azure.com:v3/ArtemRozumenko/QloHotels/QloHotels` (primary; PRs and boards live here)
- `upstream` → `git@github.com:Qloapps/QloApps.git` (read-only sync of Webkul/Qloapps)

`git push` / `git pull` default to Azure DevOps. Pull upstream with `git fetch upstream && git merge upstream/develop`.

### Work tracking

- **Work items live in Azure DevOps**, project [QloHotels](https://dev.azure.com/ArtemRozumenko/QloHotels) — *not* in GitHub issues.
- Process template: **Agile**. Work-item types: `Bug` (broken behavior) and `User Story` (features/enhancements).
- Initial backlog (IDs 232–251) was imported from upstream GitHub issues and is tagged `github-import` for filterability.
- When implementing a change linked to a work item, reference the ADO ID in commits and PRs (e.g. `Refs AB#237`).

### MCP & Skills

The Azure DevOps MCP server is registered via `.mcp.json` at the repo root (org `ArtemRozumenko`, browser-popup auth). Tools surface as `mcp__ado__*` after Claude Code is restarted following MCP config changes.

Five workflow skills under `.claude/skills/` (migrated from `microsoft/azure-devops-skills`):

| Skill | Purpose |
|---|---|
| `boards-my-work` | List work items assigned to the user, grouped by type, sorted by recently changed |
| `boards-work-item-summary` | Summarize a single work item with links and comments |
| `pipelines-build-summary` | Recent builds, status, failed-step logs, changes per build |
| `security-alert-review` | Advanced Security alerts (deps, secrets, code scanning) |
| `work-iterations` | List/create/assign iterations for projects and teams |

Prefer these skills over ad-hoc MCP tool use — they encode "ask once for project/team, fall back to listing" guards that avoid unnecessary calls.

### Knowledge Graph (graphify)

A structural knowledge graph of the full codebase lives at `.agents/graphify-out/`. Use it **before grepping cold** when you need to trace call chains, find which classes a controller depends on, or understand cross-module coupling.

**Quick-start commands** (run from `.agents/` — the CLI resolves `graphify-out/graph.json` relative to the current directory, so from the repo root it errors with "graph file not found"):

```bash
cd .agents

# Ask a question about the codebase
graphify query "how does HotelBookingDetail connect to Order"

# Trace the shortest path between two concepts
graphify path "Cart" "HotelBookingDetail"

# Full explanation of a class and its connections
graphify explain "HotelRoomTypeFeaturePricing"
```

All three commands read `.agents/graphify-out/graph.json` — no network, no LLM tokens.

The CLI is installed as a `uv` tool (`uv tool install graphifyy`), exposing `graphify` and `graphify-mcp`. The same graph is also served over MCP as the **`graphify`** server (wired in `.mcp.json`), so agents can call its tools directly instead of shelling out.

**Per-community wiki** (3,891 articles, one per community cluster) is at `.agents/graphify-out/wiki/`. Start at `index.md` for navigation, then read a community article to get the key nodes and cross-community edges before diving into code.

**Named communities (top 5 by size):**

| Community | Size | What it covers |
|-----------|------|----------------|
| Core PrestaShop Classes | 349 nodes | `classes/`, Tools, Translate, ObjectModel |
| Admin Controllers | 320 nodes | `controllers/admin/` |
| Front Controllers | 315 nodes | `controllers/front/` |
| Tools & Utilities | 252 nodes | `classes/Tools.php`, helpers |
| Database Schema | 236 nodes | SQL, Db class, table definitions |

**When to use it:**

- `rca-investigator` — before tracing a bug, run `graphify path "SymptomClass" "SuspectClass"` to find the shortest call chain
- `tech-lead` — before decomposing a story, run `graphify query "affected components for [feature]"` to surface hidden dependencies
- `Explore` / `js-dev` — use `graphify explain "ClassName"` to see all callers/callees before touching a class

**Incremental update** (after code changes):

```bash
cd .agents && graphify --update /path/to/changed/dir
```

**Hotel-domain semantic graph** (design rationale, hook relationships) is at `.agents/graphify-hotelres/` once the semantic extraction run completes. It covers `modules/hotelreservationsystem/` with LLM-extracted edges that the AST run cannot see.

### Override of upstream "Agents must not" rules

The upstream rules forbid agents from running git commands or modifying core files automatically. In this fork:

- Routine **read-only** git commands (`status`, `diff`, `log`, `branch`, `remote -v`) may be run without asking.
- **Write** git operations (`commit`, `push`, `merge`, `rebase`, `reset`, branch creation/deletion) still require explicit user approval before being executed.
- Modifying core files is allowed for fork-specific work (e.g., the AdminLoginController patch), but every such change should be called out in the response so the user can decide whether it should also be sent upstream.

### Role overrides

All agents import `.agents/role-overrides.md` at session start. That file is the canonical
source for ADO-specific command overrides (replacing `gh issue`/`gh pr` with `mcp__ado__*`
calls), git remote rules, L3 pipeline routing, and branch/commit naming conventions.
**Read it before writing any issue comment or opening any PR.**

---

## Current Product Goals

### 1. hotels.com visual parity

The primary user-facing goal is to make the QloApps booking flow look and feel like
[hotels.com](https://hotels.com). Key areas in priority order:

| Area | Pages / templates affected |
|---|---|
| Search form | `modules/wkroomsearchblock/views/templates/hook/searchForm.tpl` |
| Search results | `modules/hotelreservationsystem/` front controllers |
| Hotel / property page | Room listing, photos, reviews, booking widget |
| Checkout | Order flow (`controllers/front/order*`) |
| Header / navigation | `themes/hotel-reservation-theme/header.tpl` |

CSS baseline: `themes/hotel-reservation-theme/css/hotels-com-theme.css` (new file, not yet committed).

When working on UI tasks: use the `frontend-design` skill and compare against https://hotels.com.
Use `qa-ux` and `qa-mobile` skills to verify output.

### 2. L3 Support Pipeline

Structured bug escalation path for production issues:

```
Bug reported (ADO work item, type: Bug)
  ↓
Issue Reproducer — confirms + documents exact reproduction steps
  ↓
RCA Investigator — traces code path, identifies root cause, posts findings
  ↓
Tech Lead — reviews RCA, creates fix task(s) as child work items
  ↓
js-dev — implements fix on fix/AB-<ID>-* branch, opens ADO PR
  ↓
QA — verifies fix, comments on ADO work item, PM closes
```

All communication goes through **ADO work item comments** (`mcp__ado__wit_add_work_item_comment`).
Terminal output to PM/user is a one-line summary only.

---

**Resources:**
- Fork (primary): https://dev.azure.com/ArtemRozumenko/QloHotels
- Upstream Documentation: https://docs.qloapps.com
- Upstream Forum: https://forums.qloapps.com
- Upstream GitHub: https://github.com/Qloapps/QloApps
- Security Issues (upstream): support@qloapps.com
