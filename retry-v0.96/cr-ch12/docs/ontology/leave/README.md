---
context: leave
kind: core
status: approved
---

# Leave

Employees' leave requests from asking to the final answer, and the balances they draw on. This is why the application
exists.

**Not responsible for:** what the rules are (leave-policy), who works where and for whom (staff), keeping the
activity log (audit).

## Why this boundary

A request, its decision, override and status must change together, and the balance it draws on is read in the same
check. These are the employee's and manager's words. HR time-off products draw the same line, with time-off requests
and quotas together and the rules apart (unverified, see [domain references](../../references/domains.md)).

## What it owns

| Concept | DDD type | Lifecycle |
|---|---|---|
| [LeaveRequest](leave-request.md) | aggregate-root | Pending or RuleRefused → Approved → Cancelled; ends Refused, Withdrawn or Cancelled |
| [LeaveBalance](leave-balance.md) | aggregate-root | |
| [BalanceEntry](balance-entry.md) | entity of LeaveBalance | |
| [LeavePeriod](leave-period.md), [LeaveType](leave-type.md), [ManagerDecision](manager-decision.md), [Override](override.md), [LeaveSummary](leave-summary.md) | value-object | |
| [LeaveRequestStatusChanged](leave-request-status-changed.md) | domain-event | |
| [CompanyEmail](company-email.md), [InternalSystem](internal-system.md) | external-system | |

## What others may use

| Entry point | Kind | Used by |
|---|---|---|
| leave summary | query | InternalSystem, through the summary service |
| leave requests for review, read only | query | compliance auditors, through the web adapter (UC-013) |
| `leave-request.status-changed` | event | the e-mail sender inside this context; audit reads nothing from it |

## What it depends on

| On | Through | Relationship | Why |
|---|---|---|---|
| leave-policy | the rules check | customer-supplier | leave needs a verdict; leave-policy owns the rules |
| staff | employee lookup and `employee.changed` | customer-supplier | leave needs each employee's site, manager and mark |
| audit | the activity log | conformist | leave writes entries in audit's shape |
| CompanyEmail | e-mail sending | anti-corruption layer | the middleware's message format stays at the edge |

## Model

```mermaid
classDiagram
  direction LR
  class LeaveRequest { <<aggregate-root>> }
  class LeaveBalance { <<aggregate-root>> }
  LeaveRequest "1" *-- "1" LeavePeriod : covers
  LeaveRequest "1" *-- "0..1" ManagerDecision : is decided by
  LeaveRequest "1" *-- "0..1" Override : is let through by
  LeaveRequest "1" --> "0..*" RuleBreach : is refused by
  LeaveBalance "1" *-- "0..*" BalanceEntry : holds
```

## Rules

[RULE-001](RULE-001-enough-balance.md), [RULE-002](RULE-002-no-overlap.md), [RULE-003](RULE-003-request-window.md),
[RULE-004](RULE-004-one-approver.md), [RULE-005](RULE-005-override-with-reason.md),
[RULE-006](RULE-006-award-within-limits.md), [RULE-007](RULE-007-withdraw-or-cancel.md).

## Built as

Data: [leave data](../../architecture/data/leave.md). Endpoints: [vacation-tracking API](../../architecture/api/vacation-tracking.md). Hexagon: [leave](../../architecture/hexagons.md#leave).
