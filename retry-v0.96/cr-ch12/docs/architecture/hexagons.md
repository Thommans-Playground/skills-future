---
uid: 01a2abd3-8fef-7091-9f19-0955d7c2b809
type: architecture
updated: 2026-12-25
status: draft
---

# Hexagons: one per bounded context

Each of the four contexts in the [ontology](../ontology/README.md) is a hexagon: a core with its rules, the ports the
core owns, and the adapters at its edge. All four are modules of one service, `vacation-tracking`, inside the
intranet portal (CTX-006, CTX-008): a modular monolith, because one small team builds it, the contexts are released
together, and the existing hardware gives one place to run it. Splitting a context out later means turning its
in-process ports into remote calls, nothing more.

```mermaid
flowchart LR
  subgraph SVC["vacation-tracking (one service)"]
    L["leave (core)"]
    P["leave-policy (core)"]
    S["staff (supporting)"]
    A["audit (generic)"]
  end
  P -- "leave.RulesCheck" --> L
  S -- "leave.StaffDirectory" --> L
  L -- "audit.ActivityLog" --> A
  P -- "audit.ActivityLog" --> A
  S -- "audit.ActivityLog" --> A
```

## Context map as ports and adapters

| From | To | Relationship (from the ontology) | Port, owned by | Adapter | Why |
|---|---|---|---|---|---|
| leave | leave-policy | customer-supplier | `leave.RulesCheck`, leave (call) | in-process call to `policy.CheckRequest` | leave needs a verdict; leave-policy owns the rules |
| leave | staff | customer-supplier | `leave.StaffDirectory`, leave (call) | in-process call to `staff.FindEmployee` | leave needs site, approver and mark; staff owns them |
| staff | leave | customer-supplier | `staff.EmployeeChanged`, staff (event) | in-process outbox dispatch to `leave.OnEmployeeChanged` | staff need not know who reacts |
| leave, leave-policy, staff | audit | conformist | `audit.ActivityLog` (call), declared once in audit | in-process call, same transaction | every context logs in audit's shape |
| staff | HrLegacySystem | anti-corruption layer | `staff.HrFeed`, staff (call) | HR feed adapter | legacy field names stop at the edge |
| staff | PortalSignOn | conformist | `staff.SignedInUser`, staff (call) | portal sign-on adapter | the portal's session is taken as it is |
| leave | CompanyEmail | anti-corruption layer | `leave.Mailer`, leave (call) | e-mail adapter over the middleware | the middleware's format stays at the edge |
| InternalSystem | leave | open host / published language | `leave.GiveLeaveSummary`, leave (call) | summary REST adapter | one documented contract for every system |

## Shared mechanisms

