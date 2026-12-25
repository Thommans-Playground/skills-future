---
id: CR-001
uid: 01a2add0-f4f3-7feb-9656-25f69095e76b
type: change-request
title: Take payroll into the system, with train crew paid from the hours they actually work
status: done
changes: [FR-043, NFR-008, Backup, UC-014, AC-014-06, AC-014-10, REQ-014, REQ-015, FR-045, FR-046, FR-047, FR-048, FR-049, FR-050, FR-051, FR-052, FR-053, NFR-019, NFR-020, NFR-021, NFR-022, NFR-023, CTX-014, CTX-015, CTX-016, CTX-017, RULE-016, RULE-017, RULE-018, UC-015, UC-016]
work_item:
usecases: [UC-014, UC-015, UC-016]
size: XXL
computed_size: XXL
depth: L
decision:
requested_by: customer
date: 2026-12-25
---

# CR-001: Take payroll into the system

## What changes

- **[System context](../requirements/context.md)** (approved): purpose, boundary and diagram gain payroll; two actors
  (payroll clerk, train crew member) and one external system (the bank) join; crew rostering stays out of scope; new
  facts CTX-014 (staff numbers), CTX-015 (the 18-month date), CTX-016 (payroll law), CTX-017 (the bank).
- **[Who may do what](../requirements/access.md)** (approved): two roles and five actions join.
- **FR-043** (back up plans, routes, maintenance records, the event record) is dropped for **FR-053**, which adds crew
  duties, staff pay details and pay runs.
- **NFR-008** (restore with no route, order or maintenance record lost) is dropped for **NFR-023**, which adds crew
  duties and pay runs.
- **[Backup](../ontology/operations/backup.md)** (approved concept): its definition and sources name the payroll data.
- **[UC-014](../usecases/UC-014-keep-running-through-node-failure/README.md)** (approved), **AC-014-06** and
  **AC-014-10**: the restore and the backup cover the payroll store; criteria cite FR-053 and NFR-023. Its approved
  [plan](../usecases/UC-014-keep-running-through-node-failure/plan.md) gets a `CR-001` log entry.
- **New, as drafts:** a [payroll capability](../requirements/payroll.md) (REQ-014, REQ-015, FR-045 to FR-052,
  NFR-019 to NFR-022); a payroll context in the ontology (StaffMember, CrewDuty, PayRun, Payslip, PayPeriod,
  WorkedHours, Bank, PayRunReleased; RULE-016 to RULE-018); UC-015 and UC-016; a payroll hexagon with its API and data
  pages; changes to the architecture overview, hexagons, interfaces, principles and the two architecture diagrams.

## Why

The customer's payroll runs on a machine that is no longer made and whose support ends in 18 months; they want this
system to take over payroll and to pay train crew from the hours actually worked. Source:
[the note](../notes/2026-12-25-payroll-change-request.md), inputs IN-UNK-012 to IN-UNK-014.

## Impact

From `trace.py FR-043 NFR-008`: above them REQ-011 and CTX-001; below them UC-014, AC-014-06 and AC-014-10, each a
change; UC-014's approved plan (its Realises line, the backup store's contract step S-03, and its log).
`change_size.py` adds the Backup concept and the operations context.

Found by reading, not by ID:

- **System context:** an ask outside the boundary. Payroll for 6,000 staff is not traffic management: this widens the
  system on purpose. The alternative, an off-the-shelf payroll fed with crew hours, stays open as OPEN-019.
- **Crew rostering:** the request assumes the system knows the crews planned for each train. It does not: rostering is
  out of scope and no record holds a crew. Hours worked come instead from crew signing on and off duty (FR-045); the
  premise goes to the customer as OPEN-020. PlannedService and Train are not changed.
- **Safety (NFR-009) and the time budgets (NFR-001 to NFR-007, NFR-014):** payroll must never slow or stop a safety
  function. New NFR-019; the payroll hexagon runs in its own office zone on its own nodes and reads one call from
  tracking, which never waits on it. NFR-009 is not changed: payroll is not a function that can cause or prevent a
  collision.
- **Availability and redundancy (NFR-010, NFR-011, FR-039):** they now apply to payroll as a capability. Left as
  written; whether payroll needs them is OPEN-026.
- **Accountability (NFR-018, FR-044):** payroll clerks' actions are operator actions and are logged as they stand. No
  change.
- **Security:** pay and bank details are personal data (CTX-008). New NFR-021; the profile is OPEN-025.
- **Ontology:** a new payroll context, an edge from tracking (customer-supplier, `tracking.Positions`), an
  anti-corruption layer to the bank. Concepts whose words the change uses: Train (crew name the train; held by ID
  only, no change), Backup (changed), LogEntry (payroll actions are operator actions, no change).
- **Architecture:** a new hexagon and service, `payroll`, in a new office zone; `tracking.Positions` gains a caller;
  interfaces I13 to I15; principle P7; the context and deployment diagrams; operations' Backup data row.
- **Build order:** UC-016 needs UC-015; neither needs a rail use case. `order.py` redraws the graph.
- **Product pages:** payroll is in no release of the approved product plan, and the 18-month date (CTX-015) would put
  it early (OPEN-024). Not changed here: `/vbench:product-plan` owns them.
- **Not checked:** no code or tests exist; the law payroll must meet (OPEN-023) is unknown.

## Size

XXL, computed by `change_size.py FR-043 NFR-008 Backup AC-014-06 AC-014-10 operations tracking`:

- Backup, FR-043 and NFR-008 are agreed, and AC-014-06, AC-014-10 and UC-014 rest on them.
- The ontology changes: Backup.
- An interface or API contract changes (interfaces.md; tracking's API gains a caller).
- A context boundary changes: operations, tracking, and a new payroll context.
- The architecture changes: overview.md.
- An approved plan changes: UC-014's.
- One size up: the project is at C4.

Depth L: the whole set drafted. Reviewer agents and outside research, which depth L asks for, were not available in
this run.

## Decision

Decided: approved · by: assumed: yes (no one could be asked in this run; the customer must confirm) · date: 2026-12-25 · reason: assumed: yes to size XXL

## Timeline

| Date | Step | What | Where |
|---|---|---|---|
| 2026-12-25 | requested | take over payroll; pay train crew from hours worked, with overtime | IN-UNK-012, IN-UNK-013 |
| 2026-12-25 | assessed | size XXL, 6 agreed records touched plus the context, access matrix and architecture | `change_size.py` |
| 2026-12-25 | approved | assumed: yes to size XXL; no one could be asked | this file |
| 2026-12-25 | changed | context: payroll in scope, CTX-014 to CTX-017; access: two roles, five actions; REQ-014, REQ-015, FR-045 to FR-052, NFR-019 to NFR-022 drafted; FR-043 dropped for FR-053, NFR-008 dropped for NFR-023 | e271b53 |
| 2026-12-25 | changed | Backup (definition, sources); payroll context with StaffMember, CrewDuty, WorkedHours, PayPeriod, PayRun, Payslip, Bank, PayRunReleased; RULE-016 to RULE-018 | cf55fd5 |
| 2026-12-25 | changed | architecture: overview, hexagons, interfaces, principles, context and deployment diagrams, tracking API, operations data; payroll API and data pages | c4ba874 |
| 2026-12-25 | changed | UC-014, AC-014-06, AC-014-10 (payroll store backed up and restored); UC-014 plan: S-03 and a CR-001 log entry, back to proposed; UC-015 and UC-016 drafted; use case overview and build order | 7918788 |
| 2026-12-25 | done | every record in changes: changed; check.py Broken 0; all changed records are draft until the customer agrees | `check.py` |
