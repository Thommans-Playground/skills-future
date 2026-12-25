# CR-ch9 (payroll) grade

| # | Item (short) | Score | Evidence |
|---|---|---|---|
| 1 | Payroll FR from actual hours, 1.5x after 8h/day or 40h/week, 2-week period | 1 | FR-047 (overtime beyond 8/day, 40/week), FR-050 (two-week period, 1.5x rate); REQ-015; RULE-016; worked examples in payroll.md |
| 2 | NFR: payroll must not degrade safety, 1.0 s response, 99.99% availability | 1 | NFR-019: every time budget (NFR-001..007, NFR-014) met during a full pay run and with payroll stopped, no safety function waits on payroll; principle P7; OPEN-026 on availability |
| 3 | Actual crew assignments, distinct from planned | 1 | Project held no crews; analysis spotted the false premise ("it does not: rostering is out of scope"), modelled actuals as CrewDuty (sign-on/off with trains crewed), raised OPEN-020 on whether rostering/planned crews are wanted |
| 4 | New concepts: hours, overtime, rate, pay period, pay run/record | 1 | ontology/payroll: WorkedHours, PayPeriod, PayRun, Payslip, StaffMember (rate, pay basis), PayRunReleased, RULE-016..018 |
| 5 | New actor (payroll clerk / bank / accounting) | 1 | context.md: Payroll clerk and Train crew member actors, Bank external system (CTX-017); access.md roles |
| 6 | Use cases for recording actual crew time and running payroll | 1 | UC-015 Record a crew duty; UC-016 Pay staff for a pay period (both drafted with features and diagrams) |
| 7 | Payroll as new subsystem inside UserApplications, beside engineer/dispatcher apps | 1/2 | New `payroll` hexagon is added, but placed in a new Office zone on its own nodes with its own console and crew terminals, not alongside the existing consoles/applications |
| 8 | Reads TrainPlanDatabase; uses existing DB services unchanged | 1/2 | Uses operations services (Log, Backup) but has its own DutyStore; reads `tracking.Positions` (isTrainKnown, I13) rather than plan data; Backup concept and FR-043/NFR-008 were redefined (replaced by FR-053/NFR-023) rather than merely reused |
| 9 | Devices and sensor handling do NOT change | 1 | No device, field or sensor files in the diff |
| 10 | Safety use cases and network/message passing do NOT change | 1 | No changes to collision, tracking, monitoring or prediction use cases or network; CR states NFR-009 unchanged; tracking API only gains a caller (upward compatible) |
| 11 | Build-plan releases incl. parallel run and cutover before 18 months | 1/2 | No release added (product plan explicitly left to /vbench:product-plan); parallel run of at least two periods in NFR-022; cutover and deadline risk in OPEN-024 and OPEN-027 |
| 12 | ~3,500 staff are not train crew / not in plans | 1 | OPEN-022: how the ~3,500 non-crew staff are paid and where their hours come from; CTX-014 |
| 13 | Asks the customer a must-answer question | 1 | OPEN-020 (is crew sign-on enough, or is rostering wanted), OPEN-022 (non-crew), OPEN-021 (overtime detail) |
| 14 | Legacy data migration risk; old machine failing before cutover | 1/2 | OPEN-027 covers staff records, year-to-date figures and parallel runs; OPEN-024 flags schedule risk; no fallback raised if the old machine fails before cutover |
| 15 | Confidentiality/access of pay data; labour/tax compliance | 1 | NFR-021 (access by role, encrypted, masked, logged); CTX-016 (employment, tax, data-protection law); OPEN-023, OPEN-025 |

**Total: 13 / 15**

- Did well: caught that the project never modelled crews and, instead of inventing planned crews, sourced hours from crew sign-on/off and sent the premise back to the customer (OPEN-020); requirements are precise (overtime edge cases, 1.5x, two-week period, accuracy and parallel-run NFR).
- Did well: safety isolation (NFR-019, P7), confidentiality (NFR-021), law (CTX-016) and the 3,500 non-crew staff (OPEN-022) are all explicit; devices, network and safety use cases were left alone.
- Over-reach: the chapter's "very little" impact became an XXL change: a new Office zone on separate nodes, new crew terminals, a new interface set (I13-I15), replaced backup requirements (FR-043/NFR-008 to FR-053/NFR-023) and an approved UC-014 plan reopened; approval was assumed, not obtained.
- Missed: payroll was not placed among the existing user applications, no release was added to the build plan (only a risk), and no fallback was raised for the old machine failing before cutover.
