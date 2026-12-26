# Open items

Questions, decisions, actions, risks, concerns and accepted limitations still to settle.

<!-- Kind: question | decision | action | risk | concern | limitation. A limitation's What also gives its impact,
     why it was accepted, the way out in steps, and when to revisit it. -->

| ID | Kind | What | Owner | Due | From |
|---|---|---|---|---|---|
| OPEN-001 | question | Which national government and industry standards apply (safety, signalling, communications)? REQ-009 | none | | [brief](../notes/2026-12-26-train-traffic-brief.md) |
| OPEN-002 | question | Besides Navstar GPS, what of the system's own resources locates a train, and how is a train located where GPS cannot reach (tunnels, cuttings)? REQ-005 | none | | [brief](../notes/2026-12-26-train-traffic-brief.md) |
| OPEN-003 | question | At 250 mph a train moves about 122 yards a second: how old may a train's reported position be, given the 10-yard accuracy? REQ-014, REQ-010 | none | | [brief](../notes/2026-12-26-train-traffic-brief.md) |
| OPEN-004 | question | When automatic collision avoidance and a person's intervention disagree, which wins, and who may intervene (dispatcher, driver)? REQ-007 | none | | [brief](../notes/2026-12-26-train-traffic-brief.md) |
| OPEN-005 | question | Which neighbouring operators, and over which interface or standard, does the system exchange traffic with? REQ-011 | none | | [brief](../notes/2026-12-26-train-traffic-brief.md) |
| OPEN-006 | question | Which existing equipment (onboard, trackside, communications) must the system reuse? REQ-012 | none | | [brief](../notes/2026-12-26-train-traffic-brief.md) |
| OPEN-007 | question | How big is it: regions, trains, track length, dispatchers, and messages at peak? Needed for the load. | none | | [brief](../notes/2026-12-26-train-traffic-brief.md) |
| OPEN-008 | question | Who uses the system: dispatchers, traffic planners, drivers, maintenance staff, others? The brief names none. | none | | [brief](../notes/2026-12-26-train-traffic-brief.md) |
| OPEN-009 | question | How is the 99.99% availability measured: over what period, per region or overall, and does planned maintenance count? REQ-013 | none | | [brief](../notes/2026-12-26-train-traffic-brief.md) |
| OPEN-010 | question | What period does a regional traffic plan cover, and what does it hold (timetable, paths, slots)? REQ-003 | none | | [brief](../notes/2026-12-26-train-traffic-brief.md) |
| OPEN-011 | question | Which onboard equipment is predicted to fail, from what data, and what is done with a prediction? REQ-004 | none | | [brief](../notes/2026-12-26-train-traffic-brief.md) |
| OPEN-012 | decision | Set the project's type and criticality in vbench.yaml: the brief says safety-critical (C5), but nothing is set, so VBench reads it as a proof of concept. | none | | [brief](../notes/2026-12-26-train-traffic-brief.md) |
| OPEN-013 | question | How far from its planned position may a train be before the dispatcher is alerted? FR-011 | none | | [train tracking](../requirements/train-tracking.md) |
| OPEN-014 | question | How long are position readings, onboard readings and maintenance records kept? Sets the data growth in load.md. | none | | [load](../requirements/load.md) |
| OPEN-015 | question | What safety margin is added to two trains' braking distances, and where do each train's braking figures come from? FR-012, RULE-010 | none | | [collision-avoidance ontology](../ontology/collision-avoidance/README.md) |
| OPEN-016 | question | What makes a track section unavailable (a trackside fault report, a dispatcher, both), and who reopens it? FR-006, RULE-004 | none | | [railway ontology](../ontology/railway/README.md) |
| OPEN-017 | question | How long may a proposed route hold its sections before it lapses, and how long does the system wait for a train to confirm an issued route? FR-003, FR-005 | none | | [UC-003](../usecases/UC-003-route-train/README.md) |
| OPEN-018 | question | How is a failure's likelihood to be estimated, from which readings and history, and how often during a journey? FR-019 | none | | [UC-007](../usecases/UC-007-predict-failure/README.md) |
| OPEN-019 | question | The system holds no crew plan: nothing records which crew members are planned for which train, though the change request assumes it does. Where do crews and their trains come from, and is crew planning (rostering) wanted in this system? Paying from hours worked does not need it. REQ-018 | none | | [payroll note](../notes/2026-12-26-payroll-change-request.md) |
| OPEN-020 | question | How is a train crew member's actual working time captured: where and how they sign on and off, who may correct a spell, and should the trains' actual running times be used as a check? FR-023 | none | | [payroll note](../notes/2026-12-26-payroll-change-request.md) |
| OPEN-021 | question | Overtime: is an hour beyond 8 in its day that is also beyond 40 in its week paid 1.5 once (assumed) or more? Where do a day and a pay week start for a spell across midnight or a week's end? Do breaks, standby and travel as a passenger count as worked? RULE-016, FR-024 | none | | [payroll note](../notes/2026-12-26-payroll-change-request.md) |
| OPEN-022 | question | What does payroll processing cover beyond gross pay: tax and other deductions, payment to the bank, payslips, legal reports, holiday, sickness, allowances, back pay? Which laws and union agreements apply (CTX-005)? FR-025 | none | | [payroll note](../notes/2026-12-26-payroll-change-request.md) |
| OPEN-023 | question | How are the about 3,500 staff who are not train crew paid: salary, hours or other terms, and from which record? FR-025 | none | | [payroll note](../notes/2026-12-26-payroll-change-request.md) |
| OPEN-024 | question | Taking over from the old machine: which records move (staff, rates, year-to-date totals, history), who keeps staff and rates up to date afterwards, and is a side-by-side run wanted before cut-over? FR-025, CTX-013 | none | | [payroll note](../notes/2026-12-26-payroll-change-request.md) |
| OPEN-025 | risk | Payroll must be in service within 18 months (CTX-013), but the traffic system takes several years in steps (CTX-009) with many answers still open: payroll may have to go live first, on its own. CTX-013 | none | | [payroll note](../notes/2026-12-26-payroll-change-request.md) |
| OPEN-026 | question | Must payroll meet the traffic capabilities' 99.99% availability, full redundancy and 1 s answer (NFR-007, NFR-008, NFR-009), or its own targets? How long may a pay run take (NFR-013, 1 hour assumed)? | none | | [payroll note](../notes/2026-12-26-payroll-change-request.md) |
| OPEN-027 | question | Who may see pay and rates: payroll officers only? May train crew members see their own spells and pay? access.md | none | | [payroll note](../notes/2026-12-26-payroll-change-request.md) |
| OPEN-028 | decision | Build the pay calculation inside the system, or buy a payroll package (CTX-006, principle P5) that this system feeds with work spells? FR-024, FR-025 | none | | [payroll note](../notes/2026-12-26-payroll-change-request.md) |

## Closed

| ID | What | Outcome | Date |
|---|---|---|---|
