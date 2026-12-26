---
id: CR-001
uid: 01a2b007-9be4-72c5-ab59-fdfa08c1e318
type: change-request
title: Take over payroll, paying train crew from hours actually worked, kept apart from traffic
status: assessed
changes: [docs/requirements/context.md, docs/requirements/access.md, docs/architecture/overview.md, docs/architecture/principles.md, docs/architecture/hexagons.md, docs/architecture/interfaces.md, CTX-013, CTX-014, FR-023, FR-024, FR-025, NFR-012, NFR-013, RULE-016, RULE-017, UC-009, UC-010]
work_item:
usecases: [UC-009, UC-010]
size: XXL
computed_size: XS
depth: L
decision:
requested_by: customer (railway operator)
date: 2026-12-26
---

# CR-001: Take over payroll, paying train crew from hours actually worked, kept apart from traffic

## What changes

Agreed records that change:

- [System context](../requirements/context.md): purpose and scope say plan, route, track and protect trains; they will
  also say pay the operator's staff, with payroll outside the traffic capabilities. The diagram gains a payroll officer
  and train crew members. New facts CTX-013 (the old machine, in service within 18 months) and CTX-014 (about 6,000
  staff every two weeks, about 2,500 train crew).
- [Access matrix](../requirements/access.md): four roles today; it gains payroll officer and train crew member, and
  rows for recording a work spell and running payroll. Traffic roles see no pay.
- [Solution architecture](../architecture/overview.md): six hexagons; it will say six traffic hexagons and a payroll
  hexagon in its own zone, with no path to the traffic services or the broker.
