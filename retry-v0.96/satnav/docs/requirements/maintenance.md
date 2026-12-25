# Maintenance

Lets maintainers keep the ground equipment and the software in service over a long life, cheaply and without
stopping the service.

## Functional requirements

| ID | The system shall … | Priority | Status | From |
|---|---|---|---|---|
| FR-040 | When the system detects a fault in ground equipment, it shall open a work order for that equipment. | Should | Draft | REQ-005 |
| FR-041 | When a maintainer takes ground equipment out of service, the system shall first move its function to a redundant unit. | Should | Draft | REQ-005, REQ-008 |
| FR-042 | The system shall return repaired ground equipment to service only after its acceptance test passes. | Should | Draft | REQ-005 |
| FR-043 | The system shall accept a software release for deployment only when its origin is verified and its tests have passed. | Should | Draft | REQ-009 |
| FR-044 | When a supervisor approves a software release, the system shall install it on its ground element or upload it to its satellite. | Should | Draft | REQ-009 |
| FR-045 | If an installed software release fails its post-installation check, then the system shall restore the previous release. | Should | Draft | REQ-009 |

## Non-functional requirements

| ID | Quality | Fit criterion | How to check | Priority | Status | From |
|---|---|---|---|---|---|---|
| NFR-027 | Time to repair | Mean time to return failed ground equipment to service is at most 4 hours (assumed) | work-order records over a quarter | Should | Draft | REQ-005, CTX-011 |
| NFR-028 | Safe software change | A failed installation is rolled back to the previous release within 15 minutes, with no loss of the navigation service (assumed) | rollback rehearsal on the test bed | Should | Draft | REQ-009, CTX-004 |

## Requests

### REQ-005: Easy to maintain

Asked by the customer, 2026-12-25. From the brief, What the system must do and Quality targets; [note](../notes/2026-12-25-satnav-brief.md).

> The system is maintained by maintainers, who are outside the system. It is easy to maintain, to keep maintenance
> costs down.

**Story:** As a maintainer, I want to find and fix faults quickly and cheaply, so that the system stays in service at
a low maintenance cost.

### REQ-009: Long-lived and extensible

Asked by the customer, 2026-12-25. From the brief, Quality targets and Context and expectations; [note](../notes/2026-12-25-satnav-brief.md).

> The system has a long service life, especially the space-based elements; its functionality can be enhanced later;
> its architecture is expected to evolve, relying on existing standards as far as practical.

**Story:** As the customer, I want the system to last and to grow with new functions, so that the investment pays off
over many years.

## Out of scope

- Repairing satellites in orbit: a satellite is recovered by command, or replaced.

## Asked

| Date | Asked | Recommended | Answer |
|---|---|---|---|
| 2026-12-25 | Can a work order be cancelled, for example when the fault clears on its own? | yes, with a reason | assumed: yes → FR-040 |
| 2026-12-25 | May the person who prepared a release also approve it? | no: a different supervisor approves | assumed: no → FR-044 |
