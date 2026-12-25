# Requirements

One row for each current requirement. Each capability has one file; [system.md](system.md) applies everywhere.
Read them against the [system context](context.md), [who may do what](access.md) and the [load](load.md).

## [Navigation service](navigation-service.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| FR-001 | Broadcast the navigation signal | Must | Draft |
| FR-002 | Determine orbits and clocks | Must | Draft |
| FR-003 | Generate navigation messages each cycle | Must | Draft |
| FR-004 | Check each message independently | Must | Draft |
| FR-005 | Upload before the current message expires | Must | Draft |
| FR-006 | Steer system time to UTC | Must | Draft |
| FR-007 | Mark a satellite unusable on an integrity breach | Must | Draft |
| FR-008 | Restore a satellite only on a supervisor's confirmation | Must | Draft |
| FR-009 | Publish a notice before a planned outage | Could | Draft |
| FR-010 | Update or cancel a notice | Could | Draft |
| NFR-001 | Time to alarm 10 s | Must | Draft, CTX-009 |
| NFR-002 | Message refresh every 3 hours | Must | Draft, CTX-003 |
| NFR-003 | Computation within 15 minutes | Must | Draft |
| NFR-004 | Measurement every 30 s | Must | Draft, CTX-005 |
| NFR-005 | Range error 1 m, 95% | Must | Draft, CTX-009 |
| NFR-006 | Notice 48 hours ahead | Could | Draft, CTX-001 |

## [Constellation](constellation.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| FR-011 | Open a launch campaign, start its clock | Must | Draft |
| FR-012 | Record launch-preparation steps | Must | Draft |
| FR-013 | Acquire the satellite after separation | Must | Draft |
| FR-014 | Bring the satellite into its slot | Must | Draft |
| FR-015 | Run in-orbit checkout tests | Must | Draft |
| FR-016 | Declare operational, start broadcasting | Must | Draft |
| FR-017 | Warn when the campaign clock runs late | Must | Draft |
| FR-018 | Raise an anomaly, mark unusable | Must | Draft |
| FR-019 | Recover a satellite by command | Must | Draft |
| FR-020 | Declare a satellite failed | Must | Draft |
| FR-021 | Propose a replacement | Must | Draft |
| FR-022 | Open a replacement campaign with a one-week deadline | Must | Draft |
| FR-023 | Predict drift out of the slot | Should | Draft |
| FR-024 | Command a station-keeping manoeuvre | Should | Draft |
| FR-025 | Dispose of and passivate a satellite | Could | Draft |
| FR-026 | Release the slot | Must | Draft |
| FR-027 | Show satellites and slots | Must | Draft |
| NFR-019 | Under 168 hours to transmit | Must | Draft |
| NFR-020 | Replacement within 7 days | Must | Draft |
| NFR-021 | Telemetry read every second | Must | Draft, CTX-003 |
| NFR-022 | Anomaly to unusable in 10 s | Must | Draft, CTX-003 |

## [Operations](operations.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| FR-028 | Alert the operator on duty | Must | Draft |
| FR-029 | Escalate an unacknowledged alert | Must | Draft |
| FR-030 | Run routine work automatically | Must | Draft |
| FR-031 | Manual mode per satellite | Must | Draft |
| FR-032 | Record every command and decision | Must | Draft |
| FR-033 | Backup power without interruption | Must | Draft |
| FR-034 | Return to purchased power | Must | Draft |
| FR-035 | Warn on low backup fuel | Must | Draft |
| FR-036 | Move traffic to a backup link | Must | Draft |
| FR-037 | Move traffic back | Must | Draft |
| FR-038 | Keep the standby centre in step | Must | Draft |
| FR-039 | Standby centre takes over | Must | Draft |
| NFR-023 | Alert in 5 s, escalate after 5 minutes | Must | Draft, CTX-004 |
| NFR-024 | No interruption on power loss | Must | Draft |
| NFR-025 | Link failover in 30 s | Must | Draft |
| NFR-026 | Takeover within 1 hour | Must | Draft, CTX-005 |

## [Maintenance](maintenance.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| FR-040 | Open a work order on a fault | Should | Draft |
| FR-041 | Move function to a redundant unit first | Should | Draft |
| FR-042 | Return to service after acceptance test | Should | Draft |
| FR-043 | Accept only verified, tested releases | Should | Draft |
| FR-044 | Install an approved release | Should | Draft |
| FR-045 | Roll back a failed release | Should | Draft |
| NFR-027 | Repair within 4 hours on average | Should | Draft, CTX-011 |
| NFR-028 | Roll back within 15 minutes | Should | Draft, CTX-004 |

## [System-wide](system.md)

| ID | In short | Priority | Status |
|---|---|---|---|
| NFR-007 | Availability 99.5% | Must | Draft |
| NFR-008 | No single failure stops the service | Must | Draft |
| NFR-009 | Control available 99.9% | Must | Draft |
| NFR-010 | Routine work needs no operator | Must | Draft |
| NFR-011 | Transmissions within allocation | Must | Draft |
| NFR-012 | Standard interfaces | Must | Draft |
| NFR-013 | Off-the-shelf first | Should | Draft |
| NFR-014 | New signals keep old receivers working | Should | Draft |
| NFR-015 | 12-year satellite life | Should | Draft, CTX-003 |
| NFR-016 | Authenticated commands | Must | Draft |
| NFR-017 | Audit trail | Must | Draft |
| NFR-018 | Data loss at most 5 minutes | Must | Draft, CTX-005 |
