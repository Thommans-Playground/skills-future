# Ontology

One name for each concept, and how they relate. The YAML in each file is the record. Everything here is `draft`:
nobody has agreed it yet.

## Context map

```mermaid
flowchart LR
  subgraph Ours["Vacation tracking"]
    L["leave (core)"]
    P["leave-policy (core)"]
    S["staff (supporting)"]
    A["audit (generic)"]
  end
  H["HrLegacySystem"]:::ext
  SO["PortalSignOn"]:::ext
  M["CompanyEmail"]:::ext
  I["InternalSystem"]:::ext
  H -- "employees and changes · anti-corruption layer" --> S
  SO -- "who is signed in · conformist" --> S
  P -- "rules verdict · customer-supplier" --> L
  S -- "employee lookup, employee.changed · customer-supplier" --> L
  A -- "log entries · conformist" --> L
  A -- "log entries · conformist" --> P
  A -- "log entries · conformist" --> S
  L -- "e-mails · anti-corruption layer" --> M
  L -- "leave summary · open host / published language" --> I
  classDef ext stroke-dasharray: 4 3
```

| Upstream | Downstream | Kind | What flows | Where it is translated |
|---|---|---|---|---|
| HrLegacySystem | staff | anti-corruption layer | employees, joiners, leavers, site and manager changes | the HR feed adapter in staff |
| PortalSignOn | staff | conformist | who is signed in | the sign-in adapter in staff |
| leave-policy | leave | customer-supplier | the rules verdict (RuleBreach list), award limits | none: leave-policy publishes the rules check |
| staff | leave | customer-supplier | employee lookup; `employee.changed` | none: staff publishes the lookup and the event |
| audit | leave, leave-policy, staff | conformist | log entries, in audit's shape | none |
| leave | CompanyEmail | anti-corruption layer | approval asks, status news, reminders | the e-mail adapter in leave |
| leave | InternalSystem | open host / published language | LeaveSummary | the summary service adapter in leave |

## Concepts

| Concept | Context | DDD type | Meaning |
|---|---|---|---|
| [LeaveRequest](leave/leave-request.md) | leave | aggregate-root | an employee's ask for one leave type over one period, and its story |
| [LeaveBalance](leave/leave-balance.md) | leave | aggregate-root | how much of one leave type an employee has in one year |
| [BalanceEntry](leave/balance-entry.md) | leave | entity | an HR adjustment or a manager's award |
| [LeavePeriod](leave/leave-period.md) | leave | value-object | first and last day, whole or half |
| [LeaveType](leave/leave-type.md) | leave | value-object | vacation, sick leave or personal time |
| [ManagerDecision](leave/manager-decision.md) | leave | value-object | the approving manager's approve or refuse |
| [Override](leave/override.md) | leave | value-object | letting through a rules refusal, with a reason |
| [LeaveSummary](leave/leave-summary.md) | leave | value-object | what another system is told about an employee's leave |
| [LeaveRequestStatusChanged](leave/leave-request-status-changed.md) | leave | domain-event | a request moved to a new status |
| [CompanyEmail](leave/company-email.md) | leave | external-system | the company e-mail service |
| [InternalSystem](leave/internal-system.md) | leave | external-system | another system that asks for summaries |
| [LeavePolicy](leave-policy/leave-policy.md) | leave-policy | aggregate-root | the company's or a site's leave rules |
| [LeaveRule](leave-policy/leave-rule.md) | leave-policy | entity | one checkable condition, in force from a date |
| [RulesCheck](leave-policy/rules-check.md) | leave-policy | domain-service | judges a request against the rules in force |
| [RuleBreach](leave-policy/rule-breach.md) | leave-policy | value-object | one rule broken, in plain words |
| [Employee](staff/employee.md) | staff | aggregate-root | a member of staff, their employee number, site, approving manager, mark and roles |
| [Site](staff/site.md) | staff | value-object | a company location |
| [EmployeeChanged](staff/employee-changed.md) | staff | domain-event | joined, left, or site or manager changed |
| [HrLegacySystem](staff/hr-legacy-system.md) | staff | external-system | HR's existing systems |
| [PortalSignOn](staff/portal-sign-on.md) | staff | external-system | the portal's single sign-on |
| [ActivityLogEntry](audit/activity-log-entry.md) | audit | aggregate-root | one record of one change |

## Events

| Event | Context that publishes | Consumers | What they do with it | Version | Delivery |
|---|---|---|---|---|---|
| `leave-request.status-changed` | leave | leave's e-mail sender | e-mail the manager (now Pending) or the employee (any other move) | 1 | at least once |
| `employee.changed` | staff | leave | make balances for a joiner; move Pending requests to a new approving manager | 1 | at least once |

- "At least once": each consumer must be safe to run twice, so an e-mail is sent once per event ID.

## Rules

| Rule | Context | Statement |
|---|---|---|
| [RULE-001](leave/RULE-001-enough-balance.md) | leave | refused when it would take the balance below the lowest allowed, counting Pending and Approved requests |
| [RULE-002](leave/RULE-002-no-overlap.md) | leave | refused when it overlaps the employee's own Pending or Approved request |
| [RULE-003](leave/RULE-003-request-window.md) | leave | refused beyond eighteen months ahead or before the previous calendar year |
| [RULE-004](leave/RULE-004-one-approver.md) | leave | only the request's approver decides, once, never their own |
| [RULE-005](leave/RULE-005-override-with-reason.md) | leave | only HR or an administrator overrides a RuleRefused request, with a reason, never their own |
| [RULE-006](leave/RULE-006-award-within-limits.md) | leave | an award stays within the policy's limit, to employees the manager approves for |
| [RULE-007](leave/RULE-007-withdraw-or-cancel.md) | leave | withdraw while Pending; cancel while Approved and before the first day |
| [RULE-008](audit/RULE-008-every-change-logged.md) | audit | every change adds one log entry in the same save; entries never change |
| [RULE-009](leave-policy/RULE-009-rules-in-force-on-submit.md) | leave-policy | a request is judged by the rules in force on the day it is submitted |

## Asked

Nobody could be asked; each answer is the recommendation, assumed.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Agree the four contexts (leave, leave-policy, staff, audit), 21 concepts and 9 rules as proposed? | yes | assumed: yes, all left draft |
| 2026-12-25 | Roles: can one person hold two roles (an HR clerk who is also an employee)? | yes, never acting on their own request | assumed: yes |
| 2026-12-25 | Delegation: can someone approve for an absent manager? | not in the first release | assumed: no; OPEN-008 stays open |
| 2026-12-25 | Can an employee have more than one approving manager? | no: one, from HR's records | assumed: one (0..1); OPEN-001 stays open |
| 2026-12-25 | Is the balance written by each request, or counted from requests? | counted from Pending and Approved requests | assumed: counted, so no save spans two aggregates |
| 2026-12-25 | Is a request the rules refused kept? | yes, as RuleRefused, so it can be overridden and logged | assumed: yes |
| 2026-12-25 | May a rule in force be changed? | no: retire it and add a new one | assumed: no |
| 2026-12-25 | CR-001: is a compliance auditor a concept of its own? | no: a role on Employee, like HR clerk; the request, decision and override already hold what auditors read | assumed: a role on Employee → Employee `roles` (draft) |
| 2026-12-25 | CR-001: a new rule for "auditors only read" or "kept seven years"? | no: the first is the access matrix (NFR-007), the second NFR-014 and the data design | assumed: no new rule |
