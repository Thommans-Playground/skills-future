# Requirements

One row for each current requirement. Each capability has one file; [system.md](system.md) applies everywhere.
Read them against the [system context](context.md) and [who may do what](access.md).

## [Traffic planning](traffic-planning.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| FR-001 | build a regional traffic plan for a period | Should | Approved |
| FR-002 | check a plan for section conflicts | Should | Approved |
| FR-003 | publish a conflict-free plan | Should | Approved |
| FR-004 | withdraw a published plan | Should | Approved |
| FR-005 | copy an earlier plan | Could | Approved |
| FR-006 | draw up a train's route | Must | Approved |
| FR-007 | refuse an infeasible or conflicting route | Must | Approved |
| FR-008 | issue a route onboard, held until acknowledged | Must | Approved |
| FR-009 | change a running train's route | Must | Approved |
| FR-010 | cancel a route not yet started | Should | Approved |
| FR-011 | ask the interlocking to set the sections ahead | Must | Approved |
| NFR-001 | route check within 1 s | Must | Approved |

## [Traffic monitoring](traffic-monitoring.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| FR-012 | position and speed from GPS plus own sources | Must | Approved |
| FR-013 | carry on without GPS, marked degraded | Must | Approved |
| FR-014 | live display of every train in a region | Must | Approved |
| FR-015 | alert on lateness beyond the margin | Should | Approved |
| FR-016 | show each section's state | Must | Approved |
| FR-017 | take a section out of service and back | Should | Approved |
| FR-018 | list trains routed over a closed section | Should | Approved |
| FR-019 | offer a train to a neighbour | Should | Approved |
| FR-020 | accept or refuse a neighbour's train | Should | Approved |
| FR-021 | move responsibility at the boundary point | Should | Approved |
| FR-022 | hand a region's control to another dispatcher | Should | Approved |
| FR-023 | one controlling dispatcher per region | Must | Approved |
| NFR-002 | position once a second | Must | Approved |
| NFR-003 | display positions under 2 s old | Must | Approved |

## [Collision avoidance](collision-avoidance.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| FR-024 | predict separation conflicts every cycle | Must | Approved |
| FR-025 | warn dispatcher and both engineers | Must | Approved |
| FR-026 | stop a train automatically as a last resort | Must | Approved |
| FR-027 | dispatcher orders slow, stop, hold | Must | Approved |
| FR-028 | only the controlling dispatcher releases | Must | Approved |
| FR-029 | a silent train fills its last section plus braking distance | Must | Approved |
| FR-030 | record every warning, stop, order and release | Must | Approved |
| NFR-004 | prediction cycle within 1 s | Must | Approved |
| NFR-005 | warning lead time at 250 mph | Must | Approved |

## [Onboard monitoring](onboard-monitoring.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| FR-031 | read each monitored unit's sensors | Must | Approved |
| FR-032 | alarm the engineer and the dispatcher | Must | Approved |
| FR-033 | keep readings as the unit's history | Should | Approved |
| FR-034 | estimate failure before the journey's end | Should | Approved |
| FR-035 | alert on a likely failure, with the nearest depot | Should | Approved |
| FR-036 | record maintenance | Should | Approved |
| FR-037 | correct a record by adding a correction | Should | Approved |
| FR-038 | show a train's maintenance history | Should | Approved |
| NFR-006 | sensors once a second, alarm within 1 s | Must | Approved |

## [Operations](operations.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| FR-039 | active and standby node, failover without loss | Must | Approved |
| FR-040 | show node and link states | Must | Approved |
| FR-041 | alert on a failed node, link or feed | Must | Approved |
| FR-042 | take a standby out of service and back | Should | Approved |
| FR-044 | log system events and operator actions | Must | Approved |
| FR-053 | back up and restore, payroll data included | Must | Draft |
| NFR-007 | failover within 1 s | Must | Approved |
| NFR-023 | restore with nothing accepted lost, pay included | Must | Draft |

## [Payroll](payroll.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| FR-045 | crew sign on and off duty, naming their trains | Must | Draft |
| FR-046 | correct a duty by adding a correction | Should | Draft |
| FR-047 | hours per day and week, normal and overtime | Must | Draft |
| FR-048 | flag open duties and unchecked trains | Should | Draft |
| FR-049 | keep each staff member's pay details | Must | Draft |
| FR-050 | work out every staff member's pay each two weeks | Must | Draft |
| FR-051 | check and release a pay run; pay and payslips on release | Must | Draft |
| FR-052 | correct released pay by a later adjustment | Should | Draft |
| NFR-019 | payroll never slows or stops a safety function | Must | Draft |
| NFR-020 | pay run within 2 hours | Must | Draft |
| NFR-021 | pay seen only by payroll clerks; logged | Must | Draft |
| NFR-022 | pay correct to the cent; parallel run | Must | Draft |

## [System-wide](system.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| NFR-009 | safety integrity level of the standard | Must | Approved |
| NFR-010 | 99.99% availability | Must | Approved |
| NFR-011 | no single failure removes a capability | Must | Approved |
| NFR-012 | position within 10 yards | Must | Approved |
| NFR-013 | speed within 1.5 mph | Must | Approved |
| NFR-014 | operator input answered within 1 s | Must | Approved |
| NFR-015 | existing devices through adapters, unchanged | Must | Approved |
| NFR-016 | a new device touches only its adapter | Must | Approved |
| NFR-017 | commands and exchanges authenticated | Must | Approved |
| NFR-018 | operator actions logged, unalterable | Must | Approved |
