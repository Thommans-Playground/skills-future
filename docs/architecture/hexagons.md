---
uid: 01a2ab10-874a-7020-b5ef-3e92b3c1b659
type: architecture
---

# Hexagons: one per bounded context

One service, an extension of the intranet portal, with a module per context (NFR-004). `leave` is the core;
`people` mirrors HR's systems; `audit` and `notification` are generic modules.

## Context map as ports and adapters

| From | To | Relationship (from the ontology) | Port, owned by | Adapter | Why |
|---|---|---|---|---|---|
| HR legacy systems | people | anti-corruption layer | `people.EmployeeFeed`, people | HR feed adapter | keeps HR's model out of the core |
| leave | people | customer-supplier | `leave.Directory`, leave | in-process call to people | leave reads site, manager, approval need |
| leave | audit | published language | `leave.AuditLog`, leave | in-process call to audit | every change logged in the same transaction |
| leave | notification | published language | `leave.Notifications`, leave | outbox, then the e-mail adapter | request events become e-mails |
| other systems | leave | open host | `leave.LeaveSummaries`, leave | summary web service | read-only, versioned |
| portal | leave | conformist | `leave.Identity`, leave | sign-in adapter | the portal's single sign-on (NFR-002) |

## Shared mechanisms

| Mechanism | Broad (analysis) | How (design) | Lives in | Hexagons | Use cases |
|---|---|---|---|---|---|
| sign-in | every caller is a signed-in person or a known system | the portal's single sign-on, read by the sign-in adapter; no pages outside it (NFR-002) | port `leave.Identity`; adapter sign-in | leave | all |
| who may see what | an employee sees their own leave; their manager sees it without the category of sick leave; HR sees all (RULE-005, NFR-003) | `Visibility.of(viewer, request)` in the core, used by every view and the summary | core policy | leave | UC-002, UC-004, UC-010 |
| rule checks | a request is checked by its category's and site's rules, and a refusal names the rule (FR-002) | `RuleCheck.check(request, balance, rules)` returns a verdict with each failed rule's explanation | core policy | leave | UC-001, UC-005 |
| logging | every change is logged, never changed (FR-010, NFR-005) | the application service writes the entry through `leave.AuditLog` in the same transaction as the change | port `leave.AuditLog`; audit module | leave, audit | all that change data |
| keeping | each aggregate is saved whole | one transaction per aggregate; a request and its balance change together in one unit of work | ports `leave.Requests`, `leave.Balances`, `leave.Rules`; adapter store | leave | all |
| telling people | e-mails follow request events, never lost if mail is down | events written to an outbox in the same transaction; a sender delivers them (FR-008, FR-009) | port `leave.Notifications`; adapters outbox, e-mail | leave, notification | UC-001, UC-002, UC-003, UC-011 |
| the time | dates and waiting times use one clock and the site's working days | `leave.Clock`, fixed in tests; working days from the Site's rules | port `leave.Clock`; core policy | leave | UC-001, UC-011 |
| refusals | a refused action changes nothing and says why | a `Refused(reason)` result; the web shows the reason | core policy, web adapter | leave | all |
| HR data | employees, sites and managers come from HR, translated at the edge | the HR feed adapter maps HR's records to Employee; this system changes only needsApproval and awardLimit | port `people.EmployeeFeed`; adapter HR feed | people | UC-009 |

## leave

**Kind:** core · **Built as:** module `leave` in the portal extension

### Why this hexagon

Requests, balances, categories and their rules change together and are the HR lead's words. One module: one team,
one deployment with the portal (NFR-004).

### Core

| Aggregate root | Saved as one transaction with | Rules it guards (`RULE-`) | Lifecycle |
|---|---|---|---|
| LeaveRequest | its override; the balance change in the same unit of work | RULE-002, RULE-003, RULE-006, RULE-007 | [LeaveRequest](../ontology/leave/leave-request.md#lifecycle) |
| LeaveBalance | its awards | RULE-001, RULE-004 | |
| LeaveCategory | its rules | RULE-005 | |
| Site | its rules | | |

Domain services: RuleCheck (decides a request against its rules and balance), Visibility (who may see what).
Events it publishes: `request.submitted`, `request.decided`, `request.cancelled`, `request.waiting`.

### Ports

| Port | Side | Kind | What it offers or needs | Used by | Why a port (a second adapter, or a test fake) |
|---|---|---|---|---|---|
| `leave.RequestLeave` | driving | call | submit a request | web | the web and tests call it |
| `leave.DecideRequest` | driving | call | approve or refuse a pending request | web | the web and tests call it |
| `leave.ManageMyRequests` | driving | call | withdraw or cancel | web | the web and tests call it |
| `leave.ViewLeave` | driving | call | my requests and balances; my team's pending requests | web | the web and tests call it |
| `leave.OverrideRefusal` | driving | call | override a refusal | web | the web and tests call it |
| `leave.AwardTime` | driving | call | award personal time | web | the web and tests call it |
| `leave.ManageRules` | driving | call | categories, sites and their rules | web | the web and tests call it |
| `leave.ManageBalances` | driving | call | set allowances and correct balances | web | the web and tests call it |
| `leave.LeaveSummaries` | driving | call | one employee's leave summary | summary service | other systems and tests |
| `leave.RunTimers` | driving | call | remind on waiting requests; mark leave taken | timer | a timer in production, a test in tests |
| `leave.Requests` | driven | call | keep and load requests | core | a fake in tests |
| `leave.Balances` | driven | call | keep and load balances | core | a fake in tests |
| `leave.Rules` | driven | call | keep and load categories and sites | core | a fake in tests |
| `leave.Directory` | driven | call | an employee's site, manager and approval need | core | the people module, or a fake |
| `leave.AuditLog` | driven | call | write a log entry | core | the audit module, or a fake |
| `leave.Notifications` | driven | event | publish request events | core | the outbox, or a fake |
| `leave.Clock` | driven | call | the time now | core | a fixed clock in tests |
| `leave.Identity` | driven | call | who is signed in, and their roles | core | a fake in tests |

### Adapters

| Adapter | Implements | Technology | Notes |
|---|---|---|---|
| web | the eight web ports | not chosen | pages in the portal |
| summary service | `LeaveSummaries` | not chosen | versioned, read-only |
| store | `Requests`, `Balances`, `Rules` | not chosen | the existing database (NFR-004) |
| outbox | `Notifications` | in the store | written in the change's transaction |
| sign-in | `Identity` | the portal's single sign-on | |
| timer | `RunTimers` | not chosen | |

## people

**Kind:** supporting · **Built as:** module `people`

Core: Employee (aggregate root). Ports: `people.EmployeeFeed` (driven, call; the HR feed adapter, technology not
chosen), `people.Employees` (driving; answers `leave.Directory`).

## audit and notification

**Kind:** generic · **Built as:** modules `audit` and `notification`

audit: LogEntry, append only (NFR-005). notification: reads the outbox and sends e-mail through the existing mail
server (adapter e-mail, technology not chosen).

## Choices still open

| Adapter | Hexagon | What must be chosen | Waits for | Decision |
|---|---|---|---|---|
| web, summary service | leave | the portal's language and framework | IT naming the existing middleware (OPEN-007) | /vbench:adr, not started |
| store | leave | the existing database | OPEN-007 | /vbench:adr, not started |
| HR feed | people | how HR's systems are read: file, database view or service | OPEN-007, OPEN-004 | /vbench:adr, not started |
| e-mail | notification | the mail server and how to reach it | OPEN-007 | /vbench:adr, not started |
| timer | leave | what calls `RunTimers` | the web choice | /vbench:adr, not started |
