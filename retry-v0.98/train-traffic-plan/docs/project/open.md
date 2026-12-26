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

## Closed

| ID | What | Outcome | Date |
|---|---|---|---|