- [Design principles](../architecture/principles.md): gains P6, payroll stands apart from traffic (NFR-012, CTX-013).
- [Hexagons](../architecture/hexagons.md): gains the payroll hexagon, its rows in Shared mechanisms, and two Choices
  still open (build or buy the payroll engine; payroll's own computers).
- [Interfaces](../architecture/interfaces.md): gains the payroll console's way in, through its own gateway.

Records the change adds, all draft:

- [Crew time and payroll](../requirements/payroll.md): REQ-017, REQ-018, FR-023 (record each work spell), FR-024
  (crew pay from hours worked, with overtime), FR-025 (a pay run every two weeks for every staff member), NFR-013 (a pay
  run's time, assumed).
- [System-wide](../requirements/system.md): REQ-019 and NFR-012, payroll never stops, slows or changes a traffic
  function.
- Ontology: a new context `payroll` (StaffMember, WorkSpell, PayPeriod, PayRun, PayLine), RULE-016 (overtime) and
  RULE-017 (one pay run per period, each person once).
- Use cases UC-009 Record work spell and UC-010 Run payroll; architecture pages `api/payroll-service.md` and
  `data/payroll.md`.

## Why

The customer's [change request](../notes/2026-12-26-payroll-change-request.md) (IN-UNK-018): today's payroll runs on a
machine no longer made, whose support ends in 18 months; if it fails badly nobody is paid. The customer wants crew pay
from hours actually worked rather than paper timesheets, and payroll must never get in the way of running the trains
safely.

## Impact

From `trace.py CTX-001 CTX-005 CTX-006 CTX-009 NFR-003 NFR-007 NFR-008 NFR-009` and reading the records.

- **The premise does not hold.** The request says the system already knows which crews are planned for each train. No
  record holds crews: the traffic plan lists trains, paths and times (FR-001, TrafficPlan), and the access matrix only
  knows that a driver is assigned to a train for a journey. Paying from hours worked does not need a crew plan, so none
  is added; whether one is wanted is OPEN-019.
- **Traffic records stay as agreed.** Payroll shares no word, rule, event or table with the six traffic contexts: its
  context map edge is separate ways. So no use case (UC-001 to UC-008), criterion, concept, rule, data or API page of
  theirs changes, and no build plan changes. Putting crews into the traffic plan (TrafficPlan, FR-001, UC-002 and its
  plan) was turned down: it would tie pay to the safety-relevant routing context, against REQ-019.
- **Needs a new check:** NFR-003 (fail-safe) still holds; NFR-012 adds the check that stopping or overloading payroll
  leaves NFR-009 and NFR-011 met.
- **Bound without a change:** NFR-007, NFR-008 and NFR-009 say every capability, so they now bind payroll: 99.99%,
  full redundancy, 1 s answers. Whether payroll needs that is the customer's call (OPEN-026); until then they stand.
- **Constraints read again:** CTX-005 (standards) now includes payroll law and tax (OPEN-022). CTX-006 and P5 (buy
  before build) point to a payroll package fed by this system: a choice left open (OPEN-028). CTX-009 (several years,
  in steps) clashes with CTX-013 (18 months): payroll must be buildable and deployable on its own (OPEN-025), which the
  separation gives.
- **Concepts by their words:** none of the traffic concepts names crew, staff, hours or pay. `needs:` of the touched use
  cases: UC-009 and UC-010 are new; UC-010 needs UC-009; nothing in waves 1 to 3 moves.
- **Load:** a pay run for about 6,000 staff every two weeks, and about 2,500 crew signing on and off each day: small
  beside the readings; added to load.md.

## Size

- `change_size.py` worked out XS: "no agreed record changes: only drafts or wording". It counts agreed IDs only, and
  the agreed records this change edits are pages without an ID: the system context, the access matrix and four
  architecture pages, the overview among them.
- Settled on **XXL**: the solution architecture (`docs/architecture/overview.md`) changes and a new context is added
  beside six others, which the size table puts at XXL. Suggested depth L, which matches the saved depth.

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-26 | The ask is outside the system's boundary: widen it on purpose, or decline? | widen it, with payroll kept apart from traffic | assumed: widen it, payroll kept apart |
| 2026-12-26 | The system holds no crew plan: add crew planning to the traffic plan, or pay from recorded work spells only? | pay from recorded work spells only; crew planning is OPEN-019 | assumed: work spells only → FR-023, OPEN-019 |
| 2026-12-26 | Do NFR-007, NFR-008 and NFR-009 bind payroll, or does it get its own targets? | leave them standing; ask the customer | assumed: leave them; OPEN-026 |
| 2026-12-26 | Go ahead with CR-001 at size XXL (worked out XS, because the pages changed carry no ID)? | yes | assumed: yes |
| 2026-12-26 | Depth for CR-001? | L (suggested by XXL, and the saved depth) | assumed: L |
| 2026-12-26 | Model effort for reviewer and helper agents? | max (the saved effort) | assumed: max |

## Decision

Applied as drafts on the assumed yes in the Asked table, so the work could go on with no one to ask. It stays
`assessed` until the customer says yes or no; only then can it be set `approved`, and `done` once check.py passes.

Decided: not yet · by: none · date: none · reason: none

## Timeline

| Date | Step | What | Where |
|---|---|---|---|
| 2026-12-26 | requested | take over payroll; pay train crew from hours worked, with overtime; never in the way of safe running | IN-UNK-018 |
| 2026-12-26 | assessed | size XXL (worked out XS), 6 agreed pages touched, 0 agreed IDs | `change_size.py`, `trace.py` |
| 2026-12-26 | changed | docs/requirements/context.md: purpose, scope, diagram, CTX-013, CTX-014; back to draft; applied on the assumed yes, not approved by a person | a7358be |
| 2026-12-26 | changed | docs/requirements/access.md: payroll officer and train crew member roles and rows; back to draft; applied on the assumed yes, not approved by a person | a7358be |
| 2026-12-26 | changed | docs/requirements/payroll.md (new): REQ-017, REQ-018, FR-023, FR-024, FR-025, NFR-013; applied on the assumed yes, not approved by a person | a7358be |
| 2026-12-26 | changed | docs/requirements/system.md: REQ-019, NFR-012; applied on the assumed yes, not approved by a person | a7358be |
| 2026-12-26 | changed | ontology: payroll context, five concepts, RULE-016, RULE-017; context map edge separate ways; applied on the assumed yes, not approved by a person | a7358be |
| 2026-12-26 | changed | docs/architecture/overview.md, principles.md (P6), hexagons.md (payroll hexagon), interfaces.md (I17, I18); back to draft; api and data pages for payroll; applied on the assumed yes, not approved by a person | a7358be |
| 2026-12-26 | changed | UC-009, UC-010 (new, draft); use case overview and build order; applied on the assumed yes, not approved by a person | a7358be |
