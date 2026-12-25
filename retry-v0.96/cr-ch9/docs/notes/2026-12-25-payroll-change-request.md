---
uid: 01a2add0-f4ec-71c9-84c8-06080ad9f921
type: note
date: 2026-12-25
with: [customer (change request in docs/inbox)]
about: The customer asks the traffic management system to take over payroll, with train crew paid from hours actually worked
---

# Payroll change request

- **Source:** a change request message from the customer, received in `docs/inbox/` on 2026-12-25 and moved to
  `docs/inbox/filed/` (out of git). Author: not named. Date: not given, so today's date is used.

## As restated

- **Take over payroll processing** for all staff (about 6,000, paid every two weeks), because the machine payroll runs
  on is no longer manufactured and its failure would stop staff being paid. → REQ-014, CTX-014, CTX-015
- **Pay train crew from the hours they actually worked**, overtime included, rather than from paper timesheets (about
  2,500 of the 6,000 are train crew). The customer says the system already knows which crews are planned for each
  train. → REQ-015
- **Overtime** is paid at 1.5 times the normal rate after 8 hours in a day or 40 hours in a week. → REQ-015, RULE-016
- **Payroll must never get in the way of running the trains safely.** → NFR-019
- **In service within 18 months**, when the old machine's support contract ends. → CTX-015

## To check

- **A premise that does not hold.** The system does not know which crews are planned for each train: crew rostering is
  out of scope ([context](../requirements/context.md)), and no requirement, concept or table holds a crew. The only
  person tied to a train is the train engineer, through the cab sign-on (access.md). Hours actually worked need a
  record of each crew member's time on duty, which is new. → OPEN-020
- **Outside the boundary.** Payroll for every member of staff is not traffic management. Taking it in widens the
  system on purpose; the alternative is an off-the-shelf payroll fed with crew hours from this system (CTX-010 asks for
  off-the-shelf parts as far as possible). → OPEN-019
- **Overtime rule is ambiguous:** whether an hour over 8 in a day also counts toward the 40, which day a duty crossing
  midnight belongs to, when the week starts, and whether other premiums apply. → OPEN-021
- **Most staff are not train crew** (about 3,500): the request does not say how their pay is worked out. → OPEN-022
- **Payroll is more than hours:** deductions, tax and other returns, payslips and payment through a bank are not
  mentioned, and law sets them. → OPEN-023
- **The date against the plan:** the system is designed only, nothing is built, and it is delivered over several years
  (CTX-013); payroll is in no release of the [product plan](../product/plan.md). → OPEN-024
- **Pay is personal data** (CTX-008: security 3, obligations 3). → OPEN-025
- **System-wide qualities** (NFR-010 99.99%, NFR-011 no single failure removes a capability) would apply to payroll
  as a new capability. → OPEN-026
- **Cut-over** from the old machine (staff records, year-to-date figures, parallel runs) is not mentioned. → OPEN-027

## Impact

Changes agreed records, so it runs as [CR-001](../changes/CR-001-payroll.md), size XXL. Linked (by `trace.py`):
FR-043 and NFR-008 (what is backed up and restored) and, below them, UC-014 with AC-014-06 and AC-014-10 and its
approved plan. Judged: the system context (purpose, boundary, actors, external systems), who may do what, the ontology
(a new payroll context; Backup), the architecture (a new hexagon in a new zone; a read of `tracking.Positions`), the
use case overview and the build order. Not checked: the product pages (strategy, plan), which `/vbench:product-plan`
owns; no code exists.

```mermaid
flowchart LR
  P["Payroll in the system"] --> C["CTX: boundary, actors"]
  P --> B["FR-043, NFR-008: backup"] --> U["UC-014, AC-014-06, AC-014-10, plan"]
  P -. "judged" .-> O["new payroll context"]
  P -. "judged" .-> T["tracking.Positions read"]
  P -. "judged" .-> S["NFR-009 to NFR-011: safety, availability"]
```

## Follow-through

| Item | Kind | Filed as | Touches | Next | Done so far |
|---|---|---|---|---|---|
| Take over payroll | ask, change | [REQ-014](../requirements/payroll.md), [CR-001](../changes/CR-001-payroll.md) | context, FR-043, NFR-008, UC-014 | requirements, ontology, architecture, usecase | capture 2026-12-25; drafted under CR-001 |
| Pay crew from hours worked | ask | [REQ-015](../requirements/payroll.md) | context (crew rostering) | requirements, ontology, usecase | capture 2026-12-25; drafted under CR-001 |
| Overtime rule | ask | RULE-016 | REQ-015 | ontology | capture 2026-12-25; drafted under CR-001 |
| Never get in the way of safety | ask | NFR-019 | NFR-009 | requirements, architecture | capture 2026-12-25; drafted under CR-001 |
| In service in 18 months | context | CTX-015 | product plan | product-plan | capture 2026-12-25 |
| Payroll in or beside the system | open item | [OPEN-019](../project/open.md) | CR-001 | decide | capture 2026-12-25 |
| Crews are not known | open item | [OPEN-020](../project/open.md) | REQ-015 | decide | capture 2026-12-25 |
| Overtime detail | open item | [OPEN-021](../project/open.md) | RULE-016 | decide | capture 2026-12-25 |
| Pay of other staff | open item | [OPEN-022](../project/open.md) | REQ-014 | decide | capture 2026-12-25 |
| Deductions, returns, bank | open item | [OPEN-023](../project/open.md) | REQ-014 | decide | capture 2026-12-25 |
| The date against the plan | open item | [OPEN-024](../project/open.md) | CTX-015 | decide | capture 2026-12-25 |
| Personal data | open item | [OPEN-025](../project/open.md) | NFR-021 | decide | capture 2026-12-25 |
| Availability for payroll | open item | [OPEN-026](../project/open.md) | NFR-010, NFR-011 | decide | capture 2026-12-25 |
| Cut-over | open item | [OPEN-027](../project/open.md) | NFR-022 | decide | capture 2026-12-25 |
