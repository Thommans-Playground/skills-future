# Open items

Questions, decisions, actions, risks, concerns and accepted limitations still to settle.

| ID | Kind | What | Owner | Due | From |
|---|---|---|---|---|---|
| OPEN-001 | question | Coverage area is not decided, so the number of satellites, orbits and ground sites are open (REQ-001) | none | | [note](../notes/2026-12-25-satnav-brief.md) |
| OPEN-002 | question | Numeric targets for reliability (service guarantee) and accuracy are not given (REQ-008) | none | | [note](../notes/2026-12-25-satnav-brief.md) |
| OPEN-003 | question | Failure and exception handling is not specified (REQ-002, REQ-003, REQ-004) | none | | [note](../notes/2026-12-25-satnav-brief.md) |
| OPEN-004 | question | Does the replacement week run from the satellite failure or from the start of launch preparation? (REQ-003, REQ-004) | none | | [note](../notes/2026-12-25-satnav-brief.md) |
| OPEN-005 | question | Which operations the system may perform alone and which need an operator's confirmation (REQ-002) | none | | [note](../notes/2026-12-25-satnav-brief.md) |
| OPEN-006 | question | Is any service restricted to some users, such as a protected military signal? (REQ-001) | none | | [note](../notes/2026-12-25-satnav-brief.md) |
| OPEN-007 | question | The upload cycle, measurement rate, computation time and telemetry rate are suggestions, not given (NFR-002, NFR-003, NFR-004, NFR-021) | none | | [requirements](../requirements/navigation-service.md) |
| OPEN-008 | risk | A replacement within a week needs a spare satellite and a launch ready on standby; nobody has said they will be (NFR-020, CTX-016) | none | | [requirements](../requirements/constellation.md) |
| OPEN-009 | question | The vision says "whatever the location" but the coverage area is not decided: is coverage worldwide? (CTX-002) | none | | [context](../requirements/context.md) |
| OPEN-010 | question | Satellite design life, and what ends a satellite's service, are not given (NFR-015, FR-025) | none | | [requirements](../requirements/constellation.md) |
| OPEN-011 | risk | The 10 s time to alarm (NFR-001) holds only while every satellite is in view of an uplink station, or the satellites relay to each other; with about 5 uplink stations (CTX-005) there will be gaps | none | | [hexagons](../architecture/hexagons.md) |
| OPEN-012 | risk | The availability budget treats the two control centres as independent, but they run the same software: one software fault could stop both (NFR-009, NFR-008) | none | | [hexagons](../architecture/hexagons.md) |

## Closed

| ID | What | Outcome | Date |
|---|---|---|---|
