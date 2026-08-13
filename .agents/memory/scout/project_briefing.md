---
type: project
project: QloHotels
updated: 2026-05-11
---

# Project Briefing — Scout

## What this project is

QloApps fork — PHP 8.3 hotel reservation SaaS. PrestaShop 1.6 MVC fork with hotel
domain layered on top via `modules/hotelreservationsystem/`.

**Current goals:** hotels.com visual parity + L3 support pipeline.

## Install context

- Claude Code native install (`.claude/agents/<role>/AGENT.md`)
- Memory: `.agents/memory/<role>/` — IDE-neutral
- 8 agents installed: `ba`, `js-dev`, `project-manager`, `qa`, `rca-investigator`, `scout`, `tech-lead`, `issue-reproducer`
- 38 skills in `.claude/skills/` (all available)
- External skills tracked in `skills-lock.json`: `php-pro` (jeffallan/claude-skills), `frontend-design` (anthropics/skills)

## What was seeded on 2026-05-11

- `.agents/role-overrides.md` — ADO command overrides for all agents (GitHub→ADO, L3 pipeline, branch naming)
- `.agents/memory/<role>/project_briefing.md` — for all 7 non-scout roles
- `.agents/memory/<role>/MEMORY.md` — index file for all 7 non-scout roles
- Updated all 7 AGENT.md files with missing skills
- Updated `AGENTS.md` with L3 pipeline + hotels.com sections

## Key exploration shortcuts

```bash
# Find hotel domain code
ls modules/hotelreservationsystem/

# Front templates
ls themes/hotel-reservation-theme/

# Modified files in this fork vs upstream
git diff upstream/develop --name-only | head -30

# ADO work items via MCP
# Use boards-my-work skill

# Docker
docker compose up -d
# Front: http://localhost:8080/ · Admin: http://localhost:8080/admin/
```

## Agent skill gaps resolved

| Agent | Added skills |
|---|---|
| qa | 14 skills (all qa-*, systematic-debugging, memory, security-alert-review, boards-work-item-summary) |
| project-manager | boards-my-work, boards-work-item-summary, work-iterations, pipelines-build-summary, security-alert-review |
| ba | boards-my-work, boards-work-item-summary |
| tech-lead | php-pro, tdd, implement-feature, systematic-debugging, task-completion, verification-before-completion, requesting-code-review, receiving-code-review, boards-work-item-summary, pipelines-build-summary |
| js-dev | php-pro, frontend-design |
| rca-investigator | systematic-debugging, memory (+ ADO override import) |
| issue-reproducer | systematic-debugging, memory, browser-verify (+ ADO override import) |

## Known gaps / future work

- `task-completion` skill uses `gh pr create` (GitHub CLI) — role-overrides.md documents ADO equivalents but no native ADO task-completion skill exists. If team uses this heavily, build one.
- `php-pro` skill targets Laravel/Symfony — all agents briefed on the PrestaShop adaptation (use ObjectModel, pSQL, set PHPStan to level 5–7 for legacy)
- PHPUnit tests are sparse in `tests/Unit/` — new features should add tests
- No CI pipeline configured in ADO yet — `pipelines-build-summary` will have nothing to show until one is set up
