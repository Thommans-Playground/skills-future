---
uid: 01a2abc7-9860-7ffc-b6d5-2b9f32fa9ca8
type: note
date: 2026-12-25
with: [HR lead, IT lead]
about: The brief for an intranet web application where employees and managers manage leave
---

# Vacation tracking brief

The HR and IT leads' brief, filed from `docs/inbox/` on 2026-12-25 (the brief carries no date of its own, so today's
date is used). The original is kept, unchanged and out of git, in `docs/inbox/filed/2026-12-25-vacation-tracking-brief.md`.

## As restated

Background (context, not an ask): staff split their time across several projects and report to several project
managers, so managers see less of them and lose track of their leave. Today every leave request is approved by the
employee's immediate manager and then checked by an HR clerk, which can take days.

1. **Ask.** Each employee manages their own vacation, sick leave and personal time off in a web application, without
   having to know the company's or their local site's leave policy. → [REQ-001](../requirements/leave-requests.md#req-001-manage-my-own-leave)
2. **Ask.** Each leave request is checked by rules that can be changed (flexible, rules-based), instead of by an HR
   clerk. HR leaves the request chain. → [REQ-002](../requirements/leave-requests.md#req-002-rules-check-each-request)
3. **Ask.** A leave request needs at most one manual approval, by the employee's immediate manager. Manager approval
   is optional, and some senior staff need none. → [REQ-003](../requirements/leave-requests.md#req-003-at-most-one-manual-approval)
4. **Ask.** People can see requests back to the start of the previous calendar year, and can request leave up to a
   year and a half ahead. → [REQ-004](../requirements/leave-requests.md#req-004-how-far-back-and-ahead)
5. **Ask.** E-mail asks a manager for approval, and tells the employee when a request's status changes.
   → [REQ-005](../requirements/leave-requests.md#req-005-e-mail-on-approval-and-status-change)
6. **Ask.** HR still enters and updates employees' leave data. → [REQ-006](../requirements/leave-administration.md#req-006-hr-keeps-leave-data)
7. **Ask.** HR and system administrators can override anything the rules refuse, and each override is logged.
   → [REQ-007](../requirements/leave-administration.md#req-007-override-a-rule-refusal)
8. **Ask.** Managers can award personal leave time directly, within limits the system sets.
   → [REQ-008](../requirements/leave-administration.md#req-008-award-personal-leave)
9. **Ask.** An activity log records every transaction. → [REQ-009](../requirements/leave-administration.md#req-009-activity-log)
10. **Ask.** A web service lets other internal systems ask for any employee's leave summary.
    → [REQ-010](../requirements/hr-integration.md#req-010-leave-summary-for-other-systems)
11. **Ask.** The application reads employee information, and changes to it, from HR's legacy systems.
    → [REQ-011](../requirements/hr-integration.md#req-011-employee-data-from-hr-legacy-systems)
12. **Ask.** The overriding goal: it must be easy to use. → [REQ-012](../requirements/leave-requests.md#req-012-easy-to-use)
13. **Context (constraint).** It is part of the existing intranet portal, signs people in through the portal's single
    sign-on, and runs on the existing hardware and middleware. Kept here for `/vbench:requirements` to record as
    system context facts.

## To check

What the check of the brief found, most serious first. Nobody could be asked, so each is an open item.

| Found | The words | Why it matters | Settles it | Open item |
|---|---|---|---|---|
| Possible contradiction | "report to several project managers" and "at most one manual approval, by the immediate manager" | With several managers, which one is "immediate" decides who gets the approval e-mail | Who is an employee's approving manager | [OPEN-001](../project/open.md) |
| Vague | "manager approval, optional" and "some senior staff need none" | Optional for whom, and set by whom, decides who can skip approval | Who decides, and per person, role or leave type | [OPEN-002](../project/open.md) |
| Possible contradiction | "HR still enters and updates employees' leave data" and "reads employee information and changes from HR's legacy systems" | If both change the same data, one will overwrite the other | Which data HR keys in and which comes from the legacy systems | [OPEN-003](../project/open.md) |
| Vague | "within limits the system sets" | Nobody can build or test an award limit without a number or a rule | The limits on awarded personal leave | [OPEN-004](../project/open.md) |
| Loose end | "sick leave" is managed "on their own", like vacation | Sick leave is usually recorded after it happens, not asked for ahead | Whether sick leave is requested ahead, recorded after, or both | [OPEN-005](../project/open.md) |
| Loose end | e-mail "to ask a manager for approval" | Nothing says what happens when the manager does not answer | Reminder, escalation, or nothing | [OPEN-006](../project/open.md) |
| Loose end | "a flexible, rules-based check" | Nobody is named to keep the rules, and site policies differ | Who changes the rules, and when a change takes effect | [OPEN-007](../project/open.md) |
| Loose end | one approver, the immediate manager | Nothing says who approves when that manager is away | Whether someone may approve for an absent manager | [OPEN-008](../project/open.md) |
| Vague | "any employee's leave summary" for "other internal systems" | Sick leave is sensitive; "any" to "any system" is wide | Which systems may ask, and what the summary shows | [OPEN-009](../project/open.md) |
| Loose end | "see requests back to the previous calendar year" | Says what people see, not how long records and the log are kept | How long leave records and the activity log are kept | [OPEN-010](../project/open.md) |

## Impact

Nothing to compare with: the project had no requirements, use cases, ontology or decisions. Not checked: the
company's leave policies, the legacy HR systems and the portal, none of which are in the repository.

## Follow-through

| Item | Kind | Filed as | Touches | Next | Done so far |
|---|---|---|---|---|---|
| 1 Manage my own leave | ask | REQ-001 | nothing found | approval of the requirements, use cases and plans, then build | capture 2026-12-25; product-discover, product-plan, requirements, ontology, architecture, usecase (UC-001 to UC-012), build-plan 2026-12-25 |
| 2 Rules check each request | ask | REQ-002 | nothing found | approval of the requirements, use cases and plans, then build | capture 2026-12-25; product-discover, product-plan, requirements, ontology, architecture, usecase (UC-001 to UC-012), build-plan 2026-12-25 |
| 3 At most one manual approval | ask | REQ-003 | nothing found | approval of the requirements, use cases and plans, then build | capture 2026-12-25; product-discover, product-plan, requirements, ontology, architecture, usecase (UC-001 to UC-012), build-plan 2026-12-25 |
| 4 How far back and ahead | ask | REQ-004 | nothing found | approval of the requirements, use cases and plans, then build | capture 2026-12-25; product-discover, product-plan, requirements, ontology, architecture, usecase (UC-001 to UC-012), build-plan 2026-12-25 |
| 5 E-mail on approval and status change | ask | REQ-005 | nothing found | approval of the requirements, use cases and plans, then build | capture 2026-12-25; product-discover, product-plan, requirements, ontology, architecture, usecase (UC-001 to UC-012), build-plan 2026-12-25 |
| 6 HR keeps leave data | ask | REQ-006 | nothing found | approval of the requirements, use cases and plans, then build | capture 2026-12-25; product-discover, product-plan, requirements, ontology, architecture, usecase (UC-001 to UC-012), build-plan 2026-12-25 |
| 7 Override a rule refusal | ask | REQ-007 | nothing found | approval of the requirements, use cases and plans, then build | capture 2026-12-25; product-discover, product-plan, requirements, ontology, architecture, usecase (UC-001 to UC-012), build-plan 2026-12-25 |
| 8 Award personal leave | ask | REQ-008 | nothing found | approval of the requirements, use cases and plans, then build | capture 2026-12-25; product-discover, product-plan, requirements, ontology, architecture, usecase (UC-001 to UC-012), build-plan 2026-12-25 |
| 9 Activity log | ask | REQ-009 | nothing found | approval of the requirements, use cases and plans, then build | capture 2026-12-25; product-discover, product-plan, requirements, ontology, architecture, usecase (UC-001 to UC-012), build-plan 2026-12-25 |
| 10 Leave summary for other systems | ask | REQ-010 | nothing found | approval of the requirements, use cases and plans, then build | capture 2026-12-25; product-discover, product-plan, requirements, ontology, architecture, usecase (UC-001 to UC-012), build-plan 2026-12-25 |
| 11 Employee data from HR legacy systems | ask | REQ-011 | nothing found | approval of the requirements, use cases and plans, then build | capture 2026-12-25; product-discover, product-plan, requirements, ontology, architecture, usecase (UC-001 to UC-012), build-plan 2026-12-25 |
| 12 Easy to use | ask | REQ-012 | nothing found | approval of the requirements, use cases and plans, then build | capture 2026-12-25; product-discover, product-plan, requirements, ontology, architecture, usecase (UC-001 to UC-012), build-plan 2026-12-25 |
| 13 Portal, single sign-on, existing hardware | context | this note | nothing found | done | capture 2026-12-25; requirements (CTX-006 to CTX-008) 2026-12-25 |
| OPEN-001 to OPEN-010 | open item | [open.md](../project/open.md) | nothing found | decide | capture 2026-12-25 |

## Asked

Nobody could be asked while this was filed, so each answer below is the recommendation, assumed.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Depth for this input (no requirements yet): S, M or L? | L | assumed: L |
| 2026-12-25 | What is the brief, and where is it filed? | a message, as this note; the file to docs/inbox/filed/ | assumed: a message, as this note; the file to docs/inbox/filed/ |
| 2026-12-25 | New capability files: leave requests, leave administration, HR integration? | yes | assumed: yes |
| 2026-12-25 | File the ten gaps found as open items? | yes | assumed: yes |
| 2026-12-25 | product-discover: look outside with a web search? | no | assumed: no (no web searches are approved) |
| 2026-12-25 | product-discover: which pain sounds most like yours? | waiting days for a two-step answer | assumed: waiting days for a two-step answer; unconfirmed |
| 2026-12-25 | product-discover: which How might we question to take forward? | know within a day, no manual policy check | assumed: know within a day, no manual policy check |
| 2026-12-25 | product-market at depth L? | skip | assumed: skip, because no web searches are approved; market.md not written |
| 2026-12-25 | product-plan: first slice = employee data, ask for vacation with one rule, manager decides by e-mail, see my requests, log? | yes | assumed: yes |
| 2026-12-25 | product-plan: priorities as proposed (Must: REQ-001 to 006, 009, 011, 012, withdraw or cancel; Should: 007, 008, 010; Could: reminders; Won't: mobile app)? | yes | assumed: yes |
| 2026-12-25 | architecture: four hexagons as modules of one service, ten shared mechanisms, data, API, interfaces and principles as proposed? | yes | assumed: yes, all left draft |
| 2026-12-25 | architecture: record each adapter still open as a decision with /vbench:adr now? | later, once OPEN-013 says what the middleware offers | assumed: later |
