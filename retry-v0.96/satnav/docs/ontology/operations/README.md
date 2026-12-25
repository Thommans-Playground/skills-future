---
context: operations
kind: supporting
status: draft
---

# Operations

The people side: alerts, roles and delegation, software releases and the audit trail.

**Not responsible for:** Deciding what is wrong (the other contexts raise events); staffing rosters (outside).

## Why this boundary

What serves operators and maintainers across every other context; ITIL groups event, release and access management (unverified).

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [Alert](alert.md) | aggregate-root | Raised → Escalated → Acknowledged → Resolved |
| [SoftwareRelease](software-release.md) | aggregate-root | Received → Verified → Rejected → Approved → Installed → RolledBack |
| [AuditRecord](audit-record.md) | aggregate-root |  |
| [Role](role.md) | value-object |  |
| [Delegation](delegation.md) | value-object |  |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| `operations.RaiseAlert` | call | every context |
| `operations.Record` | call | every context |

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| Navigation, Integrity, Constellation, Ground | their events | customer-supplier | each event that needs a person becomes an alert |
| DutyRoster | `operations.Roster` | anti-corruption layer | who is on duty |

## Model

```mermaid
classDiagram
  direction LR
  class Alert {
    <<aggregate-root>>
  }
  class SoftwareRelease {
    <<aggregate-root>>
  }
  class AuditRecord {
    <<aggregate-root>>
  }
  class Role {
    <<value-object>>
  }
  class Delegation {
    <<value-object>>
  }
```

## Built as

Data: [operations data](../../architecture/data/operations.md). Hexagon: Operations in [hexagons](../../architecture/hexagons.md). Console operations and errors: [control centre API](../../architecture/api/control-centre.md).

## Rules

| Rule | Statement |
|---|---|
| [RULE-012](RULE-012-another-supervisor-approves-a-release.md) | A software release is approved by a supervisor other than the person who prepared it. |
| [RULE-014](RULE-014-escalate-unacknowledged-alerts.md) | An alert not acknowledged within 5 minutes is escalated to the supervisor on duty. |