Decided once for the whole system (Booch's mechanisms); a use case cites one rather than deciding it again.

| Mechanism | Broad (analysis) | How (design) | Lives in | Hexagons | Use cases |
|---|---|---|---|---|---|
| keeping | each aggregate is saved whole, in one transaction, and survives a restart | one repository port per aggregate root; relational database (not chosen: Choices still open) | ports `leave.LeaveRequests`, `leave.LeaveBalances`, `policy.LeavePolicies`, `staff.Employees`; adapter `db` | all | UC-001 to UC-013 |
| sign-in | the person acting is known from the portal's session; no session, no action | `staff.SignedInUser.current()` gives an `Actor` (employee ID and roles); protocol not chosen | port `staff.SignedInUser`, adapter `portal-sso` | staff; used by every driving adapter | UC-001 to UC-008, UC-012, UC-013 |
| who may do what | each action is allowed by the access matrix, never on one's own request (RULE-004, RULE-005, NFR-007) | `AccessPolicy.allows(actor, action, record)`, a core policy in each hexagon reading [access.md](../requirements/access.md) | core policy | leave, leave-policy, staff, audit | UC-001 to UC-008, UC-010, UC-012, UC-013 |
| refusals | a refused action changes nothing, says why in plain words, and is logged | a `Refused(code, message)` result from the core; the web adapter maps each code to Problem Details, as the [API page](api/vacation-tracking.md) lists | core policy, web adapter | all | UC-001 to UC-008, UC-010, UC-012, UC-013 |
| history | every change adds one activity log entry in the same transaction (RULE-008) | each application service calls `audit.ActivityLog.append(entry)` inside its transaction | port `audit.ActivityLog`, adapter `db` | all | UC-001 to UC-009 |
| sending | e-mail follows a status change, and is never lost or sent twice | the core records `leave-request.status-changed` in an outbox table in the same transaction; a dispatcher hands it to `leave.Mailer`, once per event ID (Transactional Outbox, Idempotent Consumer) | port `leave.Mailer`, outbox in adapter `db`, adapter `email` | leave | UC-001, UC-002, UC-003, UC-005, UC-009, UC-011 |
| the time | "today", working days and the clock come from one place, testable | `Clock.today()`, `Clock.now()`; working days per site from the LeavePolicy | port `leave.Clock` (and the same in policy) | leave, leave-policy | UC-001, UC-003, UC-004, UC-007, UC-009, UC-011 |
| two edits at once | two saves of one record never lose each other; two submits of one employee never spend the same days | a `version` column on every root, checked on save (optimistic lock); submit, cancel and override hold a per-employee lock for the check and the save | core policy, adapter `db` | leave, leave-policy | UC-001 to UC-009, UC-011 |
| timers | work started by the clock runs once per due time, even after a restart | a scheduler driving adapter calls a driving port; each job is idempotent by (job, due date) | adapter `scheduler` | leave, leave-policy, staff | UC-007, UC-009, UC-011 |
| IDs | a record has its ID before it is saved | UUID v7 made by the core | core policy | all | UC-001 to UC-012 |

## leave

**Kind:** core · **Built as:** module `leave` in `vacation-tracking`

### Why this hexagon

A request, its decision, override and status change together, and the balance it draws on is read in the same check
([context page](../ontology/leave/README.md)). HR time-off products draw the same line (unverified). A module, not a
service: it is released with the rest, and its only heavy partner, leave-policy, is called on every submit.

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| LeaveRequest | its ManagerDecision, Override and RuleBreach copies; its log entry and outbox row | RULE-001, RULE-002, RULE-003, RULE-004, RULE-005, RULE-007 | [LeaveRequest](../ontology/leave/leave-request.md#lifecycle) |
| LeaveBalance | its BalanceEntry rows; its log entry | RULE-006 | none |

Domain services: `BalanceCalculator` (entitlement from the policy, plus entries, less Pending and Approved requests).
Events it publishes: `leave-request.status-changed`.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `leave.RequestLeave` | driving | call | submit a request and get the verdict | web | web and tests |
| `leave.DecideRequest` | driving | call | list waiting requests; approve or refuse one | web (including the e-mail link) | web and tests |
| `leave.TakeBackRequest` | driving | call | withdraw or cancel one's own request | web | web and tests |
| `leave.SeeMyLeave` | driving | call | one's requests and balances | web | web and tests |
| `leave.OverrideRefusal` | driving | call | override a RuleRefused request | web | web and tests |
| `leave.AwardPersonalTime` | driving | call | award personal time | web | web and tests |
| `leave.AdjustLeaveData` | driving | call | adjust a balance; set the no-approval mark (passed to staff) | web | web and tests |
| `leave.GiveLeaveSummary` | driving | call | an employee's LeaveSummary | summary REST adapter | the published contract, and tests |
| `leave.ReviewLeave` | driving | call | find and show any leave request, with its decision and override, for a compliance auditor; read only | web | web and tests |
| `leave.RemindApprovers` | driving | call | send due reminders | scheduler | scheduler and tests |
| `leave.OnEmployeeChanged` | driving | event | react to `employee.changed` | staff's outbox dispatcher | staff does not call leave |
| `leave.LeaveRequests` | driven | call | find, save and query requests | core | a fake in tests; the database |
| `leave.LeaveBalances` | driven | call | find and save balances | core | a fake in tests; the database |
| `leave.RulesCheck` | driven | call | judge a request (from leave-policy) | core | a fake in tests; leave-policy |
| `leave.StaffDirectory` | driven | call | an employee's site, approver, mark, roles and e-mail; their name and employee number; employees found by employee number, name or site, leavers included (from staff) | core | a fake in tests; staff |
| `leave.Mailer` | driven | call | hand an e-mail to the company e-mail service | outbox dispatcher | a fake in tests; the middleware |
| `leave.Clock` | driven | call | today and now | core | a fixed clock in tests |
| `audit.ActivityLog` | driven | call | append an entry (declared in audit) | core | a fake in tests; the database |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| `web` | the driving call ports | not chosen (Choices still open) | a page inside the portal; the auditors' leave review page calls only `leave.ReviewLeave` |
| `summary-api` | `leave.GiveLeaveSummary` | REST over HTTPS, JSON; framework not chosen | service credential per InternalSystem |
| `scheduler` | `leave.RemindApprovers` | not chosen | daily, working days |
| `db` | `leave.LeaveRequests`, `leave.LeaveBalances`, outbox | not chosen | one transaction per aggregate, plus its log entry and outbox row |
| `email` | `leave.Mailer` | not chosen: the existing middleware | |
| `policy-call` | `leave.RulesCheck` | in process | calls `policy.CheckRequest` |
| `staff-call` | `leave.StaffDirectory` | in process | calls `staff.FindEmployee` |

## leave-policy

**Kind:** core · **Built as:** module `policy` in `vacation-tracking`

### Why this hexagon

Rules change on HR's schedule and must be testable alone, by replaying past requests
([context page](../ontology/leave-policy/README.md)). DMN and Rules as Code keep rules apart from cases (unverified).
A module: it is called in process on every submit, within the 2-second budget (NFR-002).

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| LeavePolicy | its LeaveRule rows; its log entry | RULE-009 | [LeaveRule](../ontology/leave-policy/leave-rule.md#lifecycle) |

Domain services: `RulesCheck`. Events it publishes: none.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `policy.CheckRequest` | driving | call | the RuleBreach list for a request, as of a date | leave | leave and tests |
| `policy.MaintainRules` | driving | call | list, add, change and retire rules | web | web and tests |
| `policy.ActivateRules` | driving | call | move Scheduled rules whose date has come to InForce | scheduler | scheduler and tests |
| `policy.LeavePolicies` | driven | call | find and save policies | core | a fake in tests; the database |
| `policy.Clock` | driven | call | today | core | a fixed clock in tests |
| `audit.ActivityLog` | driven | call | append an entry | core | a fake in tests |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| `web` | `policy.MaintainRules` | not chosen | HR pages |
| `scheduler` | `policy.ActivateRules` | not chosen | daily at 00:05 |
| `db` | `policy.LeavePolicies` | not chosen | |

## staff

**Kind:** supporting · **Built as:** module `staff` in `vacation-tracking`

### Why this hexagon

HR's model of a person is translated once, here, so the core never sees legacy fields
([context page](../ontology/staff/README.md)). A module: it is small and read on every request.

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| Employee | its roles and mark; its log entry and outbox row | RULE-004 (who approves), RULE-008 | [Employee](../ontology/staff/employee.md#lifecycle) |

Domain services: none. Events it publishes: `employee.changed`.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `staff.FindEmployee` | driving | call | an employee's site, approver, mark, roles, e-mail, status, name and employee number; employees by employee number, name or site, leavers included | leave, policy | other modules and tests |
| `staff.ImportEmployeeChanges` | driving | call | take in one night's changes from the HR feed | scheduler | scheduler and tests |
| `staff.SetApprovalMark` | driving | call | set or remove the no-approval mark | leave's `AdjustLeaveData` | one caller and tests |
| `staff.EmployeeChanged` | driving | event | `employee.changed`, to leave | leave | others react without calling back |
| `staff.HrFeed` | driven | call | read the changes since the last run | core | a fake in tests; the legacy systems |
| `staff.SignedInUser` | driven | call | who is signed in | every driving adapter | a fake in tests; the portal |
| `staff.Employees` | driven | call | find and save employees | core | a fake in tests; the database |
| `staff.Alerts` | driven | call | alert the system administrator | core | a fake in tests; the alert channel |
| `audit.ActivityLog` | driven | call | append an entry | core | a fake in tests |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| `hr-feed` | `staff.HrFeed` | not chosen: depends on the legacy systems | translates legacy records (anti-corruption layer) |
| `portal-sso` | `staff.SignedInUser` | not chosen: the portal's protocol | |
| `alerts` | `staff.Alerts` | not chosen: the operations team's alert channel | |
| `scheduler` | `staff.ImportEmployeeChanges` | not chosen | nightly, done by 07:00 (NFR-004) |
| `db` | `staff.Employees`, outbox | not chosen | |

## audit

**Kind:** generic · **Built as:** module `audit` in `vacation-tracking`

### Why this hexagon

Every context logs the same way and only HR and administrators read it ([context page](../ontology/audit/README.md)).

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| ActivityLogEntry | the change it records, in the caller's transaction | RULE-008 | none |

Domain services: none. Events it publishes: none.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `audit.ActivityLog` | driving | call | append an entry | leave, policy, staff | three callers and tests |
| `audit.SearchLog` | driving | call | find entries by employee, request and dates | web | web and tests |
| `audit.LogEntries` | driven | call | append and query entries; no update, no delete | core | a fake in tests; the database |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| `web` | `audit.SearchLog` | not chosen | HR and administrator page |
| `db` | `audit.LogEntries` | not chosen | the database user has insert and select only (NFR-008) |

## Choices still open

Each waits for what the existing infrastructure offers (CTX-008, OPEN-013). `/vbench:adr` was offered for each and
not started (assumed answer: later). Build plans stop before these adapters.

| Adapter | Hexagon | What must be chosen | Waits for | Decision |
|---|---|---|---|---|
| `db` | all | the relational database, from the existing middleware | OPEN-013 | /vbench:adr, not started |
| `web` | leave, policy, audit | the web framework and how a page sits in the portal | OPEN-013 | /vbench:adr, not started |
| `portal-sso` | staff | the portal's single sign-on protocol | OPEN-013 | /vbench:adr, not started |
| `hr-feed` | staff | how the legacy systems give changes: file, database view or service | OPEN-003, OPEN-013 | /vbench:adr, not started |
| `email` | leave | the middleware's way to send e-mail | OPEN-013 | /vbench:adr, not started |
| `alerts` | staff | the operations team's alert channel | OPEN-013 | /vbench:adr, not started |
| `scheduler` | leave, policy, staff | the job runner on the existing hardware | OPEN-013 | /vbench:adr, not started |
| `summary-api` | leave | the service credential scheme for internal systems | OPEN-009, OPEN-013 | /vbench:adr, not started |
