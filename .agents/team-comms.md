# Team Comms — QloHotels L3 Support Pipeline

## Pipeline Overview

```
ADO Bug Work Item (inbound)
        │
        ▼
┌─────────────────┐
│  Project Manager│  Max — dispatches each stage, holds merge gate, posts status to ADO
│  (pm agent)     │  Reads: boards-my-work, boards-work-item-summary
└────────┬────────┘
         │ routes to BA for triage
         ▼
┌─────────────────┐
│  Triage         │  BA (Alex) — classifies: Code bug / Infra / User error
│  (ba agent)     │  Mis-routes go back to L1/L2; code bugs continue
└────────┬────────┘
         │ confirmed code bug → routes to Reproducer
         ▼
┌─────────────────┐
│  Reproducer     │  issue-reproducer — confirms bug with evidence (logs, screenshots,
│                 │  browser traces). Posts steps + evidence to ADO work item.
└────────┬────────┘
         │ CONFIRMED → routes to RCA
         ▼
┌─────────────────┐
│  RCA            │  rca-investigator — traces call path to exact file, function,
│                 │  offending lines. Posts full RCA report to ADO work item.
└────────┬────────┘
         │ report posted → routes to Tech Lead
         ▼
┌─────────────────┐
│  Tech Lead      │  Rio — reviews RCA, creates fix task(s) as child ADO items,
│  (tech-lead)    │  assigns to developer with acceptance criteria
└────────┬────────┘
         │ tasks assigned → developer picks up
         ▼
┌─────────────────┐
│  Developer      │  js-dev (Jay) — writes failing test → fix → green.
│  (js-dev)       │  Opens ADO PR on fix/AB-<ID>-* branch. Comments on work item.
└────────┬────────┘
         │ PR opened → routes to QA
         ▼
┌─────────────────┐
│  QA             │  qa agent — verifies fix on PR branch (browser + unit).
│  (qa agent)     │  Signs off (✅) or rejects (❌) on ADO work item comment.
└────────┬────────┘
         │ signed off → back to Tech Lead for code review
         ▼
┌─────────────────┐
│  Tech Lead      │  Code-review checks blocking issues. Approves PR or sends back.
│  (review pass)  │  On approve: notifies PM to merge.
└────────┬────────┘
         │ approved → PM merges
         ▼
┌─────────────────┐
│  Project Manager│  Merges PR via ADO. Updates work item state to Resolved/Closed.
│  (merge gate)   │  Posts closure comment to ADO work item.
└─────────────────┘
```

## Telegram Notifications (mcp__notify__notify)

`mcp__notify__notify` is a **deferred tool** — its schema is NOT auto-loaded at session start. Any agent that calls it without first loading the schema gets a silent `InputValidationError` and the notification is dropped. Every agent MUST run the two-step pattern once per session before sending:

```
Step 1 — Load schema:  ToolSearch("select:mcp__notify__notify")
Step 2 — Send:         mcp__notify__notify(message="...", from_role="<role-name>")
```

Notify at: task start (acknowledgement), blocked (what + needed action), completion (what + what's next), errors.

## Audit Trail

Every stage posts a comment to the ADO work item. The work item is the single source of truth for the entire pipeline. No Slack, no GitHub Issues.

```
mcp__ado__wit_add_work_item_comment(id=<N>, text="<stage> complete: <summary>")
```

## Agent Roster

| Agent | Alias | Claude Code invocation | ADO role |
|---|---|---|---|
| project-manager | max, pm | `/pm` subagent | Pipeline dispatcher + merge gate |
| ba | alex | `/ba` subagent | Triage classifier |
| issue-reproducer | reproducer | `/issue-reproducer` subagent | Bug confirmation |
| rca-investigator | rca | `/rca-investigator` subagent | Root cause analysis |
| tech-lead | rio | `/tech-lead` subagent | Fix planning + code review |
| js-dev | jay | `/js-dev` subagent | Implementation |
| qa | | `/qa` subagent | Verification |
| scout | kit | `/scout` subagent | Codebase onboarding |

## Routing Conventions

- All communication goes through **ADO work item comments**
- Brief terminal output only: one-line status + "full report on AB#<N>"
- Branch naming: `fix/AB-<ID>-short-desc` (bugs) · `feature/AB-<ID>-short-desc` (stories)
- Commits must include `AB#<ID>` to auto-link in ADO
- PRs created via `mcp__ado__repo_create_pull_request`

## Worktrees

Single repo — use `git worktree add` for parallel task work:
```bash
git worktree add ../QloApps-AB-237 fix/AB-237-availability-fix
```
Never switch branches in the main checkout.
