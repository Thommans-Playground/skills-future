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

## Closed

| ID | What | Outcome | Date |
|---|---|---|---|
