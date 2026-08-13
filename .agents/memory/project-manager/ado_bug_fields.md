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
