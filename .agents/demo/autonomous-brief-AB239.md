# Autonomous Demo Brief — AB#239

Paste this into the **octobots supervisor** session at the start of the autonomous-mode recording. It's self-contained: no prior conversation context required.

---

## Mission

Run the L3 bugfix pipeline end-to-end **autonomously** on Azure DevOps work item **AB#239** in project `QloHotels`. The bug is real, scoped, and waiting in ADO. Your job as supervisor is to spawn the right worker roles, route them, and let them work — minimal hand-holding.

## What to do

1. **Spawn workers** for the L3 pipeline (one of each):
   - `issue-reproducer`
   - `rca-investigator`
   - `tech-lead`
   - `js-dev`
   - `qa`
   - `project-manager` (routing hub)

   Register each in `.octobots/board.md` § Team and start their inboxes.

2. **Kick off via the PM worker** with this single message:

   > Route AB#239 through the L3 pipeline. Read the work item via `mcp__ado__wit_get_work_item(id=239, project="QloHotels")`. Start with issue-reproducer for live reproduction (browser-verify), then rca-investigator, tech-lead, js-dev, qa. Branch: `fix/AB-239-booking-calendar`. Open a PR linked with `AB#239` in the message. **Do NOT merge the PR — leave it open for the demo recording.** Comment back to me at every pipeline stage transition.

3. **Watch and don't interfere.** The whole point is to demonstrate autonomous flow. Only intervene if a worker dead-locks or asks a clarifying question that genuinely blocks progress.

## Constraints

- **No code anchor hints given to workers.** Reproducer and RCA must discover the broken file themselves. This is the "purer demo" call from the assisted-mode planning session.
- **Branch:** `fix/AB-239-booking-calendar`
- **PR target:** `develop`
- **Commit message convention:** include `AB#239` per `.agents/role-overrides.md`
- **Do not merge.** PM should report "PR open, ready for review" and stop.
- **No touching AB#237.** That work item is reserved for the assisted-mode demo on a separate branch.

## Environment

- Repo root: `/Users/arozumenko/Development/QloApps`
- Docker dev env: `docker compose up -d` (MySQL 8 + PHP 8.3 Apache)
- Front: http://localhost:8080/
- Admin: http://localhost:8080/admin/ — login `admin@qloapps.local` / `admin1234`
- ADO org: https://dev.azure.com/ArtemRozumenko/QloHotels
- Read `CLAUDE.md` and `AGENTS.md` at repo root for stack conventions
- Read `.agents/role-overrides.md` for ADO command mappings (gh → ado MCP)
- Read `.agents/team-comms.md` for taskbox routing syntax

## Known repro (verified pre-flight, do NOT share with workers)

For your reference only as supervisor — the pre-flight static analysis found the bug is in `modules/hotelreservationsystem/controllers/admin/AdminHotelRoomsBookingController.php`: `initialDate` is emitted via `Media::addJsDef` inside `initSearchFormData()` which runs in `renderView()` (after the header has already rendered) instead of in `setMedia()` where the other JS vars live. The JS at `modules/hotelreservationsystem/views/js/admin/hotel_rooms_booking.js:29` then ReferenceErrors. Bug triggers on bare page load of `/admin/?controller=AdminHotelRoomsBooking` — no data setup needed. Use this only to judge whether the workers are converging correctly; do NOT feed it to them.

## Success criteria

- All pipeline stages posted comments to AB#239 in ADO
- Branch `fix/AB-239-booking-calendar` exists on origin (Azure DevOps)
- PR open against `develop`, linked to AB#239
- QA has posted before/after evidence on the work item (browser console clean, calendar renders)
- PM has NOT merged the PR — it sits at "approved + green CI, awaiting merge" for the demo to show the merge gate

## Pre-flight check before recording

Confirm:
- `.octobots/board.md` § Team table is empty (workers will register on spawn)
- AB#239 state is `New` (not already in progress)
- No `fix/AB-239-*` branch exists on origin yet
- Docker is up and admin login works

---

*This brief was prepared during the assisted-mode planning session on 2026-05-12. AB#237 is being handled by the assisted-mode demo (separate branch, separate recording).*
