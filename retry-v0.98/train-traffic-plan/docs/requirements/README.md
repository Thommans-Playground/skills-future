# Requirements

One row for each current requirement. Each capability has one file; [system.md](system.md) applies everywhere.

## [Train routing](train-routing.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| FR-001 | Hold a region's traffic plan | Should | Draft |
| FR-002 | Refuse a conflicting plan | Should | Draft |
| FR-003 | Draw up a train's route | Must | Draft |
| FR-004 | Never double-reserve a section | Must | Draft |
| FR-005 | Send an approved route | Must | Draft |
| FR-006 | Propose a new route when a section fails | Must | Draft |

## [Train tracking](train-tracking.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| FR-007 | Position and speed from GPS and own sensors | Must | Draft |
| FR-008 | Keep tracking without GPS | Must | Draft |
| FR-009 | Alert on a lost position | Must | Draft |
| FR-010 | Show a region's trains | Must | Draft |
| FR-011 | Alert on a train off its plan | Must | Draft |
| NFR-001 | Position within 10 yards | Must | Draft |
| NFR-002 | Speed within 1.5 mph | Must | Draft |

## [Collision avoidance](collision-avoidance.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| FR-012 | Detect a threatened collision | Must | Draft |
| FR-013 | Alert dispatchers and drivers | Must | Draft |
| FR-014 | Brake a train at its braking point | Must | Draft |
| FR-015 | Let a dispatcher stop a train | Must | Draft |
| NFR-011 | Detect a threatened collision within 1 s | Must | Draft |

## [Train health and maintenance](train-health.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| FR-016 | Receive onboard readings | Must | Draft |
| FR-017 | Alert on an out-of-range reading | Must | Draft |
| FR-018 | Show a train's onboard state | Must | Draft |
| FR-019 | Estimate failure likelihood for the route | Should | Draft |
| FR-020 | Alert on a likely failure | Should | Draft |
| FR-021 | Record a maintenance job | Should | Draft |
| FR-022 | Show maintenance history | Should | Draft |

## [System-wide](system.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| NFR-003 | Fail-safe on any single failure | Must | Draft |
| NFR-004 | Criteria hold from 0 to 250 mph | Must | Draft |
| NFR-005 | Hand trains over at the boundary | Should | Draft |
| NFR-006 | Work with kept equipment | Should | Draft |
| NFR-007 | 99.99% available | Must | Draft |
| NFR-008 | Survive any one computer or link failing | Must | Draft |
| NFR-009 | Answer an operator within 1 s | Must | Draft |
| NFR-010 | Hardware change stays in its adapter | Must | Draft |
