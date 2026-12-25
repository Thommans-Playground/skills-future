# Open items

Questions, decisions, actions, risks, concerns and accepted limitations still to settle.

| ID | Kind | What | Owner | Due | From |
|---|---|---|---|---|---|
| OPEN-001 | question | Which national government and industry standards apply (REQ-010), and what safety integrity level they set for collision avoidance | none | | [note](../notes/2026-12-25-train-traffic-brief.md) |
| OPEN-002 | question | The brief calls the system safety-critical; the project profile says criticality 4, where 5 is "safety or the law is breached". The owner to confirm or change the score in vbench.yaml | none | | [note](../notes/2026-12-25-train-traffic-brief.md) |
| OPEN-003 | question | What the system may command (REQ-006): does it stop trains and set routes itself, or advise a person; do existing interlockings and onboard protection stay the final safety authority | none | | [note](../notes/2026-12-25-train-traffic-brief.md) |
| OPEN-004 | risk | Off-the-shelf hardware and software may not support complete functional redundancy at 99.99% availability (REQ-010) | none | | [note](../notes/2026-12-25-train-traffic-brief.md) |
| OPEN-005 | question | Which existing onboard and wayside equipment must be reused, and whether it works at 250 mph (REQ-010) | none | | [note](../notes/2026-12-25-train-traffic-brief.md) |
| OPEN-006 | question | At what confidence (always, 95%) the 10-yard, 1.5-mph and 1-second figures hold, and for which operator inputs the 1 s applies (REQ-010) | none | | [note](../notes/2026-12-25-train-traffic-brief.md) |
| OPEN-007 | question | How many trains, regions, dispatchers and track sections the system must carry (REQ-004) | none | | [note](../notes/2026-12-25-train-traffic-brief.md) |
| OPEN-008 | question | Which neighbouring operators, what they exchange, and in what format (REQ-005) | none | | [note](../notes/2026-12-25-train-traffic-brief.md) |
| OPEN-009 | question | The baseline and target for "lower operating costs", so the goal can be measured | none | | [note](../notes/2026-12-25-train-traffic-brief.md) |
| OPEN-010 | risk | GPS plus own sources may not give position to 10 yards and speed to 1.5 mph at 250 mph and in tunnels (FR-012, FR-013, NFR-012, NFR-013); the product plan's riskiest assumption | none | | [traffic monitoring](../requirements/traffic-monitoring.md) |
| OPEN-011 | question | How many planned services a traffic plan, and how many sections a route, may hold, and what the user sees at the limit (FR-001, FR-006) | none | | [traffic planning](../requirements/traffic-planning.md) |
| OPEN-012 | question | The time budget's rates, all assumed: position once a second (NFR-002), display under 2 s (NFR-003), prediction cycle 1 s (NFR-004), sensors once a second (NFR-006), failover 1 s (NFR-007) | none | | [traffic monitoring](../requirements/traffic-monitoring.md) |
| OPEN-013 | question | Which onboard units are monitored, with their sensors, rates and safe ranges (FR-031) | none | | [onboard monitoring](../requirements/onboard-monitoring.md) |
| OPEN-014 | risk | How accurate a failure prediction must be before anyone acts on it, and its alert threshold (FR-034, FR-035) | none | | [onboard monitoring](../requirements/onboard-monitoring.md) |
| OPEN-015 | question | How long readings, alarms, maintenance records, the event record and the operator log are kept (FR-033, FR-044) | none | | [onboard monitoring](../requirements/onboard-monitoring.md) |
| OPEN-016 | question | How long a restore from backup may take (NFR-008) | none | | [operations](../requirements/operations.md) |
| OPEN-017 | question | May a dispatcher act for a train engineer, such as braking a train whose cab does not answer, beyond the automatic stop (FR-027) | none | | [access](../requirements/access.md) |
| OPEN-018 | question | What the existing cab display can show and which keys it has (acknowledge key, tones, colours), which the cab modes of UC-009 assume (CTX-004, OPEN-005) | none | | [UC-009](../usecases/UC-009-order-a-train/README.md) |
| OPEN-019 | decision | Payroll inside this system (as CR-001 drafts it, CTX-016) or in a separate off-the-shelf payroll fed with crew hours from this system (CTX-010); either way it must stay out of the safety functions (NFR-019) | none | | [note](../notes/2026-12-25-payroll-change-request.md) |
| OPEN-020 | question | The change request says the system knows which crews are planned for each train; it does not: crew rostering is out of scope and nothing holds a crew. Is crew sign-on and sign-off of duty enough (FR-045, as drafted), should the engineer's duty come from the cab sign-on, or is crew rostering wanted too | none | | [note](../notes/2026-12-25-payroll-change-request.md) |
| OPEN-021 | question | Overtime detail for RULE-016 and FR-047: does an hour over 8 in a day also count toward the 40 in a week (assumed no), which day a duty crossing midnight belongs to (assumed the day it starts), when the week starts (assumed Monday), do paid leave and travel to work count, and are there other premiums (nights, rest days, holidays) | none | | [note](../notes/2026-12-25-payroll-change-request.md) |
| OPEN-022 | question | How the staff who are not train crew (about 3,500) are paid: salaried, hourly from timesheets, or otherwise, and where their hours come from (FR-049, FR-050) | none | | [note](../notes/2026-12-25-payroll-change-request.md) |
| OPEN-023 | question | Which deductions and returns the law and the staff's contracts require (tax, social insurance, pensions, union dues), which bank, payment format and cut-off, how payslips reach staff, and the year-end filings (CTX-016, FR-050, FR-051) | none | | [note](../notes/2026-12-25-payroll-change-request.md) |
| OPEN-024 | risk | Payroll must be in service within 18 months (CTX-015), but the system is designed only, nothing is built, delivery runs over several years (CTX-013) and payroll is in no release of the product plan; payroll also needs the operations service (log, backup, node pairs) built first. The product plan's release order to be revisited | none | | [note](../notes/2026-12-25-payroll-change-request.md) |
| OPEN-025 | question | Pay and bank details are personal data: which data-protection law applies, how long pay records must be kept, and whether the profile's security 3 and obligations 3 in vbench.yaml should rise for payroll (NFR-021, CTX-008) | none | | [note](../notes/2026-12-25-payroll-change-request.md) |
| OPEN-026 | question | Does payroll need the system-wide 99.99% availability and an active and standby pair (NFR-010, NFR-011, FR-039), or a lower target that still pays on time (NFR-020) | none | | [note](../notes/2026-12-25-payroll-change-request.md) |
| OPEN-027 | question | Cut-over from the old payroll machine: moving staff records and year-to-date figures, and how many pay periods run in parallel before it is switched off (NFR-022) | none | | [note](../notes/2026-12-25-payroll-change-request.md) |

## Closed

| ID | What | Outcome | Date |
|---|---|---|---|
