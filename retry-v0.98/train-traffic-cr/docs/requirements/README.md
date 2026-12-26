# Requirements

One row for each current requirement. Each capability has one file; [system.md](system.md) applies everywhere.

## [Train routing](train-routing.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| FR-001 | Hold a region's traffic plan | Should | Approved |
| FR-002 | Refuse a conflicting plan | Should | Approved |
| FR-003 | Draw up a train's route | Must | Approved |
| FR-004 | Never double-reserve a section | Must | Approved |
| FR-005 | Send an approved route | Must | Approved |
| FR-006 | Propose a new route when a section fails | Must | Approved |

## [Train tracking](train-tracking.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| FR-007 | Position and speed from GPS and own sensors | Must | Approved |
| FR-008 | Keep tracking without GPS | Must | Approved |
| FR-009 | Alert on a lost position | Must | Approved |
| FR-010 | Show a region's trains | Must | Approved |
| FR-011 | Alert on a train off its plan | Must | Approved |
| NFR-001 | Position within 10 yards | Must | Approved |
| NFR-002 | Speed within 1.5 mph | Must | Approved |

## [Collision avoidance](collision-avoidance.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| FR-012 | Detect a threatened collision | Must | Approved |
| FR-013 | Alert dispatchers and drivers | Must | Approved |
| FR-014 | Brake a train at its braking point | Must | Approved |
| FR-015 | Let a dispatcher stop a train | Must | Approved |
| NFR-011 | Detect a threatened collision within 1 s | Must | Approved |

## [Train health and maintenance](train-health.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| FR-016 | Receive onboard readings | Must | Approved |
| FR-017 | Alert on an out-of-range reading | Must | Approved |
| FR-018 | Show a train's onboard state | Must | Approved |
| FR-019 | Estimate failure likelihood for the route | Should | Approved |
| FR-020 | Alert on a likely failure | Should | Approved |
| FR-021 | Record a maintenance job | Should | Approved |
| FR-022 | Show maintenance history | Should | Approved |

## [Crew time and payroll](payroll.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| FR-023 | Record each crew work spell | Must | Draft |
| FR-024 | Crew pay from hours worked, with overtime | Must | Draft |
| FR-025 | Pay run every two weeks for every staff member | Must | Draft |
| NFR-013 | Pay run within 1 hour (assumed) | Must | Draft |

## [System-wide](system.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| NFR-003 | Fail-safe on any single failure | Must | Approved |
| NFR-004 | Criteria hold from 0 to 250 mph | Must | Approved |
| NFR-005 | Hand trains over at the boundary | Should | Approved |
| NFR-006 | Work with kept equipment | Should | Approved |
| NFR-007 | 99.99% available | Must | Approved |
| NFR-008 | Survive any one computer or link failing | Must | Approved |
| NFR-009 | Answer an operator within 1 s | Must | Approved |
| NFR-010 | Hardware change stays in its adapter | Must | Approved |
| NFR-012 | Payroll never reaches a traffic function | Must | Draft |
