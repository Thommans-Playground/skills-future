---
uid: 01a2b007-9bde-7a95-84c5-ca8138af626f
type: note
date: 2026-12-26
with: [customer (railway operator)]
about: The customer asks the traffic management system to take over payroll, paying train crew from hours actually worked
---

# Payroll: the customer's change request

Came in as a document in the inbox, undated, so it is dated the day it was filed. It is kept, unchanged, outside git at
`docs/inbox/filed/2026-12-26-payroll-change-request.md`. It changes the agreed system context, so it runs as
[CR-001](../changes/CR-001-payroll.md).

## As restated

1. **Context.** Today's payroll runs on a machine that is no longer made. If it fails badly, the operator cannot pay
   its staff. Its support contract ends in 18 months. → CTX-013
2. **Ask.** The traffic management system takes over payroll processing for all staff. → REQ-017
3. **Ask.** Train crew pay is worked out from the hours each crew member actually worked, overtime included, instead of
   from paper timesheets. The customer gives as the reason that the system already knows which crews are planned for
   each train. → REQ-018
4. **Rule.** Overtime is paid at 1.5 times the normal rate for hours beyond 8 in a day or beyond 40 in a week. → RULE-016
5. **Context.** About 6,000 staff are paid every two weeks; about 2,500 of them are train crew. → CTX-014
6. **Ask (quality).** Payroll must never get in the way of running the trains safely. → REQ-019
7. **Constraint.** Payroll must be in service in this system before the old machine's support ends, 18 months from now.
   → CTX-013

## To check

Most serious first.

| Point | The words | Why it matters | Kind | Open item |
|---|---|---|---|---|
| The premise is not so | "It already knows which crews are planned for each train" | Nothing recorded holds crews or crew plans: no requirement, concept or use case. A traffic plan lists trains, paths and times (FR-001); the access matrix knows only that a driver is assigned to a train for a journey. | certain gap | OPEN-019 |
| Outside the boundary | "take over payroll processing" | The system's purpose is to plan, route, track and protect trains (context.md). Payroll for all 6,000 staff widens it on purpose. | clash with the context | CR-001 |
| Hours worked are not train hours | "from the hours they actually worked" | A crew member's working day runs from signing on to signing off, longer than the train's running time; how the hours are captured is not said. | gap | OPEN-020 |
| Overtime counted twice? | "after 8 hours in a day or 40 hours in a week" | An hour can be beyond 8 in its day and beyond 40 in its week; whether it is paid 1.5 once, and where a day and a week start for a shift across midnight, is not said. | ambiguous | OPEN-021 |
| What payroll covers | "payroll processing" | Tax, deductions, payments, payslips and legal reports are not said; nor which laws and agreements apply. | gap | OPEN-022 |
| The other 3,500 staff | "about 6,000 staff … 2,500 of them train crew" | Only crew pay is described; how the others are paid is not. | gap | OPEN-023 |
| Taking over | "take over" | What moves from the old machine (staff, rates, year-to-date totals) and whether both run side by side first is not said. | gap | OPEN-024 |
| 18 months against several years | "must be in service before then" | The traffic system takes several years and is delivered in steps (CTX-009); payroll may have to go live before any traffic capability. | risk | OPEN-025 |
| Payroll's own targets | "never get in the way" | NFR-007, NFR-008 and NFR-009 bind every capability, so payroll too: 99.99% and full redundancy may be more than payroll needs. | question | OPEN-026 |

## Impact

- **Linked:** CTX-005 (standards now include payroll law), CTX-006 and principle P5 (buy before build), CTX-009 (several
  years), NFR-007, NFR-008, NFR-009 (every capability, so payroll too).
- **Judged:** the system context's purpose, scope and diagram; the access matrix (new roles); the ontology's context map
  (a new context); the solution architecture, principles, hexagons and interfaces (a new hexagon kept apart from
  traffic); load. No existing use case, criterion, concept or rule changes: payroll keeps to itself (separate ways), so
  traffic records stay as agreed.
- **Not checked:** payroll law and tax for the customer's country, which is not named.

```mermaid
flowchart LR
  I["Payroll in the traffic system"] --> L1["context.md: purpose, scope"]
  I --> L2["NFR-007, NFR-008, NFR-009: every capability"]
  I -. "judged" .-> J1["ontology: new payroll context"]
  I -. "judged" .-> J2["architecture: a hexagon kept apart"]
  I -. "judged" .-> J3["access.md: new roles"]
```

## Follow-through

| Item | Kind | Filed as | Touches | Next | Done so far |
|---|---|---|---|---|---|
| Take over payroll | ask | [REQ-017](../requirements/payroll.md#req-017-take-over-payroll) | context.md, CR-001 | requirements, usecase | FR-025, NFR-013, UC-010 drafted |
| Crew pay from hours worked | ask | [REQ-018](../requirements/payroll.md#req-018-pay-train-crew-for-hours-actually-worked) | CR-001 | requirements, ontology, usecase | FR-023, FR-024, RULE-016, UC-009, UC-010 drafted |
| Never in the way of safe running | ask | [REQ-019](../requirements/system.md#req-019-payroll-never-in-the-way-of-safe-running) | NFR-003, architecture | requirements, architecture | NFR-012 drafted, P6 |
| Old machine, 18 months, scale | context | CTX-013, CTX-014 in [context](../requirements/context.md) | CTX-009 | requirements | drafted |
| Open questions | open item | OPEN-019 to OPEN-028 in [open.md](../project/open.md) | | decide | filed |

## Asked

Nobody could be asked while this was filed; each answer below is the recommended one, assumed.

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | What is the inbox file, and where does it go? | the customer's message: a note, the file to docs/inbox/filed/ | assumed: the customer's message: a note, the file to docs/inbox/filed/ |
| 2026-12-26 | Name it | 2026-12-26-payroll-change-request (undated, so today) | assumed: 2026-12-26-payroll-change-request |
| 2026-12-26 | The speaker's code? | UNK | assumed: UNK |
| 2026-12-26 | The ask is outside the boundary: widen the system on purpose, or decline? | widen it on purpose, with payroll kept apart from traffic | assumed: widen it, payroll kept apart → CR-001 |
